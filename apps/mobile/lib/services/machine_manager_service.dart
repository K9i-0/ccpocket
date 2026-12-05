import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/logger.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../models/machine.dart';
import '../utils/network_endpoint.dart';
import '../utils/uuid_v4.dart';
import 'bridge_endpoint_probe.dart';

typedef BridgeWsUrlResolver = Future<String> Function(
  Machine machine, {
  String? password,
  Future<String?> Function()? promptForPassword,
});

typedef BridgeHttpBaseUrlResolver = Future<String> Function(
  Machine machine, {
  String? password,
  Future<String?> Function()? promptForPassword,
});

/// Returns the ID of the machine whose Bridge tunnel listens on [localPort].
typedef BridgeTunnelMachineIdResolver = String? Function(int localPort);

/// Manages machine configurations, health status, and version info.
///
/// Responsibilities:
/// - CRUD operations for machine configurations
/// - Automatic save on connection (recordConnection)
/// - Periodic health checks with version fetching
/// - Secure credential storage (API keys, SSH passwords/keys)
/// - Migration from old data formats
class MachineManagerService {
  // New storage key for unified Machine model
  static const _prefsKey = 'machines_v2';
  // Old keys for migration
  static const _oldMachinesKey = 'remote_machines';
  static const _oldUrlHistoryKey = 'url_history';
  static const _secureKeyPrefix = 'machine_';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;
  final BridgeEndpointProbe _endpointProbe;

  final _machinesController =
      StreamController<List<MachineWithStatus>>.broadcast();
  List<Machine> _machines = [];
  final Map<String, MachineStatus> _statusCache = {};
  final Map<String, DateTime> _lastChecked = {};

  /// Bumped by [markConnected] so a health check that started before a live
  /// connection was established cannot overwrite it with a stale failure.
  final Map<String, int> _connectionEpochs = {};
  final Map<String, String> _lastErrors = {};
  final Map<String, BridgeVersionInfo> _versionCache = {};
  final Set<String> _authRequiredIds = {};
  BridgeWsUrlResolver? _bridgeWsUrlResolver;
  BridgeHttpBaseUrlResolver? _bridgeHttpBaseUrlResolver;
  BridgeTunnelMachineIdResolver? _bridgeTunnelMachineIdResolver;
  Timer? _healthCheckTimer;

  MachineManagerService(
    this._prefs,
    this._secureStorage, {
    BridgeEndpointProbe? endpointProbe,
    Future<http.Response> Function(Uri url)? versionHttpGet,
  }) : _endpointProbe = endpointProbe ?? BridgeEndpointProbe(),
       _versionHttpGet = versionHttpGet ?? http.get;

  /// Reads `/version`; replaced in tests.
  final Future<http.Response> Function(Uri url) _versionHttpGet;
  bool _disposed = false;

  void configureBridgeTunnelResolvers({
    BridgeWsUrlResolver? wsUrlResolver,
    BridgeHttpBaseUrlResolver? httpBaseUrlResolver,
    BridgeTunnelMachineIdResolver? machineIdForLocalPort,
  }) {
    _bridgeWsUrlResolver = wsUrlResolver;
    _bridgeHttpBaseUrlResolver = httpBaseUrlResolver;
    _bridgeTunnelMachineIdResolver = machineIdForLocalPort;
  }

  /// Stream of machines with their current status
  Stream<List<MachineWithStatus>> get machines => _machinesController.stream;

  /// Current list of machines
  List<Machine> get currentMachines => List.unmodifiable(_machines);

  /// Get machines with current status and version info
  List<MachineWithStatus> get machinesWithStatus {
    return _machines.map((m) {
      return MachineWithStatus(
        machine: m,
        status: _statusCache[m.id] ?? MachineStatus.unknown,
        lastChecked: _lastChecked[m.id],
        lastError: _lastErrors[m.id],
        versionInfo: _versionCache[m.id],
        authRequired: _authRequiredIds.contains(m.id),
      );
    }).toList();
  }

  /// Initialize service, migrate if needed, and load machines
  Future<void> init() async {
    await _migrateIfNeeded();
    _machines = await _loadFromPrefs();
    _sortMachines();
    _notifyListeners();
    // Start health check after loading
    await checkAllHealth();
  }

