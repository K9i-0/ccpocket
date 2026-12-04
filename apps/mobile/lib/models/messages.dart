import 'dart:convert';
import 'dart:typed_data';

import '../utils/request_user_input.dart';
import 'github.dart';
import 'input_delivery.dart';
import 'protocol_version.dart';

export 'github.dart';
export 'input_delivery.dart';

bool isCodexAutoReviewApprovalsReviewer(String? value) {
  return value == 'auto_review' || value == 'guardian_subagent';
}

// ---- Assistant content types ----

sealed class AssistantContent {
  factory AssistantContent.fromJson(Map<String, dynamic> json) {
    return switch (json['type'] as String) {
      'text' => TextContent(text: json['text'] as String),
      'tool_use' => ToolUseContent(
        id: json['id'] as String,
        name: json['name'] as String,
        input: Map<String, dynamic>.from(json['input'] as Map),
      ),
      'thinking' => ThinkingContent(
        thinking: json['thinking'] as String? ?? '',
      ),
      _ => TextContent(text: '[Unknown content type: ${json['type']}]'),
    };
  }
}

class TextContent implements AssistantContent {
  final String text;
  const TextContent({required this.text});
}

class ToolUseContent implements AssistantContent {
  final String id;
  final String name;
  final Map<String, dynamic> input;
  const ToolUseContent({
    required this.id,
    required this.name,
    required this.input,
  });
}

class ThinkingContent implements AssistantContent {
  final String thinking;
  const ThinkingContent({required this.thinking});
}

// ---- Assistant message ----

class AssistantMessage {
  final String id;
  final String role;
  final List<AssistantContent> content;
  final String model;

  const AssistantMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.model,
  });

  factory AssistantMessage.fromJson(Map<String, dynamic> json) {
    final contentList = (json['content'] as List)
        .map((c) => AssistantContent.fromJson(c as Map<String, dynamic>))
        .toList();
    return AssistantMessage(
      id: json['id'] as String? ?? '',
      role: json['role'] as String? ?? 'assistant',
      content: contentList,
      model: sanitizeCodexModelName(json['model'] as String?) ?? '',
    );
  }
}

// ---- Bridge connection state ----

enum BridgeConnectionState { disconnected, connecting, connected, reconnecting }

/// WebSocket close code the Bridge uses when the API key is missing or wrong.
const bridgeUnauthorizedCloseCode = 4001;

/// The Bridge rejected the connection because it requires an API key that the
/// app does not have (or has an outdated one). Reconnecting cannot succeed
/// until the user re-pairs, e.g. by scanning the Bridge's QR code again.
class BridgeAuthRejection {
  final String host;
  final int? port;

  const BridgeAuthRejection({required this.host, this.port});

  factory BridgeAuthRejection.fromUrl(String url) {
    final uri = Uri.tryParse(url);
    return BridgeAuthRejection(
      host: uri?.host ?? url,
      port: uri != null && uri.hasPort ? uri.port : null,
    );
  }

  /// `host:port` for display.
  String get label => port == null ? host : '$host:$port';

  @override
  bool operator ==(Object other) =>
      other is BridgeAuthRejection && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);
}

// ---- Message status (for user messages) ----

enum MessageStatus { sending, sent, queued, failed }

enum PermissionOutcome {
  approved,
  approvedForSession,
  rejected,
  answered;

  static PermissionOutcome? fromString(String? value) => switch (value) {
    'approved' => PermissionOutcome.approved,
    'approved_for_session' => PermissionOutcome.approvedForSession,
    'rejected' => PermissionOutcome.rejected,
    'answered' => PermissionOutcome.answered,
    _ => null,
  };
}

// ---- Process status ----

enum ProcessStatus {
  starting,
  idle,
  running,
  waitingApproval,
  compacting;

  static ProcessStatus fromString(String value) {
    return switch (value) {
      'starting' => ProcessStatus.starting,
      'idle' => ProcessStatus.idle,
      'running' => ProcessStatus.running,
      'waiting_approval' => ProcessStatus.waitingApproval,
      'compacting' => ProcessStatus.compacting,
      _ => ProcessStatus.idle,
    };
  }
}

enum CodexThreadGoalStatus {
  active('active'),
  paused('paused'),
  blocked('blocked'),
  usageLimited('usageLimited'),
  budgetLimited('budgetLimited'),
  complete('complete');

  final String value;
  const CodexThreadGoalStatus(this.value);

  static CodexThreadGoalStatus fromString(String value) => switch (value) {
    'paused' => CodexThreadGoalStatus.paused,
    'blocked' => CodexThreadGoalStatus.blocked,
    'usageLimited' => CodexThreadGoalStatus.usageLimited,
    'budgetLimited' => CodexThreadGoalStatus.budgetLimited,
    'complete' => CodexThreadGoalStatus.complete,
    _ => CodexThreadGoalStatus.active,
  };
}

class CodexGoal {
  final String threadId;
  final String objective;
  final CodexThreadGoalStatus status;
  final int? tokenBudget;
  final int tokensUsed;
  final int timeUsedSeconds;
  final int createdAt;
  final int updatedAt;

