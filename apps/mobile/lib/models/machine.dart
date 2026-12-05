import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/network_endpoint.dart';

part 'machine.freezed.dart';
part 'machine.g.dart';

const machineErrorBridgeNotFound = 'bridge_not_found';
const machineErrorSecureConnectionUnavailable = 'secure_connection_unavailable';

Map<String, dynamic> _migrateMachineJson(Map<String, dynamic> json) {
  final migrated = Map<String, dynamic>.from(json);
  migrated.putIfAbsent(
    'connectionMode',
    () => json['useSsl'] == true ? 'secureOnly' : 'automatic',
  );
  migrated.putIfAbsent('hasResolvedTransport', () => false);
  return migrated;
}

/// Compare semantic version strings with up to three numeric components.
///
/// Returns a negative value when [left] is older than [right], zero when they
/// are equal, and a positive value when [left] is newer than [right].
int compareSemanticVersions(String left, String right) {
  final parts1 = left.split('.').map(int.tryParse).toList();
  final parts2 = right.split('.').map(int.tryParse).toList();

  for (var i = 0; i < 3; i++) {
    final p1 = i < parts1.length ? (parts1[i] ?? 0) : 0;
    final p2 = i < parts2.length ? (parts2[i] ?? 0) : 0;
    if (p1 != p2) return p1 - p2;
  }
  return 0;
}

/// Status of a machine's Bridge Server
enum MachineStatus {
  /// Not checked yet
  unknown,

  /// Health check passed (Bridge Server running)
  online,

  /// Health check failed (Bridge Server not running)
  offline,

  /// Network unreachable or connection refused
  unreachable,
}

/// How the app chooses the Bridge transport for a machine.
enum BridgeConnectionMode {
  /// Probe HTTPS and HTTP without credentials, preferring HTTPS.
  automatic,

  /// Require HTTPS/WSS and never fall back to plaintext.
  secureOnly,

  /// Use HTTP/WS without probing HTTPS.
  standardOnly,
}

/// SSH authentication type
/// What kind of computer a saved Mac or PC is; picks its icon in the list.
enum MachineDeviceKind { laptop, desktop, server }

enum SshAuthType {
  /// Password authentication
  password,

  /// Private key authentication
  privateKey,
}

/// Bridge Server version information from /version endpoint
@freezed
abstract class BridgeVersionInfo with _$BridgeVersionInfo {
  const BridgeVersionInfo._();

  const factory BridgeVersionInfo({
    required String version,
    String? nodeVersion,
    String? platform,
    String? arch,
    String? gitCommit,
    String? gitBranch,

    /// What started the Bridge: `desktop-app` (the Sozoro desktop app's
    /// launcher) or `other`. Null on Bridges that do not report it.
    String? managedBy,
  }) = _BridgeVersionInfo;

  factory BridgeVersionInfo.fromJson(Map<String, dynamic> json) =>
      _$BridgeVersionInfoFromJson(json);

  /// Compare versions (simple semver comparison)
  /// Returns: negative if this is older, 0 if equal, positive if this is newer
  int compareTo(String otherVersion) =>
      compareSemanticVersions(version, otherVersion);

  /// Check if update is needed (this version is older than expected)
  bool needsUpdate(String expectedVersion) => compareTo(expectedVersion) < 0;

  /// The Sozoro desktop app runs this Bridge and updates it on restart, so
  /// the SSH update (which drives the `setup` service) does not apply.
  bool get isManagedByDesktopApp => managedBy == 'desktop-app';
}

/// Unified machine model combining saved machines and recent connections.
///
/// Key features:
/// - name is optional (defaults to host:port display)
/// - lastConnected for recency sorting
/// - isFavorite for pinning important machines
/// - host:port is the unique key for deduplication
@freezed
abstract class Machine with _$Machine {
  const Machine._();