  /// Migrate from old RemoteMachine + UrlHistoryEntry to new Machine format
  Future<void> _migrateIfNeeded() async {
    // Check if already migrated
    if (_prefs.containsKey(_prefsKey)) return;

    final machines = <Machine>[];
    final seenKeys = <String>{}; // host:port keys for deduplication

    // 1. Migrate old RemoteMachine entries (mark as favorites)
    final oldMachinesRaw = _prefs.getString(_oldMachinesKey);
    if (oldMachinesRaw != null && oldMachinesRaw.isNotEmpty) {
      try {
        final list = jsonDecode(oldMachinesRaw) as List;
        for (final e in list) {
          final old = e as Map<String, dynamic>;
          final host = normalizeHostInput(old['host'] as String);
          final port = old['port'] as int? ?? 8765;
          final key = endpointIdentityKey(host, port);

          if (seenKeys.add(key)) {
            machines.add(
              Machine(
                id: old['id'] as String? ?? generateUuidV4(),
                name: old['name'] as String?,
                host: host,
                port: port,
                useSsl: old['useSsl'] as bool? ?? false,
                connectionMode: old['useSsl'] == true
                    ? BridgeConnectionMode.secureOnly
                    : BridgeConnectionMode.automatic,
                hasResolvedTransport: old['useSsl'] == true,
                hasApiKey: old['hasApiKey'] as bool? ?? false,
                isFavorite: true, // Mark saved machines as favorites
                sshEnabled: old['sshEnabled'] as bool? ?? false,
                sshUsername: old['sshUsername'] as String?,
                sshPort: old['sshPort'] as int? ?? 22,
                sshAuthType: _parseSshAuthType(old['sshAuthType']),
                sshJumpHost: old['sshJumpHost'] as String?,
                sshJumpPort: old['sshJumpPort'] as int? ?? 22,
                sshJumpUsername: old['sshJumpUsername'] as String?,
                sshJumpAuthType: _parseSshAuthType(old['sshJumpAuthType']),
                hasCredentials: old['hasCredentials'] as bool? ?? false,
                hasJumpCredentials: old['hasJumpCredentials'] as bool? ?? false,
              ),
            );
          }
        }
      } catch (e) {
        logger.error('[MachineManager] Failed to migrate old machines', e);
      }
    }

    // 2. Migrate URL history entries (not favorites)
    final urlHistoryRaw = _prefs.getString(_oldUrlHistoryKey);
    if (urlHistoryRaw != null && urlHistoryRaw.isNotEmpty) {
      try {
        final list = jsonDecode(urlHistoryRaw) as List;
        for (final e in list) {
          final entry = e as Map<String, dynamic>;
          final url = entry['url'] as String;
          final uri = Uri.tryParse(url);
          if (uri == null) continue;

          final host = normalizeHostInput(uri.host);
          final port = uri.hasPort ? uri.port : 8765;
          final useSsl = uri.scheme == 'wss' || uri.scheme == 'https';
          final key = endpointIdentityKey(host, port);

          if (seenKeys.add(key)) {
            // Migrate API key to secure storage
            final apiKey = entry['apiKey'] as String?;
            final machineId = generateUuidV4();
            if (apiKey != null && apiKey.isNotEmpty) {
              await _secureStorage.write(
                key: '$_secureKeyPrefix${machineId}_api',
                value: apiKey,
              );
            }

            final lastConnectedStr = entry['lastConnected'] as String?;
            DateTime? lastConnected;
            if (lastConnectedStr != null) {
              lastConnected = DateTime.tryParse(lastConnectedStr);
            }

            machines.add(
              Machine(
                id: machineId,
                name: entry['name'] as String?,
                host: host,
                port: port,
                useSsl: useSsl,
                connectionMode: useSsl
                    ? BridgeConnectionMode.secureOnly
                    : BridgeConnectionMode.automatic,
                hasResolvedTransport: useSsl,
                hasApiKey: apiKey != null && apiKey.isNotEmpty,
                lastConnected: lastConnected,
                isFavorite: false, // URL history entries are not favorites
              ),
            );
          }
        }
      } catch (e) {
        logger.error('[MachineManager] Failed to migrate URL history', e);
      }
    }

    // Save migrated data
    if (machines.isNotEmpty) {
      _machines = machines;
      await _saveToPrefs();
      logger.info('[MachineManager] Migrated ${machines.length} machines');
    }

    // Note: Keep old keys for rollback safety
  }

  SshAuthType _parseSshAuthType(dynamic value) {
    if (value == 'privateKey') return SshAuthType.privateKey;
    return SshAuthType.password;
  }