  const CodexGoal({
    required this.threadId,
    required this.objective,
    required this.status,
    required this.tokenBudget,
    required this.tokensUsed,
    required this.timeUsedSeconds,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CodexGoal.fromJson(Map<String, dynamic> json) => CodexGoal(
    threadId: json['threadId'] as String,
    objective: json['objective'] as String,
    status: CodexThreadGoalStatus.fromString(json['status'] as String),
    tokenBudget: json['tokenBudget'] as int?,
    tokensUsed: json['tokensUsed'] as int? ?? 0,
    timeUsedSeconds: json['timeUsedSeconds'] as int? ?? 0,
    createdAt: json['createdAt'] as int? ?? 0,
    updatedAt: json['updatedAt'] as int? ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodexGoal &&
          threadId == other.threadId &&
          objective == other.objective &&
          status == other.status &&
          tokenBudget == other.tokenBudget &&
          tokensUsed == other.tokensUsed &&
          timeUsedSeconds == other.timeUsedSeconds &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    threadId,
    objective,
    status,
    tokenBudget,
    tokensUsed,
    timeUsedSeconds,
    createdAt,
    updatedAt,
  );
}

// ---- Provider ----

enum Provider {
  claude('claude', 'Claude'),
  codex('codex', 'Codex'),
  antigravity('antigravity', 'Antigravity');

  final String value;
  final String label;
  const Provider(this.value, this.label);

  /// Look up a provider by its wire-format value.
  static Provider? fromValue(String? value) {
    for (final provider in values) {
      if (provider.value == value) return provider;
    }
    return null;
  }
}

// ---- Antigravity session settings ----

/// A model Antigravity offers for the current account.
class AntigravityModel {
  final String id;
  final String name;

  const AntigravityModel({required this.id, required this.name});

  factory AntigravityModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final name = json['name'] as String?;
    return AntigravityModel(
      id: id,
      name: name == null || name.trim().isEmpty ? id : name,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AntigravityModel && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// A model family Antigravity offers (`gemini-3.8-flash`) with the thinking
/// levels it can run at. Family and level together make an [AntigravityModel]
/// id (`gemini-3.8-flash-high`).
class AntigravityModelOption {
  final String id;
  final String name;
  final List<String> thoughtLevels;

  const AntigravityModelOption({
    required this.id,
    required this.name,
    this.thoughtLevels = const [],
  });

  static AntigravityModelOption? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    final name = json['name'];
    return AntigravityModelOption(
      id: id,
      name: name is String && name.trim().isNotEmpty ? name : id,
      thoughtLevels: [
        for (final level in json['thoughtLevels'] as List? ?? const [])
          if (level is String && level.isNotEmpty) level,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AntigravityModelOption &&
      other.id == id &&
      other.name == name &&
      _listEquals(other.thoughtLevels, thoughtLevels);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(thoughtLevels));
}

/// Tokens in an Antigravity session's context window.
class AntigravityContextUsage {
  final int used;
  final int size;

  const AntigravityContextUsage({required this.used, required this.size});

  static AntigravityContextUsage? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    final used = json['used'];
    final size = json['size'];
    if (used is! num || size is! num || size <= 0) return null;
    return AntigravityContextUsage(used: used.toInt(), size: size.toInt());
  }

  /// Share of the window in use, 0 to 1.
  double get fraction => (used / size).clamp(0, 1).toDouble();

  /// Whole percent in use; at least 1 once anything is used.
  int get percent => used <= 0 ? 0 : (fraction * 100).round().clamp(1, 100);

  @override
  bool operator ==(Object other) =>
      other is AntigravityContextUsage &&
      other.used == used &&
      other.size == size;

  @override
  int get hashCode => Object.hash(used, size);
}

/// Permission modes offered when the Bridge has not reported the account's
/// own list yet.
const defaultAntigravityPermissionModes = <PermissionMode>[
  PermissionMode.defaultMode,
  PermissionMode.acceptEdits,
  PermissionMode.plan,
];

/// Clamp [mode] to a mode a new Antigravity session can start in. [available]
/// is the account's list from the Bridge, when known.
PermissionMode antigravityStartPermissionMode(
  PermissionMode? mode, {
  List<PermissionMode>? available,
}) {
  final modes = available == null || available.isEmpty
      ? defaultAntigravityPermissionModes
      : available;
  return modes.contains(mode) ? mode! : PermissionMode.defaultMode;
}

PermissionMode? _antigravityPermissionMode(Object? raw) => switch (raw) {
  'default' => PermissionMode.defaultMode,
  'acceptEdits' => PermissionMode.acceptEdits,
  'auto' => PermissionMode.auto,
  'plan' => PermissionMode.plan,
  'bypassPermissions' => PermissionMode.bypassPermissions,
  _ => null,
};

/// Short label for a thinking level id (`xhigh` -> `XHigh`).
String antigravityThoughtLevelLabel(String level) => switch (level) {
  'minimal' => 'Minimal',
  'low' => 'Low',
  'medium' => 'Medium',
  'high' => 'High',
  'xhigh' => 'XHigh',
  'max' => 'Max',
  _ => level,
};

/// Current and selectable model / permission mode of an Antigravity session
/// (`antigravity` on system messages, `antigravitySettings` on summaries),
/// and what a new session offers (`antigravity_catalog`).
/// The Bridge always sends the whole object, so it replaces the previous one.
class AntigravitySettings {
  /// Model id: family and thinking level in one (`gemini-3.8-flash-high`).
  final String? model;
  final List<AntigravityModel> models;

  /// Current model family (`gemini-3.8-flash`). Bridges before
  /// `antigravity_v2` do not report it.
  final String? baseModel;
  final List<AntigravityModelOption> modelOptions;
  final String? thoughtLevel;

  /// Thinking levels the current model offers.
  final List<String> thoughtLevels;
  final PermissionMode? permissionMode;

  /// Modes this account can use, in the Bridge's order.
  final List<PermissionMode> permissionModes;

  /// `login` (Google account) or `api_key`.
  final String? authMode;

  /// Name of the plan the account is on (`Google AI Ultra`).
  final String? tierName;
  final AntigravityContextUsage? contextUsage;

  /// Version of the `agy` CLI on the Bridge machine.
  final String? agentVersion;

  const AntigravitySettings({
    this.model,
    this.models = const [],
    this.baseModel,
    this.modelOptions = const [],
    this.thoughtLevel,
    this.thoughtLevels = const [],
    this.permissionMode,
    this.permissionModes = const [],
    this.authMode,
    this.tierName,
    this.contextUsage,
    this.agentVersion,
  });

  static AntigravitySettings? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    String? text(Object? raw) => raw is String && raw.isNotEmpty ? raw : null;
    final tier = json['tier'];
    return AntigravitySettings(
      model: text(json['model']),
      models: [
        for (final entry in json['models'] as List? ?? const [])
          if (entry is Map && entry['id'] is String)
            AntigravityModel.fromJson(Map<String, dynamic>.from(entry)),
      ],
      baseModel: text(json['baseModel']),
      modelOptions: [
        for (final entry in json['modelOptions'] as List? ?? const [])
          ?AntigravityModelOption.fromJsonOrNull(entry),
      ],
      thoughtLevel: text(json['thoughtLevel']),
      thoughtLevels: [
        for (final level in json['thoughtLevels'] as List? ?? const [])
          if (level is String && level.isNotEmpty) level,
      ],
      permissionMode: _antigravityPermissionMode(json['permissionMode']),
      permissionModes: [
        for (final entry in json['permissionModes'] as List? ?? const [])
          ?_antigravityPermissionMode(entry),
      ],
      authMode: json['authMode'] as String?,
      tierName: tier is Map ? text(tier['name']) : null,
      contextUsage: AntigravityContextUsage.fromJsonOrNull(
        json['contextUsage'],
      ),
      agentVersion: text(json['agentVersion']),
    );
  }

  /// Modes to offer in the UI: the account's list, or the safe fallback.
  List<PermissionMode> get selectablePermissionModes => permissionModes.isEmpty
      ? defaultAntigravityPermissionModes
      : permissionModes;

  /// Whether the Bridge reports model families and thinking levels apart.
  bool get hasModelOptions => modelOptions.isNotEmpty;

  /// The current model family, when the Bridge reports families.
  AntigravityModelOption? get currentModelOption {
    final current = baseModel;
    if (current == null) return null;
    for (final option in modelOptions) {
      if (option.id == current) return option;
    }
    return null;
  }

  /// Display name of [model], falling back to its id.
  String? get modelLabel {
    final current = model;
    if (current == null) return null;
    for (final entry in models) {
      if (entry.id == current) return entry.name;
    }
    return current;
  }

  /// Display name of the model family, falling back to [modelLabel].
  String? get baseModelLabel => currentModelOption?.name ?? modelLabel;

  /// Model family with its thinking level (`Gemini 3.8 Flash · High`), or
  /// the full model name on Bridges that do not report families.
  String? get modelSummary {
    final family = currentModelOption?.name;
    if (family == null) return modelLabel;
    final level = thoughtLevel;
    return level == null || !thoughtLevels.contains(level)
        ? family
        : '$family · ${antigravityThoughtLevelLabel(level)}';
  }

  /// What a session just asked for shows until the agent reports its own
  /// settings: this catalog with the chosen family, level and mode. A
  /// [model] or [thoughtLevel] the catalog does not list keeps its default.
  AntigravitySettings forNewSession({
    String? model,
    String? thoughtLevel,
    PermissionMode? permissionMode,
  }) {
    AntigravityModelOption? family;
    for (final option in modelOptions) {
      if (option.id == (model ?? baseModel)) family = option;
    }
    if (family == null) return copyWith(permissionMode: permissionMode);
    final levels = family.thoughtLevels;
    final level =
        thoughtLevel ?? (family.id == baseModel ? this.thoughtLevel : null);
    return copyWith(
      baseModel: family.id,
      thoughtLevel: level != null && levels.contains(level) ? level : null,
      thoughtLevels: levels,
      permissionMode: permissionMode,
    );
  }

  static const _unset = Object();

  AntigravitySettings copyWith({
    String? model,
    String? baseModel,
    Object? thoughtLevel = _unset,
    List<String>? thoughtLevels,
    PermissionMode? permissionMode,
  }) => AntigravitySettings(
    model: model ?? this.model,
    models: models,
    baseModel: baseModel ?? this.baseModel,
    modelOptions: modelOptions,
    thoughtLevel: identical(thoughtLevel, _unset)
        ? this.thoughtLevel
        : thoughtLevel as String?,
    thoughtLevels: thoughtLevels ?? this.thoughtLevels,
    permissionMode: permissionMode ?? this.permissionMode,
    permissionModes: permissionModes,
    authMode: authMode,
    tierName: tierName,
    contextUsage: contextUsage,
    agentVersion: agentVersion,
  );

  @override
  bool operator ==(Object other) =>
      other is AntigravitySettings &&
      other.model == model &&
      other.baseModel == baseModel &&
      other.thoughtLevel == thoughtLevel &&
      other.permissionMode == permissionMode &&
      other.authMode == authMode &&
      other.tierName == tierName &&
      other.contextUsage == contextUsage &&
      other.agentVersion == agentVersion &&
      _listEquals(other.models, models) &&
      _listEquals(other.modelOptions, modelOptions) &&
      _listEquals(other.thoughtLevels, thoughtLevels) &&
      _listEquals(other.permissionModes, permissionModes);

  @override
  int get hashCode => Object.hash(
    model,
    baseModel,
    thoughtLevel,
    permissionMode,
    authMode,
    tierName,
    contextUsage,
    agentVersion,
    Object.hashAll(models),
    Object.hashAll(modelOptions),
    Object.hashAll(thoughtLevels),
    Object.hashAll(permissionModes),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String? sanitizeCodexModelName(String? model) {
  final normalized = model?.trim();
  if (normalized == null || normalized.isEmpty || normalized == 'codex') {
    return null;
  }
  return normalized;
}

bool codexSupportsReasoningEffort(String? model, ReasoningEffort effort) =>
    sanitizeCodexModelName(model) != 'gpt-6-astra' ||
    (effort != ReasoningEffort.none && effort != ReasoningEffort.minimal);

bool codexSupportsNoneReasoningEffort(String? model) =>
    codexSupportsReasoningEffort(model, ReasoningEffort.none);

const defaultCodexModels = <String>[
  'gpt-5.5',
  'gpt-5.4',
  'gpt-5.4-mini',
  'gpt-5.3-codex',
  'gpt-5.3-codex-spark',
];

const _deprecatedCodexModels = <String>{'gpt-5.2-codex'};

bool isDeprecatedCodexModel(String? model) {
  final normalized = sanitizeCodexModelName(model);
  return normalized != null && _deprecatedCodexModels.contains(normalized);
}

String? normalizeCodexModelForAvailableList(
  String? model,
  Iterable<String> availableModels,
) {
  final normalized = sanitizeCodexModelName(model);
  if (normalized == null) return null;
  if (!isDeprecatedCodexModel(normalized)) return normalized;

  final candidates = availableModels.toList();
  final effectiveModels = candidates.isNotEmpty
      ? candidates
      : defaultCodexModels;
  for (final candidate in effectiveModels) {
    final sanitizedCandidate = sanitizeCodexModelName(candidate);
    if (sanitizedCandidate == null ||
        isDeprecatedCodexModel(sanitizedCandidate)) {
      continue;
    }
    return sanitizedCandidate;
  }
  return null;
}

// ---- Permission mode ----

enum PermissionMode {
  defaultMode('default', 'Default'),
  acceptEdits('acceptEdits', 'Accept Edits'),
  plan('plan', 'Plan'),
  auto('auto', 'Auto'),
  bypassPermissions('bypassPermissions', 'Bypass All');

  final String value;
  final String label;
  const PermissionMode(this.value, this.label);
}

enum ExecutionMode {
  defaultMode('default', 'Default'),
  acceptEdits('acceptEdits', 'Accept Edits'),
  fullAccess('fullAccess', 'Full Access');

  final String value;
  final String label;
  const ExecutionMode(this.value, this.label);
}

ExecutionMode? executionModeFromRaw(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  for (final value in ExecutionMode.values) {
    if (value.value == raw) return value;
  }
  return null;
}

enum CodexApprovalPolicy {
  untrusted('untrusted'),
  onRequest('on-request'),
  onFailure('on-failure'),
  never('never');

  final String value;
  const CodexApprovalPolicy(this.value);
}

enum CodexPermissionsMode {
  defaultPermissions('default', 'Default permissions'),
  autoReview('autoReview', 'Auto-review'),
  fullAccess('fullAccess', 'Full access'),
  custom('custom', 'Custom (config.toml)');

  final String value;
  final String label;
  const CodexPermissionsMode(this.value, this.label);
}

CodexPermissionsMode? codexPermissionsModeFromRaw(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  for (final value in CodexPermissionsMode.values) {
    if (value.value == raw) return value;
  }
  return null;
}

CodexPermissionsMode codexPermissionsModeFromSettings({
  String? codexPermissionsMode,
  String? approvalPolicy,
  String? approvalsReviewer,
  String? sandboxMode,
}) {
  final explicit = codexPermissionsModeFromRaw(codexPermissionsMode);
  if (explicit != null) return explicit;
  if (codexPermissionsMode != null && codexPermissionsMode.isNotEmpty) {
    return CodexPermissionsMode.custom;
  }
  final normalizedSandbox = switch (sandboxMode) {
    'danger-full-access' || 'off' => 'danger-full-access',
    'workspace-write' || 'on' => 'workspace-write',
    'read-only' => 'read-only',
    _ => null,
  };
  if (approvalPolicy == CodexApprovalPolicy.never.value &&
      normalizedSandbox == 'danger-full-access') {
    return CodexPermissionsMode.fullAccess;
  }
  if (approvalPolicy == CodexApprovalPolicy.onRequest.value &&
      normalizedSandbox == 'workspace-write') {
    if (isCodexAutoReviewApprovalsReviewer(approvalsReviewer)) {
      return CodexPermissionsMode.autoReview;
    }
    if (approvalsReviewer == null || approvalsReviewer == 'user') {
      return CodexPermissionsMode.defaultPermissions;
    }
  }
  return CodexPermissionsMode.custom;
}

String? _resolveCodexPermissionsMode(Map<String, dynamic>? codexSettings) {
  if (codexSettings == null) return null;
  final explicit = codexPermissionsModeFromRaw(
    codexSettings['codexPermissionsMode'] as String?,
  );
  if (explicit != null) return explicit.value;
  if (codexSettings['codexPermissionsMode'] != null) {
    return CodexPermissionsMode.custom.value;
  }
  if (codexSettings['approvalPolicy'] == null ||
      codexSettings['sandboxMode'] == null) {
    return null;
  }
  return codexPermissionsModeFromSettings(
    approvalPolicy: codexSettings['approvalPolicy'] as String?,
    approvalsReviewer: codexSettings['approvalsReviewer'] as String?,
    sandboxMode: codexSettings['sandboxMode'] as String?,
  ).value;
}

CodexApprovalPolicy? approvalPolicyForCodexPermissionsMode(
  CodexPermissionsMode mode,
) => switch (mode) {
  CodexPermissionsMode.defaultPermissions ||
  CodexPermissionsMode.autoReview => CodexApprovalPolicy.onRequest,
  CodexPermissionsMode.fullAccess => CodexApprovalPolicy.never,
  CodexPermissionsMode.custom => null,
};

String? approvalsReviewerForCodexPermissionsMode(CodexPermissionsMode mode) =>
    switch (mode) {
      CodexPermissionsMode.autoReview => 'auto_review',
      CodexPermissionsMode.defaultPermissions ||
      CodexPermissionsMode.fullAccess => 'user',
      CodexPermissionsMode.custom => null,
    };

SandboxMode? sandboxModeForCodexPermissionsMode(CodexPermissionsMode mode) =>
    switch (mode) {
      CodexPermissionsMode.defaultPermissions ||
      CodexPermissionsMode.autoReview => SandboxMode.on,
      CodexPermissionsMode.fullAccess => SandboxMode.off,
      CodexPermissionsMode.custom => null,
    };

CodexApprovalPolicy? codexApprovalPolicyFromRaw(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (raw == CodexApprovalPolicy.onFailure.value) {
    return CodexApprovalPolicy.onRequest;
  }
  for (final value in CodexApprovalPolicy.values) {
    if (value.value == raw) return value;
  }
  return null;
}

CodexApprovalPolicy codexApprovalPolicyFromLegacyExecutionMode(String? raw) {
  return executionModeFromRaw(raw) == ExecutionMode.fullAccess
      ? CodexApprovalPolicy.never
      : CodexApprovalPolicy.onRequest;
}

String codexApprovalPolicyFromLegacyExecutionModeValue(String? raw) =>
    codexApprovalPolicyFromLegacyExecutionMode(raw).value;

bool derivePlanMode({bool? planMode, String? permissionMode}) {
  return planMode ?? (permissionMode == PermissionMode.plan.value);
}

ExecutionMode deriveExecutionMode({
  String? provider,
  String? executionMode,
  String? permissionMode,
  String? approvalPolicy,
}) {
  final explicit = executionModeFromRaw(executionMode);
  if (explicit != null) return explicit;

  if (permissionMode == PermissionMode.bypassPermissions.value) {
    return ExecutionMode.fullAccess;
  }
  if (permissionMode == PermissionMode.acceptEdits.value) {
    return provider == Provider.codex.value
        ? ExecutionMode.defaultMode
        : ExecutionMode.acceptEdits;
  }
  if (approvalPolicy == 'never') return ExecutionMode.fullAccess;
  return ExecutionMode.defaultMode;
}

String? resolveCodexApprovalPolicy({
  String? approvalPolicy,
  String? executionMode,
}) {
  return approvalPolicy?.isNotEmpty == true
      ? approvalPolicy
      : (executionMode?.isNotEmpty == true
            ? codexApprovalPolicyFromLegacyExecutionModeValue(executionMode)
            : null);
}

PermissionMode legacyPermissionModeFromModes(
  Provider provider, {
  required ExecutionMode executionMode,
  required bool planMode,
}) {
  if (planMode) return PermissionMode.plan;
  switch (executionMode) {
    case ExecutionMode.defaultMode:
      return provider == Provider.codex
          ? PermissionMode.acceptEdits
          : PermissionMode.defaultMode;
    case ExecutionMode.acceptEdits:
      return PermissionMode.acceptEdits;
    case ExecutionMode.fullAccess:
      return PermissionMode.bypassPermissions;
  }
}

enum ClaudeEffort {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High'),
  xhigh('xhigh', 'X High'),
  max('max', 'Max');

  final String value;
  final String label;
  const ClaudeEffort(this.value, this.label);
}

ClaudeEffort? claudeEffortByValue(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  for (final effort in ClaudeEffort.values) {
    if (effort.value == value) return effort;
  }
  return null;
}

// ---- Sandbox mode (Claude & Codex) ----

enum SandboxMode {
  on('on', 'Sandbox On'),
  off('off', 'Sandbox Off');

  final String value;
  final String label;
  const SandboxMode(this.value, this.label);
}

final class ReasoningEffort {
  static const none = ReasoningEffort._('none', 'None');
  static const minimal = ReasoningEffort._('minimal', 'Minimal');
  static const low = ReasoningEffort._('low', 'Light');
  static const medium = ReasoningEffort._('medium', 'Medium');
  static const high = ReasoningEffort._('high', 'High');
  static const xhigh = ReasoningEffort._('xhigh', 'Extra High');
  static const max = ReasoningEffort._('max', 'Max');
  static const ultra = ReasoningEffort._('ultra', 'Ultra');

  static const values = [none, minimal, low, medium, high, xhigh, max, ultra];

  final String value;
  final String label;
  const ReasoningEffort._(this.value, this.label);

  factory ReasoningEffort.fromValue(String value) {
    for (final effort in values) {
      if (effort.value == value) return effort;
    }
    final words = value.split(RegExp(r'[-_\s]+'));
    final label = words
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
    return ReasoningEffort._(value, label.isEmpty ? value : label);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReasoningEffort && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

ReasoningEffort? reasoningEffortByValue(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  return ReasoningEffort.fromValue(value);
}

/// A service tier retains its wire id even when this app does not know it.
class CodexSpeed {
  static const standard = CodexSpeed('standard', 'Standard');
  static const fast = CodexSpeed('fast', 'Fast');

  final String value;
  final String label;
  final String? description;
  const CodexSpeed(this.value, this.label, {this.description});

  factory CodexSpeed.fromJson(Map<String, dynamic> json) => CodexSpeed(
    codexSpeedFromRaw(json['id'] as String).value,
    json['name'] as String,
    description: json['description'] as String?,
  );

  @override
  bool operator ==(Object other) => other is CodexSpeed && value == other.value;

  @override
  int get hashCode => value.hashCode;
}

CodexSpeed codexSpeedFromRaw(String? raw) {
  final value = raw?.trim();
  return switch (value) {
    null || '' || 'standard' || 'default' => CodexSpeed.standard,
    'fast' || 'priority' => CodexSpeed.fast,
    _ => CodexSpeed(value, value),
  };
}

enum WebSearchMode {
  disabled('disabled', 'Disabled'),
  cached('cached', 'Cached'),
  live('live', 'Live');

  final String value;
  final String label;
  const WebSearchMode(this.value, this.label);
}

// ---- Image reference ----

class ImageRef {
  final String id;
  final String url;
  final String mimeType;
  final String? thumbnailUrl;

  /// Source file on the Bridge host, set for images the assistant embedded
  /// with markdown image syntax.
  final String? path;

  /// Label the assistant wrote as the image's alt text.
  final String? alt;

  const ImageRef({
    required this.id,
    required this.url,
    required this.mimeType,
    this.thumbnailUrl,
    this.path,
    this.alt,
  });

  factory ImageRef.fromJson(Map<String, dynamic> json) {
    return ImageRef(
      id: json['id'] as String,
      url: json['url'] as String,
      mimeType: json['mimeType'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      path: json['path'] as String?,
      alt: json['alt'] as String?,
    );
  }
}

// ---- Worktree info ----

class WorktreeInfo {
  final String worktreePath;
  final String branch;
  final String projectPath;
  final String? head;

  const WorktreeInfo({
    required this.worktreePath,
    required this.branch,
    required this.projectPath,
    this.head,
  });

  factory WorktreeInfo.fromJson(Map<String, dynamic> json) {
    return WorktreeInfo(
      worktreePath: json['worktreePath'] as String,
      branch: json['branch'] as String,
      projectPath: json['projectPath'] as String,
      head: json['head'] as String?,
    );
  }
}

// ---- Gallery image ----

class GalleryImage {
  final String id;
  final String url;
  final String mimeType;
  final String projectPath;
  final String projectName;
  final String? sessionId;
  final String addedAt;
  final int sizeBytes;

  const GalleryImage({
    required this.id,
    required this.url,
    required this.mimeType,
    required this.projectPath,
    required this.projectName,
    this.sessionId,
    required this.addedAt,
    required this.sizeBytes,
  });

  factory GalleryImage.fromJson(Map<String, dynamic> json) {
    return GalleryImage(
      id: json['id'] as String,
      url: json['url'] as String,
      mimeType: json['mimeType'] as String,
      projectPath: json['projectPath'] as String,
      projectName: json['projectName'] as String,
      sessionId: json['sessionId'] as String?,
      addedAt: json['addedAt'] as String,
      sizeBytes: json['sizeBytes'] as int? ?? 0,
    );
  }
}

class QueuedInputItem {
  final String? clientMessageId;
  final bool waitingForUsageLimit;
  final String? retryAt;
  final String itemId;
  final String text;
  final String createdAt;
  final String? updatedAt;
  final int imageCount;
  final List<Map<String, String>> skills;
  final List<Map<String, String>> mentions;

  const QueuedInputItem({
    this.clientMessageId,
    this.waitingForUsageLimit = false,
    this.retryAt,
    required this.itemId,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.imageCount = 0,
    this.skills = const [],
    this.mentions = const [],
  });

  factory QueuedInputItem.fromJson(Map<String, dynamic> json) {
    return QueuedInputItem(
      clientMessageId: json['clientMessageId'] as String?,
      waitingForUsageLimit: json['waitingForUsageLimit'] as bool? ?? false,
      retryAt: json['retryAt'] as String?,
      itemId: json['itemId'] as String? ?? '',
      text: json['text'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String?,
      imageCount: json['imageCount'] as int? ?? 0,
      skills: _stringMapList(json['skills']),
      mentions: _stringMapList(json['mentions']),
    );
  }
}

// ---- Usage info ----

class UsageWindow {
  final double utilization;
  final String resetsAt;

  const UsageWindow({required this.utilization, required this.resetsAt});

  factory UsageWindow.fromJson(Map<String, dynamic> json) {
    return UsageWindow(
      utilization: (json['utilization'] as num).toDouble(),
      resetsAt: json['resetsAt'] as String,
    );
  }

  /// Parse resetsAt as DateTime (ISO 8601).
  DateTime? get resetsAtDateTime => DateTime.tryParse(resetsAt);
}

/// A weekly window scoped to one model (e.g. Fable), labeled by the server.
class UsageModelWindow extends UsageWindow {
  final String label;

  const UsageModelWindow({
    required this.label,
    required super.utilization,
    required super.resetsAt,
  });

  factory UsageModelWindow.fromJson(Map<String, dynamic> json) {
    return UsageModelWindow(
      label: json['label'] as String,
      utilization: (json['utilization'] as num).toDouble(),
      resetsAt: json['resetsAt'] as String,
    );
  }
}

class UsageInfo {
  final String provider;

  /// Name of the quota group, for providers that report several (Antigravity:
  /// `Gemini Models`, `Claude and GPT models`).
  final String? label;
  final UsageWindow? fiveHour;
  final UsageWindow? sevenDay;

  /// Model-scoped weekly windows; empty when the account has none or the
  /// Bridge predates the field.
  final List<UsageModelWindow> modelWindows;
  final String? error;

  const UsageInfo({
    required this.provider,
    this.label,
    this.fiveHour,
    this.sevenDay,
    this.modelWindows = const [],
    this.error,
  });

  factory UsageInfo.fromJson(Map<String, dynamic> json) {
    return UsageInfo(
      provider: json['provider'] as String,
      label: json['label'] as String?,
      fiveHour: json['fiveHour'] != null
          ? UsageWindow.fromJson(json['fiveHour'] as Map<String, dynamic>)
          : null,
      sevenDay: json['sevenDay'] != null
          ? UsageWindow.fromJson(json['sevenDay'] as Map<String, dynamic>)
          : null,
      modelWindows: [
        for (final entry in json['modelWindows'] as List? ?? const [])
          if (entry is Map<String, dynamic>) UsageModelWindow.fromJson(entry),
      ],
      error: json['error'] as String?,
    );
  }

  bool get hasData => fiveHour != null || sevenDay != null;
  bool get hasError => error != null && !hasData;

  /// Short name of the quota group (`Gemini`, `Claude · GPT`), or null when
  /// the provider has a single set of limits.
  String? get groupLabel {
    final raw = label?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw
        .replaceFirst(RegExp(r'\s+models$', caseSensitive: false), '')
        .replaceAll(' and ', ' · ');
  }

  /// [groupLabel] without the spaces around its separators, for narrow
  /// columns (`Gemini`, `Claude·GPT`).
  String? get compactGroupLabel => groupLabel?.replaceAll(' · ', '·');

  /// Key that tells groups of one provider apart.
  String get usageKey => label == null ? provider : '$provider:$label';
}

// ---- Helpers ----

/// Normalize tool_result content: Claude CLI may send String or List of content blocks.
String _normalizeToolResultContent(dynamic content) {
  if (content is String) return content;
  if (content is List) {
    return content
        .whereType<Map<String, dynamic>>()
        .where((c) => c['type'] == 'text')
        .map((c) => c['text']?.toString() ?? '')
        .join('\n');
  }
  return content?.toString() ?? '';
}

// ---- Server messages ----

class ProjectSetupResultMessage implements ServerMessage {
  final String requestId;
  final String? projectPath;
  final String? error;
  final List<String> copiedFiles;
  ProjectSetupResultMessage({
    required this.requestId,
    this.projectPath,
    this.error,
    this.copiedFiles = const [],
  });
}

sealed class ServerMessage {
  factory ServerMessage.fromJson(Map<String, dynamic> json) {
    return switch (json['type'] as String) {
      'project_setup_result' => ProjectSetupResultMessage(
        requestId: json['requestId'] as String,
        projectPath: json['projectPath'] as String?,
        error: json['error'] as String?,
        copiedFiles: (json['copiedFiles'] as List?)?.cast<String>() ?? const [],
      ),
      'system' => SystemMessage(
        subtype: json['subtype'] as String? ?? '',
        sessionId: json['sessionId'] as String?,
        claudeSessionId: json['claudeSessionId'] as String?,
        model: json['model'] as String?,
        approvalPolicy: json['approvalPolicy'] as String?,
        approvalsReviewer: json['approvalsReviewer'] as String?,
        codexPermissionsMode: json['codexPermissionsMode'] as String?,
        provider: json['provider'] as String?,
        projectPath: json['projectPath'] as String?,
        workspace: switch (json['workspace']) {
          final Map workspace => SessionWorkspaceInfo.fromJson(
            Map<String, dynamic>.from(workspace),
          ),
          _ => null,
        },
        permissionMode: json['permissionMode'] as String?,
        executionMode: json['executionMode'] as String?,
        planMode: json['planMode'] as bool?,
        sandboxMode: json['sandboxMode'] as String?,
        modelReasoningEffort: json['modelReasoningEffort'] as String?,
        serviceTier: json['serviceTier'] as String?,
        effort: json['effort'] as String?,
        fastMode: json['fastMode'] as bool?,
        ultracode: json['ultracode'] as bool?,
        networkAccessEnabled: json['networkAccessEnabled'] as bool?,
        webSearchMode: json['webSearchMode'] as String?,
        slashCommands:
            (json['slashCommands'] as List?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        slashCommandDescriptions: {
          for (final entry
              in (json['slashCommandDescriptions'] as Map?)?.entries ??
                  const <MapEntry<Object?, Object?>>[])
            if (entry.key is String && entry.value is String)
              entry.key as String: entry.value as String,
        },
        skills:
            (json['skills'] as List?)?.map((e) => e as String).toList() ??
            const [],
        skillMetadata:
            (json['skillMetadata'] as List?)
                ?.map(
                  (e) => CodexSkillMetadata.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
        apps:
            (json['apps'] as List?)?.map((e) => e as String).toList() ??
            const [],
        appMetadata:
            (json['appMetadata'] as List?)
                ?.map(
                  (e) => CodexAppMetadata.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
        plugins:
            (json['plugins'] as List?)?.whereType<String>().toList() ??
            const [],
        pluginMetadata:
            (json['pluginMetadata'] as List?)
                ?.map(
                  (e) =>
                      CodexPluginMetadata.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
        worktreePath: json['worktreePath'] as String?,
        worktreeBranch: json['worktreeBranch'] as String?,
        clearContext: json['clearContext'] as bool? ?? false,
        sourceSessionId: json['sourceSessionId'] as String?,
        forked: json['forked'] == true,
        handoff: json['handoff'] == true,
        resumeRequestId: json['resumeRequestId'] as String?,
        requestId: json['requestId'] as String?,
        tipCode: json['tipCode'] as String?,
        codexCliJoin: json['codexCliJoin'] is Map<String, dynamic>
            ? CodexCliJoinTarget.fromJson(
                json['codexCliJoin'] as Map<String, dynamic>,
              )
            : null,
        antigravity: AntigravitySettings.fromJsonOrNull(json['antigravity']),
      ),
      'assistant' => AssistantServerMessage(
        message: AssistantMessage.fromJson(
          json['message'] as Map<String, dynamic>,
        ),
        messageUuid: json['messageUuid'] as String?,
        images:
            (json['images'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map(ImageRef.fromJson)
                .toList() ??
            const [],
      ),
      'tool_result' => ToolResultMessage(
        toolUseId: json['toolUseId'] as String,
        content: _normalizeToolResultContent(json['content']),
        toolName: json['toolName'] as String?,
        permissionOutcome: PermissionOutcome.fromString(
          json['permissionOutcome'] as String?,
        ),
        images:
            (json['images'] as List?)
                ?.map((i) => ImageRef.fromJson(i as Map<String, dynamic>))
                .toList() ??
            const [],
        userMessageUuid: json['userMessageUuid'] as String?,
      ),
      'result' => ResultMessage(
        notification: json['notification'] as String?,
        subtype: json['subtype'] as String? ?? '',
        result: json['result'] as String?,
        error: json['error'] as String?,
        cost: (json['cost'] as num?)?.toDouble(),
        duration: (json['duration'] as num?)?.toDouble(),
        sessionId: json['sessionId'] as String?,
        stopReason: json['stopReason'] as String?,
        inputTokens: json['inputTokens'] as int?,
        cachedInputTokens: json['cachedInputTokens'] as int?,
        outputTokens: json['outputTokens'] as int?,
        thoughtTokens: (json['thoughtTokens'] as num?)?.toInt(),
        toolCalls: json['toolCalls'] as int?,
        fileEdits: json['fileEdits'] as int?,
      ),
      'guardian_approval' => GuardianApprovalMessage(
        risk: GuardianApprovalRisk.fromString(json['risk'] as String?),
        reason: json['reason'] as String? ?? '',
        authorization: json['authorization'] as String?,
      ),
      'error' => ErrorMessage(
        message: json['message'] as String,
        errorCode: json['errorCode'] as String?,
        protocolVersion: json['protocolVersion'] is int
            ? json['protocolVersion'] as int
            : null,
        minimumProtocolVersion: json['minimumProtocolVersion'] is int
            ? json['minimumProtocolVersion'] as int
            : null,
        sessionId: json['sessionId'] as String?,
        toolUseId: json['toolUseId'] as String?,
        path: json['path'] as String?,
        projectId: json['projectId'] as String?,
        workspaceKind: json['workspaceKind'] as String?,
        requestId: json['requestId'] as String?,
        requestScope: json['requestScope'] as String?,
        offset: json['offset'] as int?,
      ),
      'push_registration_result' => PushRegistrationResultMessage(
        token: json['token'] as String,
        requestId: json['requestId'] as String,
        success: json['success'] as bool,
        error: json['error'] as String?,
      ),
      'session_link_resolution' => SessionLinkResolutionMessage(
        requestId: json['requestId'] as String,
        sourceSessionId: json['sourceSessionId'] as String,
        status: SessionLinkResolutionStatus.fromString(
          json['status'] as String?,
        ),
        bridgeSessionId: json['bridgeSessionId'] as String?,
        provider: json['provider'] as String?,
        recentSession: switch (json['recentSession']) {
          final Map<String, dynamic> value => RecentSession.fromJson(value),
          _ => null,
        },
      ),
      'session_context' => SessionContextMessage(
        sessionId: json['sessionId'] as String,
        context: SessionInfo.fromJson(json['context'] as Map<String, dynamic>),
      ),
      'session_activity' => SessionActivityMessage(),
      'status' => StatusMessage(
        status: ProcessStatus.fromString(json['status'] as String),
      ),
      'history' => HistoryMessage(
        messages: (json['messages'] as List)
            .map((m) => ServerMessage.fromJson(m as Map<String, dynamic>))
            .toList(),
        olderHistoryAvailable: json['olderHistoryAvailable'] == true,
      ),
      'context_compaction' => ContextCompactionMessage.fromJson(json),
      'agent_activity' => AgentActivityMessage.fromJson(json),
      'session_recap' => SessionRecapMessage.fromJson(json),
      'session_transcript' => SessionTranscriptMessage.fromJson(json),
      'history_delta' => HistoryDeltaMessage(
        filtered: json['filtered'] == true,
        sessionId: json['sessionId'] as String?,
        fromSeq: json['fromSeq'] as int? ?? 0,
        toSeq: json['toSeq'] as int? ?? 0,
        entries: (json['messages'] as List)
            .map((m) => HistoryEntry.fromJson(m as Map<String, dynamic>))
            .toList(),
        status: json['status'] != null
            ? ProcessStatus.fromString(json['status'] as String)
            : null,
      ),
      'history_snapshot' => HistorySnapshotMessage(
        sessionId: json['sessionId'] as String?,
        fromSeq: json['fromSeq'] as int? ?? 0,
        toSeq: json['toSeq'] as int? ?? 0,
        entries: (json['messages'] as List)
            .map((m) => HistoryEntry.fromJson(m as Map<String, dynamic>))
            .toList(),
        status: json['status'] != null
            ? ProcessStatus.fromString(json['status'] as String)
            : null,
        reason: json['reason'] as String? ?? 'compacted',
        olderHistoryAvailable: json['olderHistoryAvailable'] == true,
      ),
      'background_tasks' => BackgroundTasksMessage(
        sessionId: json['sessionId'] as String?,
        tasks:
            (json['tasks'] as List?)
                ?.whereType<Map>()
                .map(
                  (task) => BackgroundTaskInfo.fromJson(
                    Map<String, dynamic>.from(task),
                  ),
                )
                .whereType<BackgroundTaskInfo>()
                .toList() ??
            const [],
      ),
      'conversation_queue' => ConversationQueueMessage(
        sessionId: json['sessionId'] as String?,
        limit: json['limit'] as int? ?? 1,
        items:
            (json['items'] as List?)
                ?.map(
                  (item) =>
                      QueuedInputItem.fromJson(item as Map<String, dynamic>),
                )
                .toList() ??
            const [],
      ),
      'codex_recovery_state' => CodexRecoveryStateMessage(
        sessionId: json['sessionId'] as String?,
        recovery: CodexRecoveryInfo.fromJson(
          json['recovery'] as Map<String, dynamic>,
        ),
      ),
      'goal_state' => GoalStateMessage(
        notification: json['notification'] as String?,
        sessionId: json['sessionId'] as String?,
        goal: json['goal'] is Map<String, dynamic>
            ? CodexGoal.fromJson(json['goal'] as Map<String, dynamic>)
            : null,
      ),
      'permission_request' => PermissionRequestMessage(
        toolUseId: json['toolUseId'] as String,
        toolName: json['toolName'] as String,
        input: Map<String, dynamic>.from(json['input'] as Map),
      ),
      'permission_resolved' => PermissionResolvedMessage(
        toolUseId: json['toolUseId'] as String,
      ),
      'stream_delta' => StreamDeltaMessage(text: json['text'] as String),
      'thinking_delta' => ThinkingDeltaMessage(text: json['text'] as String),
      'session_list' => SessionListMessage(
        sessions: (json['sessions'] as List)
            .map((s) => SessionInfo.fromJson(s as Map<String, dynamic>))
            .toList(),
        allowedDirs:
            (json['allowedDirs'] as List?)?.map((e) => e as String).toList() ??
            const [],
        claudeModels:
            (json['claudeModels'] as List?)?.map((e) => e as String).toList() ??
            const [],
        claudeModelOptions: ClaudeModelOption.listFromSessionList(json),
        claudeModelEfforts:
            (json['claudeModelEfforts'] as Map?)?.map(
              (key, value) => MapEntry(
                key as String,
                (value as List?)?.whereType<String>().toList() ?? const [],
              ),
            ) ??
            const {},
        codexModels:
            (json['codexModels'] as List?)?.map((e) => e as String).toList() ??
            const [],
        codexModelReasoningEfforts:
            (json['codexModelReasoningEfforts'] as Map?)?.map(
              (key, value) => MapEntry(
                key as String,
                (value as List?)?.whereType<String>().toList() ?? const [],
              ),
            ) ??
            const {},
        codexModelServiceTiers:
            (json['codexModelServiceTiers'] as Map?)?.map(
              (key, value) => MapEntry(
                key as String,
                (value as List?)?.whereType<String>().toList() ?? const [],
              ),
            ) ??
            const {},
        codexModelServiceTierMetadata:
            (json['codexModelServiceTierMetadata'] as Map?)?.map(
              (key, value) => MapEntry(
                key as String,
                (value as List)
                    .map(
                      (entry) => CodexSpeed.fromJson(
                        Map<String, dynamic>.from(entry as Map),
                      ),
                    )
                    .toList(),
              ),
            ) ??
            const {},
        codexProfiles:
            (json['codexProfiles'] as List?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        defaultCodexProfile: json['defaultCodexProfile'] as String?,
        codexAutoReviewDisabled:
            json['codexAutoReviewDisabled'] as bool? ?? false,
        bridgeVersion: json['bridgeVersion'] as String?,
        bridgeInstanceId: json['bridgeInstanceId'] as String?,
        protocolVersion: json['protocolVersion'] as int?,
        minimumProtocolVersion: json['minimumProtocolVersion'] as int?,
        protocolCapabilities:
            (json['protocolCapabilities'] as List?)
                ?.whereType<String>()
                .toSet() ??
            const {},
      ),
      'recent_sessions' => RecentSessionsMessage(
        sessions: (json['sessions'] as List)
            .map((s) => RecentSession.fromJson(s as Map<String, dynamic>))
            .toList(),
        hasMore: json['hasMore'] as bool? ?? false,
        limit: json['limit'] as int?,
        offset: json['offset'] as int?,
        projectPath: json['projectPath'] as String?,
        projectId: json['projectId'] as String?,
        workspaceKind: json['workspaceKind'] as String?,
        requestScope: json['requestScope'] as String?,
        requestId: json['requestId'] as String?,
        pinnedSessions: (json['pinnedSessions'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(RecentSession.fromJson)
            .toList(),
      ),
      'past_history' => PastHistoryMessage(
        claudeSessionId: json['claudeSessionId'] as String? ?? '',
        messages: (json['messages'] as List)
            .map((m) => PastMessage.fromJson(m as Map<String, dynamic>))
            .toList(),
      ),
      'gallery_list' => GalleryListMessage(
        images: (json['images'] as List)
            .map((i) => GalleryImage.fromJson(i as Map<String, dynamic>))
            .toList(),
        projectPath: (json['projectPath'] ?? json['project']) as String?,
        sessionId: json['sessionId'] as String?,
        requestId: json['requestId'] as String?,
      ),
      'gallery_new_image' => GalleryNewImageMessage(
        image: GalleryImage.fromJson(json['image'] as Map<String, dynamic>),
      ),
      'window_list' => WindowListMessage(
        windows: (json['windows'] as List)
            .map((w) => WindowInfo.fromJson(w as Map<String, dynamic>))
            .toList(),
      ),
      'screenshot_result' => ScreenshotResultMessage(
        projectPath: json['projectPath'] as String?,
        sessionId: json['sessionId'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        image: json['image'] != null
            ? GalleryImage.fromJson(json['image'] as Map<String, dynamic>)
            : null,
        error: json['error'] as String?,
      ),
      'debug_bundle' => DebugBundleMessage(
        sessionId: json['sessionId'] as String? ?? '',
        generatedAt: json['generatedAt'] as String? ?? '',
        session: DebugBundleSession.fromJson(
          json['session'] as Map<String, dynamic>? ?? const {},
        ),
        pastMessageCount: json['pastMessageCount'] as int? ?? 0,
        historySummary:
            (json['historySummary'] as List?)?.cast<String>() ?? const [],
        debugTrace:
            (json['debugTrace'] as List?)
                ?.map(
                  (e) => DebugTraceEvent.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
        traceFilePath: json['traceFilePath'] as String?,
        savedBundlePath: json['savedBundlePath'] as String?,
        reproRecipe: DebugReproRecipe.fromJson(
          json['reproRecipe'] as Map<String, dynamic>? ??
              const <String, dynamic>{},
        ),
        agentPrompt: json['agentPrompt'] as String? ?? '',
        diff: json['diff'] as String? ?? '',
        diffError: json['diffError'] as String?,
      ),
      'reveal_file_result' => FileRevealResultMessage(
        requestId: json['requestId'] as String,
        errorCode: json['errorCode'] as String?,
      ),
      'file_content' => FileContentMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        filePath: json['filePath'] as String,
        kind: json['kind'] as String? ?? 'text',
        content: json['content'] as String? ?? '',
        language: json['language'] as String?,
        error: json['error'] as String?,
        totalLines: json['totalLines'] as int?,
        truncated: json['truncated'] as bool? ?? false,
        base64: json['base64'] as String?,
        mimeType: json['mimeType'] as String?,
        sizeBytes: json['sizeBytes'] as int?,
        mediaUrl: json['mediaUrl'] as String?,
      ),
      'file_download_ready' => FileDownloadReadyMessage(
        requestId: json['requestId'] as String,
        filePath: json['filePath'] as String,
        fileName: json['fileName'] as String,
        mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
        sizeBytes: json['sizeBytes'] as int? ?? 0,
        downloadUrl: json['downloadUrl'] as String,
      ),
      'file_upload_ready' => FileUploadReadyMessage(
        requestId: json['requestId'] as String,
        fileName: json['fileName'] as String,
        sizeBytes: json['sizeBytes'] as int? ?? 0,
        uploadUrl: json['uploadUrl'] as String,
        uploadToken: json['uploadToken'] as String,
      ),
      'file_upload_complete' => FileUploadCompleteMessage(
        requestId: json['requestId'] as String,
        filePath: json['filePath'] as String,
        fileName: json['fileName'] as String,
        sizeBytes: json['sizeBytes'] as int? ?? 0,
        sha256: json['sha256'] as String,
        skipped: json['skipped'] as bool? ?? false,
      ),
      'file_list' => FileListMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        files: (json['files'] as List).cast<String>(),
        ignoredFiles: _parseIgnoredFiles(json),
        modifiedAt: _parseFileModificationTimes(json),
        totalFiles: json['totalFiles'] as int?,
        truncated: json['truncated'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'project_history' => ProjectHistoryMessage(
        projects: (json['projects'] as List).cast<String>(),
      ),
      'projects' => ProjectsMessage.fromJson(json),
      'directory_listing' => DirectoryListingMessage(
        path: json['path'] as String? ?? '',
        directories: _parseDirectoryListingEntries(json['directories']),
        files: json['files'] is List
            ? _parseDirectoryListingEntries(json['files'])
            : null,
        requestId: json['requestId'] as String?,
      ),
      'diff_result' => DiffResultMessage(
        hasCommits: json['hasCommits'] as bool?,
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        staged: json['staged'] as bool?,
        diff: json['diff'] as String? ?? '',
        error: json['error'] as String?,
        errorCode: json['errorCode'] as String?,
        imageChanges:
            (json['imageChanges'] as List?)
                ?.map(
                  (e) => DiffImageChange.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
      ),
      'diff_image_result' => DiffImageResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        filePath: json['filePath'] as String,
        version: json['version'] as String,
        base64: json['base64'] as String?,
        mimeType: json['mimeType'] as String?,
        error: json['error'] as String?,
        oldBase64: json['oldBase64'] as String?,
        newBase64: json['newBase64'] as String?,
      ),
      'worktree_list' => WorktreeListMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        worktrees: (json['worktrees'] as List)
            .map((w) => WorktreeInfo.fromJson(w as Map<String, dynamic>))
            .toList(),
        mainBranch: json['mainBranch'] as String?,
        error: json['error'] as String?,
      ),
      'git_log_result' => GitLogResultMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        skip: (json['skip'] as num?)?.toInt() ?? 0,
        commits: [
          for (final commit in json['commits'] as List? ?? const [])
            if (commit is Map)
              GitLogCommit.fromJson(Map<String, dynamic>.from(commit)),
        ],
        hasMore: json['hasMore'] as bool? ?? false,
        error: json['error'] as String?,
        errorCode: json['errorCode'] as String?,
      ),
      'git_commit_diff_result' => GitCommitDiffResultMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        commit: json['commit'] as String? ?? '',
        diff: json['diff'] as String? ?? '',
        error: json['error'] as String?,
        errorCode: json['errorCode'] as String?,
      ),
      'file_edit_content' => FileEditContentMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        filePath: json['filePath'] as String? ?? '',
        content: json['content'] as String? ?? '',
        sha256: json['sha256'] as String?,
        sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
        error: json['error'] as String?,
        errorCode: json['errorCode'] as String?,
      ),
      'ai_settings_list' => AiSettingsListMessage(
        requestId: json['requestId'] as String?,
        roots: [
          for (final root in json['roots'] as List? ?? const [])
            if (root is Map && root['path'] is String)
              AiSettingsRoot(
                id: root['id'] as String? ?? '',
                path: root['path'] as String,
                files: [
                  for (final file in root['files'] as List? ?? const [])
                    if (file is String) file,
                ],
                truncated: root['truncated'] == true,
              ),
        ],
        error: json['error'] as String?,
      ),
      'write_file_result' => WriteFileResultMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        filePath: json['filePath'] as String? ?? '',
        sha256: json['sha256'] as String?,
        sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
        currentSha256: json['currentSha256'] as String?,
        error: json['error'] as String?,
        errorCode: json['errorCode'] as String?,
      ),
      'github_list_result' => GitHubListResultMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        kind: GitHubItemKind.fromWire(json['kind']),
        repository: json['repository'] as String?,
        items: [
          for (final item in json['items'] as List? ?? const [])
            if (item is Map)
              GitHubItemSummary.fromJson(Map<String, dynamic>.from(item)),
        ],
        error: GitHubError.fromJson(json['error']),
      ),
      'github_item_result' => GitHubItemResultMessage(
        requestId: json['requestId'] as String?,
        projectPath: json['projectPath'] as String?,
        kind: GitHubItemKind.fromWire(json['kind']),
        number: (json['number'] as num?)?.toInt() ?? 0,
        item: json['item'] is Map
            ? GitHubItemDetail.fromJson(
                Map<String, dynamic>.from(json['item'] as Map),
              )
            : null,
        error: GitHubError.fromJson(json['error']),
      ),
      'worktree_removed' => WorktreeRemovedMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        worktreePath: json['worktreePath'] as String,
        error: json['error'] as String?,
      ),
      'tool_use_summary' => ToolUseSummaryMessage(
        summary: json['summary'] as String,
        precedingToolUseIds:
            (json['precedingToolUseIds'] as List?)?.cast<String>() ?? const [],
      ),
      'user_input' => UserInputMessage(
        text: json['text'] as String? ?? '',
        clientMessageId: json['clientMessageId'] as String?,
        userMessageUuid: json['userMessageUuid'] as String?,
        isSynthetic: json['isSynthetic'] as bool? ?? false,
        isMeta: json['isMeta'] as bool? ?? false,
        imageCount: json['imageCount'] as int? ?? 0,
        timestamp: json['timestamp'] as String?,
        imageUrls:
            (json['images'] as List?)
                ?.map((e) => (e as Map<String, dynamic>)['url'] as String?)
                .whereType<String>()
                .toList() ??
            const [],
      ),
      'rewind_preview' => RewindPreviewMessage(
        canRewind: json['canRewind'] as bool? ?? false,
        filesChanged: (json['filesChanged'] as List?)?.cast<String>(),
        insertions: json['insertions'] as int?,
        deletions: json['deletions'] as int?,
        error: json['error'] as String?,
      ),
      'rewind_result' => RewindResultMessage(
        success: json['success'] as bool? ?? false,
        mode: json['mode'] as String? ?? 'both',
        error: json['error'] as String?,
      ),
      'conversation_rewound' => const ConversationRewoundMessage(),
      'input_retracted' => InputRetractedMessage(
        text: json['text'] as String? ?? '',
      ),
      'input_ack' => InputAckMessage(
        sessionId: json['sessionId'] as String?,
        clientMessageId: json['clientMessageId'] as String?,
        acceptedSeq: json['acceptedSeq'] as int?,
        queued: json['queued'] as bool? ?? false,
      ),
      'input_rejected' => InputRejectedMessage(
        sessionId: json['sessionId'] as String?,
        clientMessageId: json['clientMessageId'] as String?,
        reason: json['reason'] as String?,
      ),
      'antigravity_catalog' => AntigravityCatalogMessage(
        requestId: json['requestId'] as String?,
        catalog: AntigravitySettings.fromJsonOrNull(json['catalog']),
        error: json['error'] as String?,
      ),
      'usage_result' => UsageResultMessage(
        providers: (json['providers'] as List)
            .map((p) => UsageInfo.fromJson(p as Map<String, dynamic>))
            .toList(),
      ),
      'recording_list' => RecordingListMessage(
        recordings: (json['recordings'] as List)
            .map((r) => RecordingInfo.fromJson(r as Map<String, dynamic>))
            .toList(),
      ),
      'recording_content' => RecordingContentMessage(
        sessionId: json['sessionId'] as String? ?? '',
        content: json['content'] as String? ?? '',
      ),
      'message_images_result' => MessageImagesResultMessage(
        messageUuid: json['messageUuid'] as String? ?? '',
        images:
            (json['images'] as List?)
                ?.map((i) => ImageRef.fromJson(i as Map<String, dynamic>))
                .toList() ??
            const [],
      ),
      'prompt_history_backup_result' => PromptHistoryBackupResultMessage(
        success: json['success'] as bool? ?? false,
        backedUpAt: json['backedUpAt'] as String?,
        error: json['error'] as String?,
      ),
      'prompt_history_restore_result' => PromptHistoryRestoreResultMessage(
        success: json['success'] as bool? ?? false,
        data: json['data'] as String?,
        appVersion: json['appVersion'] as String?,
        dbVersion: json['dbVersion'] as int?,
        backedUpAt: json['backedUpAt'] as String?,
        error: json['error'] as String?,
      ),
      'prompt_history_backup_info' => PromptHistoryBackupInfoMessage(
        exists: json['exists'] as bool? ?? false,
        appVersion: json['appVersion'] as String?,
        dbVersion: json['dbVersion'] as int?,
        backedUpAt: json['backedUpAt'] as String?,
        sizeBytes: json['sizeBytes'] as int?,
      ),
      'prompt_history_sync_result' => PromptHistorySyncResultMessage(
        success: json['success'] as bool? ?? false,
        bridgeInstanceId: json['bridgeInstanceId'] as String?,
        revision: json['revision'] as int?,
        syncedAt: json['syncedAt'] as String?,
        fullSnapshot: json['fullSnapshot'] as bool? ?? false,
        entries:
            (json['entries'] as List?)
                ?.map(
                  (e) => PromptHistoryServerEntry.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList() ??
            const [],
        error: json['error'] as String?,
      ),
      'prompt_history_mutation_result' => PromptHistoryMutationResultMessage(
        success: json['success'] as bool? ?? false,
        bridgeInstanceId: json['bridgeInstanceId'] as String?,
        revision: json['revision'] as int?,
        entry: json['entry'] is Map<String, dynamic>
            ? PromptHistoryServerEntry.fromJson(
                json['entry'] as Map<String, dynamic>,
              )
            : null,
        error: json['error'] as String?,
      ),
      'pins' => PinsMessage(
        sessions: [
          for (final pin in json['sessions'] as List? ?? const [])
            if (pin is Map &&
                pin['provider'] is String &&
                pin['sessionId'] is String)
              (
                provider: pin['provider'] as String,
                sessionId: pin['sessionId'] as String,
                projectPath: pin['projectPath'] as String? ?? '',
              ),
        ],
        projects: (json['projects'] as List? ?? const [])
            .whereType<String>()
            .toList(),
      ),
      'shared_state' => SharedStateMessage(
        storeId: json['storeId'] as String? ?? '',
        entries: Map<String, Object?>.from(
          json['entries'] as Map? ?? const <String, Object?>{},
        ),
      ),
      'shared_state_changed' => SharedStateChangedMessage(
        key: json['key'] as String? ?? '',
        value: json['value'],
        mutationId: json['mutationId'] as String?,
      ),
      'shared_state_seeded' => SharedStateSeededMessage(
        storeId: json['storeId'] as String? ?? '',
      ),
      'prompt_history_status' => PromptHistoryStatusMessage(
        bridgeInstanceId: json['bridgeInstanceId'] as String? ?? '',
        revision: json['revision'] as int? ?? 0,
        entryCount: json['entryCount'] as int? ?? 0,
        updatedAt: json['updatedAt'] as String?,
      ),
      'rename_result' => RenameResultMessage(
        sessionId: json['sessionId'] as String? ?? '',
        name: json['name'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'archive_result' => ArchiveResultMessage(
        sessionId: json['sessionId'] as String? ?? '',
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'branch_update' => BranchUpdateMessage(
        sessionId: json['sessionId'] as String? ?? '',
        branch: json['branch'] as String? ?? '',
      ),
      // ---- Git Operations (Phase 1-3) ----
      'git_stage_result' => GitStageResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_unstage_result' => GitUnstageResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_unstage_hunks_result' => GitUnstageHunksResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_commit_result' => GitCommitResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        commitHash: json['commitHash'] as String?,
        message: json['message'] as String?,
        error: json['error'] as String?,
      ),
      'git_push_result' => GitPushResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_branches_result' => GitBranchesResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        current: json['current'] as String? ?? '',
        branches: (json['branches'] as List?)?.cast<String>() ?? const [],
        checkedOutBranches:
            (json['checkedOutBranches'] as List?)?.cast<String>() ?? const [],
        remoteStatusByBranch:
            (json['remoteStatusByBranch'] as Map?)?.map(
              (key, value) => MapEntry(
                key as String,
                GitBranchRemoteStatus.fromJson(
                  Map<String, dynamic>.from(value as Map),
                ),
              ),
            ) ??
            const {},
        error: json['error'] as String?,
      ),
      'git_create_branch_result' => GitCreateBranchResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_checkout_branch_result' => GitCheckoutBranchResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_revert_file_result' => GitRevertFileResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_revert_hunks_result' => GitRevertHunksResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_fetch_result' => GitFetchResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      'git_pull_result' => GitPullResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        success: json['success'] as bool? ?? false,
        message: json['message'] as String?,
        error: json['error'] as String?,
      ),
      'git_status_result' => GitStatusResultMessage(
        requestId: json['requestId'] as String?,
        sessionId: json['sessionId'] as String?,
        projectPath: json['projectPath'] as String? ?? '',
        hasUncommittedChanges: json['hasUncommittedChanges'] as bool? ?? false,
        stagedCount: json['stagedCount'] as int? ?? 0,
        unstagedCount: json['unstagedCount'] as int? ?? 0,
        untrackedCount: json['untrackedCount'] as int? ?? 0,
        remoteStatusIncluded: json['remoteStatusIncluded'] as bool? ?? false,
        hasRemoteChanges: json['hasRemoteChanges'] as bool? ?? false,
        commitsAhead: json['commitsAhead'] as int? ?? 0,
        commitsBehind: json['commitsBehind'] as int? ?? 0,
        hasUpstream: json['hasUpstream'] as bool? ?? false,
        branch: json['branch'] as String?,
        remoteError: json['remoteError'] as String?,
        error: json['error'] as String?,
      ),
      'git_remote_status_result' => GitRemoteStatusResultMessage(
        projectPath: json['projectPath'] as String?,
        requestId: json['requestId'] as String?,
        ahead: json['ahead'] as int? ?? 0,
        behind: json['behind'] as int? ?? 0,
        branch: json['branch'] as String? ?? '',
        hasUpstream: json['hasUpstream'] as bool? ?? false,
        error: json['error'] as String?,
      ),
      _ => ErrorMessage(message: 'Unknown message type: ${json['type']}'),
    };
  }
}

abstract interface class ProjectCorrelatedMessage {
  String? get projectPath;
  String? get requestId;
}

/// Metadata for a Codex skill, returned by the `skills/list` RPC.
class CodexSkillMetadata {
  final String name;
  final String path;
  final String description;
  final String? shortDescription;
  final bool enabled;
  final String scope;
  final String? displayName;
  final String? defaultPrompt;
  final String? brandColor;

  const CodexSkillMetadata({
    required this.name,
    required this.path,
    required this.description,
    this.shortDescription,
    this.enabled = true,
    this.scope = 'user',
    this.displayName,
    this.defaultPrompt,
    this.brandColor,
  });

  factory CodexSkillMetadata.fromJson(Map<String, dynamic> json) {
    return CodexSkillMetadata(
      name: json['name'] as String? ?? '',
      path: json['path'] as String? ?? '',
      description: json['description'] as String? ?? '',
      shortDescription: json['shortDescription'] as String?,
      enabled: json['enabled'] as bool? ?? true,
      scope: json['scope'] as String? ?? 'user',
      displayName: json['displayName'] as String?,
      defaultPrompt: json['defaultPrompt'] as String?,
      brandColor: json['brandColor'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'path': path};

  /// Best human-readable label for UI display.
  String get label => displayName ?? name;

  /// Best short description for UI display.
  String get summary => shortDescription ?? description;
}

/// Metadata for a Codex app / connector, returned by the `app/list` RPC.
class CodexAppMetadata {
  final String id;
  final String name;
  final String description;
  final String? installUrl;
  final bool isAccessible;
  final bool isEnabled;

  const CodexAppMetadata({
    required this.id,
    required this.name,
    required this.description,
    this.installUrl,
    this.isAccessible = true,
    this.isEnabled = true,
  });

  factory CodexAppMetadata.fromJson(Map<String, dynamic> json) {
    return CodexAppMetadata(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      installUrl: json['installUrl'] as String?,
      isAccessible: json['isAccessible'] as bool? ?? true,
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'path': 'app://$id',
  };

  String get label => name.isNotEmpty ? name : id;
}

/// Metadata for a Codex plugin, returned by the `plugin/list` RPC.
class CodexPluginMetadata {
  final String id;
  final String name;
  final String path;
  final String marketplaceName;
  final String? marketplacePath;
  final bool installed;
  final bool enabled;
  final String? displayName;
  final String? shortDescription;
  final String? longDescription;
  final String? defaultPrompt;
  final String? brandColor;
  final String? composerIcon;
  final String? composerIconUrl;

  const CodexPluginMetadata({
    required this.id,
    required this.name,
    required this.path,
    required this.marketplaceName,
    this.marketplacePath,
    this.installed = true,
    this.enabled = true,
    this.displayName,
    this.shortDescription,
    this.longDescription,
    this.defaultPrompt,
    this.brandColor,
    this.composerIcon,
    this.composerIconUrl,
  });

  factory CodexPluginMetadata.fromJson(Map<String, dynamic> json) {
    final id = _nonEmptyString(json['id']) ?? '';
    return CodexPluginMetadata(
      id: id,
      name: _nonEmptyString(json['name']) ?? '',
      path: _nonEmptyString(json['path']) ?? 'plugin://$id',
      marketplaceName: _nonEmptyString(json['marketplaceName']) ?? '',
      marketplacePath: _nonEmptyString(json['marketplacePath']),
      installed: json['installed'] as bool? ?? true,
      enabled: json['enabled'] as bool? ?? true,
      displayName: _nonEmptyString(json['displayName']),
      shortDescription: _nonEmptyString(json['shortDescription']),
      longDescription: _nonEmptyString(json['longDescription']),
      defaultPrompt: _firstString(json['defaultPrompt']),
      brandColor: _nonEmptyString(json['brandColor']),
      composerIcon: _nonEmptyString(json['composerIcon']),
      composerIconUrl: _nonEmptyString(json['composerIconUrl']),
    );
  }

  Map<String, dynamic> toJson() => {'name': label, 'path': path};

  String get label => displayName ?? name;

  String get summary =>
      shortDescription ?? longDescription ?? (name.isNotEmpty ? name : id);
}

String? _firstString(dynamic value) {
  final text = _nonEmptyString(value);
  if (text != null) return text;
  if (value is! List) return null;
  for (final entry in value) {
    final text = _nonEmptyString(entry);
    if (text != null) return text;
  }
  return null;
}

class SystemMessage implements ServerMessage {
  final String subtype;
  final String? sessionId;

  /// The full Claude CLI session UUID (for JSONL lookups).
  /// Falls back to [sessionId] when not provided.
  final String? claudeSessionId;
  final String? model;
  final String? approvalPolicy;
  final String? approvalsReviewer;
  final String? codexPermissionsMode;
  final String? provider;
  final String? projectPath;
  final SessionWorkspaceInfo? workspace;
  final String? permissionMode;
  final String? executionMode;
  final bool? planMode;
  final String? sandboxMode;
  final String? modelReasoningEffort;
  final String? serviceTier;

  /// Claude effort level (claude_settings).
  final String? effort;

  /// Claude fast mode (claude_settings).
  final bool? fastMode;
  final bool? ultracode;
  final bool? networkAccessEnabled;
  final String? webSearchMode;
  final List<String> slashCommands;

  /// Descriptions for [slashCommands] the session reported, by command name.
  final Map<String, String> slashCommandDescriptions;
  final List<String> skills;
  final List<CodexSkillMetadata> skillMetadata;
  final List<String> apps;
  final List<CodexAppMetadata> appMetadata;
  final List<String> plugins;
  final List<CodexPluginMetadata> pluginMetadata;
  final String? worktreePath;
  final String? worktreeBranch;
  final bool clearContext;
  final String? sourceSessionId;

  /// session_created for a fork: the source session keeps running.
  final bool forked;

  /// session_created for a handoff: the session continues [sourceSessionId],
  /// which has been stopped, in another provider.
  final bool handoff;
  final String? resumeRequestId;
  final String? requestId;
  final String? tipCode;
  final CodexCliJoinTarget? codexCliJoin;

  /// Antigravity session settings (`init`, `antigravity_settings`).
  final AntigravitySettings? antigravity;
  const SystemMessage({
    required this.subtype,
    this.sessionId,
    this.claudeSessionId,
    this.model,
    this.approvalPolicy,
    this.approvalsReviewer,
    this.codexPermissionsMode,
    this.provider,
    this.projectPath,
    this.workspace,
    this.permissionMode,
    this.executionMode,
    this.planMode,
    this.sandboxMode,
    this.modelReasoningEffort,
    this.serviceTier,
    this.effort,
    this.fastMode,
    this.ultracode,
    this.networkAccessEnabled,
    this.webSearchMode,
    this.slashCommands = const [],
    this.slashCommandDescriptions = const {},
    this.skills = const [],
    this.skillMetadata = const [],
    this.apps = const [],
    this.appMetadata = const [],
    this.plugins = const [],
    this.pluginMetadata = const [],
    this.worktreePath,
    this.worktreeBranch,
    this.clearContext = false,
    this.sourceSessionId,
    this.forked = false,
    this.handoff = false,
    this.resumeRequestId,
    this.requestId,
    this.tipCode,
    this.codexCliJoin,
    this.antigravity,
  });
}

class CodexCliJoinTarget {
  final String url;
  final String command;

  const CodexCliJoinTarget({required this.url, required this.command});

  factory CodexCliJoinTarget.fromJson(Map<String, dynamic> json) {
    return CodexCliJoinTarget(
      url: json['url'] as String? ?? '',
      command: json['command'] as String? ?? '',
    );
  }

  bool get isValid => url.trim().isNotEmpty && command.trim().isNotEmpty;
}

class AssistantServerMessage implements ServerMessage {
  final AssistantMessage message;
  final String? messageUuid;

  /// Local images the assistant embedded with `![label](path)`, registered
  /// by the Bridge so they can be shown below the message.
  final List<ImageRef> images;
  const AssistantServerMessage({
    required this.message,
    this.messageUuid,
    this.images = const [],
  });
}

class ToolResultMessage implements ServerMessage {
  final String toolUseId;
  final String content;
  final String? toolName;
  final PermissionOutcome? permissionOutcome;
  final List<ImageRef> images;
  final String? userMessageUuid;
  const ToolResultMessage({
    required this.toolUseId,
    required this.content,
    this.toolName,
    this.permissionOutcome,
    this.images = const [],
    this.userMessageUuid,
  });
}

class ResultMessage implements ServerMessage {
  final String? notification;
  final String subtype;
  final String? result;
  final String? error;
  final double? cost;
  final double? duration;
  final String? sessionId;
  final String? stopReason;
  final int? inputTokens;
  final int? cachedInputTokens;
  final int? outputTokens;
  final int? thoughtTokens;
  final int? toolCalls;
  final int? fileEdits;
  const ResultMessage({
    this.notification,
    required this.subtype,
    this.result,
    this.error,
    this.cost,
    this.duration,
    this.sessionId,
    this.stopReason,
    this.inputTokens,
    this.cachedInputTokens,
    this.outputTokens,
    this.thoughtTokens,
    this.toolCalls,
    this.fileEdits,
  });
}

class ErrorMessage implements ServerMessage {
  final String message;
  final String? errorCode;
  final int? protocolVersion;
  final int? minimumProtocolVersion;
  final String? sessionId;
  final String? toolUseId;
  final String? path;
  final String? projectId;
  final String? workspaceKind;
  final String? requestId;
  final String? requestScope;
  final int? offset;

  const ErrorMessage({
    required this.message,
    this.errorCode,
    this.protocolVersion,
    this.minimumProtocolVersion,
    this.sessionId,
    this.toolUseId,
    this.path,
    this.projectId,
    this.workspaceKind,
    this.requestId,
    this.requestScope,
    this.offset,
  });
}

class PushRegistrationResultMessage implements ServerMessage {
  final String token;
  final String requestId;
  final bool success;
  final String? error;

  const PushRegistrationResultMessage({
    required this.token,
    required this.requestId,
    required this.success,
    this.error,
  });
}

enum SessionLinkResolutionStatus {
  live,
  recent,
  unavailable;

  static SessionLinkResolutionStatus fromString(String? value) {
    return switch (value) {
      'live' => live,
      'recent' => recent,
      _ => unavailable,
    };
  }
}

class SessionLinkResolutionMessage implements ServerMessage {
  final String requestId;
  final String sourceSessionId;
  final SessionLinkResolutionStatus status;
  final String? bridgeSessionId;
  final String? provider;
  final RecentSession? recentSession;

  const SessionLinkResolutionMessage({
    required this.requestId,
    required this.sourceSessionId,
    required this.status,
    this.bridgeSessionId,
    this.provider,
    this.recentSession,
  });
}

class SessionContextMessage implements ServerMessage {
  final String sessionId;
  final SessionInfo context;

  const SessionContextMessage({required this.sessionId, required this.context});
}

enum GuardianApprovalRisk {
  medium,
  high;

  static GuardianApprovalRisk fromString(String? value) => switch (value) {
    'high' => GuardianApprovalRisk.high,
    _ => GuardianApprovalRisk.medium,
  };
}

class GuardianApprovalMessage implements ServerMessage {
  final GuardianApprovalRisk risk;
  final String reason;
  final String? authorization;
  const GuardianApprovalMessage({
    required this.risk,
    required this.reason,
    this.authorization,
  });
}

class StatusMessage implements ServerMessage {
  final ProcessStatus status;
  const StatusMessage({required this.status});
}

class HistoryMessage implements ServerMessage {
  final List<ServerMessage> messages;

  /// The Bridge or app cache dropped older messages from this window. The
  /// full conversation is available through `get_session_transcript`.
  final bool olderHistoryAvailable;
  const HistoryMessage({
    required this.messages,
    this.olderHistoryAvailable = false,
  });
}

/// A context compaction boundary. Messages before it are summarized in the
/// model context. See docs/context-compaction.md.
class ContextCompactionMessage implements ServerMessage {
  final String? id;
  final String provider;

  /// `manual` (/compact) or `auto`.
  final String? trigger;
  final int? preTokens;
  final int? postTokens;

  /// Claude only. Codex summaries are not readable.
  final String? summary;
  final String? timestamp;

  const ContextCompactionMessage({
    this.id,
    required this.provider,
    this.trigger,
    this.preTokens,
    this.postTokens,
    this.summary,
    this.timestamp,
  });

  factory ContextCompactionMessage.fromJson(
    Map<String, dynamic> json, {
    String? fallbackProvider,
  }) {
    final summary = json['summary'];
    return ContextCompactionMessage(
      id: json['id'] as String?,
      provider: json['provider'] as String? ?? fallbackProvider ?? 'claude',
      trigger: json['trigger'] as String?,
      preTokens: (json['preTokens'] as num?)?.toInt(),
      postTokens: (json['postTokens'] as num?)?.toInt(),
      summary: summary is String && summary.trim().isNotEmpty ? summary : null,
      timestamp: json['timestamp'] as String?,
    );
  }

  bool get isManual => trigger == 'manual';
  bool get isAuto => trigger == 'auto';
}

/// Ephemeral mid-turn live agent activity state (`agent_activity`).
class AgentActivityInfo {
  final String? summary;
  final String? toolName;
  final String? toolUseId;
  final String? toolHint;
  final bool preparingTool;
  final int? elapsedSeconds;
  final int? thinkingTokens;
  final String? phase;

  const AgentActivityInfo({
    this.summary,
    this.toolName,
    this.toolUseId,
    this.toolHint,
    this.preparingTool = false,
    this.elapsedSeconds,
    this.thinkingTokens,
    this.phase,
  });

  factory AgentActivityInfo.fromJson(Map<String, dynamic> json) {
    String? nonEmpty(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    return AgentActivityInfo(
      summary: nonEmpty(json['summary']),
      toolName: nonEmpty(json['toolName']),
      toolUseId: nonEmpty(json['toolUseId']),
      toolHint: nonEmpty(json['toolHint']),
      preparingTool: json['preparingTool'] == true,
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt(),
      thinkingTokens: (json['thinkingTokens'] as num?)?.toInt(),
      phase: nonEmpty(json['phase']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentActivityInfo &&
          summary == other.summary &&
          toolName == other.toolName &&
          toolUseId == other.toolUseId &&
          toolHint == other.toolHint &&
          preparingTool == other.preparingTool &&
          elapsedSeconds == other.elapsedSeconds &&
          thinkingTokens == other.thinkingTokens &&
          phase == other.phase;

  @override
  int get hashCode => Object.hash(
    summary,
    toolName,
    toolUseId,
    toolHint,
    preparingTool,
    elapsedSeconds,
    thinkingTokens,
    phase,
  );
}

class AgentActivityMessage implements ServerMessage {
  final String? sessionId;
  final AgentActivityInfo? activity;

  const AgentActivityMessage({this.sessionId, this.activity});

  factory AgentActivityMessage.fromJson(Map<String, dynamic> json) {
    final raw = json['activity'];
    return AgentActivityMessage(
      sessionId: json['sessionId'] as String?,
      activity: raw is Map
          ? AgentActivityInfo.fromJson(Map<String, dynamic>.from(raw))
          : null,
    );
  }
}

/// Claude session recap (`away_summary` or `/recap` command output).
class SessionRecapMessage implements ServerMessage {
  final String content;
  final String? source;
  final String? timestamp;

  const SessionRecapMessage({
    required this.content,
    this.source,
    this.timestamp,
  });

  factory SessionRecapMessage.fromJson(Map<String, dynamic> json) {
    return SessionRecapMessage(
      content: (json['content'] as String? ?? '').trim(),
      source: json['source'] as String?,
      timestamp: json['timestamp'] as String?,
    );
  }
}

/// Local marker for messages dropped from the live history window; never
/// received from the wire.
class OlderHistoryMarkerMessage implements ServerMessage {
  const OlderHistoryMarkerMessage();
}

/// Local trailing row while the session status is `compacting`; never
/// received from the wire.
class ContextCompactingMessage implements ServerMessage {
  const ContextCompactingMessage();
}

/// Request id prefix of `get_session_transcript`; responses and errors with
/// it belong to the transcript screen, not the chat.
const sessionTranscriptRequestIdPrefix = 'transcript-';

bool isSessionTranscriptRequestId(String? requestId) =>
    requestId?.startsWith(sessionTranscriptRequestIdPrefix) ?? false;

/// One page of the full read-only session transcript.
class SessionTranscriptMessage implements ServerMessage {
  final String sessionId;
  final String requestId;
  final String provider;
  final int startIndex;
  final int endIndex;
  final int total;
  final List<PastMessage> messages;

  const SessionTranscriptMessage({
    required this.sessionId,
    required this.requestId,
    required this.provider,
    required this.startIndex,
    required this.endIndex,
    required this.total,
    required this.messages,
  });

  factory SessionTranscriptMessage.fromJson(Map<String, dynamic> json) =>
      SessionTranscriptMessage(
        sessionId: json['sessionId'] as String? ?? '',
        requestId: json['requestId'] as String? ?? '',
        provider: json['provider'] as String? ?? 'claude',
        startIndex: (json['startIndex'] as num?)?.toInt() ?? 0,
        endIndex: (json['endIndex'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        messages: (json['messages'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PastMessage.fromJson)
            .toList(),
      );

  bool get hasOlder => startIndex > 0;
}

class HistoryEntry {
  final int seq;
  final ServerMessage message;
  const HistoryEntry({required this.seq, required this.message});

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      seq: json['seq'] as int? ?? 0,
      message: ServerMessage.fromJson(json['message'] as Map<String, dynamic>),
    );
  }
}

/// Local event ordered with history frames; never received from the wire.
class SessionHistoryResetMessage implements ServerMessage {
  const SessionHistoryResetMessage();
}

class SessionActivityMessage implements ServerMessage {
  const SessionActivityMessage();
}

class HistoryDeltaMessage implements ServerMessage {
  final bool filtered;
  final String? sessionId;
  final int fromSeq;
  final int toSeq;
  final List<HistoryEntry> entries;
  final ProcessStatus? status;

  const HistoryDeltaMessage({
    this.filtered = false,
    this.sessionId,
    required this.fromSeq,
    required this.toSeq,
    required this.entries,
    this.status,
  });
}

class HistorySnapshotMessage implements ServerMessage {
  final String? sessionId;
  final int fromSeq;
  final int toSeq;
  final List<HistoryEntry> entries;
  final ProcessStatus? status;
  final String reason;
  final bool olderHistoryAvailable;

  const HistorySnapshotMessage({
    this.sessionId,
    required this.fromSeq,
    required this.toSeq,
    required this.entries,
    this.status,
    required this.reason,
    this.olderHistoryAvailable = false,
  });
}

class ToolSuggestionApp {
  final String id;
  final String name;
  final String? description;
  final String? installUrl;
  final String? category;

  const ToolSuggestionApp({
    required this.id,
    required this.name,
    this.description,
    this.installUrl,
    this.category,
  });

  factory ToolSuggestionApp.fromJson(Map<String, dynamic> json) {
    return ToolSuggestionApp(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      installUrl: json['installUrl'] as String?,
      category: json['category'] as String?,
    );
  }
}

/// Bridge prompt request, covering permission approvals and user questions.
class PermissionRequestMessage implements ServerMessage {
  final String toolUseId;
  final String toolName;
  final Map<String, dynamic> input;
  const PermissionRequestMessage({
    required this.toolUseId,
    required this.toolName,
    required this.input,
  });

  bool get isRequestUserInputApproval =>
      toolName == 'AskUserQuestion' && isMcpApprovalRequestUserInput(input);

  bool get isMcpElicitation => toolName == 'McpElicitation';

  bool get isToolSuggestion => toolName == 'ToolSuggestion';

  String get suggestedToolName =>
      input['toolName'] as String? ?? displayToolName;

  String get toolSuggestionReason =>
      input['suggestReason'] as String? ??
      input['message'] as String? ??
      suggestedToolName;

  String get toolSuggestionInstallState =>
      input['installState'] as String? ?? 'idle';

  String? get toolSuggestionInstallError => input['installError'] as String?;

  String? get toolSuggestionInstallUrl => input['installUrl'] as String?;

  String? get toolSuggestionType => input['toolType'] as String?;

  List<ToolSuggestionApp> get appsNeedingAuthentication {
    final raw = input['appsNeedingAuth'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((app) => ToolSuggestionApp.fromJson(app.cast<String, dynamic>()))
        .where((app) => app.id.isNotEmpty && app.name.isNotEmpty)
        .toList(growable: false);
  }

  bool get hasQuestions => hasRequestUserInputQuestions(input);

  bool get isQuestionPrompt =>
      (toolName == 'AskUserQuestion' || isMcpElicitation) && hasQuestions;

  bool get isQuestionApproval =>
      isQuestionPrompt && isMcpApprovalRequestUserInput(input);

  bool get usesAskUserUi =>
      isQuestionPrompt && !(isMcpElicitation && isQuestionApproval);

  bool get isPermissionGrantRequest => toolName == 'Permissions';

  bool get isMalformedAskUserQuestion =>
      toolName == 'AskUserQuestion' && !hasQuestions;

  List<String> get availableDecisions =>
      _stringList(input['availableDecisions']);

  bool get canApprove =>
      !isMalformedAskUserQuestion &&
      (availableDecisions.isEmpty || availableDecisions.contains('accept'));

  bool get canApproveForSession =>
      !isMalformedAskUserQuestion &&
      (availableDecisions.isEmpty ||
          availableDecisions.contains('acceptForSession'));

  bool get canDecline =>
      isMalformedAskUserQuestion ||
      availableDecisions.isEmpty ||
      availableDecisions.contains('decline') ||
      availableDecisions.contains('cancel');

  bool get showsCancelAction =>
      availableDecisions.contains('cancel') &&
      !availableDecisions.contains('decline');

  PermissionPresentation get presentation => PermissionPresentation.from(this);

  String get displayToolName {
    if (isToolSuggestion) {
      return input['toolName'] as String? ?? 'Plugin suggestion';
    }
    if (isQuestionApproval) {
      return requestUserInputHeader(input) ?? 'App Tool Approval';
    }
    if (isMcpElicitation) {
      final serverName = input['serverName'] as String?;
      return serverName == null || serverName.isEmpty
          ? 'MCP Elicitation'
          : 'MCP: $serverName';
    }
    if (isPermissionGrantRequest) {
      return 'Additional Permissions';
    }
    return toolName;
  }

  /// Human-readable summary of the permission request input.
  String get summary => presentation.summary;

  List<String> get detailLines => presentation.secondaryDetails;
}

class PermissionPresentation {
  final String title;
  final String summary;
  final String? riskBadge;
  final String? scopeLabel;
  final String? primaryTargetLabel;
  final String? primaryTarget;
  final List<String> secondaryDetails;
  final String rawDetails;

  const PermissionPresentation({
    required this.title,
    required this.summary,
    required this.rawDetails,
    this.riskBadge,
    this.scopeLabel,
    this.primaryTargetLabel,
    this.primaryTarget,
    this.secondaryDetails = const [],
  });

  factory PermissionPresentation.from(PermissionRequestMessage message) {
    final input = message.input;
    final rawDetails = const JsonEncoder.withIndent('  ').convert(input);

    if (message.isToolSuggestion) {
      return PermissionPresentation(
        title: message.suggestedToolName,
        summary: message.toolSuggestionReason,
        rawDetails: rawDetails,
        riskBadge: message.toolSuggestionType == 'plugin'
            ? 'Plugin'
            : 'Connector',
      );
    }

    if (message.isQuestionApproval && !message.isMcpElicitation) {
      return PermissionPresentation(
        title: message.displayToolName,
        summary: requestUserInputQuestionText(input) ?? message.displayToolName,
        rawDetails: rawDetails,
        riskBadge: 'App Tool',
        secondaryDetails: _buildCommonSecondaryDetails(
          input,
          includePermissions: false,
        ),
      );
    }

    if (message.isQuestionPrompt && !message.isMcpElicitation) {
      return PermissionPresentation(
        title: requestUserInputHeader(input) ?? message.displayToolName,
        summary:
            requestUserInputQuestionText(input) ??
            _mcpSummary(input) ??
            message.displayToolName,
        rawDetails: rawDetails,
        riskBadge: message.isMcpElicitation ? 'MCP' : 'Question',
        secondaryDetails: _buildCommonSecondaryDetails(
          input,
          includePermissions: false,
        ),
      );
    }

    if (message.isMcpElicitation) {
      final toolDescription = _mcpToolDescription(input);
      final summary =
          toolDescription ??
          _mcpSummary(input) ??
          requestUserInputQuestionText(input) ??
          message.displayToolName;
      return PermissionPresentation(
        title: message.displayToolName,
        summary: summary,
        rawDetails: rawDetails,
        riskBadge: 'MCP',
        primaryTargetLabel: input['url'] is String ? 'URL' : null,
        primaryTarget: input['url'] as String?,
        secondaryDetails: _dedupeDetailLines(
          summary: summary,
          primaryTarget: input['url'] as String?,
          lines: [
            if (_nonEmptyString(input['serverName']) case final serverName?)
              'Server: $serverName',
            ..._mcpToolParamLines(input),
            if (_nonEmptyString(input['message']) case final reason?)
              'Reason: $reason',
            ..._buildCommonSecondaryDetails(input, includePermissions: false),
          ],
        ),
      );
    }

    if (message.isPermissionGrantRequest) {
      final permissions = _flattenPermissionValues(input['permissions']);
      return PermissionPresentation(
        title: 'Additional Permissions',
        summary:
            _nonEmptyString(input['reason']) ??
            (permissions.isNotEmpty
                ? 'Grant additional access for this task'
                : message.displayToolName),
        rawDetails: rawDetails,
        riskBadge: 'Permissions',
        primaryTargetLabel: permissions.isNotEmpty ? 'Requested' : null,
        primaryTarget: permissions.isNotEmpty ? permissions.join(', ') : null,
        secondaryDetails: _buildCommonSecondaryDetails(
          input,
          includePermissions: true,
        ),
      );
    }

    switch (message.toolName) {
      case 'Bash':
        final command = input['command'] as String?;
        final visibleReason = _visibleReason(
          input['reason'],
          primaryTarget: command,
        );
        return PermissionPresentation(
          title: 'Command Approval',
          summary: visibleReason ?? 'Allow command execution',
          rawDetails: rawDetails,
          riskBadge: 'Command',
          primaryTargetLabel: command != null ? 'Command' : null,
          primaryTarget: command,
          secondaryDetails: _dedupeDetailLines(
            summary: visibleReason ?? 'Allow command execution',
            primaryTarget: command,
            lines: _buildCommonSecondaryDetails(
              input,
              includePermissions: false,
              primaryTarget: command,
            ),
          ),
        );
      case 'FileChange':
        final changes = _changePaths(input['changes']);
        return PermissionPresentation(
          title: 'File Change Approval',
          summary:
              _nonEmptyString(input['reason']) ??
              _fileChangeSummary(changes) ??
              'Allow file changes',
          rawDetails: rawDetails,
          riskBadge: 'File Changes',
          primaryTargetLabel: changes.isNotEmpty ? 'Files' : null,
          primaryTarget: changes.isNotEmpty
              ? _compactFileTargets(changes)
              : null,
          secondaryDetails: [
            if (_nonEmptyString(input['grantRoot']) case final grantRoot?)
              'Grant root: $grantRoot',
            ..._buildCommonSecondaryDetails(
              input,
              includePermissions: false,
              includeReason: false,
            ),
          ],
        );
      default:
        final fallbackPrimary = _firstInputValue(input, const [
          'command',
          'file_path',
          'path',
          'pattern',
          'url',
        ]);
        return PermissionPresentation(
          title: message.displayToolName,
          summary:
              _visibleReason(input['reason'], primaryTarget: fallbackPrimary) ??
              fallbackPrimary ??
              message.displayToolName,
          rawDetails: rawDetails,
          riskBadge: message.displayToolName,
          primaryTargetLabel: fallbackPrimary != null ? 'Target' : null,
          primaryTarget: fallbackPrimary,
          secondaryDetails: _dedupeDetailLines(
            summary:
                _visibleReason(
                  input['reason'],
                  primaryTarget: fallbackPrimary,
                ) ??
                fallbackPrimary ??
                message.displayToolName,
            primaryTarget: fallbackPrimary,
            lines: _buildCommonSecondaryDetails(
              input,
              includePermissions: false,
              primaryTarget: fallbackPrimary,
            ),
          ),
        );
    }
  }
}

List<String> _flattenPermissionValues(dynamic value, [String prefix = '']) {
  if (value is Map) {
    final out = <String>[];
    for (final entry in value.entries) {
      final key = entry.key.toString();
      final nextPrefix = prefix.isEmpty ? key : '$prefix.$key';
      out.addAll(_flattenPermissionValues(entry.value, nextPrefix));
    }
    return out;
  }
  if (value is List) {
    return value
        .map((entry) => entry.toString())
        .where((entry) => entry.isNotEmpty)
        .map((entry) => prefix.isEmpty ? entry : '$prefix=$entry')
        .toList();
  }
  if (value is bool || value is num || value is String) {
    final text = value.toString();
    if (text.isEmpty) return const [];
    return [prefix.isEmpty ? text : '$prefix=$text'];
  }
  return const [];
}

String? _stringMapSummary(dynamic value) {
  if (value is! Map) return null;
  final parts = value.entries
      .map((entry) => '${entry.key}=${entry.value}')
      .where((entry) => entry.isNotEmpty)
      .toList();
  if (parts.isEmpty) return null;
  return parts.join(', ');
}

String? _networkPolicySummary(dynamic value) {
  if (value is! List) return null;
  final parts = value
      .map((entry) => _stringMapSummary(entry))
      .whereType<String>()
      .toList();
  if (parts.isEmpty) return null;
  return parts.join(' | ');
}

String? _mcpSummary(Map<String, dynamic> input) {
  final message = input['message'] as String?;
  final url = input['url'] as String?;
  if (message != null && message.isNotEmpty && url != null && url.isNotEmpty) {
    return '$message | $url';
  }
  return _nonEmptyString(message) ?? _nonEmptyString(url);
}

String? _nonEmptyString(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _visibleReason(dynamic value, {String? primaryTarget}) {
  final reason = _nonEmptyString(value);
  final target = _nonEmptyString(primaryTarget);
  if (reason == null || target == null) return reason;

  final normalizedReason = reason.replaceAll('`', '');
  final normalizedTarget = target.replaceAll('`', '');
  final approvalBoilerplates = <String>[
    '$normalizedTarget requires approval:',
    '$normalizedTarget requires permission:',
  ];
  if (normalizedReason == normalizedTarget ||
      approvalBoilerplates.any(normalizedReason.startsWith)) {
    return null;
  }
  return reason;
}

String? _firstInputValue(Map<String, dynamic> input, List<String> keys) {
  for (final key in keys) {
    final value = _nonEmptyString(input[key]);
    if (value != null) return value;
  }
  return null;
}

List<String> _changePaths(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((entry) {
        if (entry is! Map) return null;
        return _nonEmptyString(entry['file']) ??
            _nonEmptyString(entry['path']) ??
            _nonEmptyString(entry['target']);
      })
      .whereType<String>()
      .toList();
}

String? _fileChangeSummary(List<String> changes) {
  if (changes.isEmpty) return null;
  if (changes.length == 1) return 'Allow changes to ${changes.first}';
  return 'Allow changes to ${changes.length} files';
}

String _compactFileTargets(List<String> changes) {
  if (changes.isEmpty) return '';
  if (changes.length == 1) return changes.first;
  return '${changes.first} +${changes.length - 1} more';
}

List<String> _buildCommonSecondaryDetails(
  Map<String, dynamic> input, {
  required bool includePermissions,
  bool includeReason = true,
  String reasonLabel = 'Why',
  String? primaryTarget,
}) {
  final lines = <String>[];

  // An Antigravity swarm worker asks through its coordinator's session.
  if (_nonEmptyString(input['swarmWorker']) case final worker?) {
    lines.add('Swarm worker: $worker');
  }

  if (includeReason) {
    final reason = _visibleReason(
      input['reason'],
      primaryTarget: primaryTarget,
    );
    if (reason != null) {
      lines.add('$reasonLabel: $reason');
    }
  }

  if (includePermissions) {
    final permissions = _flattenPermissionValues(input['permissions']);
    if (permissions.isNotEmpty) {
      lines.add('Permissions: ${permissions.join(', ')}');
    }
  }

  final additionalPermissions = _flattenPermissionValues(
    input['additionalPermissions'],
  );
  if (additionalPermissions.isNotEmpty) {
    lines.add('Additional permissions: ${additionalPermissions.join(', ')}');
  }

  final execAmendment = _stringMapSummary(input['proposedExecpolicyAmendment']);
  if (execAmendment != null) {
    lines.add('Exec policy: $execAmendment');
  }

  final networkAmendments = _networkPolicySummary(
    input['proposedNetworkPolicyAmendments'],
  );
  if (networkAmendments != null) {
    lines.add('Network policy: $networkAmendments');
  }

  return lines;
}

String? _mcpToolDescription(Map<String, dynamic> input) {
  final meta = _stringKeyedMap(input['_meta']);
  return _nonEmptyString(meta?['tool_description']);
}

List<String> _mcpToolParamLines(Map<String, dynamic> input) {
  final meta = _stringKeyedMap(input['_meta']);
  final paramsDisplay = meta?['tool_params_display'];
  if (paramsDisplay is List) {
    final lines = paramsDisplay
        .map((entry) {
          final item = _stringKeyedMap(entry);
          if (item == null) return null;
          final label =
              _nonEmptyString(item['display_name']) ??
              _nonEmptyString(item['name']);
          final value = _nonEmptyString(item['value']);
          if (label == null || value == null) return null;
          return '${_titleCaseLabel(label)}: $value';
        })
        .whereType<String>()
        .toList();
    if (lines.isNotEmpty) return lines;
  }

  final params = _stringKeyedMap(meta?['tool_params']);
  if (params == null || params.isEmpty) return const [];
  return params.entries
      .map((entry) {
        final value = _stringifyDetailValue(entry.value);
        if (value == null) return null;
        return '${_titleCaseLabel(entry.key)}: $value';
      })
      .whereType<String>()
      .toList();
}

List<String> _dedupeDetailLines({
  required String summary,
  String? primaryTarget,
  required List<String> lines,
}) {
  final normalizedSummary = _normalizeDetailValue(summary);
  final normalizedPrimary = _normalizeDetailValue(primaryTarget);
  final seen = <String>{};
  final deduped = <String>[];

  for (final line in lines) {
    final normalizedLine = _normalizeDetailValue(_detailLineValue(line));
    if (normalizedLine == null || normalizedLine.isEmpty) {
      if (seen.add(line)) deduped.add(line);
      continue;
    }
    if (normalizedLine == normalizedSummary ||
        normalizedLine == normalizedPrimary) {
      continue;
    }
    if (!seen.add(normalizedLine)) continue;
    deduped.add(line);
  }

  return deduped;
}

Map<String, dynamic>? _stringKeyedMap(dynamic value) {
  if (value is! Map) return null;
  return value.map((key, value) => MapEntry(key.toString(), value));
}

String? _stringifyDetailValue(dynamic value) {
  if (value == null) return null;
  if (value is String) return _nonEmptyString(value);
  if (value is num || value is bool) return value.toString();
  if (value is List) {
    final parts = value.map(_stringifyDetailValue).whereType<String>().toList();
    return parts.isEmpty ? null : parts.join(', ');
  }
  if (value is Map) {
    final parts = value.entries
        .map((entry) {
          final rendered = _stringifyDetailValue(entry.value);
          if (rendered == null) return null;
          return '${entry.key}=$rendered';
        })
        .whereType<String>()
        .toList();
    return parts.isEmpty ? null : parts.join(', ');
  }
  return value.toString();
}

String _titleCaseLabel(String label) {
  final normalized = label.replaceAll('_', ' ').trim();
  if (normalized.isEmpty) return label;
  return normalized
      .split(RegExp(r'\s+'))
      .map((part) {
        if (part.isEmpty) return part;
        return '${part[0].toUpperCase()}${part.substring(1)}';
      })
      .join(' ');
}

String? _detailLineValue(String line) {
  final idx = line.indexOf(':');
  if (idx == -1) return line;
  return line.substring(idx + 1).trim();
}

String? _normalizeDetailValue(String? value) {
  final text = _nonEmptyString(value);
  if (text == null) return null;
  return text.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((entry) => entry.toString())
      .where((entry) => entry.isNotEmpty)
      .toList();
}

List<Map<String, String>> _stringMapList(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map(
        (entry) => {
          'name': entry['name']?.toString() ?? '',
          'path': entry['path']?.toString() ?? '',
        },
      )
      .where((entry) => entry['name']!.isNotEmpty && entry['path']!.isNotEmpty)
      .toList();
}

class PermissionResolvedMessage implements ServerMessage {
  final String toolUseId;
  const PermissionResolvedMessage({required this.toolUseId});
}

class StreamDeltaMessage implements ServerMessage {
  final String text;
  const StreamDeltaMessage({required this.text});
}

class ThinkingDeltaMessage implements ServerMessage {
  final String text;
  const ThinkingDeltaMessage({required this.text});
}

/// A Claude model choice as reported by the Agent SDK (same list as the CLI
/// `/model` picker). [value] is what gets sent back to the Bridge.
class ClaudeModelOption {
  final String value;
  final String? displayName;
  final String? description;

  /// Claude Code fast mode is available for this model.
  final bool supportsFastMode;

  const ClaudeModelOption({
    required this.value,
    this.displayName,
    this.description,
    this.supportsFastMode = false,
  });

  /// The SDK labels the default model "Default (recommended)"; the suffix
  /// pushes the effort label out of the compact settings chips, so drop it.
  String get label {
    final name = displayName?.replaceFirst(_recommendedSuffix, '').trim();
    return name == null || name.isEmpty ? value : name;
  }

  static final _recommendedSuffix = RegExp(
    r'\s*\(recommended\)\s*$',
    caseSensitive: false,
  );

  static ClaudeModelOption? fromJson(Object? json) {
    if (json is! Map) return null;
    final value = json['value'];
    if (value is! String || value.isEmpty) return null;
    final displayName = json['displayName'];
    final description = json['description'];
    return ClaudeModelOption(
      value: value,
      displayName: displayName is String && displayName.isNotEmpty
          ? displayName
          : null,
      description: description is String && description.isNotEmpty
          ? description
          : null,
      supportsFastMode: json['supportsFastMode'] == true,
    );
  }

  /// Older Bridges only send `claudeModels`; synthesize plain options then.
  static List<ClaudeModelOption> listFromSessionList(
    Map<String, dynamic> json,
  ) {
    final options = (json['claudeModelOptions'] as List?)
        ?.map(fromJson)
        .whereType<ClaudeModelOption>()
        .toList();
    if (options != null && options.isNotEmpty) return options;
    return [
      for (final model
          in (json['claudeModels'] as List?)?.whereType<String>() ??
              const <String>[])
        ClaudeModelOption(value: model),
    ];
  }
}

class SessionListMessage implements ServerMessage {
  final List<SessionInfo> sessions;
  final List<String> allowedDirs;
  final List<String> claudeModels;
  final List<ClaudeModelOption> claudeModelOptions;
  final Map<String, List<String>> claudeModelEfforts;
  final List<String> codexModels;
  final Map<String, List<String>> codexModelReasoningEfforts;
  final Map<String, List<String>> codexModelServiceTiers;
  final Map<String, List<CodexSpeed>> codexModelServiceTierMetadata;
  final List<String> codexProfiles;
  final String? defaultCodexProfile;
  final bool codexAutoReviewDisabled;
  final String? bridgeVersion;
  final String? bridgeInstanceId;
  final int? protocolVersion;
  final int? minimumProtocolVersion;
  final Set<String> protocolCapabilities;
  const SessionListMessage({
    required this.sessions,
    this.allowedDirs = const [],
    this.claudeModels = const [],
    this.claudeModelOptions = const [],
    this.claudeModelEfforts = const {},
    this.codexModels = const [],
    this.codexModelReasoningEfforts = const {},
    this.codexModelServiceTiers = const {},
    this.codexModelServiceTierMetadata = const {},
    this.codexProfiles = const [],
    this.defaultCodexProfile,
    this.codexAutoReviewDisabled = false,
    this.bridgeVersion,
    this.bridgeInstanceId,
    this.protocolVersion,
    this.minimumProtocolVersion,
    this.protocolCapabilities = const {},
  });
}

/// Provider-qualified identity of a recent (provider) session.
typedef RecentSessionRef = ({String provider, String sessionId});

/// One project in `list_recent_sessions.projectFilters` / `pinnedProjects`.
class RecentProjectFilter {
  final String? projectPath;
  final String? projectId;
  final String? workspaceKind;

  const RecentProjectFilter({
    this.projectPath,
    this.projectId,
    this.workspaceKind,
  });

  /// Decode an app filter key: `project:<id>` or a folder path.
  factory RecentProjectFilter.fromKey(String key) {
    const prefix = 'project:';
    if (key.startsWith(prefix) && key.length > prefix.length) {
      return RecentProjectFilter(
        projectId: key.substring(prefix.length),
        workspaceKind: 'project',
      );
    }
    return RecentProjectFilter(projectPath: key);
  }

  Map<String, dynamic> toJson() => {
    'projectPath': ?projectPath,
    'projectId': ?projectId,
    'workspaceKind': ?workspaceKind,
  };
}

RecentSessionRef recentSessionRefOf(RecentSession session) => (
  provider: session.provider ?? Provider.claude.value,
  sessionId: session.sessionId,
);

class RecentSessionsMessage implements ServerMessage {
  final List<RecentSession> sessions;
  final bool hasMore;
  final int? limit;
  final int? offset;
  final String? projectPath;
  final String? projectId;
  final String? workspaceKind;
  final String? requestScope;
  final String? requestId;

  /// Requested pinned sessions matching the listing filters, independent of
  /// pagination. Null when the Bridge does not support it or no pins were
  /// requested.
  final List<RecentSession>? pinnedSessions;
  const RecentSessionsMessage({
    required this.sessions,
    this.hasMore = false,
    this.limit,
    this.offset,
    this.projectPath,
    this.projectId,
    this.workspaceKind,
    this.requestScope,
    this.requestId,
    this.pinnedSessions,
  });

  String? get projectFilterKey {
    if (projectId != null && projectId!.isNotEmpty) {
      return 'project:$projectId';
    }
    return projectPath;
  }
}

class PastHistoryMessage implements ServerMessage {
  final String claudeSessionId;
  final List<PastMessage> messages;
  const PastHistoryMessage({
    required this.claudeSessionId,
    required this.messages,
  });
}

class GalleryListMessage implements ServerMessage {
  final List<GalleryImage> images;
  final String? projectPath;
  final String? sessionId;
  final String? requestId;

  const GalleryListMessage({
    required this.images,
    this.projectPath,
    this.sessionId,
    this.requestId,
  });
}

class GalleryNewImageMessage implements ServerMessage {
  final GalleryImage image;
  const GalleryNewImageMessage({required this.image});
}

// ---- Screenshot / Window ----

class WindowInfo {
  final int windowId;
  final String ownerName;
  final String windowTitle;

  const WindowInfo({
    required this.windowId,
    required this.ownerName,
    required this.windowTitle,
  });

  factory WindowInfo.fromJson(Map<String, dynamic> json) {
    return WindowInfo(
      windowId: json['windowId'] as int,
      ownerName: json['ownerName'] as String? ?? '',
      windowTitle: json['windowTitle'] as String? ?? '',
    );
  }
}

class WindowListMessage implements ServerMessage {
  final List<WindowInfo> windows;
  const WindowListMessage({required this.windows});
}

class ScreenshotResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  final String? sessionId;
  @override
  final String? requestId;
  final bool success;
  final GalleryImage? image;
  final String? error;
  const ScreenshotResultMessage({
    this.projectPath,
    this.sessionId,
    this.requestId,
    required this.success,
    this.image,
    this.error,
  });
}

class DebugTraceEvent {
  final String ts;
  final String sessionId;
  final String direction;
  final String channel;
  final String type;
  final String? detail;

  const DebugTraceEvent({
    required this.ts,
    required this.sessionId,
    required this.direction,
    required this.channel,
    required this.type,
    this.detail,
  });

  factory DebugTraceEvent.fromJson(Map<String, dynamic> json) {
    return DebugTraceEvent(
      ts: json['ts'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      direction: json['direction'] as String? ?? '',
      channel: json['channel'] as String? ?? '',
      type: json['type'] as String? ?? '',
      detail: json['detail'] as String?,
    );
  }
}

class DebugBundleSession {
  final String id;
  final String provider;
  final String status;
  final String projectPath;
  final String? worktreePath;
  final String? worktreeBranch;
  final String? claudeSessionId;
  final String createdAt;
  final String lastActivityAt;

  const DebugBundleSession({
    required this.id,
    required this.provider,
    required this.status,
    required this.projectPath,
    this.worktreePath,
    this.worktreeBranch,
    this.claudeSessionId,
    required this.createdAt,
    required this.lastActivityAt,
  });

  factory DebugBundleSession.fromJson(Map<String, dynamic> json) {
    return DebugBundleSession(
      id: json['id'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      status: json['status'] as String? ?? '',
      projectPath: json['projectPath'] as String? ?? '',
      worktreePath: json['worktreePath'] as String?,
      worktreeBranch: json['worktreeBranch'] as String?,
      claudeSessionId: json['claudeSessionId'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      lastActivityAt: json['lastActivityAt'] as String? ?? '',
    );
  }
}

class DebugReproRecipe {
  final String wsUrlHint;
  final String startBridgeCommand;
  final Map<String, dynamic> resumeSessionMessage;
  final Map<String, dynamic> getHistoryMessage;
  final Map<String, dynamic> getDebugBundleMessage;
  final List<String> notes;

  const DebugReproRecipe({
    this.wsUrlHint = '',
    this.startBridgeCommand = '',
    this.resumeSessionMessage = const <String, dynamic>{},
    this.getHistoryMessage = const <String, dynamic>{},
    this.getDebugBundleMessage = const <String, dynamic>{},
    this.notes = const [],
  });

  factory DebugReproRecipe.fromJson(Map<String, dynamic> json) {
    return DebugReproRecipe(
      wsUrlHint: json['wsUrlHint'] as String? ?? '',
      startBridgeCommand: json['startBridgeCommand'] as String? ?? '',
      resumeSessionMessage:
          (json['resumeSessionMessage'] as Map<String, dynamic>?) ??
          const <String, dynamic>{},
      getHistoryMessage:
          (json['getHistoryMessage'] as Map<String, dynamic>?) ??
          const <String, dynamic>{},
      getDebugBundleMessage:
          (json['getDebugBundleMessage'] as Map<String, dynamic>?) ??
          const <String, dynamic>{},
      notes: (json['notes'] as List?)?.cast<String>() ?? const [],
    );
  }
}

class DebugBundleMessage implements ServerMessage {
  final String sessionId;
  final String generatedAt;
  final DebugBundleSession session;
  final int pastMessageCount;
  final List<String> historySummary;
  final List<DebugTraceEvent> debugTrace;
  final String? traceFilePath;
  final String? savedBundlePath;
  final DebugReproRecipe reproRecipe;
  final String agentPrompt;
  final String diff;
  final String? diffError;

  const DebugBundleMessage({
    required this.sessionId,
    required this.generatedAt,
    required this.session,
    required this.pastMessageCount,
    this.historySummary = const [],
    this.debugTrace = const [],
    this.traceFilePath,
    this.savedBundlePath,
    this.reproRecipe = const DebugReproRecipe(),
    this.agentPrompt = '',
    required this.diff,
    this.diffError,
  });
}

class FileListMessage implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final List<String> files;
  final Set<String> ignoredFiles;
  final Map<String, int> modifiedAt;
  final int? totalFiles;
  final bool truncated;
  final String? error;

  const FileListMessage({
    this.projectPath,
    this.requestId,
    required this.files,
    this.ignoredFiles = const {},
    this.modifiedAt = const {},
    this.totalFiles,
    this.truncated = false,
    this.error,
  });
}

Map<String, int> _parseFileModificationTimes(Map<String, dynamic> json) {
  final raw = json['modifiedAt'];
  if (raw is Map) {
    return {
      for (final entry in raw.entries)
        if (entry.key is String && entry.value is num)
          entry.key as String: (entry.value as num).round(),
    };
  }

  // Accept the earlier aligned-array format for protocol compatibility.
  final files = (json['files'] as List?)?.cast<String>() ?? const [];
  final times = raw as List?;
  if (times == null) return const {};
  final result = <String, int>{};
  final count = files.length < times.length ? files.length : times.length;
  for (var index = 0; index < count; index++) {
    final time = times[index];
    if (time is num) result[files[index]] = time.round();
  }
  return result;
}

Set<String> _parseIgnoredFiles(Map<String, dynamic> json) {
  final files = (json['files'] as List?)?.cast<String>() ?? const [];
  final flags = json['ignored'] as List?;
  if (flags != null) {
    return {
      for (var index = 0; index < files.length && index < flags.length; index++)
        if (flags[index] == true) files[index],
    };
  }

  // Accept the path-list format for protocol compatibility.
  return (json['ignoredFiles'] as List?)?.cast<String>().toSet() ?? const {};
}

class FileContentMessage implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final String filePath;
  final String kind;
  final String content;
  final String? language;
  final String? error;
  final int? totalLines;
  final bool truncated;
  final String? base64;
  final String? mimeType;
  final int? sizeBytes;
  final String? mediaUrl;
  const FileContentMessage({
    this.projectPath,
    this.requestId,
    required this.filePath,
    this.kind = 'text',
    required this.content,
    this.language,
    this.error,
    this.totalLines,
    this.truncated = false,
    this.base64,
    this.mimeType,
    this.sizeBytes,
    this.mediaUrl,
  });
}

class FileRevealResultMessage implements ServerMessage {
  final String requestId;
  final String? errorCode;

  const FileRevealResultMessage({required this.requestId, this.errorCode});
}

class FileDownloadReadyMessage implements ServerMessage {
  final String requestId;
  final String filePath;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String downloadUrl;

  const FileDownloadReadyMessage({
    required this.requestId,
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.downloadUrl,
  });
}

class FileUploadReadyMessage implements ServerMessage {
  final String requestId;
  final String fileName;
  final int sizeBytes;
  final String uploadUrl;
  final String uploadToken;

  const FileUploadReadyMessage({
    required this.requestId,
    required this.fileName,
    required this.sizeBytes,
    required this.uploadUrl,
    required this.uploadToken,
  });
}

class FileUploadCompleteMessage implements ServerMessage {
  final String requestId;
  final String filePath;
  final String fileName;
  final int sizeBytes;
  final String sha256;
  final bool skipped;

  const FileUploadCompleteMessage({
    required this.requestId,
    required this.filePath,
    required this.fileName,
    required this.sizeBytes,
    required this.sha256,
    required this.skipped,
  });
}

class ProjectHistoryMessage implements ServerMessage {
  final List<String> projects;
  const ProjectHistoryMessage({required this.projects});
}

class WorkspaceProject {
  final String id;
  final String name;
  final List<String> rootPaths;
  final String createdAt;
  final String updatedAt;

  const WorkspaceProject({
    required this.id,
    required this.name,
    required this.rootPaths,
    required this.createdAt,
    required this.updatedAt,
  });

  String get primaryPath => rootPaths.first;
  List<String> get secondaryPaths => rootPaths.skip(1).toList();

  factory WorkspaceProject.fromJson(Map<String, dynamic> json) =>
      WorkspaceProject(
        id: json['id'] as String,
        name: json['name'] as String,
        rootPaths: _stringList(json['rootPaths']),
        createdAt: json['createdAt'] as String? ?? '',
        updatedAt: json['updatedAt'] as String? ?? '',
      );
}

class ProjectsMessage implements ServerMessage {
  final List<WorkspaceProject> projects;
  final String? requestId;

  const ProjectsMessage({required this.projects, this.requestId});

  factory ProjectsMessage.fromJson(Map<String, dynamic> json) =>
      ProjectsMessage(
        projects: (json['projects'] as List? ?? const [])
            .whereType<Map>()
            .map(
              (project) =>
                  WorkspaceProject.fromJson(Map<String, dynamic>.from(project)),
            )
            .where((project) => project.rootPaths.isNotEmpty)
            .toList(),
        requestId: json['requestId'] as String?,
      );
}

class DirectoryListingEntry {
  final String name;
  final String path;

  const DirectoryListingEntry({required this.name, required this.path});
}

List<DirectoryListingEntry> _parseDirectoryListingEntries(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((entry) {
        final name = entry['name'];
        final path = entry['path'];
        if (name is! String ||
            path is! String ||
            name.isEmpty ||
            path.isEmpty) {
          return null;
        }
        return DirectoryListingEntry(name: name, path: path);
      })
      .whereType<DirectoryListingEntry>()
      .toList();
}

class DirectoryListingMessage implements ServerMessage {
  final String path;
  final List<DirectoryListingEntry> directories;
  final List<DirectoryListingEntry>? files;
  final String? requestId;

  const DirectoryListingMessage({
    required this.path,
    required this.directories,
    this.files,
    this.requestId,
  });
}

/// Image change detected in a git diff.
class DiffImageChange {
  final String filePath;
  final bool isNew;
  final bool isDeleted;
  final bool isSvg;
  final int? oldSize;
  final int? newSize;
  final String? oldBase64;
  final String? newBase64;
  final String mimeType;
  final bool loadable;
  final bool autoDisplay;

  const DiffImageChange({
    required this.filePath,
    this.isNew = false,
    this.isDeleted = false,
    this.isSvg = false,
    this.oldSize,
    this.newSize,
    this.oldBase64,
    this.newBase64,
    required this.mimeType,
    this.loadable = false,
    this.autoDisplay = false,
  });

  factory DiffImageChange.fromJson(Map<String, dynamic> json) =>
      DiffImageChange(
        filePath: json['filePath'] as String,
        isNew: json['isNew'] as bool? ?? false,
        isDeleted: json['isDeleted'] as bool? ?? false,
        isSvg: json['isSvg'] as bool? ?? false,
        oldSize: json['oldSize'] as int?,
        newSize: json['newSize'] as int?,
        oldBase64: json['oldBase64'] as String?,
        newBase64: json['newBase64'] as String?,
        mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
        loadable: json['loadable'] as bool? ?? false,
        autoDisplay: json['autoDisplay'] as bool? ?? false,
      );
}

class DiffResultMessage implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final bool? staged;
  final bool? hasCommits;
  final String diff;
  final String? error;
  final String? errorCode;
  final List<DiffImageChange> imageChanges;
  const DiffResultMessage({
    this.projectPath,
    this.requestId,
    this.staged,
    this.hasCommits,
    required this.diff,
    this.error,
    this.errorCode,
    this.imageChanges = const [],
  });
}

class DiffImageResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final String filePath;
  final String version;
  final String? base64;
  final String? mimeType;
  final String? error;

  /// For version="both": old/new base64 in a single response.
  final String? oldBase64;
  final String? newBase64;

  const DiffImageResultMessage({
    this.projectPath,
    this.requestId,
    required this.filePath,
    required this.version,
    this.base64,
    this.mimeType,
    this.error,
    this.oldBase64,
    this.newBase64,
  });
}

/// One commit of the project's history (`git_log_result`).
class GitLogCommit {
  final String hash;
  final String shortHash;
  final List<String> parents;
  final String authorName;

  /// Author date in the device's time zone, or null when unparseable.
  final DateTime? authoredAt;

  /// Decorations as git prints them: `HEAD -> main`, `origin/main`, `tag: v1`.
  final List<String> refs;
  final String subject;
  final String body;

  const GitLogCommit({
    required this.hash,
    required this.shortHash,
    this.parents = const [],
    this.authorName = '',
    this.authoredAt,
    this.refs = const [],
    this.subject = '',
    this.body = '',
  });

  bool get isMerge => parents.length > 1;

  factory GitLogCommit.fromJson(Map<String, dynamic> json) {
    final hash = json['hash'] as String? ?? '';
    final shortHash = json['shortHash'] as String?;
    return GitLogCommit(
      hash: hash,
      shortHash: shortHash == null || shortHash.isEmpty
          ? (hash.length > 7 ? hash.substring(0, 7) : hash)
          : shortHash,
      parents: [
        for (final parent in json['parents'] as List? ?? const [])
          if (parent is String) parent,
      ],
      authorName: json['authorName'] as String? ?? '',
      authoredAt: DateTime.tryParse(json['authoredAt'] as String? ?? '')
          ?.toLocal(),
      refs: [
        for (final ref in json['refs'] as List? ?? const [])
          if (ref is String) ref,
      ],
      subject: json['subject'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}

/// One page of the project's commit history, newest first.
class GitLogResultMessage implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;

  /// Offset from HEAD this page starts at.
  final int skip;
  final List<GitLogCommit> commits;
  final bool hasMore;
  final String? error;
  final String? errorCode;

  const GitLogResultMessage({
    this.requestId,
    this.projectPath,
    this.skip = 0,
    this.commits = const [],
    this.hasMore = false,
    this.error,
    this.errorCode,
  });
}

/// Unified diff of one commit against its first parent.
class GitCommitDiffResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;
  final String commit;
  final String diff;
  final String? error;
  final String? errorCode;

  const GitCommitDiffResultMessage({
    this.requestId,
    this.projectPath,
    required this.commit,
    this.diff = '',
    this.error,
    this.errorCode,
  });
}

/// The whole text of a file, loaded for editing (never truncated).
class FileEditContentMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;
  final String filePath;
  final String content;

  /// Hash of the bytes on disk; sent back as `baseSha256` when saving.
  final String? sha256;
  final int? sizeBytes;
  final String? error;
  final String? errorCode;

  const FileEditContentMessage({
    this.requestId,
    this.projectPath,
    required this.filePath,
    this.content = '',
    this.sha256,
    this.sizeBytes,
    this.error,
    this.errorCode,
  });
}

/// One global AI settings folder on the Bridge's machine.
class AiSettingsRoot {
  /// `claude`, `codex` or `agents`.
  final String id;

  /// Absolute path; the `projectPath` of edit requests for its files.
  final String path;

  /// Editable files, relative to [path].
  final List<String> files;
  final bool truncated;

  const AiSettingsRoot({
    required this.id,
    required this.path,
    this.files = const [],
    this.truncated = false,
  });
}

/// The global AI settings files the editor may open.
class AiSettingsListMessage implements ServerMessage {
  final String? requestId;
  final List<AiSettingsRoot> roots;
  final String? error;

  const AiSettingsListMessage({
    this.requestId,
    this.roots = const [],
    this.error,
  });
}

/// Outcome of saving a file from the editor.
class WriteFileResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;
  final String filePath;

  /// Hash of the saved bytes; absent when nothing was written.
  final String? sha256;
  final int? sizeBytes;

  /// Hash on disk when the save was refused as a conflict.
  final String? currentSha256;
  final String? error;
  final String? errorCode;

  const WriteFileResultMessage({
    this.requestId,
    this.projectPath,
    required this.filePath,
    this.sha256,
    this.sizeBytes,
    this.currentSha256,
    this.error,
    this.errorCode,
  });
}

/// Open pull requests or issues of the project's GitHub repository.
class GitHubListResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;
  final GitHubItemKind kind;

  /// `owner/name`.
  final String? repository;
  final List<GitHubItemSummary> items;
  final GitHubError? error;

  const GitHubListResultMessage({
    this.requestId,
    this.projectPath,
    required this.kind,
    this.repository,
    this.items = const [],
    this.error,
  });
}

/// Body and latest comments of one pull request or issue.
class GitHubItemResultMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? requestId;
  @override
  final String? projectPath;
  final GitHubItemKind kind;
  final int number;
  final GitHubItemDetail? item;
  final GitHubError? error;

  const GitHubItemResultMessage({
    this.requestId,
    this.projectPath,
    required this.kind,
    required this.number,
    this.item,
    this.error,
  });
}

class WorktreeListMessage implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final List<WorktreeInfo> worktrees;
  final String? mainBranch;
  final String? error;
  const WorktreeListMessage({
    this.projectPath,
    this.requestId,
    required this.worktrees,
    this.mainBranch,
    this.error,
  });
}

class WorktreeRemovedMessage
    implements ServerMessage, ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;
  final String worktreePath;
  final String? error;
  const WorktreeRemovedMessage({
    this.projectPath,
    this.requestId,
    required this.worktreePath,
    this.error,
  });
}

/// Summary of tool uses within a subagent (Task tool).
/// This message replaces multiple tool_result messages with a compressed summary.
class ToolUseSummaryMessage implements ServerMessage {
  /// Human-readable summary of the tools used (e.g., "Read 3 files and analyzed code")
  final String summary;

  /// IDs of the tool_use calls that this summary replaces
  final List<String> precedingToolUseIds;

  const ToolUseSummaryMessage({
    required this.summary,
    this.precedingToolUseIds = const [],
  });
}

/// User text input message (emitted from history replay).
///
/// Bridge sends this when restoring in-memory history so that Flutter can
/// reconstruct [UserChatEntry] with the original text and UUID.
class UserInputMessage implements ServerMessage {
  final String text;
  final String? clientMessageId;
  final String? userMessageUuid;

  /// Whether this message was synthetically generated by Claude CLI
  /// (e.g. plan approval, Task agent prompts) rather than typed by the user.
  final bool isSynthetic;

  /// Whether this is a meta message (e.g. skill loading prompt).
  final bool isMeta;

  /// Number of images attached to this user message.
  final int imageCount;

  /// ISO 8601 timestamp from the bridge server (may be null for older history).
  final String? timestamp;

  /// Image URLs (relative, e.g. "/images/{id}") from the bridge image store.
  final List<String> imageUrls;
  const UserInputMessage({
    required this.text,
    this.clientMessageId,
    this.userMessageUuid,
    this.isSynthetic = false,
    this.isMeta = false,
    this.imageCount = 0,
    this.timestamp,
    this.imageUrls = const [],
  });
}

class RewindPreviewMessage implements ServerMessage {
  final bool canRewind;
  final List<String>? filesChanged;
  final int? insertions;
  final int? deletions;
  final String? error;
  const RewindPreviewMessage({
    required this.canRewind,
    this.filesChanged,
    this.insertions,
    this.deletions,
    this.error,
  });
}

class RewindResultMessage implements ServerMessage {
  final bool success;
  final String mode;
  final String? error;
  const RewindResultMessage({
    required this.success,
    required this.mode,
    this.error,
  });
}

/// The conversation was rewound in place (message edit or retract). Cached
/// history is stale; clients drop it and fetch the session history again.
class ConversationRewoundMessage implements ServerMessage {
  const ConversationRewoundMessage();
}

/// The interrupted prompt was removed from the conversation so the user can
/// edit and resend it. Sent before the replacement session's
/// `session_created`.
class InputRetractedMessage implements ServerMessage {
  final String text;
  const InputRetractedMessage({required this.text});
}

class InputAckMessage implements ServerMessage {
  final String? sessionId;
  final String? clientMessageId;
  final int? acceptedSeq;

  /// When true the agent was busy and the message was queued for the next turn.
  /// An automatic interrupt is triggered server-side so the agent picks it up
  /// promptly, but the client can show a brief "queued" indicator.
  final bool queued;
  const InputAckMessage({
    this.sessionId,
    this.clientMessageId,
    this.acceptedSeq,
    this.queued = false,
  });
}

/// A live background task of a Claude session (shell, monitor, subagent).
class BackgroundTaskInfo {
  final String taskId;
  final String taskType;
  final String? description;
  final String? subagentType;
  final String? summary;
  final String? lastToolName;

  /// For an Antigravity swarm worker: its place in the order workers joined,
  /// from 0. Picks its colour, the same one as on its board posts.
  final int? swarmIndex;

  const BackgroundTaskInfo({
    required this.taskId,
    required this.taskType,
    this.description,
    this.subagentType,
    this.summary,
    this.lastToolName,
    this.swarmIndex,
  });

  static const _agentTaskTypes = {
    'local_agent',
    'remote_agent',
    'local_workflow',
    'codex_agent',
    'antigravity_agent',
  };

  /// Agents, as opposed to shells, monitors and terminals.
  bool get isAgent => _agentTaskTypes.contains(taskType);

  static BackgroundTaskInfo? fromJson(Map<String, dynamic> json) {
    final taskId = json['taskId'];
    if (taskId is! String || taskId.isEmpty) return null;
    return BackgroundTaskInfo(
      taskId: taskId,
      taskType: json['taskType'] as String? ?? 'unknown',
      description: json['description'] as String?,
      subagentType: json['subagentType'] as String?,
      summary: json['summary'] as String?,
      lastToolName: json['lastToolName'] as String?,
      swarmIndex: switch (json['swarmIndex']) {
        final num index when index >= 0 => index.toInt(),
        _ => null,
      },
    );
  }
}

/// Full set of live background tasks for a session; replaces the previous set.
class BackgroundTasksMessage implements ServerMessage {
  final String? sessionId;
  final List<BackgroundTaskInfo> tasks;
  const BackgroundTasksMessage({this.sessionId, required this.tasks});
}

class ConversationQueueMessage implements ServerMessage {
  final String? sessionId;
  final int limit;
  final List<QueuedInputItem> items;
  const ConversationQueueMessage({
    this.sessionId,
    required this.limit,
    required this.items,
  });
}

class CodexRecoveryInfo {
  final bool enabled;
  final String phase;
  final int attempts;
  final int maxAttempts;
  final DateTime? retryAt;
  final String? reason;
  const CodexRecoveryInfo({
    this.enabled = false,
    this.phase = 'off',
    this.attempts = 0,
    this.maxAttempts = 5,
    this.retryAt,
    this.reason,
  });
  factory CodexRecoveryInfo.fromJson(Map<String, dynamic> json) =>
      CodexRecoveryInfo(
        enabled: json['enabled'] == true,
        phase: json['phase'] as String? ?? 'off',
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        maxAttempts: (json['maxAttempts'] as num?)?.toInt() ?? 5,
        retryAt: json['retryAt'] is num
            ? DateTime.fromMillisecondsSinceEpoch(
                (json['retryAt'] as num).toInt(),
              )
            : null,
        reason: json['reason'] as String?,
      );
}

class CodexRecoveryStateMessage implements ServerMessage {
  final String? sessionId;
  final CodexRecoveryInfo recovery;
  const CodexRecoveryStateMessage({this.sessionId, required this.recovery});
}

class GoalStateMessage implements ServerMessage {
  final String? notification;
  final String? sessionId;
  final CodexGoal? goal;
  const GoalStateMessage({
    this.sessionId,
    required this.goal,
    this.notification,
  });
}

class InputRejectedMessage implements ServerMessage {
  final String? sessionId;
  final String? clientMessageId;
  final String? reason;
  const InputRejectedMessage({
    this.sessionId,
    this.clientMessageId,
    this.reason,
  });
}

class UsageResultMessage implements ServerMessage {
  final List<UsageInfo> providers;
  const UsageResultMessage({required this.providers});
}

/// What a new Antigravity session offers, or why it could not be read.
class AntigravityCatalogMessage implements ServerMessage {
  final String? requestId;
  final AntigravitySettings? catalog;
  final String? error;
  const AntigravityCatalogMessage({this.requestId, this.catalog, this.error});
}

class RecordingListMessage implements ServerMessage {
  final List<RecordingInfo> recordings;
  const RecordingListMessage({required this.recordings});
}

class RecordingContentMessage implements ServerMessage {
  final String sessionId;
  final String content;
  const RecordingContentMessage({
    required this.sessionId,
    required this.content,
  });
}

class RenameResultMessage implements ServerMessage {
  final String sessionId;
  final String? name;
  final bool success;
  final String? error;
  const RenameResultMessage({
    required this.sessionId,
    this.name,
    required this.success,
    this.error,
  });
}

class ArchiveResultMessage implements ServerMessage {
  final String sessionId;
  final bool success;
  final String? error;
  const ArchiveResultMessage({
    required this.sessionId,
    required this.success,
    this.error,
  });
}

/// Response to a `refresh_branch` request with the current git branch.
class BranchUpdateMessage implements ServerMessage {
  final String sessionId;
  final String branch;
  const BranchUpdateMessage({required this.sessionId, required this.branch});
}

class PromptHistoryBackupResultMessage implements ServerMessage {
  final bool success;
  final String? backedUpAt;
  final String? error;
  const PromptHistoryBackupResultMessage({
    required this.success,
    this.backedUpAt,
    this.error,
  });
}

class PromptHistoryRestoreResultMessage implements ServerMessage {
  final bool success;
  final String? data;
  final String? appVersion;
  final int? dbVersion;
  final String? backedUpAt;
  final String? error;
  const PromptHistoryRestoreResultMessage({
    required this.success,
    this.data,
    this.appVersion,
    this.dbVersion,
    this.backedUpAt,
    this.error,
  });
}

class PromptHistoryBackupInfoMessage implements ServerMessage {
  final bool exists;
  final String? appVersion;
  final int? dbVersion;
  final String? backedUpAt;
  final int? sizeBytes;
  const PromptHistoryBackupInfoMessage({
    required this.exists,
    this.appVersion,
    this.dbVersion,
    this.backedUpAt,
    this.sizeBytes,
  });
}

class PromptHistoryServerEntry {
  final String id;
  final String text;
  final String projectPath;
  final String? projectId;
  final String? projectName;
  final int totalUseCount;
  final bool isFavorite;
  final String createdAt;
  final String lastUsedAt;
  final String updatedAt;
  final String? favoriteUpdatedAt;
  final String? deletedAt;
  final String commandKind;
  final Map<String, PromptHistoryClientStat> clientStats;
  final Map<String, PromptHistorySessionStat> sessionStats;

  const PromptHistoryServerEntry({
    required this.id,
    required this.text,
    required this.projectPath,
    this.projectId,
    this.projectName,
    required this.totalUseCount,
    required this.isFavorite,
    required this.createdAt,
    required this.lastUsedAt,
    required this.updatedAt,
    this.favoriteUpdatedAt,
    this.deletedAt,
    required this.commandKind,
    required this.clientStats,
    required this.sessionStats,
  });

  factory PromptHistoryServerEntry.fromJson(Map<String, dynamic> json) {
    return PromptHistoryServerEntry(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      projectPath: json['projectPath'] as String? ?? '',
      projectId: json['projectId'] as String?,
      projectName: json['projectName'] as String?,
      totalUseCount: json['totalUseCount'] as int? ?? 0,
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
      lastUsedAt: json['lastUsedAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      favoriteUpdatedAt: json['favoriteUpdatedAt'] as String?,
      deletedAt: json['deletedAt'] as String?,
      commandKind: json['commandKind'] as String? ?? 'none',
      clientStats:
          (json['clientStats'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(
              key,
              PromptHistoryClientStat.fromJson(value as Map<String, dynamic>),
            ),
          ) ??
          const {},
      sessionStats:
          (json['sessionStats'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(
              key,
              PromptHistorySessionStat.fromJson(value as Map<String, dynamic>),
            ),
          ) ??
          const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'projectPath': projectPath,
    'projectId': ?projectId,
    'projectName': ?projectName,
    'totalUseCount': totalUseCount,
    'isFavorite': isFavorite,
    'createdAt': createdAt,
    'lastUsedAt': lastUsedAt,
    'updatedAt': updatedAt,
    'favoriteUpdatedAt': ?favoriteUpdatedAt,
    'deletedAt': ?deletedAt,
    'commandKind': commandKind,
    'clientStats': clientStats.map(
      (key, value) => MapEntry(key, value.toJson()),
    ),
    'sessionStats': sessionStats.map(
      (key, value) => MapEntry(key, value.toJson()),
    ),
  };
}

class PromptHistoryClientStat {
  final int useCount;
  final String lastUsedAt;
  final String? clientName;

  const PromptHistoryClientStat({
    required this.useCount,
    required this.lastUsedAt,
    this.clientName,
  });

  factory PromptHistoryClientStat.fromJson(Map<String, dynamic> json) {
    return PromptHistoryClientStat(
      useCount: json['useCount'] as int? ?? 0,
      lastUsedAt: json['lastUsedAt'] as String? ?? '',
      clientName: json['clientName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'useCount': useCount,
    'lastUsedAt': lastUsedAt,
    'clientName': ?clientName,
  };
}

class PromptHistorySessionStat {
  final int useCount;
  final String lastUsedAt;

  const PromptHistorySessionStat({
    required this.useCount,
    required this.lastUsedAt,
  });

  factory PromptHistorySessionStat.fromJson(Map<String, dynamic> json) {
    return PromptHistorySessionStat(
      useCount: json['useCount'] as int? ?? 0,
      lastUsedAt: json['lastUsedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'useCount': useCount,
    'lastUsedAt': lastUsedAt,
  };
}

class PromptHistorySyncResultMessage implements ServerMessage {
  final bool success;
  final String? bridgeInstanceId;
  final int? revision;
  final String? syncedAt;
  final bool fullSnapshot;
  final List<PromptHistoryServerEntry> entries;
  final String? error;

  const PromptHistorySyncResultMessage({
    required this.success,
    this.bridgeInstanceId,
    this.revision,
    this.syncedAt,
    this.fullSnapshot = false,
    this.entries = const [],
    this.error,
  });
}

class PromptHistoryMutationResultMessage implements ServerMessage {
  final bool success;
  final String? bridgeInstanceId;
  final int? revision;
  final PromptHistoryServerEntry? entry;
  final String? error;

  const PromptHistoryMutationResultMessage({
    required this.success,
    this.bridgeInstanceId,
    this.revision,
    this.entry,
    this.error,
  });
}

/// A pinned session as the Bridge stores it.
typedef PinnedSessionEntry = ({
  String provider,
  String sessionId,
  String projectPath,
});

/// Pinned sessions and projects shared by every client of the Bridge.
class PinsMessage implements ServerMessage {
  final List<PinnedSessionEntry> sessions;
  final List<String> projects;

  const PinsMessage({required this.sessions, required this.projects});
}

/// Every entry the Bridge shares between its clients.
class SharedStateMessage implements ServerMessage {
  /// Identifies the Bridge's store; changes when its file is lost.
  final String storeId;
  final Map<String, Object?> entries;

  const SharedStateMessage({required this.storeId, required this.entries});
}

/// One shared entry changed; [value] is null when the key is absent.
class SharedStateChangedMessage implements ServerMessage {
  final String key;
  final Object? value;

  /// The `mutationId` of the `set_shared_state` that caused the change.
  final String? mutationId;

  const SharedStateChangedMessage({
    required this.key,
    required this.value,
    this.mutationId,
  });
}

/// The Bridge finished adopting the entries offered by this client.
class SharedStateSeededMessage implements ServerMessage {
  final String storeId;

  const SharedStateSeededMessage({required this.storeId});
}

class PromptHistoryStatusMessage implements ServerMessage {
  final String bridgeInstanceId;
  final int revision;
  final int entryCount;
  final String? updatedAt;

  const PromptHistoryStatusMessage({
    required this.bridgeInstanceId,
    required this.revision,
    required this.entryCount,
    this.updatedAt,
  });
}

class MessageImagesResultMessage implements ServerMessage {
  final String messageUuid;
  final List<ImageRef> images;
  const MessageImagesResultMessage({
    required this.messageUuid,
    required this.images,
  });
}

// ---- Git Operations (Phase 1-3) ----

abstract class GitProjectResultMessage implements ProjectCorrelatedMessage {
  @override
  final String? projectPath;
  @override
  final String? requestId;

  const GitProjectResultMessage({this.projectPath, this.requestId});
}

class GitStageResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitStageResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitUnstageResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitUnstageResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitUnstageHunksResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitUnstageHunksResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitCommitResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? commitHash;
  final String? message;
  final String? error;
  const GitCommitResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.commitHash,
    this.message,
    this.error,
  });
}

class GitPushResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitPushResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitBranchRemoteStatus {
  final int ahead;
  final int behind;
  final bool hasUpstream;

  const GitBranchRemoteStatus({
    required this.ahead,
    required this.behind,
    required this.hasUpstream,
  });

  factory GitBranchRemoteStatus.fromJson(Map<String, dynamic> json) {
    return GitBranchRemoteStatus(
      ahead: json['ahead'] as int? ?? 0,
      behind: json['behind'] as int? ?? 0,
      hasUpstream: json['hasUpstream'] as bool? ?? false,
    );
  }
}

class GitBranchesResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final String current;
  final List<String> branches;
  final List<String> checkedOutBranches;
  final Map<String, GitBranchRemoteStatus> remoteStatusByBranch;
  final String? error;
  const GitBranchesResultMessage({
    super.projectPath,
    super.requestId,
    required this.current,
    required this.branches,
    this.checkedOutBranches = const [],
    this.remoteStatusByBranch = const {},
    this.error,
  });
}

class GitCreateBranchResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitCreateBranchResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitCheckoutBranchResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitCheckoutBranchResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitRevertFileResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitRevertFileResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitRevertHunksResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitRevertHunksResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitFetchResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? error;
  const GitFetchResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.error,
  });
}

class GitPullResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final bool success;
  final String? message;
  final String? error;
  const GitPullResultMessage({
    super.projectPath,
    super.requestId,
    required this.success,
    this.message,
    this.error,
  });
}

class GitStatusResultMessage implements ServerMessage {
  final String? requestId;
  final String? sessionId;
  final String projectPath;
  final bool hasUncommittedChanges;
  final int stagedCount;
  final int unstagedCount;
  final int untrackedCount;
  final bool remoteStatusIncluded;
  final bool hasRemoteChanges;
  final int commitsAhead;
  final int commitsBehind;
  final bool hasUpstream;
  final String? branch;
  final String? remoteError;
  final String? error;
  const GitStatusResultMessage({
    this.requestId,
    this.sessionId,
    required this.projectPath,
    required this.hasUncommittedChanges,
    required this.stagedCount,
    required this.unstagedCount,
    required this.untrackedCount,
    this.remoteStatusIncluded = false,
    this.hasRemoteChanges = false,
    this.commitsAhead = 0,
    this.commitsBehind = 0,
    this.hasUpstream = false,
    this.branch,
    this.remoteError,
    this.error,
  });
}

class GitRemoteStatusResultMessage extends GitProjectResultMessage
    implements ServerMessage {
  final int ahead;
  final int behind;
  final String branch;
  final bool hasUpstream;
  final String? error;
  const GitRemoteStatusResultMessage({
    super.projectPath,
    super.requestId,
    required this.ahead,
    required this.behind,
    required this.branch,
    required this.hasUpstream,
    this.error,
  });
}

class RecordingInfo {
  final String name;
  final String modified;
  final int sizeBytes;
  final String? projectPath;
  final String? projectId;
  final String? workspaceProjectName;
  final String? summary;
  final String? firstPrompt;
  final String? lastPrompt;

  const RecordingInfo({
    required this.name,
    required this.modified,
    required this.sizeBytes,
    this.projectPath,
    this.projectId,
    this.workspaceProjectName,
    this.summary,
    this.firstPrompt,
    this.lastPrompt,
  });

  factory RecordingInfo.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>?;
    return RecordingInfo(
      name: json['name'] as String? ?? '',
      modified: json['modified'] as String? ?? '',
      sizeBytes: json['sizeBytes'] as int? ?? 0,
      projectPath: meta?['projectPath'] as String?,
      projectId: meta?['projectId'] as String?,
      workspaceProjectName: meta?['projectName'] as String?,
      summary: json['summary'] as String?,
      firstPrompt: json['firstPrompt'] as String?,
      lastPrompt: json['lastPrompt'] as String?,
    );
  }

  /// Display text prioritizing summary > firstPrompt > name fallback.
  String get displayText {
    if (summary != null && summary!.isNotEmpty) return summary!;
    if (firstPrompt != null && firstPrompt!.isNotEmpty) return firstPrompt!;
    return name;
  }

  /// Short project name (last path component).
  String? get projectName {
    if (workspaceProjectName?.isNotEmpty == true) {
      return workspaceProjectName;
    }
    if (projectPath == null || projectPath!.isEmpty) return null;
    return pathBasename(projectPath!);
  }

  String get sizeLabel {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  DateTime? get modifiedDate => DateTime.tryParse(modified);
}

class PastMessage {
  final String role;
  final String? uuid;
  final String? timestamp;

  /// Whether this is a meta message (e.g. skill loading prompt).
  final bool isMeta;

  /// Number of images attached to this user message.
  final int imageCount;
  final String? toolUseId;
  final String? toolName;
  final List<ImageRef> images;
  final String? toolResultContent;
  final List<AssistantContent> content;

  /// Set when [role] is `compaction`.
  final ContextCompactionMessage? compaction;

  /// Set when [role] is `recap`.
  final SessionRecapMessage? recap;
  const PastMessage({
    required this.role,
    this.uuid,
    this.timestamp,
    this.isMeta = false,
    this.imageCount = 0,
    this.toolUseId,
    this.toolName,
    this.images = const [],
    this.toolResultContent,
    required this.content,
    this.compaction,
    this.recap,
  });

  factory PastMessage.fromJson(Map<String, dynamic> json) {
    final rawContent = json['content'];
    final List<AssistantContent> contentList;
    if (rawContent is String) {
      // Handle string content (e.g. user message after interrupt)
      contentList = rawContent.isNotEmpty
          ? [TextContent(text: rawContent)]
          : [];
    } else {
      contentList = (rawContent as List? ?? [])
          .map((c) => AssistantContent.fromJson(c as Map<String, dynamic>))
          .toList();
    }
    return PastMessage(
      role: json['role'] as String? ?? '',
      uuid: json['uuid'] as String?,
      timestamp: json['timestamp'] as String?,
      isMeta: json['isMeta'] as bool? ?? false,
      imageCount: json['imageCount'] as int? ?? 0,
      toolUseId: json['toolUseId'] as String?,
      toolName: json['toolName'] as String?,
      images:
          (json['images'] as List?)
              ?.map((i) => ImageRef.fromJson(i as Map<String, dynamic>))
              .toList() ??
          const [],
      toolResultContent: rawContent is String ? rawContent : null,
      content: contentList,
      compaction: json['role'] == 'compaction'
          ? ContextCompactionMessage.fromJson({
              ...?(json['compaction'] as Map<String, dynamic>?),
              'id': json['uuid'],
              'timestamp': json['timestamp'],
            }, fallbackProvider: json['provider'] as String?)
          : null,
      recap: json['role'] == 'recap'
          ? SessionRecapMessage.fromJson({
              ...?(json['recap'] as Map<String, dynamic>?),
              'timestamp': json['timestamp'],
            })
          : null,
    );
  }
}

// ---- Recent session (from sessions-index.json) ----

/// Display mode for session list cards.
enum SessionDisplayMode {
  first('First'),
  last('Last'),
  summary('Summary');

  final String label;
  const SessionDisplayMode(this.label);
}

String pathBasename(String path) {
  if (path.isEmpty) return path;
  final normalized = path.replaceAll('\\', '/');
  final parts = normalized.split('/').where((part) => part.isNotEmpty);
  final last = parts.isEmpty ? '' : parts.last;
  return last.isNotEmpty ? last : path;
}

class SessionWorkspaceInfo {
  final String kind;
  final String? projectId;
  final String? projectName;
  final List<String> rootPaths;

  const SessionWorkspaceInfo({
    required this.kind,
    this.projectId,
    this.projectName,
    this.rootPaths = const [],
  });

  factory SessionWorkspaceInfo.fromJson(Map<String, dynamic> json) =>
      SessionWorkspaceInfo(
        kind: json['kind'] as String? ?? 'unassigned',
        projectId: json['projectId'] as String?,
        projectName: json['projectName'] as String?,
        rootPaths: _stringList(json['rootPaths']),
      );
}

/// Field of a recent session that matched the search query.
enum RecentSessionSearchField {
  name,
  firstPrompt,
  lastPrompt,
  summary,
  project,
  branch,
  content,
}

class RecentSessionSearchMatch {
  final RecentSessionSearchField field;

  /// Text around the first transcript hit (content matches only).
  final String? snippet;

  const RecentSessionSearchMatch({required this.field, this.snippet});

  static RecentSessionSearchMatch? tryParse(Object? json) {
    if (json is! Map) return null;
    final field = RecentSessionSearchField.values
        .where((value) => value.name == json['field'])
        .firstOrNull;
    if (field == null) return null;
    final snippet = json['snippet'];
    return RecentSessionSearchMatch(
      field: field,
      snippet: snippet is String && snippet.isNotEmpty ? snippet : null,
    );
  }
}

class RecentSession {
  final String sessionId;
  final String? provider;
  final String? rawPermissionMode;

  /// User-assigned session name (customTitle for Claude, thread_name for Codex).
  final String? name;
  final String? agentNickname;
  final String? agentRole;
  final String? summary;
  final String firstPrompt;
  final String? lastPrompt;
  final String created;
  final String modified;
  final String gitBranch;
  final String projectPath;
  final String? resumeCwd;
  final bool isSidechain;
  final String? codexApprovalPolicy;
  final String? codexApprovalsReviewer;
  final String? codexPermissionsMode;
  final String? executionMode;
  final bool planMode;
  final String? codexSandboxMode;
  final String? codexModel;
  final String? codexProfile;
  final String? codexModelReasoningEffort;
  final String? codexServiceTier;
  final bool? codexNetworkAccessEnabled;
  final String? codexWebSearchMode;
  final List<String> codexAdditionalWritableRoots;
  final SessionWorkspaceInfo? workspace;

  /// Which field matched the search query (`recent_sessions.searchMatch`).
  /// Only present on search results from Bridges that report it.
  final RecentSessionSearchMatch? searchMatch;

  const RecentSession({
    required this.sessionId,
    this.provider,
    this.rawPermissionMode,
    this.name,
    this.agentNickname,
    this.agentRole,
    this.summary,
    required this.firstPrompt,
    this.lastPrompt,
    required this.created,
    required this.modified,
    required this.gitBranch,
    required this.projectPath,
    this.resumeCwd,
    required this.isSidechain,
    this.codexApprovalPolicy,
    this.codexApprovalsReviewer,
    this.codexPermissionsMode,
    this.executionMode,
    this.planMode = false,
    this.codexSandboxMode,
    this.codexModel,
    this.codexProfile,
    this.codexModelReasoningEffort,
    this.codexServiceTier,
    this.codexNetworkAccessEnabled,
    this.codexWebSearchMode,
    this.codexAdditionalWritableRoots = const [],
    this.workspace,
    this.searchMatch,
  });

  ExecutionMode get resolvedExecutionMode => deriveExecutionMode(
    provider: provider,
    executionMode: executionMode,
    permissionMode: rawPermissionMode,
    approvalPolicy: codexApprovalPolicy,
  );

  bool get resolvedPlanMode => planMode;

  String get permissionMode => legacyPermissionModeFromModes(
    provider == Provider.codex.value ? Provider.codex : Provider.claude,
    executionMode: resolvedExecutionMode,
    planMode: resolvedPlanMode,
  ).value;

  String get effectivePermissionMode => rawPermissionMode?.isNotEmpty == true
      ? rawPermissionMode!
      : permissionMode;

  factory RecentSession.fromJson(Map<String, dynamic> json) {
    final codexSettings = json['codexSettings'] as Map<String, dynamic>?;
    return RecentSession(
      sessionId: json['sessionId'] as String,
      provider: json['provider'] as String?,
      rawPermissionMode: json['permissionMode'] as String?,
      name: json['name'] as String?,
      agentNickname: json['agentNickname'] as String?,
      agentRole: json['agentRole'] as String?,
      summary: json['summary'] as String?,
      firstPrompt: json['firstPrompt'] as String? ?? '',
      lastPrompt: json['lastPrompt'] as String?,
      created: json['created'] as String? ?? '',
      modified: json['modified'] as String? ?? '',
      gitBranch: json['gitBranch'] as String? ?? '',
      projectPath: json['projectPath'] as String? ?? '',
      resumeCwd: json['resumeCwd'] as String?,
      isSidechain: json['isSidechain'] as bool? ?? false,
      codexApprovalPolicy: resolveCodexApprovalPolicy(
        approvalPolicy: codexSettings?['approvalPolicy'] as String?,
        executionMode: json['executionMode'] as String?,
      ),
      codexApprovalsReviewer: codexSettings?['approvalsReviewer'] as String?,
      codexPermissionsMode: _resolveCodexPermissionsMode(codexSettings),
      executionMode:
          json['executionMode'] as String? ??
          deriveExecutionMode(
            provider: json['provider'] as String?,
            permissionMode: json['permissionMode'] as String?,
            approvalPolicy: codexSettings?['approvalPolicy'] as String?,
          ).value,
      planMode: derivePlanMode(
        planMode: json['planMode'] as bool?,
        permissionMode: json['permissionMode'] as String?,
      ),
      codexSandboxMode: codexSettings?['sandboxMode'] as String?,
      codexModel: sanitizeCodexModelName(codexSettings?['model'] as String?),
      codexProfile: codexSettings?['profile'] as String?,
      codexModelReasoningEffort:
          codexSettings?['modelReasoningEffort'] as String?,
      codexServiceTier: codexSettings?['serviceTier'] as String?,
      codexNetworkAccessEnabled:
          codexSettings?['networkAccessEnabled'] as bool?,
      codexWebSearchMode: codexSettings?['webSearchMode'] as String?,
      codexAdditionalWritableRoots: _stringList(
        codexSettings?['additionalWritableRoots'],
      ),
      workspace: switch (json['workspace']) {
        final Map workspace => SessionWorkspaceInfo.fromJson(
          Map<String, dynamic>.from(workspace),
        ),
        _ => null,
      },
      searchMatch: RecentSessionSearchMatch.tryParse(json['searchMatch']),
    );
  }

  /// Extract project name from path (last segment)
  String get projectName {
    return workspace?.projectName ?? pathBasename(projectPath);
  }

  String get workspaceKind => workspace?.kind ?? 'unassigned';

  String get workspaceGroupKey => switch (workspaceKind) {
    'project' when workspace?.projectId != null =>
      'project:${workspace!.projectId}',
    _ => projectPath,
  };

  List<String> get workspaceRootPaths => workspace?.rootPaths.isNotEmpty == true
      ? workspace!.rootPaths
      : [projectPath];

  /// Display text: summary if available, otherwise firstPrompt
  String get displayText {
    if (summary != null && summary!.isNotEmpty) return summary!;
    if (firstPrompt.isNotEmpty) return firstPrompt;
    return '(no description)';
  }

  /// Create a copy with an updated name. Use [clearName] to set name to null.
  RecentSession copyWithName({String? name, bool clearName = false}) {
    return RecentSession(
      sessionId: sessionId,
      provider: provider,
      rawPermissionMode: rawPermissionMode,
      name: clearName ? null : (name ?? this.name),
      agentNickname: agentNickname,
      agentRole: agentRole,
      summary: summary,
      firstPrompt: firstPrompt,
      lastPrompt: lastPrompt,
      created: created,
      modified: modified,
      gitBranch: gitBranch,
      projectPath: projectPath,
      resumeCwd: resumeCwd,
      isSidechain: isSidechain,
      codexApprovalPolicy: codexApprovalPolicy,
      codexApprovalsReviewer: codexApprovalsReviewer,
      executionMode: executionMode,
      planMode: planMode,
      codexSandboxMode: codexSandboxMode,
      codexModel: codexModel,
      codexProfile: codexProfile,
      codexModelReasoningEffort: codexModelReasoningEffort,
      codexServiceTier: codexServiceTier,
      codexNetworkAccessEnabled: codexNetworkAccessEnabled,
      codexWebSearchMode: codexWebSearchMode,
      codexAdditionalWritableRoots: codexAdditionalWritableRoots,
      workspace: workspace,
      searchMatch: searchMatch,
    );
  }

  RecentSession copyWithCodexApprovalDefaults({
    required String approvalPolicy,
    required String approvalsReviewer,
    String? codexPermissionsMode,
  }) {
    return RecentSession(
      sessionId: sessionId,
      provider: provider,
      rawPermissionMode: rawPermissionMode,
      name: name,
      agentNickname: agentNickname,
      agentRole: agentRole,
      summary: summary,
      firstPrompt: firstPrompt,
      lastPrompt: lastPrompt,
      created: created,
      modified: modified,
      gitBranch: gitBranch,
      projectPath: projectPath,
      resumeCwd: resumeCwd,
      isSidechain: isSidechain,
      codexApprovalPolicy: approvalPolicy,
      codexApprovalsReviewer: approvalsReviewer,
      codexPermissionsMode: codexPermissionsMode ?? this.codexPermissionsMode,
      executionMode: executionMode,
      planMode: planMode,
      codexSandboxMode: codexSandboxMode,
      codexModel: codexModel,
      codexProfile: codexProfile,
      codexModelReasoningEffort: codexModelReasoningEffort,
      codexServiceTier: codexServiceTier,
      codexNetworkAccessEnabled: codexNetworkAccessEnabled,
      codexWebSearchMode: codexWebSearchMode,
      codexAdditionalWritableRoots: codexAdditionalWritableRoots,
      workspace: workspace,
      searchMatch: searchMatch,
    );
  }
}

// ---- Session info (for multi-session) ----

/// A message from another agent session that waits to be delivered
/// (docs/session-messaging.md).
class SessionInboxItem {
  final String id;

  /// `message`, `notice`, `reply` or `failure`.
  final String kind;
  final String senderName;
  final String senderProvider;
  final String senderSessionId;
  final String preview;

  const SessionInboxItem({
    required this.id,
    required this.kind,
    required this.senderName,
    required this.senderProvider,
    required this.senderSessionId,
    required this.preview,
  });

  static SessionInboxItem? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    final from = json['from'];
    final id = json['id'];
    if (id is! String || from is! Map) return null;
    return SessionInboxItem(
      id: id,
      kind: json['kind'] as String? ?? 'message',
      senderName: from['name'] as String? ?? '',
      senderProvider: from['provider'] as String? ?? '',
      senderSessionId: from['sessionId'] as String? ?? '',
      preview: json['preview'] as String? ?? '',
    );
  }
}

/// The waiting messages of one session.
class SessionInbox {
  final List<SessionInboxItem> items;

  /// Delivery stopped at the limit of turns other sessions may start; it
  /// goes on once the user writes in the session.
  final bool heldByLimit;

  const SessionInbox({required this.items, this.heldByLimit = false});

  /// Null for no inbox, or one without messages.
  static SessionInbox? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    final raw = json['items'];
    final items = [
      if (raw is List)
        for (final item in raw) ?SessionInboxItem.fromJsonOrNull(item),
    ];
    if (items.isEmpty) return null;
    return SessionInbox(items: items, heldByLimit: json['heldByLimit'] == true);
  }
}

class SessionInfo {
  final String id;
  final String? provider;
  final String projectPath;
  final String? claudeSessionId;

  /// User-assigned session name.
  final String? name;
  final String? agentNickname;
  final String? agentRole;
  final String status;
  final String createdAt;
  final String lastActivityAt;
  final String gitBranch;
  final String lastMessage;
  final String? worktreePath;
  final String? worktreeBranch;
  final String? permissionMode;
  final String? executionMode;
  final bool planMode;
  final String? model;

  /// Claude effort / fast mode selected for this session (claudeSettings).
  final String? claudeEffort;
  final bool claudeFastMode;
  final bool claudeUltracode;
  final String? codexApprovalPolicy;
  final String? codexApprovalsReviewer;
  final String? codexPermissionsMode;
  final String? codexSandboxMode;
  final bool? sandboxEnabled;
  final String? codexModel;
  final String? codexProfile;
  final String? codexModelReasoningEffort;
  final String? codexServiceTier;
  final bool? codexNetworkAccessEnabled;
  final String? codexWebSearchMode;
  final List<String> codexAdditionalWritableRoots;

  /// Model and permission modes of an Antigravity session.
  final AntigravitySettings? antigravitySettings;

  /// Oldest unresolved user prompt, including permissions and questions.
  final PermissionRequestMessage? pendingPermission;
  final QueuedInputItem? queuedInput;

  /// Messages from other sessions that wait to be delivered to this one.
  final SessionInbox? sessionInbox;

  /// Live background tasks. The turn may be idle while these run.
  final int backgroundTaskCount;

  /// Agents among [backgroundTaskCount].
  final int backgroundAgentCount;
  final SessionWorkspaceInfo? workspace;

  const SessionInfo({
    required this.id,
    this.provider,
    required this.projectPath,
    this.claudeSessionId,
    this.name,
    this.agentNickname,
    this.agentRole,
    required this.status,
    required this.createdAt,
    required this.lastActivityAt,
    this.gitBranch = '',
    this.lastMessage = '',
    this.worktreePath,
    this.worktreeBranch,
    this.permissionMode,
    this.executionMode,
    this.planMode = false,
    this.model,
    this.claudeEffort,
    this.claudeFastMode = false,
    this.claudeUltracode = false,
    this.codexApprovalPolicy,
    this.codexApprovalsReviewer,
    this.codexPermissionsMode,
    this.codexSandboxMode,
    this.sandboxEnabled,
    this.codexModel,
    this.codexProfile,
    this.codexModelReasoningEffort,
    this.codexServiceTier,
    this.codexNetworkAccessEnabled,
    this.codexWebSearchMode,
    this.codexAdditionalWritableRoots = const [],
    this.antigravitySettings,
    this.pendingPermission,
    this.queuedInput,
    this.sessionInbox,
    this.backgroundTaskCount = 0,
    this.backgroundAgentCount = 0,
    this.workspace,
  });

  String get projectName => workspace?.projectName ?? pathBasename(projectPath);

  String get workspaceKind => workspace?.kind ?? 'unassigned';

  String get workspaceGroupKey => switch (workspaceKind) {
    'project' when workspace?.projectId != null =>
      'project:${workspace!.projectId}',
    _ => projectPath,
  };

  List<String> get workspaceRootPaths => workspace?.rootPaths.isNotEmpty == true
      ? workspace!.rootPaths
      : [projectPath];

  ExecutionMode get resolvedExecutionMode => deriveExecutionMode(
    provider: provider,
    executionMode: executionMode,
    permissionMode: permissionMode,
    approvalPolicy: codexApprovalPolicy,
  );

  bool get resolvedPlanMode =>
      planMode || permissionMode == PermissionMode.plan.value;

  String get effectivePermissionMode =>
      permissionMode ??
      legacyPermissionModeFromModes(
        provider == Provider.codex.value ? Provider.codex : Provider.claude,
        executionMode: resolvedExecutionMode,
        planMode: resolvedPlanMode,
      ).value;

  SessionInfo copyWith({
    String? status,
    String? name,
    bool clearName = false,
    String? lastMessage,
    String? permissionMode,
    String? executionMode,
    bool? planMode,
    String? model,
    String? claudeEffort,
    bool? claudeFastMode,
    bool? claudeUltracode,
    String? codexApprovalPolicy,
    String? codexApprovalsReviewer,
    String? codexPermissionsMode,
    String? codexSandboxMode,
    String? codexModel,
    String? codexProfile,
    String? codexModelReasoningEffort,
    String? codexServiceTier,
    bool? codexNetworkAccessEnabled,
    String? codexWebSearchMode,
    List<String>? codexAdditionalWritableRoots,
    AntigravitySettings? antigravitySettings,
    PermissionRequestMessage? pendingPermission,
    bool clearPermission = false,
    QueuedInputItem? queuedInput,
    bool clearQueuedInput = false,
    int? backgroundTaskCount,
    int? backgroundAgentCount,
  }) {
    return SessionInfo(
      id: id,
      provider: provider,
      projectPath: projectPath,
      claudeSessionId: claudeSessionId,
      name: clearName ? null : (name ?? this.name),
      agentNickname: agentNickname,
      agentRole: agentRole,
      status: status ?? this.status,
      createdAt: createdAt,
      lastActivityAt: lastActivityAt,
      gitBranch: gitBranch,
      lastMessage: lastMessage ?? this.lastMessage,
      worktreePath: worktreePath,
      worktreeBranch: worktreeBranch,
      permissionMode: permissionMode ?? this.permissionMode,
      executionMode: executionMode ?? this.executionMode,
      planMode: planMode ?? this.planMode,
      model: model ?? this.model,
      claudeEffort: claudeEffort ?? this.claudeEffort,
      claudeFastMode: claudeFastMode ?? this.claudeFastMode,
      claudeUltracode: claudeUltracode ?? this.claudeUltracode,
      codexApprovalPolicy: codexApprovalPolicy ?? this.codexApprovalPolicy,
      codexApprovalsReviewer:
          codexApprovalsReviewer ?? this.codexApprovalsReviewer,
      codexPermissionsMode: codexPermissionsMode ?? this.codexPermissionsMode,
      codexSandboxMode: codexSandboxMode ?? this.codexSandboxMode,
      sandboxEnabled: sandboxEnabled,
      codexModel: codexModel ?? this.codexModel,
      codexProfile: codexProfile ?? this.codexProfile,
      codexModelReasoningEffort:
          codexModelReasoningEffort ?? this.codexModelReasoningEffort,
      codexServiceTier: codexServiceTier ?? this.codexServiceTier,
      codexNetworkAccessEnabled:
          codexNetworkAccessEnabled ?? this.codexNetworkAccessEnabled,
      codexWebSearchMode: codexWebSearchMode ?? this.codexWebSearchMode,
      codexAdditionalWritableRoots:
          codexAdditionalWritableRoots ?? this.codexAdditionalWritableRoots,
      antigravitySettings: antigravitySettings ?? this.antigravitySettings,
      pendingPermission: clearPermission
          ? null
          : (pendingPermission ?? this.pendingPermission),
      queuedInput: clearQueuedInput ? null : (queuedInput ?? this.queuedInput),
      sessionInbox: sessionInbox,
      backgroundTaskCount: backgroundTaskCount ?? this.backgroundTaskCount,
      backgroundAgentCount: backgroundAgentCount ?? this.backgroundAgentCount,
      workspace: workspace,
    );
  }

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    final codexSettings = json['codexSettings'] as Map<String, dynamic>?;
    final claudeSettings = json['claudeSettings'] as Map<String, dynamic>?;
    final permJson = json['pendingPermission'] as Map<String, dynamic>?;
    final queueJson = json['queuedInput'] as Map<String, dynamic>?;
    return SessionInfo(
      id: json['id'] as String,
      provider: json['provider'] as String?,
      projectPath: json['projectPath'] as String,
      claudeSessionId: json['claudeSessionId'] as String?,
      name: json['name'] as String?,
      agentNickname: json['agentNickname'] as String?,
      agentRole: json['agentRole'] as String?,
      status: json['status'] as String? ?? 'idle',
      createdAt: json['createdAt'] as String? ?? '',
      lastActivityAt: json['lastActivityAt'] as String? ?? '',
      gitBranch: json['gitBranch'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      worktreePath: json['worktreePath'] as String?,
      worktreeBranch: json['worktreeBranch'] as String?,
      permissionMode: json['permissionMode'] as String?,
      executionMode:
          json['executionMode'] as String? ??
          deriveExecutionMode(
            provider: json['provider'] as String?,
            permissionMode: json['permissionMode'] as String?,
            approvalPolicy: codexSettings?['approvalPolicy'] as String?,
          ).value,
      planMode: derivePlanMode(
        planMode: json['planMode'] as bool?,
        permissionMode: json['permissionMode'] as String?,
      ),
      model: json['model'] as String?,
      claudeEffort: claudeSettings?['effort'] as String?,
      claudeFastMode: claudeSettings?['fastMode'] == true,
      claudeUltracode: claudeSettings?['ultracode'] == true,
      codexApprovalPolicy: resolveCodexApprovalPolicy(
        approvalPolicy: codexSettings?['approvalPolicy'] as String?,
        executionMode: json['executionMode'] as String?,
      ),
      codexApprovalsReviewer: codexSettings?['approvalsReviewer'] as String?,
      codexPermissionsMode: _resolveCodexPermissionsMode(codexSettings),
      codexSandboxMode: codexSettings?['sandboxMode'] as String?,
      sandboxEnabled: json['sandboxEnabled'] as bool?,
      codexModel: sanitizeCodexModelName(codexSettings?['model'] as String?),
      codexProfile: codexSettings?['profile'] as String?,
      codexModelReasoningEffort:
          codexSettings?['modelReasoningEffort'] as String?,
      codexServiceTier: codexSettings?['serviceTier'] as String?,
      codexNetworkAccessEnabled:
          codexSettings?['networkAccessEnabled'] as bool?,
      codexWebSearchMode: codexSettings?['webSearchMode'] as String?,
      codexAdditionalWritableRoots: _stringList(
        codexSettings?['additionalWritableRoots'],
      ),
      antigravitySettings: AntigravitySettings.fromJsonOrNull(
        json['antigravitySettings'],
      ),
      pendingPermission: permJson != null
          ? PermissionRequestMessage(
              toolUseId: permJson['toolUseId'] as String,
              toolName: permJson['toolName'] as String,
              input: Map<String, dynamic>.from(permJson['input'] as Map),
            )
          : null,
      queuedInput: queueJson != null
          ? QueuedInputItem.fromJson(queueJson)
          : null,
      sessionInbox: SessionInbox.fromJsonOrNull(json['sessionInbox']),
      backgroundTaskCount: json['backgroundTaskCount'] as int? ?? 0,
      backgroundAgentCount: json['backgroundAgentCount'] as int? ?? 0,
      workspace: switch (json['workspace']) {
        final Map workspace => SessionWorkspaceInfo.fromJson(
          Map<String, dynamic>.from(workspace),
        ),
        _ => null,
      },
    );
  }
}

// ---- Client messages ----

class ClientMessage {
  final Map<String, dynamic> _json;
  final String? originBridgeInstanceId;
  ClientMessage._(this._json, {this.originBridgeInstanceId});
  factory ClientMessage.raw(
    Map<String, dynamic> json, {
    String? originBridgeInstanceId,
  }) => ClientMessage._(
    Map<String, dynamic>.from(json),
    originBridgeInstanceId: originBridgeInstanceId,
  );

  ClientMessage withOriginBridgeInstanceId(String? bridgeInstanceId) =>
      ClientMessage._(
        Map<String, dynamic>.from(_json),
        originBridgeInstanceId: bridgeInstanceId,
      );

  String get type => _json['type'] as String;

  factory ClientMessage.clientCapabilities({
    int? deliveryRevision,
    bool performanceMode = false,
    Map<String, bool> sessionPerformanceModes = const {},
    Map<String, bool>? performanceFilter,
    Map<String, Map<String, bool>>? sessionPerformanceFilters,
    String? appVersion,
    int protocolVersion = appProtocolMaxVersion,
    int minimumProtocolVersion = appProtocolMinVersion,
    List<String> supportedServerMessages = const [
      'agent_activity',
      'background_tasks',
      'context_compaction',
      'conversation_queue',
      'goal_state',
      'codex_recovery_state',
      'guardian_approval',
      'history_delta',
      'pins',
      'history_snapshot',
      'git_status_result',
      'prompt_history_status',
      'projects',
      'push_registration_result',
      'session_context',
      'session_activity',
      'session_recap',
      'shared_state',
      'shared_state_changed',
      'shared_state_seeded',
    ],
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'client_capabilities',
      'deliveryRevision': ?deliveryRevision,
      'performanceMode': performanceMode,
      'sessionPerformanceModes': sessionPerformanceModes,
      'performanceFilter': ?performanceFilter,
      'sessionPerformanceFilters': ?sessionPerformanceFilters,
      'protocolVersion': protocolVersion,
      'minimumProtocolVersion': minimumProtocolVersion,
      'appVersion': ?appVersion,
      if (supportedServerMessages.isNotEmpty)
        'supportedServerMessages': supportedServerMessages,
    });
  }

  factory ClientMessage.start(
    String projectPath, {
    String? initialPrompt,
    String? sessionId,
    bool? continueMode,
    String? permissionMode,
    String? executionMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
    bool? planMode,
    String? effort,
    bool? claudeFastMode,
    bool? claudeUltracode,
    int? maxTurns,
    double? maxBudgetUsd,
    String? fallbackModel,
    bool? forkSession,
    bool? persistSession,
    String? profile,
    bool? useWorktree,
    String? worktreeBranch,
    String? existingWorktreePath,
    String? provider,
    String? model,
    String? sandboxMode,
    String? modelReasoningEffort,
    String? serviceTier,
    bool? networkAccessEnabled,
    String? webSearchMode,
    List<String>? additionalWritableRoots,
    String? projectId,
    String? projectName,
    String? workspaceKind,
    bool? autoRename,
    String? requestId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'start',
      'initialPrompt': ?initialPrompt,
      'projectPath': projectPath,
      'sessionId': ?sessionId,
      if (continueMode == true) 'continue': true,
      'permissionMode': ?permissionMode,
      'executionMode': ?executionMode,
      'approvalPolicy': ?approvalPolicy,
      'approvalsReviewer': ?approvalsReviewer,
      'codexPermissionsMode': ?codexPermissionsMode,
      'planMode': ?planMode,
      'effort': ?effort,
      'claudeFastMode': ?claudeFastMode,
      'claudeUltracode': ?claudeUltracode,
      'maxTurns': ?maxTurns,
      'maxBudgetUsd': ?maxBudgetUsd,
      'fallbackModel': ?fallbackModel,
      'forkSession': ?forkSession,
      'persistSession': ?persistSession,
      'profile': ?profile,
      if (useWorktree == true) 'useWorktree': true,
      if (worktreeBranch != null && worktreeBranch.isNotEmpty)
        'worktreeBranch': worktreeBranch,
      'existingWorktreePath': ?existingWorktreePath,
      'provider': ?provider,
      'model': ?model,
      'sandboxMode': ?sandboxMode,
      'modelReasoningEffort': ?modelReasoningEffort,
      'serviceTier': ?serviceTier,
      'networkAccessEnabled': ?networkAccessEnabled,
      'webSearchMode': ?webSearchMode,
      if (additionalWritableRoots != null && additionalWritableRoots.isNotEmpty)
        'additionalWritableRoots': additionalWritableRoots,
      'projectId': ?projectId,
      'projectName': ?projectName,
      'workspaceKind': ?workspaceKind,
      'autoRename': ?autoRename,
      'requestId': ?requestId,
    });
  }

  factory ClientMessage.input(
    String text, {
    String? sessionId,
    String? clientMessageId,
    int? baseSeq,
    List<Map<String, String>>? images,
    Map<String, String>? skill,
    List<Map<String, String>>? skills,
    List<Map<String, String>>? mentions,
    InputDelivery? delivery,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'input',
      'text': text,
      'sessionId': ?sessionId,
      'clientMessageId': ?clientMessageId,
      'baseSeq': ?baseSeq,
      if (images != null && images.isNotEmpty) 'images': images,
      'skill': ?skill,
      if (skills != null && skills.isNotEmpty) 'skills': skills,
      if (mentions != null && mentions.isNotEmpty) 'mentions': mentions,
      'delivery': ?delivery?.value,
    });
  }

  factory ClientMessage.updateQueuedInput({
    required String sessionId,
    required String itemId,
    required String text,
    List<Map<String, String>>? skills,
    List<Map<String, String>>? mentions,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'update_queued_input',
      'sessionId': sessionId,
      'itemId': itemId,
      'text': text,
      if (skills != null && skills.isNotEmpty) 'skills': skills,
      if (mentions != null && mentions.isNotEmpty) 'mentions': mentions,
    });
  }

  factory ClientMessage.steerQueuedInput({
    required String sessionId,
    required String itemId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'steer_queued_input',
      'sessionId': sessionId,
      'itemId': itemId,
    });
  }

  /// Drop the messages from other sessions that wait for [sessionId]: one
  /// ([itemId]) or all of them.
  factory ClientMessage.discardSessionMessages({
    required String sessionId,
    String? itemId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'discard_session_messages',
      'sessionId': sessionId,
      'itemId': ?itemId,
    });
  }

  factory ClientMessage.cancelQueuedInput({
    required String sessionId,
    required String itemId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'cancel_queued_input',
      'sessionId': sessionId,
      'itemId': itemId,
    });
  }

  factory ClientMessage.pushRegister({
    required String token,
    required String platform,
    required String requestId,
    String? locale,
    bool? privacyMode,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'push_register',
    'token': token,
    'platform': platform,
    'requestId': requestId,
    'locale': ?locale,
    'privacyMode': ?privacyMode,
  });

  factory ClientMessage.pushUnregister(String token) => ClientMessage._(
    <String, dynamic>{'type': 'push_unregister', 'token': token},
  );

  factory ClientMessage.setPermissionMode(String mode, {String? sessionId}) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_permission_mode',
      'mode': mode,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.setSessionMode({
    required String legacyMode,
    String? executionMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
    bool? planMode,
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_permission_mode',
      'mode': legacyMode,
      'executionMode': ?executionMode,
      'approvalPolicy': ?approvalPolicy,
      'approvalsReviewer': ?approvalsReviewer,
      'codexPermissionsMode': ?codexPermissionsMode,
      'planMode': ?planMode,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.setCodexModel(
    String model, {
    String? modelReasoningEffort,
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_codex_model',
      'model': model,
      'modelReasoningEffort': ?modelReasoningEffort,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.setClaudeSettings({
    required String sessionId,
    String? model,
    ClaudeEffort? effort,
    bool? fastMode,
    bool? ultracode,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_claude_settings',
      'sessionId': sessionId,
      'model': ?model,
      'effort': ?effort?.value,
      'fastMode': ?fastMode,
      'ultracode': ?ultracode,
    });
  }

  factory ClientMessage.setCodexSpeed(String serviceTier, {String? sessionId}) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_codex_speed',
      'serviceTier': serviceTier,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.setCodexRecovery(String sessionId, bool enabled) =>
      ClientMessage._({
        'type': 'set_codex_recovery',
        'sessionId': sessionId,
        'enabled': enabled,
      });
  factory ClientMessage.cancelCodexRecovery(String sessionId) =>
      ClientMessage._({
        'type': 'cancel_codex_recovery',
        'sessionId': sessionId,
      });

  factory ClientMessage.getGoal(String sessionId, {bool background = false}) =>
      ClientMessage._({
        'type': 'get_goal',
        'sessionId': sessionId,
        if (background) 'background': true,
      });

  factory ClientMessage.setGoal({
    required String sessionId,
    String? objective,
    CodexThreadGoalStatus? status,
  }) => ClientMessage._({
    'type': 'set_goal',
    'sessionId': sessionId,
    'objective': ?objective,
    if (status != null) 'status': status.value,
  });

  factory ClientMessage.clearGoal(String sessionId) =>
      ClientMessage._({'type': 'clear_goal', 'sessionId': sessionId});

  factory ClientMessage.setSandboxMode(
    String sandboxMode, {
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_sandbox_mode',
      'sandboxMode': sandboxMode,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.approve(
    String id, {
    bool clearContext = false,
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'approve',
      'id': id,
      if (clearContext) 'clearContext': true,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.approveAlways(String id, {String? sessionId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'approve_always',
        'id': id,
        'sessionId': ?sessionId,
      });

  factory ClientMessage.reject(
    String id, {
    String? message,
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'reject',
      'id': id,
      'message': ?message,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.answer(
    String toolUseId,
    String result, {
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'answer',
      'toolUseId': toolUseId,
      'result': result,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.installToolSuggestion(
    String toolUseId, {
    String? sessionId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'install_tool_suggestion',
      'toolUseId': toolUseId,
      'sessionId': ?sessionId,
    });
  }

  factory ClientMessage.getHistory(String sessionId) =>
      ClientMessage._({'type': 'get_history', 'sessionId': sessionId});

  /// Requires `context_compaction_v1`; older Bridges answer
  /// `unsupported_message`.
  factory ClientMessage.getSessionTranscript({
    required String sessionId,
    required String requestId,
    int? beforeIndex,
    bool untilLatestCompaction = false,
    int? limit,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'get_session_transcript',
    'sessionId': sessionId,
    'requestId': requestId,
    'beforeIndex': ?beforeIndex,
    if (untilLatestCompaction) 'untilLatestCompaction': true,
    'limit': ?limit,
  });

  factory ClientMessage.getHistoryDelta(
    String sessionId, {
    required int sinceSeq,
  }) => ClientMessage._({
    'type': 'get_history_delta',
    'sessionId': sessionId,
    'sinceSeq': sinceSeq,
  });

  factory ClientMessage.getSessionContext(String sessionId) =>
      ClientMessage._({'type': 'get_session_context', 'sessionId': sessionId});

  factory ClientMessage.resolveSessionLink({
    required String requestId,
    required String sessionId,
    String? provider,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'resolve_session_link',
    'requestId': requestId,
    'sessionId': sessionId,
    'provider': ?provider,
  });

  factory ClientMessage.refreshBranch(String sessionId) =>
      ClientMessage._({'type': 'refresh_branch', 'sessionId': sessionId});

  factory ClientMessage.getDebugBundle(
    String sessionId, {
    int? traceLimit,
    bool? includeDiff,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'get_debug_bundle',
    'sessionId': sessionId,
    'traceLimit': ?traceLimit,
    'includeDiff': ?includeDiff,
  });

  factory ClientMessage.listSessions() =>
      ClientMessage._({'type': 'list_sessions'});

  factory ClientMessage.stopSession(String sessionId) =>
      ClientMessage._({'type': 'stop_session', 'sessionId': sessionId});

  /// Rename a session. For running sessions, sessionId is the bridge session id.
  /// For recent sessions, include provider, providerSessionId, and projectPath.
  factory ClientMessage.renameSession({
    required String sessionId,
    String? name,
    String? provider,
    String? providerSessionId,
    String? projectPath,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'rename_session',
      'sessionId': sessionId,
      'name': ?name,
      'provider': ?provider,
      'providerSessionId': ?providerSessionId,
      'projectPath': ?projectPath,
    });
  }

  factory ClientMessage.listRecentSessions({
    int? limit,
    int? offset,
    String? projectPath,
    String? projectId,
    String? workspaceKind,
    String? requestScope,
    String? requestId,
    String? provider,
    bool? namedOnly,
    String? searchQuery,
    List<RecentSessionRef>? pinnedSessions,
    List<RecentProjectFilter>? projectFilters,
    String? modifiedAfter,
    String? modifiedBefore,
    String? dateField,
    bool? pinnedOnly,
    List<RecentProjectFilter>? pinnedProjects,
    bool? searchContent,
    bool includeAntigravity = false,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'list_recent_sessions',
      'limit': ?limit,
      'offset': ?offset,
      'projectPath': ?projectPath,
      'projectId': ?projectId,
      'workspaceKind': ?workspaceKind,
      'requestScope': ?requestScope,
      'requestId': ?requestId,
      'provider': ?provider,
      'namedOnly': ?namedOnly,
      'searchQuery': ?searchQuery,
      if (pinnedSessions != null && pinnedSessions.isNotEmpty)
        'pinnedSessions': [
          for (final pin in pinnedSessions)
            {'provider': pin.provider, 'sessionId': pin.sessionId},
        ],
      if (projectFilters != null && projectFilters.isNotEmpty)
        'projectFilters': [for (final f in projectFilters) f.toJson()],
      'modifiedAfter': ?modifiedAfter,
      'modifiedBefore': ?modifiedBefore,
      'dateField': ?dateField,
      'pinnedOnly': ?pinnedOnly,
      if (pinnedProjects != null && pinnedProjects.isNotEmpty)
        'pinnedProjects': [for (final f in pinnedProjects) f.toJson()],
      'searchContent': ?searchContent,
      // Antigravity rows join the unfiltered listing only on request.
      if (includeAntigravity && provider == null) 'includeAntigravity': true,
    });
  }

  /// Switch the model of a running Antigravity session.
  factory ClientMessage.setAntigravityModel(
    String model, {
    required String sessionId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'set_antigravity_model',
    'sessionId': sessionId,
    'model': model,
  });

  /// Switch the model family and/or thinking level of a running Antigravity
  /// session. Needs a Bridge with `antigravity_v2`.
  factory ClientMessage.setAntigravitySettings({
    required String sessionId,
    String? model,
    String? thoughtLevel,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'set_antigravity_settings',
    'sessionId': sessionId,
    'model': ?model,
    'thoughtLevel': ?thoughtLevel,
  });

  /// Ask what a new Antigravity session offers (models, thinking levels,
  /// modes, plan, CLI version). Needs a Bridge with `antigravity_v2`.
  factory ClientMessage.getAntigravityCatalog({String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'get_antigravity_catalog',
        'requestId': ?requestId,
      });

  factory ClientMessage.resumeSession(
    String sessionId,
    String projectPath, {
    String? permissionMode,
    String? executionMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
    bool? planMode,
    String? effort,
    bool? claudeFastMode,
    bool? claudeUltracode,
    int? maxTurns,
    double? maxBudgetUsd,
    String? fallbackModel,
    bool? forkSession,
    bool? persistSession,
    String? profile,
    String? provider,
    String? sandboxMode,
    String? model,
    String? modelReasoningEffort,
    String? serviceTier,
    bool? networkAccessEnabled,
    String? webSearchMode,
    List<String>? additionalWritableRoots,
    String? projectId,
    String? projectName,
    String? workspaceKind,
    String? resumeRequestId,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'resume_session',
      'sessionId': sessionId,
      'projectPath': projectPath,
      'permissionMode': ?permissionMode,
      'executionMode': ?executionMode,
      'approvalPolicy': ?approvalPolicy,
      'approvalsReviewer': ?approvalsReviewer,
      'codexPermissionsMode': ?codexPermissionsMode,
      'planMode': ?planMode,
      'effort': ?effort,
      'claudeFastMode': ?claudeFastMode,
      'claudeUltracode': ?claudeUltracode,
      'maxTurns': ?maxTurns,
      'maxBudgetUsd': ?maxBudgetUsd,
      'fallbackModel': ?fallbackModel,
      'forkSession': ?forkSession,
      'persistSession': ?persistSession,
      'profile': ?profile,
      'provider': ?provider,
      'sandboxMode': ?sandboxMode,
      'model': ?model,
      'modelReasoningEffort': ?modelReasoningEffort,
      'serviceTier': ?serviceTier,
      'networkAccessEnabled': ?networkAccessEnabled,
      'webSearchMode': ?webSearchMode,
      'resumeRequestId': ?resumeRequestId,
      if (additionalWritableRoots != null && additionalWritableRoots.isNotEmpty)
        'additionalWritableRoots': additionalWritableRoots,
      'projectId': ?projectId,
      'projectName': ?projectName,
      'workspaceKind': ?workspaceKind,
    });
  }

  factory ClientMessage.listGallery({
    String? projectPath,
    String? sessionId,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'list_gallery',
    // Keep the legacy alias so project filtering still reaches older Bridges.
    'project': ?projectPath,
    'projectPath': ?projectPath,
    'sessionId': ?sessionId,
    'requestId': ?requestId,
  });

  factory ClientMessage.readFile(
    String projectPath,
    String filePath, {
    int? maxLines,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'read_file',
    'projectPath': projectPath,
    'filePath': filePath,
    'maxLines': ?maxLines,
    'requestId': ?requestId,
  });

  factory ClientMessage.revealFileLocal({
    required String projectPath,
    required String filePath,
    required String requestId,
    required int proofPort,
    required String proofToken,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'reveal_file_local',
    'projectPath': projectPath,
    'filePath': filePath,
    'requestId': requestId,
    'proofPort': proofPort,
    'proofToken': proofToken,
  });

  factory ClientMessage.revealFile({
    required String projectPath,
    required String filePath,
    required String requestId,
    required String proofPath,
    required String proofToken,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'reveal_file',
    'projectPath': projectPath,
    'filePath': filePath,
    'requestId': requestId,
    'proofPath': proofPath,
    'proofToken': proofToken,
  });

  factory ClientMessage.prepareFileDownload({
    required String projectPath,
    required String filePath,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'prepare_file_download',
    'projectPath': projectPath,
    'filePath': filePath,
    'requestId': requestId,
  });

  factory ClientMessage.prepareFileUpload({
    required String projectPath,
    required String directoryPath,
    required String fileName,
    required int sizeBytes,
    required String conflictPolicy,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'prepare_file_upload',
    'projectPath': projectPath,
    'directoryPath': directoryPath,
    'fileName': fileName,
    'sizeBytes': sizeBytes,
    'conflictPolicy': conflictPolicy,
    'requestId': requestId,
  });

  factory ClientMessage.finalizeFileUpload({
    required String uploadToken,
    required String sha256,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'finalize_file_upload',
    'uploadToken': uploadToken,
    'sha256': sha256,
    'requestId': requestId,
  });

  factory ClientMessage.cancelFileUpload(String uploadToken) => ClientMessage._(
    {'type': 'cancel_file_upload', 'uploadToken': uploadToken},
  );

  factory ClientMessage.readModelFile(
    String projectPath,
    String filePath, {
    String? requestId,
  }) => ClientMessage._({
    'type': 'read_model_file',
    'projectPath': projectPath,
    'filePath': filePath,
    'requestId': ?requestId,
  });

  factory ClientMessage.readMediaFile(
    String projectPath,
    String filePath, {
    String? requestId,
  }) => ClientMessage._({
    'type': 'read_media_file',
    'projectPath': projectPath,
    'filePath': filePath,
    'requestId': ?requestId,
  });

  factory ClientMessage.listFiles(String projectPath, {String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'list_files',
        'projectPath': projectPath,
        'requestId': ?requestId,
      });

  factory ClientMessage.listDirectory(
    String path, {
    String? requestId,
    bool includeHidden = false,
    bool includeFiles = false,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'list_directory',
    'path': path,
    'requestId': ?requestId,
    if (includeHidden) 'includeHidden': true,
    if (includeFiles) 'includeFiles': true,
  });

  factory ClientMessage.getDiff(
    String projectPath, {
    bool? staged,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'get_diff',
    'projectPath': projectPath,
    'staged': ?staged,
    'requestId': ?requestId,
  });

  factory ClientMessage.getDiffImage(
    String projectPath,
    String filePath,
    String version, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'get_diff_image',
    'projectPath': projectPath,
    'filePath': filePath,
    'version': version,
    'requestId': ?requestId,
  });

  /// Rewind to just before [targetUuid] and send [text] in its place (Codex
  /// App's edit-and-resend). Requires `message_edit_v1`.
  factory ClientMessage.editMessage({
    required String sessionId,
    required String targetUuid,
    required String text,
    String? clientMessageId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'edit_message',
    'sessionId': sessionId,
    'targetUuid': targetUuid,
    'text': text,
    'clientMessageId': ?clientMessageId,
  });

  /// [retract] asks the Bridge to also remove the prompt when the agent has
  /// shown no output for it yet. Older Bridges ignore it.
  factory ClientMessage.interrupt({String? sessionId, bool retract = false}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'interrupt',
        'sessionId': ?sessionId,
        if (retract) 'retract': true,
      });

  factory ClientMessage.listProjectHistory() =>
      ClientMessage._({'type': 'list_project_history'});

  factory ClientMessage.removeProjectHistory(String projectPath) =>
      ClientMessage._({
        'type': 'remove_project_history',
        'projectPath': projectPath,
      });

  factory ClientMessage.listProjects({String? requestId}) =>
      ClientMessage._({'type': 'list_projects', 'requestId': ?requestId});

  factory ClientMessage.bootstrapProject({
    required String parentPath,
    required String name,
    required bool initializeGit,
    required String requestId,
    String? sourcePath,
  }) => ClientMessage._({
    'type': 'bootstrap_project',
    'parentPath': parentPath,
    'name': name,
    'initializeGit': initializeGit,
    'sourcePath': ?sourcePath,
    'requestId': requestId,
  });

  factory ClientMessage.trustProject({
    required String projectPath,
    required String requestId,
    String? sessionId,
  }) => ClientMessage._({
    'type': 'trust_project',
    'projectPath': projectPath,
    'sessionId': ?sessionId,
    'requestId': requestId,
  });

  factory ClientMessage.initializeGit({
    required String projectPath,
    required String requestId,
  }) => ClientMessage._({
    'type': 'initialize_git',
    'projectPath': projectPath,
    'requestId': requestId,
  });

  factory ClientMessage.createProject({
    required String name,
    required List<String> rootPaths,
    String? requestId,
  }) => ClientMessage._({
    'type': 'create_project',
    'name': name,
    'rootPaths': rootPaths,
    'requestId': ?requestId,
  });

  factory ClientMessage.updateProject({
    required String projectId,
    required String name,
    required List<String> rootPaths,
    String? requestId,
  }) => ClientMessage._({
    'type': 'update_project',
    'projectId': projectId,
    'name': name,
    'rootPaths': rootPaths,
    'requestId': ?requestId,
  });

  factory ClientMessage.removeProject({
    required String projectId,
    String? requestId,
  }) => ClientMessage._({
    'type': 'remove_project',
    'projectId': projectId,
    'requestId': ?requestId,
  });

  /// `requestId` is required: every Bridge that knows this message echoes it.
  factory ClientMessage.gitLog({
    required String projectPath,
    required String requestId,
    int? limit,
    int? skip,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_log',
    'projectPath': projectPath,
    'limit': ?limit,
    'skip': ?skip,
    'requestId': requestId,
  });

  factory ClientMessage.gitCommitDiff({
    required String projectPath,
    required String commit,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_commit_diff',
    'projectPath': projectPath,
    'commit': commit,
    'requestId': requestId,
  });

  factory ClientMessage.listAiSettings({required String requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'list_ai_settings',
        'requestId': requestId,
      });

  factory ClientMessage.readFileForEdit({
    required String projectPath,
    required String filePath,
    required String requestId,
    bool aiSettings = false,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'read_file_for_edit',
    'projectPath': projectPath,
    'filePath': filePath,
    if (aiSettings) 'kind': 'ai_settings',
    'requestId': requestId,
  });

  /// Saves [content] only while the file on disk still hashes to
  /// [baseSha256].
  factory ClientMessage.writeFile({
    required String projectPath,
    required String filePath,
    required String content,
    required String baseSha256,
    required String requestId,
    bool aiSettings = false,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'write_file',
    'projectPath': projectPath,
    'filePath': filePath,
    if (aiSettings) 'kind': 'ai_settings',
    'content': content,
    'baseSha256': baseSha256,
    'requestId': requestId,
  });

  /// `requestId` is required: every Bridge that knows this message echoes it.
  factory ClientMessage.githubList({
    required String projectPath,
    required GitHubItemKind kind,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'github_list',
    'projectPath': projectPath,
    'kind': kind.value,
    'requestId': requestId,
  });

  factory ClientMessage.githubItem({
    required String projectPath,
    required GitHubItemKind kind,
    required int number,
    required String requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'github_item',
    'projectPath': projectPath,
    'kind': kind.value,
    'number': number,
    'requestId': requestId,
  });

  factory ClientMessage.listWorktrees(
    String projectPath, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'list_worktrees',
    'projectPath': projectPath,
    'requestId': ?requestId,
  });

  factory ClientMessage.removeWorktree(
    String projectPath,
    String worktreePath, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'remove_worktree',
    'projectPath': projectPath,
    'worktreePath': worktreePath,
    'requestId': ?requestId,
  });

  factory ClientMessage.rewind(
    String sessionId,
    String targetUuid,
    String mode,
  ) => ClientMessage._({
    'type': 'rewind',
    'sessionId': sessionId,
    'targetUuid': targetUuid,
    'mode': mode,
  });

  factory ClientMessage.rewindDryRun(String sessionId, String targetUuid) =>
      ClientMessage._({
        'type': 'rewind_dry_run',
        'sessionId': sessionId,
        'targetUuid': targetUuid,
      });

  factory ClientMessage.forkSession(String sessionId, String targetUuid) =>
      ClientMessage._({
        'type': 'fork',
        'sessionId': sessionId,
        'targetUuid': targetUuid,
      });

  /// Stop [sessionId] and continue its task in a new [target] session.
  /// [instruction] says what the target should do; it continues the task
  /// when omitted. [start] is the `start` message the app would send for a
  /// new [target] session with its remembered settings: the Bridge takes the
  /// model and, when the source's permission mode has no counterpart in the
  /// target, the mode from it.
  factory ClientMessage.handoffSession(
    String sessionId, {
    required Provider target,
    String? instruction,
    Map<String, dynamic>? start,
  }) => ClientMessage._({
    'type': 'handoff_session',
    'sessionId': sessionId,
    'targetProvider': target.value,
    if (instruction != null && instruction.isNotEmpty)
      'instruction': instruction,
    if (start != null) 'start': start,
  });

  factory ClientMessage.listWindows() =>
      ClientMessage._({'type': 'list_windows'});

  /// [refreshAntigravity] has the Bridge ask the Antigravity CLI for the
  /// plan quota anew; it is set only when a person asks for a refresh.
  factory ClientMessage.getUsage({bool refreshAntigravity = false}) =>
      ClientMessage._({
        'type': 'get_usage',
        if (refreshAntigravity) 'refreshAntigravity': true,
      });

  factory ClientMessage.listRecordings() =>
      ClientMessage._({'type': 'list_recordings'});

  factory ClientMessage.getRecording(String sessionId) =>
      ClientMessage._({'type': 'get_recording', 'sessionId': sessionId});

  factory ClientMessage.getMessageImages({
    required String claudeSessionId,
    required String messageUuid,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'get_message_images',
    'claudeSessionId': claudeSessionId,
    'messageUuid': messageUuid,
  });

  factory ClientMessage.takeScreenshot({
    required String mode,
    int? windowId,
    required String projectPath,
    String? sessionId,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'take_screenshot',
    'mode': mode,
    'projectPath': projectPath,
    'windowId': ?windowId,
    'sessionId': ?sessionId,
    'requestId': ?requestId,
  });

  factory ClientMessage.backupPromptHistory({
    required String data,
    required String appVersion,
    required int dbVersion,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'backup_prompt_history',
    'data': data,
    'appVersion': appVersion,
    'dbVersion': dbVersion,
  });

  factory ClientMessage.restorePromptHistory() =>
      ClientMessage._({'type': 'restore_prompt_history'});

  factory ClientMessage.getPromptHistoryBackupInfo() =>
      ClientMessage._({'type': 'get_prompt_history_backup_info'});

  factory ClientMessage.recordPromptHistory({
    required String text,
    required String clientId,
    String? projectPath,
    String? projectId,
    String? projectName,
    String? clientName,
    String? sessionId,
    String? usedAt,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'record_prompt_history',
    'text': text,
    'projectPath': ?projectPath,
    'projectId': ?projectId,
    'projectName': ?projectName,
    'clientId': clientId,
    'clientName': ?clientName,
    'sessionId': ?sessionId,
    'usedAt': ?usedAt,
  });

  factory ClientMessage.syncPromptHistory({
    required String clientId,
    String? clientName,
    int? sinceRevision,
    bool includeDeleted = true,
    List<PromptHistoryServerEntry> entries = const [],
  }) => ClientMessage._(<String, dynamic>{
    'type': 'sync_prompt_history',
    'clientId': clientId,
    'clientName': ?clientName,
    'sinceRevision': ?sinceRevision,
    'includeDeleted': includeDeleted,
    if (entries.isNotEmpty)
      'entries': entries.map((entry) => entry.toJson()).toList(),
  });

  factory ClientMessage.mutatePromptHistory({
    String? id,
    String? text,
    String? projectPath,
    String? projectId,
    required String action,
    bool? isFavorite,
    String? updatedAt,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'mutate_prompt_history',
    'id': ?id,
    'text': ?text,
    'projectPath': ?projectPath,
    'projectId': ?projectId,
    'action': action,
    'isFavorite': ?isFavorite,
    'updatedAt': ?updatedAt,
  });

  factory ClientMessage.archiveSession({
    required String sessionId,
    required String provider,
    required String projectPath,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'archive_session',
      'sessionId': sessionId,
      'provider': provider,
      'projectPath': projectPath,
    });
  }

  // ---- Pins shared by every client of the Bridge ----

  /// Asks for the Bridge's pins. [seedSessions] / [seedProjects] are this
  /// device's own pins, adopted only by a Bridge that never stored any.
  factory ClientMessage.getPins({
    List<PinnedSessionEntry> seedSessions = const [],
    List<String> seedProjects = const [],
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'get_pins',
      if (seedSessions.isNotEmpty || seedProjects.isNotEmpty)
        'seed': {
          'sessions': [
            for (final pin in seedSessions)
              {
                'provider': pin.provider,
                'sessionId': pin.sessionId,
                'projectPath': pin.projectPath,
              },
          ],
          'projects': seedProjects,
        },
    });
  }

  factory ClientMessage.setSessionPin({
    required String provider,
    required String sessionId,
    required String projectPath,
    required bool pinned,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_session_pin',
      'provider': provider,
      'sessionId': sessionId,
      'projectPath': projectPath,
      'pinned': pinned,
    });
  }

  factory ClientMessage.setProjectPin({
    required String projectPath,
    required bool pinned,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_project_pin',
      'projectPath': projectPath,
      'pinned': pinned,
    });
  }

  // ---- Shared state of the Bridge ----

  factory ClientMessage.getSharedState() {
    return ClientMessage._(<String, dynamic>{'type': 'get_shared_state'});
  }

  /// Stores [value] under [key]; null deletes it. With [max] the Bridge keeps
  /// a stored string that is not smaller.
  factory ClientMessage.setSharedState({
    required String key,
    required Object? value,
    required String mutationId,
    bool max = false,
  }) {
    return ClientMessage._(<String, dynamic>{
      'type': 'set_shared_state',
      'key': key,
      'value': value,
      'mutationId': mutationId,
      if (max) 'mode': 'max',
    });
  }

  /// Offers local copies; the Bridge adopts only the keys it does not have.
  factory ClientMessage.seedSharedState(Map<String, Object?> entries) {
    return ClientMessage._(<String, dynamic>{
      'type': 'seed_shared_state',
      'entries': entries,
    });
  }

  // ---- Git Operations (Phase 1-3) ----

  factory ClientMessage.gitStage(
    String projectPath, {
    List<String>? files,
    List<Map<String, dynamic>>? hunks,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_stage',
    'projectPath': projectPath,
    'files': ?files,
    'hunks': ?hunks,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitUnstage(
    String projectPath, {
    List<String>? files,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_unstage',
    'projectPath': projectPath,
    'files': ?files,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitUnstageHunks(
    String projectPath,
    List<Map<String, dynamic>> hunks, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_unstage_hunks',
    'projectPath': projectPath,
    'hunks': hunks,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitCommit(
    String projectPath, {
    String? sessionId,
    String? message,
    bool? autoGenerate,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_commit',
    'projectPath': projectPath,
    'sessionId': ?sessionId,
    'message': ?message,
    'autoGenerate': ?autoGenerate,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitPush(String projectPath, {String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'git_push',
        'projectPath': projectPath,
        'requestId': ?requestId,
      });

  factory ClientMessage.gitBranches(String projectPath, {String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'git_branches',
        'projectPath': projectPath,
        'requestId': ?requestId,
      });

  factory ClientMessage.gitCreateBranch(
    String projectPath,
    String name, {
    bool? checkout,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_create_branch',
    'projectPath': projectPath,
    'name': name,
    'checkout': ?checkout,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitCheckoutBranch(
    String projectPath,
    String branch, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_checkout_branch',
    'projectPath': projectPath,
    'branch': branch,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitRevertFile(
    String projectPath,
    List<String> files, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_revert_file',
    'projectPath': projectPath,
    'files': files,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitRevertHunks(
    String projectPath,
    List<Map<String, dynamic>> hunks, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_revert_hunks',
    'projectPath': projectPath,
    'hunks': hunks,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitFetch(String projectPath, {String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'git_fetch',
        'projectPath': projectPath,
        'requestId': ?requestId,
      });

  factory ClientMessage.gitPull(String projectPath, {String? requestId}) =>
      ClientMessage._(<String, dynamic>{
        'type': 'git_pull',
        'projectPath': projectPath,
        'requestId': ?requestId,
      });

  factory ClientMessage.gitStatus(
    String projectPath, {
    String? sessionId,
    bool includeRemote = false,
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_status',
    'projectPath': projectPath,
    'sessionId': ?sessionId,
    if (includeRemote) 'includeRemote': true,
    'requestId': ?requestId,
  });

  factory ClientMessage.gitRemoteStatus(
    String projectPath, {
    String? requestId,
  }) => ClientMessage._(<String, dynamic>{
    'type': 'git_remote_status',
    'projectPath': projectPath,
    'requestId': ?requestId,
  });

  String toJson() => jsonEncode(_json);
}

// ---- Chat entry (for UI display) ----

sealed class ChatEntry {
  DateTime get timestamp;
}

class ServerChatEntry implements ChatEntry {
  final ServerMessage message;
  @override
  final DateTime timestamp;
  ServerChatEntry(this.message, {DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();
}

class UserChatEntry implements ChatEntry {
  final String text;
  final String? sessionId;
  final String? clientMessageId;
  final List<Uint8List> imageBytesList;
  final List<String> imageUrls;
  MessageStatus status;

  /// Number of images attached to this user message (from history restoration).
  final int imageCount;

  /// UUID assigned by the SDK for this user message (set when tool_result arrives).
  String? messageUuid;
  @override
  final DateTime timestamp;
  UserChatEntry(
    this.text, {
    DateTime? timestamp,
    this.sessionId,
    this.clientMessageId,
    List<Uint8List>? imageBytesList,
    List<String>? imageUrls,
    this.imageCount = 0,
    this.status = MessageStatus.sending,
    this.messageUuid,
  }) : imageBytesList = imageBytesList ?? const [],
       imageUrls = imageUrls ?? const [],
       timestamp = timestamp ?? DateTime.now();
}

/// A resolved AskUserQuestion shown with tool styling rather than as a prompt.
class AnsweredQuestionOption {
  final String label;
  final String? description;
  final bool selected;

  const AnsweredQuestionOption({
    required this.label,
    this.description,
    this.selected = false,
  });
}

class AnsweredQuestion {
  final String? header;
  final String question;
  final bool multiSelect;
  final List<AnsweredQuestionOption> options;
  final String? freeTextAnswer;
  final bool answerHidden;

  const AnsweredQuestion({
    this.header,
    required this.question,
    this.multiSelect = false,
    this.options = const [],
    this.freeTextAnswer,
    this.answerHidden = false,
  });
}

class QuestionAnswerTranscript {
  final List<AnsweredQuestion> questions;
  final String plainText;

  const QuestionAnswerTranscript({
    required this.questions,
    required this.plainText,
  });
}

/// A resolved question transcript; unlike [UserChatEntry], it is not a prompt.
class QuestionAnswerChatEntry implements ChatEntry {
  final String text;
  final String toolUseId;
  final QuestionAnswerTranscript transcript;
  final String? sessionId;
  final String? clientMessageId;
  @override
  final DateTime timestamp;

  QuestionAnswerChatEntry(
    this.text, {
    required this.toolUseId,
    required this.transcript,
    DateTime? timestamp,
    this.sessionId,
    this.clientMessageId,
  }) : timestamp = timestamp ?? DateTime.now();
}

class StreamingChatEntry implements ChatEntry {
  String text;
  String thinking;
  @override
  final DateTime timestamp;
  StreamingChatEntry({this.text = '', this.thinking = '', DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();
}