  const factory Machine({
    /// Unique identifier (UUID)
    required String id,

    /// User-friendly display name (optional - shows host:port if null)
    String? name,

    /// IP address or hostname (typically Tailscale IP like 100.64.x.x)
    required String host,

    /// Bridge Server port
    @Default(8765) int port,

    /// Whether to connect via secure WebSocket/HTTP
    @Default(false) bool useSsl,

    /// Whether the transport is detected or explicitly required.
    @Default(BridgeConnectionMode.automatic)
    BridgeConnectionMode connectionMode,

    /// Whether [useSsl] contains a successful automatic probe result.
    @Default(false) bool hasResolvedTransport,

    /// Whether API key is stored in secure storage
    @Default(false) bool hasApiKey,

    /// Last successful connection time
    DateTime? lastConnected,

    /// Shape of the icon in the list, chosen by the user.
    @JsonKey(unknownEnumValue: MachineDeviceKind.laptop)
    @Default(MachineDeviceKind.laptop)
    MachineDeviceKind deviceKind,

    /// Whether this machine is pinned/favorited (shows at top)
    @Default(false) bool isFavorite,

    // ---- SSH Configuration ----

    /// Whether SSH remote startup is enabled
    @Default(false) bool sshEnabled,

    /// SSH username
    String? sshUsername,

    /// SSH port
    @Default(22) int sshPort,

    /// SSH authentication type
    @Default(SshAuthType.password) SshAuthType sshAuthType,

    /// Optional SSH jump host used to reach the target SSH server
    String? sshJumpHost,

    /// SSH jump host port
    @Default(22) int sshJumpPort,

    /// Optional SSH jump username. Defaults to [sshUsername] when omitted.
    String? sshJumpUsername,

    /// SSH authentication type for the jump host when separate credentials are saved.
    @Default(SshAuthType.password) SshAuthType sshJumpAuthType,

    /// Whether SSH credentials are saved (password or private key in secure storage)
    @Default(false) bool hasCredentials,

    /// Whether separate SSH jump host credentials are saved in secure storage.
    @Default(false) bool hasJumpCredentials,
  }) = _Machine;

  factory Machine.fromJson(Map<String, dynamic> json) =>
      _$MachineFromJson(_migrateMachineJson(json));

  /// Display name (name if set, otherwise host:port)
  String get displayName => name ?? formatHostPort(host, port);

  /// WebSocket URL for this machine
  String get wsUrl =>
      formatUriOrigin(scheme: useSsl ? 'wss' : 'ws', host: host, port: port);

  /// HTTP base URL for health checks
  String get httpUrl => formatUriOrigin(
    scheme: useSsl ? 'https' : 'http',
    host: host,
    port: port,
  );

  /// Unique key for deduplication (host:port)
  String get uniqueKey => endpointIdentityKey(host, port);

  /// Whether this machine can be started remotely (SSH configured)
  bool get canStartRemotely => sshEnabled && sshUsername != null;
}

/// Runtime state wrapper for Machine with status and version information.
/// This is used in the UI layer to track connection status without modifying the persisted model.
@freezed
abstract class MachineWithStatus with _$MachineWithStatus {
  const MachineWithStatus._();

  const factory MachineWithStatus({
    required Machine machine,
    @Default(MachineStatus.unknown) MachineStatus status,
    DateTime? lastChecked,
    String? lastError,

    /// Bridge version info (fetched during health check)
    BridgeVersionInfo? versionInfo,

    /// `/health` reported `auth: "required"` (Bridge requires an API key).
    @Default(false) bool authRequired,
  }) = _MachineWithStatus;

  /// The Bridge requires an API key but none is stored for this machine, so
  /// connecting will be rejected until the user re-pairs.
  bool get needsApiKey => authRequired && !machine.hasApiKey;

  /// Check if the machine needs a Bridge update
  bool needsUpdate(String expectedVersion) {
    if (versionInfo == null) return false;
    return versionInfo!.needsUpdate(expectedVersion);
  }

  /// The Sozoro desktop app runs the Bridge, so the SSH actions (which
  /// drive the `setup` service) do not apply to it.
  bool get isManagedByDesktopApp => versionInfo?.isManagedByDesktopApp ?? false;

  /// The update can be started from this app over SSH.
  bool canUpdateOverSsh(String expectedVersion) =>
      canStopOverSsh && needsUpdate(expectedVersion);

  /// The running Bridge can be stopped from this app over SSH.
  bool get canStopOverSsh =>
      status == MachineStatus.online &&
      machine.canStartRemotely &&
      !isManagedByDesktopApp;
}