  /// Load machines from SharedPreferences
  Future<List<Machine>> _loadFromPrefs() async {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      final machinesByEndpoint = <String, List<Machine>>{};
      for (final entry in list) {
        final parsed = Machine.fromJson(entry as Map<String, dynamic>);
        final machine = parsed.copyWith(
          host: normalizeHostInput(parsed.host),
          sshJumpHost: parsed.sshJumpHost == null
              ? null
              : normalizeHostInput(parsed.sshJumpHost!),
        );
        machinesByEndpoint
            .putIfAbsent(machine.uniqueKey, () => [])
            .add(machine);
      }
      final result = <Machine>[];
      for (final machines in machinesByEndpoint.values) {
        result.add(await _mergeStoredMachines(machines));
      }
      return result;
    } catch (e) {
      logger.error('[MachineManager] Failed to load machines', e);
      return [];
    }
  }

  Future<Machine> _mergeStoredMachines(List<Machine> machines) async {
    var winner = machines.first;
    for (final candidate in machines.skip(1)) {
      if (_preferStoredMachine(candidate, winner)) winner = candidate;
    }
    if (machines.length == 1) return winner;

    try {
      String? apiKey = await getApiKey(winner.id);
      String? sshPassword = await getSshPassword(winner.id);
      String? sshPrivateKey = await getSshPrivateKey(winner.id);
      String? sshJumpPassword = await getSshJumpPassword(winner.id);
      String? sshJumpPrivateKey = await getSshJumpPrivateKey(winner.id);
      for (final machine in machines) {
        if (machine.id == winner.id) continue;
        apiKey ??= await getApiKey(machine.id);
        sshPassword ??= await getSshPassword(machine.id);
        sshPrivateKey ??= await getSshPrivateKey(machine.id);
        sshJumpPassword ??= await getSshJumpPassword(machine.id);
        sshJumpPrivateKey ??= await getSshJumpPrivateKey(machine.id);
      }

      await _saveCredentials(
        winner.id,
        apiKey: apiKey,
        sshPassword: sshPassword,
        sshPrivateKey: sshPrivateKey,
        sshJumpPassword: sshJumpPassword,
        sshJumpPrivateKey: sshJumpPrivateKey,
      );
      for (final machine in machines) {
        if (machine.id != winner.id) await _deleteCredentials(machine.id);
      }
      return winner.copyWith(
        hasApiKey: apiKey != null && apiKey.isNotEmpty,
        hasCredentials:
            (sshPassword != null && sshPassword.isNotEmpty) ||
            (sshPrivateKey != null && sshPrivateKey.isNotEmpty),
        hasJumpCredentials:
            (sshJumpPassword != null && sshJumpPassword.isNotEmpty) ||
            (sshJumpPrivateKey != null && sshJumpPrivateKey.isNotEmpty),
      );
    } catch (error) {
      logger.error(
        '[MachineManager] Failed to merge duplicate credentials',
        error,
      );
      return winner;
    }
  }

  bool _preferStoredMachine(Machine candidate, Machine current) {
    if (candidate.isFavorite != current.isFavorite) return candidate.isFavorite;
    return (candidate.lastConnected?.millisecondsSinceEpoch ?? 0) >
        (current.lastConnected?.millisecondsSinceEpoch ?? 0);
  }

  /// Save machines to SharedPreferences
  Future<void> _saveToPrefs() async {
    final json = jsonEncode(_machines.map((m) => m.toJson()).toList());
    await _prefs.setString(_prefsKey, json);
  }

  /// Sort machines: favorites first, then by lastConnected DESC
  void _sortMachines() {
    _machines.sort((a, b) {
      // Favorites first
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      // Then by lastConnected (most recent first)
      final aTime = a.lastConnected?.millisecondsSinceEpoch ?? 0;
      final bTime = b.lastConnected?.millisecondsSinceEpoch ?? 0;
      return bTime - aTime;
    });
  }

  /// Enforce maximum history size (keep favorites + most recent)
  Future<void> _enforceMaxHistory() async {
    if (_machines.length <= AppConstants.maxMachineHistory) return;

    // Keep all favorites
    final favorites = _machines.where((m) => m.isFavorite).toList();
    final nonFavorites = _machines.where((m) => !m.isFavorite).toList();

    // Sort non-favorites by lastConnected
    nonFavorites.sort((a, b) {
      final aTime = a.lastConnected?.millisecondsSinceEpoch ?? 0;
      final bTime = b.lastConnected?.millisecondsSinceEpoch ?? 0;
      return bTime - aTime;
    });

    // Keep enough non-favorites to reach max
    final keepCount = AppConstants.maxMachineHistory - favorites.length;
    final toKeep = nonFavorites
        .take(keepCount.clamp(0, nonFavorites.length))
        .toList();

    // Remove excess machines and their credentials
    final toRemove = nonFavorites.skip(keepCount.clamp(0, nonFavorites.length));
    for (final m in toRemove) {
      await _deleteCredentials(m.id);
    }

    _machines = [...favorites, ...toKeep];
  }

  /// Notify listeners of updated machine list
  void _notifyListeners() {
    _machinesController.add(machinesWithStatus);
  }

  // ---- Machine Lookup ----

  /// Find machine by host:port (unique key)
  Machine? findByHostPort(String host, int port) {
    final normalizedHost = normalizeHostInput(host);
    final identity = endpointIdentityKey(normalizedHost, port);
    try {
      return _machines.firstWhere(
        (m) => endpointIdentityKey(m.host, m.port) == identity,
      );
    } catch (_) {
      return null;
    }
  }

  /// Find the saved machine that a live Bridge connection URL points at.
  ///
  /// SSH-tunnelled connections use a local forward
  /// (`127.0.0.1:<ephemeral port>`) that no saved machine matches, so fall back
  /// to the machine whose tunnel owns that local port.
  Machine? findByBridgeEndpoint(String host, int port) {
    final direct = findByHostPort(host, port);
    if (direct != null) return direct;
    final resolver = _bridgeTunnelMachineIdResolver;
    if (resolver == null || normalizeHostInput(host) != '127.0.0.1') {
      return null;
    }
    final machineId = resolver(port);
    return machineId == null ? null : getMachine(machineId);
  }

  /// Get machine by ID
  Machine? getMachine(String id) {
    try {
      return _machines.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  // ---- Auto-save on Connection ----

  /// Record a successful connection (auto-save).
  /// Creates new machine or updates existing one's lastConnected.
  Future<Machine> recordConnection({
    required String host,
    required int port,
    String? apiKey,
    String? name,
    bool? useSsl,
    BridgeConnectionMode? connectionMode,
    bool markFavorite = false,
  }) async {
    final normalizedHost = normalizeHostInput(host);
    var machine = findByHostPort(normalizedHost, port);

    if (machine != null) {
      // Update existing machine
      machine = machine.copyWith(
        host: normalizedHost,
        lastConnected: DateTime.now(),
        name: name ?? machine.name,
        isFavorite: markFavorite ? true : machine.isFavorite,
        useSsl: useSsl ?? machine.useSsl,
        connectionMode: connectionMode ?? machine.connectionMode,
        hasResolvedTransport:
            connectionMode == BridgeConnectionMode.automatic && useSsl != null
            ? true
            : machine.hasResolvedTransport,
      );
      final index = _machines.indexWhere((m) => m.id == machine!.id);
      if (index != -1) {
        _machines[index] = machine;
      }
    } else {
      // Create new machine
      machine = Machine(
        id: generateUuidV4(),
        host: normalizedHost,
        port: port,
        name: name,
        useSsl: useSsl ?? false,
        connectionMode:
            connectionMode ??
            (useSsl == true
                ? BridgeConnectionMode.secureOnly
                : BridgeConnectionMode.automatic),
        hasResolvedTransport:
            connectionMode == BridgeConnectionMode.automatic && useSsl != null,
        lastConnected: DateTime.now(),
        hasApiKey: apiKey != null && apiKey.isNotEmpty,
        isFavorite: markFavorite,
      );
      _machines.add(machine);
    }

    // Save API key if provided
    if (apiKey != null && apiKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_api',
        value: apiKey,
      );
      machine = machine.copyWith(hasApiKey: true);
      final index = _machines.indexWhere((m) => m.id == machine!.id);
      if (index != -1) {
        _machines[index] = machine;
      }
    }

    // Enforce max history and sort
    await _enforceMaxHistory();
    _sortMachines();
    await _saveToPrefs();
    _notifyListeners();

    return machine;
  }

  /// Mark the saved machine for [host]:[port] as online after a successful
  /// WebSocket connection, clearing any stale health-check error.
  ///
  /// The machine card status otherwise only reflects the last HTTP health
  /// probe, so an error from a failed probe would linger after the app
  /// reconnected on its own.
  void markConnected(String host, int port) {
    final machine = findByHostPort(host, port);
    if (machine == null) return;
    _connectionEpochs[machine.id] = (_connectionEpochs[machine.id] ?? 0) + 1;
    final wasOnline = _statusCache[machine.id] == MachineStatus.online;
    _statusCache[machine.id] = MachineStatus.online;
    _lastChecked[machine.id] = DateTime.now();
    final hadError = _lastErrors.remove(machine.id) != null;
    if (!wasOnline || hadError) _notifyListeners();
    unawaited(_refreshVersionAfterConnect(machine));
  }

  /// A new connection may be to a Bridge that was restarted on another
  /// version (that is how it is updated), so the version read by the last
  /// health probe can be stale: read it again.
  Future<void> _refreshVersionAfterConnect(Machine machine) async {
    final before = _versionCache[machine.id];
    await _fetchVersionInfo(machine);
    if (_disposed || _versionCache[machine.id] == before) return;
    _notifyListeners();
  }

  // ---- CRUD Operations ----

  /// Generate a new machine with unique ID
  Machine createNew({
    String? name,
    required String host,
    int port = 8765,
    bool useSsl = false,
  }) {
    return Machine(
      id: generateUuidV4(),
      name: name,
      host: normalizeHostInput(host),
      port: port,
      useSsl: useSsl,
    );
  }

  /// Add a new machine
  Future<void> addMachine(
    Machine machine, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
  }) async {
    final normalizedMachine = machine.copyWith(
      host: normalizeHostInput(machine.host),
      sshJumpHost: machine.sshJumpHost == null
          ? null
          : normalizeHostInput(machine.sshJumpHost!),
    );
    // Check if machine with same host:port already exists
    final existingIndex = _machines.indexWhere(
      (m) => endpointIdentityKey(m.host, m.port) == normalizedMachine.uniqueKey,
    );
    final existing = existingIndex == -1 ? null : _machines[existingIndex];
    final storedMachine = existing == null
        ? normalizedMachine
        : normalizedMachine.copyWith(id: existing.id);
    if (existingIndex != -1) {
      // Update existing machine
      _machines[existingIndex] = storedMachine;
    } else {
      _machines.add(storedMachine);
    }

    // Save credentials securely
    await _saveCredentials(
      storedMachine.id,
      apiKey: apiKey,
      sshPassword: sshPassword,
      sshPrivateKey: sshPrivateKey,
      sshJumpPassword: sshJumpPassword,
      sshJumpPrivateKey: sshJumpPrivateKey,
    );

    // Update hasApiKey and hasCredentials flags
    final hasApiKey =
        (apiKey != null && apiKey.isNotEmpty) || (existing?.hasApiKey ?? false);
    final hasCredentials =
        (sshPassword != null && sshPassword.isNotEmpty) ||
        (sshPrivateKey != null && sshPrivateKey.isNotEmpty) ||
        (existing?.hasCredentials ?? false);
    final hasJumpCredentials =
        (sshJumpPassword != null && sshJumpPassword.isNotEmpty) ||
        (sshJumpPrivateKey != null && sshJumpPrivateKey.isNotEmpty) ||
        (existing?.hasJumpCredentials ?? false);

    if (existingIndex != -1) {
      _machines[existingIndex] = storedMachine.copyWith(
        hasApiKey: hasApiKey,
        hasCredentials: hasCredentials,
        hasJumpCredentials: hasJumpCredentials,
      );
    } else {
      _machines[_machines.length - 1] = storedMachine.copyWith(
        hasApiKey: hasApiKey,
        hasCredentials: hasCredentials,
        hasJumpCredentials: hasJumpCredentials,
      );
    }

    _sortMachines();
    await _saveToPrefs();
    _notifyListeners();

    // Check health for the new/updated machine
    await checkHealth(storedMachine.id);
  }

  /// Saves the OS a Bridge reported, so the list can show it while offline.
  Future<void> _rememberPlatform(String machineId, String? platform) async {
    if (platform == null || platform.isEmpty) return;
    final index = _machines.indexWhere((m) => m.id == machineId);
    if (index == -1 || _machines[index].lastKnownPlatform == platform) return;
    _machines[index] = _machines[index].copyWith(lastKnownPlatform: platform);
    await _saveToPrefs();
  }

  /// Update an existing machine
  Future<void> updateMachine(
    Machine machine, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
    bool clearApiKey = false,
    bool clearCredentials = false,
    bool clearJumpCredentials = false,
  }) async {
    final index = _machines.indexWhere((m) => m.id == machine.id);
    if (index == -1) return;
    final normalizedMachine = machine.copyWith(
      host: normalizeHostInput(machine.host),
      sshJumpHost: machine.sshJumpHost == null
          ? null
          : normalizeHostInput(machine.sshJumpHost!),
    );

    // Handle credential updates
    if (clearApiKey) {
      await _secureStorage.delete(key: '$_secureKeyPrefix${machine.id}_api');
    } else if (apiKey != null && apiKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_api',
        value: apiKey,
      );
    }

    if (clearCredentials) {
      await _secureStorage.delete(
        key: '$_secureKeyPrefix${machine.id}_ssh_pass',
      );
      await _secureStorage.delete(
        key: '$_secureKeyPrefix${machine.id}_ssh_key',
      );
    }
    if (sshPassword != null && sshPassword.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_ssh_pass',
        value: sshPassword,
      );
    }
    if (sshPrivateKey != null && sshPrivateKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_ssh_key',
        value: sshPrivateKey,
      );
    }

    if (clearJumpCredentials) {
      await _secureStorage.delete(
        key: '$_secureKeyPrefix${machine.id}_jump_ssh_pass',
      );
      await _secureStorage.delete(
        key: '$_secureKeyPrefix${machine.id}_jump_ssh_key',
      );
    }
    if (sshJumpPassword != null && sshJumpPassword.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_jump_ssh_pass',
        value: sshJumpPassword,
      );
    }
    if (sshJumpPrivateKey != null && sshJumpPrivateKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machine.id}_jump_ssh_key',
        value: sshJumpPrivateKey,
      );
    }

    // Update flags
    final existingApiKey = await getApiKey(machine.id);
    final existingPassword = await getSshPassword(machine.id);
    final existingKey = await getSshPrivateKey(machine.id);
    final existingJumpPassword = await getSshJumpPassword(machine.id);
    final existingJumpKey = await getSshJumpPrivateKey(machine.id);

    _machines[index] = normalizedMachine.copyWith(
      hasApiKey: existingApiKey != null && existingApiKey.isNotEmpty,
      hasCredentials:
          (existingPassword != null && existingPassword.isNotEmpty) ||
          (existingKey != null && existingKey.isNotEmpty),
      hasJumpCredentials:
          (existingJumpPassword != null && existingJumpPassword.isNotEmpty) ||
          (existingJumpKey != null && existingJumpKey.isNotEmpty),
    );

    _sortMachines();
    await _saveToPrefs();
    _notifyListeners();
  }

  /// Delete a machine and its credentials
  Future<void> deleteMachine(String id) async {
    _machines.removeWhere((m) => m.id == id);
    await _deleteCredentials(id);
    _statusCache.remove(id);
    _lastChecked.remove(id);
    _lastErrors.remove(id);
    _versionCache.remove(id);
    _authRequiredIds.remove(id);
    await _saveToPrefs();
    _notifyListeners();
  }

  /// Toggle favorite status for a machine
  Future<void> toggleFavorite(String machineId) async {
    final index = _machines.indexWhere((m) => m.id == machineId);
    if (index == -1) return;

    _machines[index] = _machines[index].copyWith(
      isFavorite: !_machines[index].isFavorite,
    );
    _sortMachines();
    await _saveToPrefs();
    _notifyListeners();
  }

  // ---- Health Check ----

  /// Check health of a specific machine and fetch version info
  Future<MachineStatus> checkHealth(
    String machineId, {
    Duration timeout = const Duration(seconds: 5),
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    final storedMachine = getMachine(machineId);
    if (storedMachine == null) return MachineStatus.unknown;
    var machine = storedMachine;
    final connectionEpoch = _connectionEpochs[machineId] ?? 0;

    try {
      final usesSshTunnel = machine.sshJumpHost?.trim().isNotEmpty == true;
      final canProbeDirectly = !usesSshTunnel;
      if (machine.connectionMode == BridgeConnectionMode.automatic &&
          canProbeDirectly) {
        var result = await _endpointProbe.probe(
          host: machine.host,
          port: machine.port,
          mode: machine.hasResolvedTransport
              ? machine.useSsl
                    ? BridgeConnectionMode.secureOnly
                    : BridgeConnectionMode.standardOnly
              : BridgeConnectionMode.automatic,
          timeout: timeout,
        );
        if (!result.isReachable &&
            machine.hasResolvedTransport &&
            !machine.useSsl) {
          result = await _endpointProbe.probe(
            host: machine.host,
            port: machine.port,
            mode: BridgeConnectionMode.secureOnly,
            timeout: timeout,
          );
        }
        final latest = getMachine(machineId);
        if (latest == null) return MachineStatus.unknown;
        if (!_hasSameProbeTarget(storedMachine, latest)) {
          return _statusCache[machineId] ?? MachineStatus.unknown;
        }
        if (!result.isReachable) {
          _statusCache[machineId] = MachineStatus.offline;
          _lastErrors[machineId] =
              machine.hasResolvedTransport && machine.useSsl
              ? machineErrorSecureConnectionUnavailable
              : machineErrorBridgeNotFound;
          _versionCache.remove(machineId);
          _authRequiredIds.remove(machineId);
          return _finishHealthCheck(machineId, connectionEpoch);
        }

        if (machine.useSsl != result.useSsl || !machine.hasResolvedTransport) {
          machine = latest.copyWith(
            useSsl: result.useSsl,
            hasResolvedTransport: true,
          );
          final index = _machines.indexWhere((item) => item.id == machineId);
          if (index != -1) {
            _machines[index] = machine;
            await _saveToPrefs();
          }
        }

        _statusCache[machineId] = MachineStatus.online;
        _lastErrors.remove(machineId);
        await _fetchVersionInfo(
          machine,
          password: password,
          promptForPassword: promptForPassword,
        );
        return _finishHealthCheck(machineId, connectionEpoch);
      }

      if (machine.connectionMode == BridgeConnectionMode.automatic &&
          usesSshTunnel &&
          (machine.useSsl || !machine.hasResolvedTransport)) {
        final latest = getMachine(machineId);
        if (latest == null) return MachineStatus.unknown;
        if (!_hasSameProbeTarget(storedMachine, latest)) {
          return _statusCache[machineId] ?? MachineStatus.unknown;
        }
        machine = latest.copyWith(useSsl: false, hasResolvedTransport: true);
        final index = _machines.indexWhere((item) => item.id == machineId);
        if (index != -1) {
          _machines[index] = machine;
          await _saveToPrefs();
        }
      }

      final httpBaseUrl = await _buildHttpBaseUrl(
        machine,
        password: password,
        promptForPassword: promptForPassword,
      );
      final healthUrl = '$httpBaseUrl/health';
      final response = await http.get(Uri.parse(healthUrl)).timeout(timeout);

      if (response.statusCode == 200) {
        _statusCache[machineId] = MachineStatus.online;
        _lastErrors.remove(machineId);
        if (_healthRequiresAuth(response.body)) {
          _authRequiredIds.add(machineId);
        } else {
          _authRequiredIds.remove(machineId);
        }

        // Fetch version info for online machines
        await _fetchVersionInfo(
          machine,
          password: password,
          promptForPassword: promptForPassword,
        );
      } else {
        _statusCache[machineId] = MachineStatus.offline;
        _lastErrors[machineId] =
            machine.connectionMode == BridgeConnectionMode.secureOnly
            ? machineErrorSecureConnectionUnavailable
            : 'HTTP ${response.statusCode}';
        _versionCache.remove(machineId);
        _authRequiredIds.remove(machineId);
      }
    } on http.ClientException catch (e) {
      // Connection refused = server not running (offline), not network issue
      _statusCache[machineId] = MachineStatus.offline;
      _lastErrors[machineId] =
          machine.connectionMode == BridgeConnectionMode.secureOnly
          ? machineErrorSecureConnectionUnavailable
          : e.message;
      _versionCache.remove(machineId);
      _authRequiredIds.remove(machineId);
    } on TimeoutException {
      _statusCache[machineId] = MachineStatus.unreachable;
      _lastErrors[machineId] =
          machine.connectionMode == BridgeConnectionMode.secureOnly
          ? machineErrorSecureConnectionUnavailable
          : 'Connection timeout';
      _versionCache.remove(machineId);
      _authRequiredIds.remove(machineId);
    } catch (e) {
      _statusCache[machineId] = MachineStatus.offline;
      _lastErrors[machineId] =
          machine.connectionMode == BridgeConnectionMode.secureOnly
          ? machineErrorSecureConnectionUnavailable
          : e.toString();
      _versionCache.remove(machineId);
      _authRequiredIds.remove(machineId);
    }

    return _finishHealthCheck(machineId, connectionEpoch);
  }

  static bool _healthRequiresAuth(String body) {
    try {
      final json = jsonDecode(body);
      return json is Map<String, dynamic> && json['auth'] == 'required';
    } catch (_) {
      return false;
    }
  }

  bool _hasSameProbeTarget(Machine before, Machine after) =>
      before.host == after.host &&
      before.port == after.port &&
      before.connectionMode == after.connectionMode &&
      before.useSsl == after.useSsl &&
      before.hasResolvedTransport == after.hasResolvedTransport &&
      before.sshJumpHost == after.sshJumpHost;

  MachineStatus _finishHealthCheck(String machineId, int connectionEpoch) {
    if (_statusCache[machineId] != MachineStatus.online &&
        (_connectionEpochs[machineId] ?? 0) != connectionEpoch) {
      // The bridge connected while this probe was in flight; the live
      // connection is more authoritative than the stale probe failure.
      _statusCache[machineId] = MachineStatus.online;
      _lastErrors.remove(machineId);
    }
    _lastChecked[machineId] = DateTime.now();
    _notifyListeners();
    return _statusCache[machineId]!;
  }

  /// Fetch version info from /version endpoint
  Future<void> _fetchVersionInfo(
    Machine machine, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    try {
      final httpBaseUrl = await _buildHttpBaseUrl(
        machine,
        password: password,
        promptForPassword: promptForPassword,
      );
      final versionUrl = '$httpBaseUrl/version';
      final response = await _versionHttpGet(Uri.parse(versionUrl))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final info = BridgeVersionInfo.fromJson(json);
        _versionCache[machine.id] = info;
        await _rememberPlatform(machine.id, info.platform);
      }
    } catch (e) {
      // Version endpoint is optional, don't treat as error
      logger.warning(
        '[MachineManager] Failed to fetch version for ${machine.id}',
        e,
      );
    }
  }

  /// Check health of all machines
  Future<void> checkAllHealth() async {
    await Future.wait(_machines.map((m) => checkHealth(m.id)));
  }

  /// Start periodic health check
  void startPeriodicHealthCheck({
    Duration interval = const Duration(seconds: 30),
  }) {
    stopPeriodicHealthCheck();
    _healthCheckTimer = Timer.periodic(interval, (_) => checkAllHealth());
  }

  /// Stop periodic health check
  void stopPeriodicHealthCheck() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = null;
  }

  // ---- Secure Credential Management ----

  Future<void> _saveCredentials(
    String machineId, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
  }) async {
    if (apiKey != null && apiKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machineId}_api',
        value: apiKey,
      );
    }
    if (sshPassword != null && sshPassword.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machineId}_ssh_pass',
        value: sshPassword,
      );
    }
    if (sshPrivateKey != null && sshPrivateKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machineId}_ssh_key',
        value: sshPrivateKey,
      );
    }
    if (sshJumpPassword != null && sshJumpPassword.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machineId}_jump_ssh_pass',
        value: sshJumpPassword,
      );
    }
    if (sshJumpPrivateKey != null && sshJumpPrivateKey.isNotEmpty) {
      await _secureStorage.write(
        key: '$_secureKeyPrefix${machineId}_jump_ssh_key',
        value: sshJumpPrivateKey,
      );
    }
  }

  Future<void> _deleteCredentials(String machineId) async {
    await _secureStorage.delete(key: '$_secureKeyPrefix${machineId}_api');
    await _secureStorage.delete(key: '$_secureKeyPrefix${machineId}_ssh_pass');
    await _secureStorage.delete(key: '$_secureKeyPrefix${machineId}_ssh_key');
    await _secureStorage.delete(
      key: '$_secureKeyPrefix${machineId}_jump_ssh_pass',
    );
    await _secureStorage.delete(
      key: '$_secureKeyPrefix${machineId}_jump_ssh_key',
    );
  }

  /// Get API key for a machine
  Future<String?> getApiKey(String machineId) async {
    return await _secureStorage.read(key: '$_secureKeyPrefix${machineId}_api');
  }

  /// Get SSH password for a machine
  Future<String?> getSshPassword(String machineId) async {
    return await _secureStorage.read(
      key: '$_secureKeyPrefix${machineId}_ssh_pass',
    );
  }

  /// Get SSH private key for a machine
  Future<String?> getSshPrivateKey(String machineId) async {
    return await _secureStorage.read(
      key: '$_secureKeyPrefix${machineId}_ssh_key',
    );
  }

  /// Get SSH jump host password for a machine
  Future<String?> getSshJumpPassword(String machineId) async {
    return await _secureStorage.read(
      key: '$_secureKeyPrefix${machineId}_jump_ssh_pass',
    );
  }

  /// Get SSH jump host private key for a machine
  Future<String?> getSshJumpPrivateKey(String machineId) async {
    return await _secureStorage.read(
      key: '$_secureKeyPrefix${machineId}_jump_ssh_key',
    );
  }

  /// Build WebSocket URL with API key if available
  Future<String> buildWsUrl(String machineId) async {
    final machine = getMachine(machineId);
    if (machine == null) throw ArgumentError('Machine not found: $machineId');

    var url = await _buildWsUrl(machine);
    final apiKey = await getApiKey(machineId);
    if (apiKey != null && apiKey.isNotEmpty) {
      url = '$url?token=$apiKey';
    }
    return url;
  }

  Future<String> buildWsUrlWithSshCredentials(
    String machineId, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    final machine = getMachine(machineId);
    if (machine == null) throw ArgumentError('Machine not found: $machineId');

    var url = await _buildWsUrl(
      machine,
      password: password,
      promptForPassword: promptForPassword,
    );
    final apiKey = await getApiKey(machineId);
    if (apiKey != null && apiKey.isNotEmpty) {
      url = '$url?token=$apiKey';
    }
    return url;
  }

  Future<String> _buildWsUrl(
    Machine machine, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    final resolver = _bridgeWsUrlResolver;
    if (resolver == null) return machine.wsUrl;
    return await resolver(
      machine,
      password: password,
      promptForPassword: promptForPassword,
    );
  }

  Future<String> _buildHttpBaseUrl(
    Machine machine, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    final resolver = _bridgeHttpBaseUrlResolver;
    if (resolver == null) return machine.httpUrl;
    return await resolver(
      machine,
      password: password,
      promptForPassword: promptForPassword,
    );
  }

  /// Dispose resources
  void dispose() {
    _disposed = true;
    stopPeriodicHealthCheck();
    _machinesController.close();
  }
}
