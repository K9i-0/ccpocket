import '../../../widgets/shortcut_tooltip.dart';

import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../models/model_picker_style.dart';
import '../../../utils/model_filter.dart';
import '../../../utils/platform_helper.dart';
import '../../../widgets/desktop_option_palette.dart';
import '../../../widgets/antigravity_model_options_panel.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/provider_style.dart';
import '../../../widgets/claude_settings_panel.dart';
import '../../../widgets/codex_effort_slider.dart';
import '../../settings/state/settings_cubit.dart';
import '../../settings/state/settings_state.dart';
import '../state/chat_session_state.dart';
import '../state/chat_session_cubit.dart';
import 'codex_settings_sheet.dart';

SettingsState? _watchSettingsState(BuildContext context) {
  try {
    return context.watch<SettingsCubit>().state;
  } on ProviderNotFoundException {
    return null;
  }
}

/// Floating bar above a chat: the tool's mark with the model and effort in
/// the tool's colour, then the permission, sandbox and plan states as icons.
/// The whole bar is one button that opens the session settings sheet.
class SessionModeBar extends StatelessWidget {
  final Future<void> Function()? onBeforeRestart;
  final bool showExtendedCodexEfforts;
  final ModelPickerStyle? modelPickerStyle;
  final Set<String>? enabledClaudeModels;
  final Set<String>? enabledCodexModels;
  final Set<String>? enabledAntigravityModels;

  const SessionModeBar({
    super.key,
    this.onBeforeRestart,
    this.showExtendedCodexEfforts = false,
    this.modelPickerStyle,
    this.enabledClaudeModels,
    this.enabledCodexModels,
    this.enabledAntigravityModels,
  });

  @override
  Widget build(BuildContext context) {
    final chatCubit = context.watch<ChatSessionCubit>();
    final settingsState = _watchSettingsState(context);
    final effectivePickerStyle =
        modelPickerStyle ??
        settingsState?.modelPickerStyle ??
        ModelPickerStyle.bottomSheet;
    final effectiveClaudeModels =
        enabledClaudeModels ?? settingsState?.enabledClaudeModels ?? const {};
    final effectiveCodexModels =
        enabledCodexModels ?? settingsState?.enabledCodexModels ?? const {};
    final effectiveAntigravityModels =
        enabledAntigravityModels ??
        settingsState?.enabledAntigravityModels ??
        const {};
    final executionMode = chatCubit.state.executionMode;
    final planMode = chatCubit.state.planMode;
    final inPlanMode = chatCubit.state.inPlanMode;
    final status = chatCubit.state.status;
    final isActive =
        status == ProcessStatus.running ||
        status == ProcessStatus.waitingApproval ||
        status == ProcessStatus.compacting;
    final sandboxMode = chatCubit.state.sandboxMode;
    final permissionMode = chatCubit.state.permissionMode;
    final isCodex = chatCubit.isCodex;
    final antigravitySettings = chatCubit.isAntigravity
        ? chatCubit.state.antigravitySettings
        : null;
    final codexModel = isCodex ? _currentCodexModel(chatCubit) : null;
    final codexReasoningEffort = codexModel == null
        ? null
        : _effectiveCodexReasoningEffort(
            chatCubit.state.codexModelReasoningEffort,
            _codexReasoningEffortsForModel(context, codexModel),
          );
    final hasAntigravityModelChip =
        antigravitySettings != null && antigravitySettings.models.isNotEmpty;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    void openSettings() {
      if (isCodex) {
        showCodexModelMenu(
          context,
          chatCubit,
          showExtendedEfforts: showExtendedCodexEfforts,
          modelPickerStyle: effectivePickerStyle,
          enabledModels: effectiveCodexModels,
          onBeforeRestart: onBeforeRestart,
        );
      } else if (chatCubit.isAntigravity) {
        showAntigravityModelMenu(
          context,
          chatCubit,
          modelPickerStyle: effectivePickerStyle,
          enabledModels: effectiveAntigravityModels,
          onBeforeRestart: onBeforeRestart,
        );
      } else {
        showClaudeSettingsMenu(
          context,
          chatCubit,
          modelPickerStyle: effectivePickerStyle,
          enabledModels: effectiveClaudeModels,
          onBeforeRestart: onBeforeRestart,
        );
      }
    }

    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          decoration: BoxDecoration(
            color: isDark
                ? cs.surface.withValues(alpha: 0.6)
                : cs.surface.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.6),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            // One tap target for the whole bar: the icons are too narrow to
            // hit one by one, so every setting is changed in the sheet.
            child: InkWell(
              key: const ValueKey('session_mode_bar_button'),
              onTap: openSettings,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCodex)
                        CodexModelChip(
                          model: codexModel!,
                          reasoningEffort: codexReasoningEffort,
                          speed: codexSpeedForDisplay(
                            chatCubit.state.codexSpeed,
                            chatCubit
                                    .codexModelServiceTierMetadata[codexModel] ??
                                const [],
                          ),
                        )
                      else if (chatCubit.supportsClaudeSessionSettings)
                        ClaudeModelChip(
                          key: const ValueKey('claude_model_chip'),
                          label: claudeModelLabel(
                            _claudeModelOptions(chatCubit),
                            chatCubit.state.claudeModel,
                          ),
                          effort: chatCubit.state.claudeEffort,
                          fastMode: chatCubit.state.claudeFastMode,
                          ultracode: chatCubit.state.claudeUltracode,
                        )
                      else if (hasAntigravityModelChip)
                        AntigravityModelChip(
                          key: const ValueKey('antigravity_model_chip'),
                          label:
                              antigravitySettings.modelSummary ??
                              AppLocalizations.of(context).model,
                        )
                      else
                        // No model is known, so the tool still shows.
                        Padding(
                          padding: const EdgeInsets.only(left: 6, right: 2),
                          child: Center(
                            child: _ModeBarProviderMark(
                              chatCubit.effectiveProvider,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 4,
                        ),
                        child: VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: cs.outlineVariant.withValues(alpha: 0.4),
                        ),
                      ),
                      if (isCodex) ...[
                        PlanModeChip(enabled: planMode),
                        ExecutionModeChip(
                          currentMode: executionMode,
                          codexApprovalPolicy:
                              chatCubit.state.codexApprovalPolicy,
                          codexApprovalsReviewer:
                              chatCubit.state.codexApprovalsReviewer,
                          codexPermissionsMode:
                              chatCubit.state.codexPermissionsMode,
                          provider: chatCubit.provider,
                        ),
                      ] else
                        PermissionModeChip(
                          key: const ValueKey('permission_mode_chip'),
                          currentMode: permissionMode,
                        ),
                      if (chatCubit.supportsSandboxToggle)
                        SandboxModeChip(
                          currentMode: sandboxMode,
                          provider: chatCubit.provider,
                        ),
                      Icon(
                        Icons.arrow_drop_down,
                        key: const ValueKey('mode_bar_dropdown'),
                        size: 14,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: _PulsingModeBarSurface(
        inPlanMode: inPlanMode && isActive,
        child: bar,
      ),
    );
  }
}

class _PulsingModeBarSurface extends StatefulWidget {
  final bool inPlanMode;
  final Widget child;

  const _PulsingModeBarSurface({required this.inPlanMode, required this.child});

  @override
  State<_PulsingModeBarSurface> createState() => _PulsingModeBarSurfaceState();
}

class _PulsingModeBarSurfaceState extends State<_PulsingModeBarSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
    if (widget.inPlanMode) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_PulsingModeBarSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.inPlanMode && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.inPlanMode && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!widget.inPlanMode) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return CustomPaint(
          painter: _RotatingBorderPainter(
            progress: _controller.value,
            color: appColors.statusPlan,
            glowColor: appColors.statusPlanGlow,
            borderRadius: 12,
            strokeWidth: 1.5,
            isDark: isDark,
          ),
          child: child,
        );
      },
    );
  }
}

class _RotatingBorderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color glowColor;
  final double borderRadius;
  final double strokeWidth;
  final bool isDark;

  _RotatingBorderPainter({
    required this.progress,
    required this.color,
    required this.glowColor,
    required this.borderRadius,
    required this.strokeWidth,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Subtle base border
    final basePaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.12 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(rrect, basePaint);

    // Build path from the rounded rect and find the dot position
    final path = Path()..addRRect(rrect);
    final metric = path.computeMetrics().first;
    final totalLen = metric.length;
    final dotOffset = metric.getTangentForOffset(totalLen * progress)!.position;

    // Radial gradient centered on the dot for a clean glow
    final glowRadius = 18.0;
    final dotRect = Rect.fromCircle(center: dotOffset, radius: glowRadius);
    final radial = RadialGradient(
      colors: [
        glowColor.withValues(alpha: isDark ? 0.85 : 0.7),
        color.withValues(alpha: isDark ? 0.4 : 0.25),
        Colors.transparent,
      ],
      stops: const [0.0, 0.35, 1.0],
    );

    // Clip to border stroke region (outer rrect minus inner rrect)
    final halfW = (strokeWidth + 4) / 2;
    final outerRRect = RRect.fromRectAndRadius(
      rect.inflate(halfW),
      Radius.circular(borderRadius + halfW),
    );
    final innerRRect = RRect.fromRectAndRadius(
      rect.deflate(halfW),
      Radius.circular((borderRadius - halfW).clamp(0, double.infinity)),
    );
    final clipPath = Path()
      ..addRRect(outerRRect)
      ..addRRect(innerRRect)
      ..fillType = PathFillType.evenOdd;

    canvas.save();
    canvas.clipPath(clipPath);

    // Outer glow
    final glowPaint = Paint()
      ..shader = radial.createShader(dotRect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRect(dotRect, glowPaint);

    // Bright core
    final coreRect = Rect.fromCircle(center: dotOffset, radius: 8);
    final coreGradient = RadialGradient(
      colors: [
        glowColor.withValues(alpha: isDark ? 1.0 : 0.9),
        color.withValues(alpha: isDark ? 0.5 : 0.35),
        Colors.transparent,
      ],
      stops: const [0.0, 0.4, 1.0],
    );
    final corePaint = Paint()..shader = coreGradient.createShader(coreRect);
    canvas.drawRect(coreRect, corePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RotatingBorderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

String _currentCodexModel(ChatSessionCubit chatCubit) {
  final models = chatCubit.codexModels.isNotEmpty
      ? chatCubit.codexModels
      : defaultCodexModels;
  final current = normalizeCodexModelForAvailableList(
    chatCubit.state.codexModel,
    models,
  );
  return current ??
      (models.isNotEmpty ? models.first : defaultCodexModels.first);
}

List<ReasoningEffort> _codexReasoningEffortsForModel(
  BuildContext context,
  String model,
) {
  final raw = context
      .read<ChatSessionCubit>()
      .codexModelReasoningEfforts[model];
  final efforts = <ReasoningEffort>[
    if (codexSupportsNoneReasoningEffort(model)) ReasoningEffort.none,
  ];
  var hasSupportedMetadataEffort = false;
  if (raw != null) {
    for (final value in raw) {
      final effort = reasoningEffortByValue(value);
      if (effort == null || !codexSupportsReasoningEffort(model, effort)) {
        continue;
      }
      hasSupportedMetadataEffort = true;
      if (!efforts.contains(effort)) efforts.add(effort);
    }
  }
  if (!hasSupportedMetadataEffort) {
    efforts.addAll(const [
      ReasoningEffort.low,
      ReasoningEffort.medium,
      ReasoningEffort.high,
      ReasoningEffort.xhigh,
    ]);
  }
  return efforts;
}

ReasoningEffort _effectiveCodexReasoningEffort(
  ReasoningEffort? current,
  List<ReasoningEffort> efforts,
) => preferredCodexEffort(efforts, current: current);

void showCodexModelMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  bool showExtendedEfforts = false,
  ModelPickerStyle modelPickerStyle = ModelPickerStyle.bottomSheet,
  Set<String> enabledModels = const {},
  Future<void> Function()? onBeforeRestart,
}) {
  final allModels = chatCubit.codexModels.isNotEmpty
      ? chatCubit.codexModels
      : defaultCodexModels;
  final currentModel = _currentCodexModel(chatCubit);
  final currentEfforts = _codexReasoningEffortsForModel(context, currentModel);
  final modelEfforts = {
    for (final model in allModels)
      model: _codexReasoningEffortsForModel(context, model),
  };

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => StreamBuilder<void>(
      stream: chatCubit.codexCatalogChanges,
      builder: (_, _) => BlocBuilder<ChatSessionCubit, ChatSessionState>(
        bloc: chatCubit,
        builder: (_, state) {
          final activeModel = state.codexModel ?? currentModel;
          final models = filterEnabledModels<String>(
            models: allModels,
            enabledIds: enabledModels,
            idOf: (m) => m,
            currentId: activeModel,
          );
          return CodexSettingsSheet(
            models: models,
            modelEfforts: modelEfforts,
            modelServiceTiers: chatCubit.codexModelServiceTiers,
            modelServiceTierMetadata: chatCubit.codexModelServiceTierMetadata,
            supportsExtendedServiceTiers: chatCubit.supportsCodexServiceTiers,
            initialModel: activeModel,
            initialEffort: _effectiveCodexReasoningEffort(
              state.codexModelReasoningEffort,
              modelEfforts[activeModel] ?? currentEfforts,
            ),
            initialSpeed: state.codexSpeed,
            showExtendedEfforts: showExtendedEfforts,
            modelPickerStyle: modelPickerStyle,
            onModelChanged: (model, effort) =>
                chatCubit.setCodexModel(model, reasoningEffort: effort),
            onEffortChanged: (model, effort) =>
                chatCubit.setCodexModel(model, reasoningEffort: effort),
            onSpeedChanged: chatCubit.setCodexSpeed,
            footer: SessionRunSettingsSection(
              chatCubit: chatCubit,
              menuContext: context,
              onBeforeRestart: onBeforeRestart,
            ),
          );
        },
      ),
    ),
  );
}

List<ClaudeModelOption> _claudeModelOptions(ChatSessionCubit chatCubit) {
  final options = chatCubit.claudeModelOptions;
  if (options.isNotEmpty) return options;
  final models = chatCubit.claudeModels;
  if (models.isEmpty) return defaultClaudeModelOptions;
  return [for (final model in models) ClaudeModelOption(value: model)];
}

void showClaudeSettingsMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  ModelPickerStyle modelPickerStyle = ModelPickerStyle.bottomSheet,
  Set<String> enabledModels = const {},
  Future<void> Function()? onBeforeRestart,
}) {
  if (!chatCubit.supportsClaudeSessionSettings) {
    // An older Bridge cannot change the model; the run settings still can.
    _showRunSettingsSheet(context, chatCubit, onBeforeRestart: onBeforeRestart);
    return;
  }
  final allOptions = _claudeModelOptions(chatCubit);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Rebuild with the Bridge's confirmed settings so a rejected change
    // (e.g. ultracode on an unsupported model) shows its real state.
    builder: (_) => BlocBuilder<ChatSessionCubit, ChatSessionState>(
      bloc: chatCubit,
      buildWhen: (prev, next) =>
          prev.claudeModel != next.claudeModel ||
          prev.claudeEffort != next.claudeEffort ||
          prev.claudeFastMode != next.claudeFastMode ||
          prev.claudeUltracode != next.claudeUltracode,
      builder: (context, state) {
        final options = filterEnabledModels<ClaudeModelOption>(
          models: allOptions,
          enabledIds: enabledModels,
          idOf: (o) => o.value,
          currentId: state.claudeModel ?? 'default',
        );
        return ClaudeSettingsSheet(
          models: options,
          modelEfforts: normalizeClaudeModelEfforts(
            chatCubit.claudeModelEfforts,
          ),
          initialModel: state.claudeModel,
          initialEffort: state.claudeEffort,
          initialFastMode: state.claudeFastMode,
          initialUltracode: state.claudeUltracode,
          modelPickerStyle: modelPickerStyle,
          onChanged: ({model, effort, fastMode, ultracode}) =>
              chatCubit.setClaudeSettings(
                model: model,
                effort: effort,
                fastMode: fastMode,
                ultracode: ultracode,
              ),
          footer: SessionRunSettingsSection(
            chatCubit: chatCubit,
            menuContext: context,
            onBeforeRestart: onBeforeRestart,
          ),
        );
      },
    ),
  );
}

/// Settings sheet of an Antigravity session. Lists the models the Bridge
/// reported for this account and follows the Bridge's confirmed value, so a
/// rejected switch shows the model that is really in use. While the session
/// starts, or when no model is known, only the run settings are offered.
void showAntigravityModelMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  ModelPickerStyle modelPickerStyle = ModelPickerStyle.bottomSheet,
  Set<String> enabledModels = const {},
  Future<void> Function()? onBeforeRestart,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocBuilder<ChatSessionCubit, ChatSessionState>(
      bloc: chatCubit,
      // The status is watched too: a starting session takes no model change,
      // and that ends without the settings themselves changing.
      buildWhen: (prev, next) =>
          prev.antigravitySettings != next.antigravitySettings ||
          prev.status != next.status,
      builder: (sheetContext, state) {
        final runSettings = SessionRunSettingsSection(
          chatCubit: chatCubit,
          menuContext: context,
          onBeforeRestart: onBeforeRestart,
          showDivider: false,
        );
        final settings = state.antigravitySettings;
        if (chatCubit.antigravitySettingsProvisional ||
            settings == null ||
            settings.models.isEmpty) {
          return _RunSettingsOnlySheetBody(child: runSettings);
        }
        return AntigravityModelSheet(
          settings: settings,
          modelPickerStyle: modelPickerStyle,
          enabledModels: enabledModels,
          footer: SessionRunSettingsSection(
            chatCubit: chatCubit,
            menuContext: context,
            onBeforeRestart: onBeforeRestart,
          ),
          onSelected: (model) {
            Navigator.pop(sheetContext);
            if (model.id == state.antigravitySettings?.model) return;
            HapticFeedback.lightImpact();
            chatCubit.setAntigravityModel(model.id);
          },
          // The sheet stays open after these, so the level can follow the model.
          onFamilySelected: (family) {
            HapticFeedback.lightImpact();
            chatCubit.setAntigravitySettings(model: family.id);
          },
          onThoughtLevelSelected: (level) {
            HapticFeedback.lightImpact();
            chatCubit.setAntigravitySettings(thoughtLevel: level);
          },
        );
      },
    ),
  );
}

class AntigravityModelSheet extends StatelessWidget {
  final AntigravitySettings? settings;
  final ValueChanged<AntigravityModel> onSelected;
  final ModelPickerStyle modelPickerStyle;
  final Set<String> enabledModels;

  /// Picking a model family or a thinking level. Used instead of [onSelected]
  /// when the Bridge reports families (`antigravity_v2`).
  final ValueChanged<AntigravityModelOption>? onFamilySelected;
  final ValueChanged<String>? onThoughtLevelSelected;

  /// Shown below the model controls, e.g. the session's run settings.
  final Widget? footer;

  const AntigravityModelSheet({
    super.key,
    required this.settings,
    required this.onSelected,
    this.modelPickerStyle = ModelPickerStyle.bottomSheet,
    this.enabledModels = const {},
    this.onFamilySelected,
    this.onThoughtLevelSelected,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final settings = this.settings;
    if (settings != null &&
        settings.hasModelOptions &&
        onFamilySelected != null &&
        onThoughtLevelSelected != null) {
      final filteredOptions = filterEnabledModels<AntigravityModelOption>(
        models: settings.modelOptions,
        enabledIds: enabledModels,
        idOf: (option) => option.id,
        currentId: settings.baseModel,
      );
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AntigravityModelOptionsPanel(
                modelOptions: filteredOptions,
                model: settings.baseModel,
                thoughtLevel: settings.thoughtLevel,
                thoughtLevels: settings.thoughtLevels,
                modelPickerStyle: modelPickerStyle,
                onModelSelected: onFamilySelected!,
                onThoughtLevelSelected: onThoughtLevelSelected!,
              ),
              ?footer,
            ],
          ),
        ),
      );
    }
    final models = filterEnabledModels<AntigravityModel>(
      models: settings?.models ?? const <AntigravityModel>[],
      enabledIds: enabledModels,
      idOf: (model) => model.id,
      currentId: settings?.model,
    );
    final current = settings?.model;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l.model,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                key: const ValueKey('antigravity_model_list'),
                shrinkWrap: true,
                itemCount: models.length,
                itemBuilder: (context, index) {
                  final model = models[index];
                  final selected = model.id == current;
                  return ListTile(
                    key: ValueKey('antigravity_model_option_${model.id}'),
                    title: Text(model.name),
                    trailing: selected
                        ? Icon(Icons.check, color: cs.tertiary, size: 20)
                        : null,
                    onTap: () => onSelected(model),
                  );
                },
              ),
            ),
            if (footer case final footer?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: footer,
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// The run settings of a session inside its settings sheet: permission and
/// sandbox for Claude, plan mode and permissions for Codex, permission for
/// Antigravity. Each row opens the existing picker, with its restart
/// confirmation, from [menuContext], and follows the session's state.
class SessionRunSettingsSection extends StatelessWidget {
  final ChatSessionCubit chatCubit;

  /// Context of the chat screen. The pickers and their dialogs open from it,
  /// so they outlive the sheet.
  final BuildContext menuContext;
  final Future<void> Function()? onBeforeRestart;

  /// False when nothing stands above the section.
  final bool showDivider;

  const SessionRunSettingsSection({
    super.key,
    required this.chatCubit,
    required this.menuContext,
    this.onBeforeRestart,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatSessionCubit, ChatSessionState>(
      bloc: chatCubit,
      buildWhen: (prev, next) =>
          prev.permissionMode != next.permissionMode ||
          prev.sandboxMode != next.sandboxMode ||
          prev.planMode != next.planMode ||
          prev.codexPermissionsMode != next.codexPermissionsMode ||
          prev.codexApprovalPolicy != next.codexApprovalPolicy ||
          prev.codexApprovalsReviewer != next.codexApprovalsReviewer,
      builder: (context, state) {
        final cs = Theme.of(context).colorScheme;
        final rows = <Widget>[];
        if (chatCubit.isCodex) {
          final appColors = Theme.of(context).extension<AppColors>()!;
          final mode = _effectiveCodexPermissionsMode(
            state.codexPermissionsMode,
            state.codexApprovalPolicy,
            state.codexApprovalsReviewer,
          );
          final (icon, _, color) = _codexPermissionsChipStyle(mode, cs);
          rows.addAll([
            SwitchListTile.adaptive(
              key: const ValueKey('session_settings_plan_switch'),
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              secondary: Icon(
                Icons.assignment_outlined,
                size: 20,
                color: state.planMode
                    ? appColors.statusPlan
                    : cs.onSurfaceVariant,
              ),
              title: const Text('Plan Mode'),
              value: state.planMode,
              onChanged: (_) {
                if (!menuContext.mounted) return;
                togglePlanMode(
                  menuContext,
                  chatCubit,
                  onBeforeRestart: onBeforeRestart,
                );
              },
            ),
            _RunSettingRow(
              key: const ValueKey('session_settings_permissions_row'),
              icon: icon,
              iconColor: color,
              label: 'Permissions',
              value: mode.label,
              onTap: () {
                if (!menuContext.mounted) return;
                showCodexPermissionsMenu(
                  menuContext,
                  chatCubit,
                  onBeforeRestart: onBeforeRestart,
                );
              },
            ),
          ]);
        } else {
          final (icon, _, color) = _permissionModeStyle(
            context,
            state.permissionMode,
          );
          rows.add(
            _RunSettingRow(
              key: const ValueKey('session_settings_permission_row'),
              icon: icon,
              iconColor: color,
              label: 'Permission',
              value: state.permissionMode.label,
              onTap: () {
                if (!menuContext.mounted) return;
                showPermissionModeMenu(
                  menuContext,
                  chatCubit,
                  onBeforeRestart: onBeforeRestart,
                );
              },
            ),
          );
          if (chatCubit.supportsSandboxToggle) {
            final (icon, _, color) = _sandboxModeStyle(
              state.sandboxMode,
              true,
              cs,
            );
            rows.add(
              _RunSettingRow(
                key: const ValueKey('session_settings_sandbox_row'),
                icon: icon,
                iconColor: color,
                label: 'Sandbox',
                value: _sandboxMenuTitle(state.sandboxMode, true),
                onTap: () {
                  if (!menuContext.mounted) return;
                  showSandboxModeMenu(
                    menuContext,
                    chatCubit,
                    onBeforeRestart: onBeforeRestart,
                  );
                },
              ),
            );
          }
        }
        return Column(
          key: const ValueKey('session_run_settings'),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDivider)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Divider(
                  height: 17,
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ...rows,
          ],
        );
      },
    );
  }
}

class _RunSettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _RunSettingRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, size: 20, color: iconColor),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Sheet body for a session whose model cannot be changed from here.
class _RunSettingsOnlySheetBody extends StatelessWidget {
  final Widget child;

  const _RunSettingsOnlySheetBody({required this.child});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: child,
    ),
  );
}

void _showRunSettingsSheet(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  Future<void> Function()? onBeforeRestart,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RunSettingsOnlySheetBody(
      child: SessionRunSettingsSection(
        chatCubit: chatCubit,
        menuContext: context,
        onBeforeRestart: onBeforeRestart,
        showDivider: false,
      ),
    ),
  );
}

void showCodexPermissionsMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  Future<void> Function()? onBeforeRestart,
}) {
  if (chatCubit.provider != Provider.codex) {
    showPermissionModeMenu(
      context,
      chatCubit,
      onBeforeRestart: onBeforeRestart,
    );
    return;
  }
  final currentMode = chatCubit.state.codexPermissionsMode;

  void apply(CodexPermissionsMode mode) {
    if (mode == currentMode) return;
    HapticFeedback.lightImpact();
    _confirmCodexPermissionsModeChange(
      context,
      chatCubit,
      mode,
      onBeforeRestart: onBeforeRestart,
    );
  }

  if (isDesktopPlatform) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    showDesktopOptionPalette<CodexPermissionsMode>(
      context: context,
      title: 'Permissions',
      current: currentMode,
      options: [
        for (final mode in CodexPermissionsMode.values)
          PaletteOption(
            value: mode,
            key: ValueKey('codex_permissions_option_${mode.name}'),
            label: mode.label,
            icon: _codexPermissionsIcon(mode),
            description: _codexPermissionsSubtitle(mode, l),
            color: mode == CodexPermissionsMode.fullAccess
                ? cs.error
                : cs.primary,
          ),
      ],
    ).then((mode) {
      if (mode != null && context.mounted) apply(mode);
    });
    return;
  }

  showModalBottomSheet(
    context: context,
    builder: (sheetContext) {
      final sheetCs = Theme.of(sheetContext).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Permissions',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: sheetCs.onSurface,
                    ),
                  ),
                ),
              ),
              for (final mode in CodexPermissionsMode.values)
                ListTile(
                  key: ValueKey('codex_permissions_option_${mode.name}'),
                  leading: Icon(
                    _codexPermissionsIcon(mode),
                    color: mode == currentMode
                        ? (mode == CodexPermissionsMode.fullAccess
                              ? sheetCs.error
                              : sheetCs.primary)
                        : sheetCs.onSurfaceVariant,
                  ),
                  title: Text(mode.label),
                  subtitle: Text(
                    _codexPermissionsSubtitle(
                      mode,
                      AppLocalizations.of(context),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: mode == currentMode
                      ? Icon(
                          Icons.check,
                          color: mode == CodexPermissionsMode.fullAccess
                              ? sheetCs.error
                              : sheetCs.primary,
                          size: 20,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    apply(mode);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// Show confirmation dialog before changing permission mode for Codex sessions,
/// because the change requires a session restart (like sandbox mode).
Future<void> _confirmCodexPermissionsModeChange(
  BuildContext context,
  ChatSessionCubit chatCubit,
  CodexPermissionsMode mode, {
  Future<void> Function()? onBeforeRestart,
}) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final cs = Theme.of(dialogContext).colorScheme;
      return _ConfirmOnEnter(
        // Never by Enter for the mode that drops every check.
        enabled: mode != CodexPermissionsMode.fullAccess,
        onConfirm: () => Navigator.pop(dialogContext, true),
        child: AlertDialog(
          title: Text(l.changeApprovalPolicyTitle),
          content: Text(l.changeApprovalPolicyBody(mode.label)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: mode == CodexPermissionsMode.fullAccess
                  ? FilledButton.styleFrom(backgroundColor: cs.error)
                  : null,
              child: Text(l.restart),
            ),
          ],
        ),
      );
    },
  );
  if (confirmed == true) {
    await onBeforeRestart?.call();
    chatCubit.setCodexPermissionsMode(mode);
  }
}

Future<void> togglePlanMode(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  Future<void> Function()? onBeforeRestart,
}) async {
  final nextPlanMode = !chatCubit.state.planMode;
  final hasPendingApproval = chatCubit.state.approval is! ApprovalNone;
  final l = AppLocalizations.of(context);
  final canToggleInPlace =
      chatCubit.isCodex &&
      chatCubit.state.status == ProcessStatus.idle &&
      !hasPendingApproval;

  if (canToggleInPlace) {
    HapticFeedback.lightImpact();
    chatCubit.setSessionModes(planMode: nextPlanMode);
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(
          nextPlanMode ? l.enablePlanModeTitle : l.disablePlanModeTitle,
        ),
        content: Text(
          nextPlanMode ? l.enablePlanModeBody : l.disablePlanModeBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.restart),
          ),
        ],
      );
    },
  );
  if (confirmed == true) {
    await onBeforeRestart?.call();
    chatCubit.setSessionModes(planMode: nextPlanMode);
  }
}

void showSandboxModeMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  Future<void> Function()? onBeforeRestart,
}) {
  final currentMode = chatCubit.state.sandboxMode;
  final isClaude = chatCubit.provider != Provider.codex;
  final l = AppLocalizations.of(context);

  showModalBottomSheet(
    context: context,
    builder: (sheetContext) {
      final sheetCs = Theme.of(sheetContext).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Sandbox',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: sheetCs.onSurface,
                    ),
                  ),
                ),
              ),
              for (final mode
                  in isClaude
                      ? SandboxMode.values.reversed
                      : SandboxMode.values)
                ListTile(
                  leading: Icon(
                    _sandboxMenuIcon(mode, isClaude),
                    color: mode == currentMode
                        ? sheetCs.primary
                        : _sandboxMenuIconColor(mode, isClaude, sheetCs),
                  ),
                  title: Text(
                    _sandboxMenuTitle(mode, isClaude),
                    style: TextStyle(
                      color:
                          !isClaude &&
                              mode == SandboxMode.off &&
                              currentMode != mode
                          ? sheetCs.error
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    _sandboxMenuSubtitle(mode, isClaude, l),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: mode == currentMode
                      ? Icon(Icons.check, color: sheetCs.primary, size: 20)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    if (mode == currentMode) return;
                    HapticFeedback.lightImpact();
                    _confirmSandboxModeChange(
                      context,
                      chatCubit,
                      mode,
                      isClaude: isClaude,
                      onBeforeRestart: onBeforeRestart,
                    );
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

IconData _sandboxMenuIcon(SandboxMode mode, bool isClaude) {
  if (mode == SandboxMode.on) return Icons.shield_outlined;
  return isClaude ? Icons.code : Icons.warning_amber;
}

Color _sandboxMenuIconColor(SandboxMode mode, bool isClaude, ColorScheme cs) {
  if (mode == SandboxMode.off && !isClaude) return cs.error;
  return cs.onSurfaceVariant;
}

String _sandboxMenuTitle(SandboxMode mode, bool isClaude) {
  if (isClaude) {
    return mode == SandboxMode.on ? 'Sandbox (Safe Mode)' : 'Standard';
  }
  return mode == SandboxMode.on ? 'Sandbox On' : 'Sandbox Off';
}

String _sandboxMenuSubtitle(
  SandboxMode mode,
  bool isClaude,
  AppLocalizations l,
) {
  if (isClaude) {
    return mode == SandboxMode.on
        ? l.sandboxRestrictedDescription
        : l.sandboxNativeDescription;
  }
  return mode == SandboxMode.on
      ? l.sandboxRestrictedDescription
      : l.sandboxNativeCautionDescription;
}

/// Show confirmation dialog before changing sandbox mode, because
/// the change requires a session restart (thread/resume with new sandbox).
Future<void> _confirmSandboxModeChange(
  BuildContext context,
  ChatSessionCubit chatCubit,
  SandboxMode mode, {
  bool isClaude = false,
  Future<void> Function()? onBeforeRestart,
}) async {
  final l = AppLocalizations.of(context);
  final modeLabel = isClaude
      ? (mode == SandboxMode.on ? 'Sandbox (Safe Mode)' : 'Standard')
      : mode.label;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final cs = Theme.of(dialogContext).colorScheme;
      // For Codex, turning off sandbox is dangerous (red button).
      // For Claude, turning off is standard — no red.
      final useErrorStyle = mode == SandboxMode.off && !isClaude;
      return AlertDialog(
        title: Text(l.changeSandboxModeTitle),
        content: Text(l.changeSandboxModeBody(modeLabel)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: useErrorStyle
                ? FilledButton.styleFrom(backgroundColor: cs.error)
                : null,
            child: Text(l.restart),
          ),
        ],
      );
    },
  );
  if (confirmed == true) {
    await onBeforeRestart?.call();
    chatCubit.setSandboxMode(mode);
  }
}

void showPermissionModeMenu(
  BuildContext context,
  ChatSessionCubit chatCubit, {
  Future<void> Function()? onBeforeRestart,
}) {
  final currentMode = chatCubit.state.permissionMode;
  final l = AppLocalizations.of(context);
  const purple = Color(0xFFBB86FC);
  final appColors = Theme.of(context).extension<AppColors>()!;
  final autoModeColor = Theme.of(context).brightness == Brightness.dark
      ? appColors.warningText
      : appColors.warningBubbleBorder;

  final modeDetails =
      <PermissionMode, ({IconData icon, String description, Color color})>{
        PermissionMode.defaultMode: (
          icon: Icons.tune,
          description: l.permissionDefaultDescription,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        PermissionMode.auto: (
          icon: Icons.auto_mode_outlined,
          description: chatCubit.isAntigravity
              ? l.permissionAutoDescriptionAntigravity
              : l.permissionAutoDescription,
          color: autoModeColor,
        ),
        PermissionMode.acceptEdits: (
          icon: Icons.edit_note,
          description: l.permissionAcceptEditsDescription,
          color: purple,
        ),
        PermissionMode.plan: (
          icon: Icons.assignment_outlined,
          description: l.permissionPlanDescription,
          color: Theme.of(context).extension<AppColors>()!.statusPlan,
        ),
        PermissionMode.bypassPermissions: (
          icon: Icons.flash_on,
          description: l.permissionBypassDescription,
          color: Theme.of(context).colorScheme.error,
        ),
      };

  void apply(PermissionMode mode) {
    if (mode == currentMode) return;
    HapticFeedback.lightImpact();
    if (chatCubit.appliesPermissionModeLive) {
      // No restart, so nothing to confirm.
      chatCubit.setPermissionMode(mode);
      return;
    }
    _confirmPermissionModeChange(
      context,
      chatCubit,
      mode,
      onBeforeRestart: onBeforeRestart,
    );
  }

  if (isDesktopPlatform) {
    showDesktopOptionPalette<PermissionMode>(
      context: context,
      title: 'Permission',
      current: currentMode,
      options: [
        for (final mode in chatCubit.selectablePermissionModes)
          PaletteOption(
            value: mode,
            key: ValueKey('permission_mode_option_${mode.value}'),
            label: mode.label,
            icon: modeDetails[mode]!.icon,
            description: modeDetails[mode]!.description,
            color: modeDetails[mode]!.color,
          ),
      ],
    ).then((mode) {
      if (mode != null && context.mounted) apply(mode);
    });
    return;
  }

  showModalBottomSheet(
    context: context,
    builder: (sheetContext) {
      final sheetCs = Theme.of(sheetContext).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Permission',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: sheetCs.onSurface,
                    ),
                  ),
                ),
              ),
              for (final mode in chatCubit.selectablePermissionModes)
                ListTile(
                  key: ValueKey('permission_mode_option_${mode.value}'),
                  leading: Icon(
                    modeDetails[mode]!.icon,
                    color: mode == currentMode
                        ? modeDetails[mode]!.color
                        : sheetCs.onSurfaceVariant,
                  ),
                  title: Text(mode.label),
                  subtitle: Text(
                    modeDetails[mode]!.description,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: mode == currentMode
                      ? Icon(
                          Icons.check,
                          color: modeDetails[mode]!.color,
                          size: 20,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    apply(mode);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _confirmPermissionModeChange(
  BuildContext context,
  ChatSessionCubit chatCubit,
  PermissionMode mode, {
  Future<void> Function()? onBeforeRestart,
}) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final cs = Theme.of(dialogContext).colorScheme;
      return _ConfirmOnEnter(
        // Never by Enter for the mode that drops every check.
        enabled: mode != PermissionMode.bypassPermissions,
        onConfirm: () => Navigator.pop(dialogContext, true),
        child: AlertDialog(
          title: Text(l.changePermissionModeTitle),
          content: Text(l.changePermissionModeBody(mode.label)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: mode == PermissionMode.bypassPermissions
                  ? FilledButton.styleFrom(backgroundColor: cs.error)
                  : null,
              child: Text(l.restart),
            ),
          ],
        ),
      );
    },
  );
  if (confirmed == true) {
    await onBeforeRestart?.call();
    chatCubit.setPermissionMode(mode);
  }
}

/// The tool's mark in front of the model name, in the tool's colour.
class _ModeBarProviderMark extends StatelessWidget {
  final Provider provider;

  const _ModeBarProviderMark(this.provider);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 4),
    child: ProviderIcon(
      provider,
      key: const ValueKey('mode_bar_provider_icon'),
      size: 12,
      color: providerStyleFor(context, provider).foreground,
    ),
  );
}

/// Model name and effort of the bar, in the tool's colour.
class _ModeBarModelLabel extends StatelessWidget {
  final Provider provider;
  final String label;
  final double maxWidth;

  /// Marks such as fast mode, between the tool's mark and the name.
  final List<Widget> indicators;

  const _ModeBarModelLabel({
    required this.provider,
    required this.label,
    this.maxWidth = 130,
    this.indicators = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeBarProviderMark(provider),
          ...indicators,
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: providerStyleFor(context, provider).foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A state of the bar shown as an icon alone. The state's name is the
/// tooltip, as the bar has no room for the text.
class _ModeBarStatusIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final String? shortcutId;

  const _ModeBarStatusIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    this.shortcutId,
  });

  @override
  Widget build(BuildContext context) => ShortcutTooltip(
    message: tooltip,
    shortcutId: shortcutId,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Icon(icon, size: 14, color: color),
    ),
  );
}

(IconData, String, Color) _permissionModeStyle(
  BuildContext context,
  PermissionMode mode,
) {
  final cs = Theme.of(context).colorScheme;
  const purple = Color(0xFFBB86FC);
  final appColors = Theme.of(context).extension<AppColors>()!;
  final autoModeColor = Theme.of(context).brightness == Brightness.dark
      ? appColors.warningText
      : appColors.warningBubbleBorder;
  return switch (mode) {
    PermissionMode.defaultMode => (Icons.tune, 'Default', cs.onSurfaceVariant),
    PermissionMode.auto => (Icons.auto_mode_outlined, 'Auto', autoModeColor),
    PermissionMode.acceptEdits => (Icons.edit_note, 'Edits', purple),
    PermissionMode.plan => (
      Icons.assignment_outlined,
      'Plan',
      appColors.statusPlan,
    ),
    PermissionMode.bypassPermissions => (Icons.flash_on, 'Bypass', cs.error),
  };
}

(IconData, String, Color) _sandboxModeStyle(
  SandboxMode mode,
  bool isClaude,
  ColorScheme cs,
) => switch (mode) {
  SandboxMode.on => (Icons.shield_outlined, 'Sandbox', cs.tertiary),
  SandboxMode.off =>
    isClaude
        ? (Icons.code, 'Standard', cs.onSurfaceVariant)
        : (Icons.warning_amber, 'No SB', cs.error),
};

CodexPermissionsMode _effectiveCodexPermissionsMode(
  CodexPermissionsMode? mode,
  CodexApprovalPolicy? approvalPolicy,
  String? approvalsReviewer,
) =>
    mode ??
    codexPermissionsModeFromSettings(
      approvalPolicy: approvalPolicy?.value,
      approvalsReviewer: approvalsReviewer,
      sandboxMode: null,
    );

/// Permission mode of a Claude or Antigravity session, as an icon.
class PermissionModeChip extends StatelessWidget {
  final PermissionMode currentMode;

  const PermissionModeChip({super.key, required this.currentMode});

  @override
  Widget build(BuildContext context) {
    final (icon, label, fg) = _permissionModeStyle(context, currentMode);
    return _ModeBarStatusIcon(
      icon: icon,
      color: fg,
      tooltip: 'Permission: $label',
      shortcutId: 'permission_mode',
    );
  }
}

/// Permissions of a Codex session, as an icon.
class ExecutionModeChip extends StatelessWidget {
  final ExecutionMode currentMode;
  final CodexApprovalPolicy? codexApprovalPolicy;
  final String? codexApprovalsReviewer;
  final CodexPermissionsMode? codexPermissionsMode;
  final Provider? provider;

  const ExecutionModeChip({
    super.key,
    required this.currentMode,
    this.codexApprovalPolicy,
    this.codexApprovalsReviewer,
    this.codexPermissionsMode,
    this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // Colors aligned with Claude Code CLI
    const purple = Color(0xFFBB86FC);

    final (IconData icon, String label, Color fg) = provider == Provider.codex
        ? _codexPermissionsChipStyle(
            _effectiveCodexPermissionsMode(
              codexPermissionsMode,
              codexApprovalPolicy,
              codexApprovalsReviewer,
            ),
            cs,
          )
        : switch (currentMode) {
            ExecutionMode.defaultMode => (
              Icons.tune,
              'Default',
              cs.onSurfaceVariant,
            ),
            ExecutionMode.acceptEdits => (Icons.edit_note, 'Edits', purple),
            ExecutionMode.fullAccess => (Icons.flash_on, 'Full', cs.error),
          };

    return _ModeBarStatusIcon(
      icon: icon,
      color: fg,
      tooltip: 'Permissions: $label',
      shortcutId: 'permission_mode',
    );
  }
}

class CodexModelChip extends StatelessWidget {
  final String model;
  final ReasoningEffort? reasoningEffort;
  final CodexSpeed speed;

  const CodexModelChip({
    super.key,
    required this.model,
    this.reasoningEffort,
    required this.speed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = codexModelDisplayName(model);
    final suffix = reasoningEffort == null ? '' : ' ${reasoningEffort!.label}';

    return _ModeBarModelLabel(
      provider: Provider.codex,
      label:
          '$label$suffix${speed != CodexSpeed.standard && speed != CodexSpeed.fast ? ' · ${speed.label}' : ''}',
      indicators: [
        if (speed != CodexSpeed.standard) ...[
          Icon(Icons.bolt, size: 13, color: cs.primary),
          const SizedBox(width: 2),
        ],
      ],
    );
  }
}

IconData _codexPermissionsIcon(CodexPermissionsMode mode) => switch (mode) {
  CodexPermissionsMode.defaultPermissions => Icons.back_hand_outlined,
  CodexPermissionsMode.autoReview => Icons.shield_outlined,
  CodexPermissionsMode.fullAccess => Icons.warning_amber_outlined,
  CodexPermissionsMode.custom => Icons.settings_outlined,
};

String _codexPermissionsSubtitle(
  CodexPermissionsMode mode,
  AppLocalizations l,
) => switch (mode) {
  CodexPermissionsMode.defaultPermissions => l.sandboxRestrictedDescription,
  CodexPermissionsMode.autoReview => l.codexAutoReviewDescription,
  CodexPermissionsMode.fullAccess => l.sandboxNativeCautionDescription,
  CodexPermissionsMode.custom => 'Codex uses permissions from config.toml',
};

(IconData, String, Color) _codexPermissionsChipStyle(
  CodexPermissionsMode mode,
  ColorScheme cs,
) => switch (mode) {
  CodexPermissionsMode.defaultPermissions => (
    _codexPermissionsIcon(mode),
    'Default',
    cs.onSurfaceVariant,
  ),
  CodexPermissionsMode.autoReview => (
    _codexPermissionsIcon(mode),
    'Auto Review',
    cs.primary,
  ),
  CodexPermissionsMode.fullAccess => (
    _codexPermissionsIcon(mode),
    'Full',
    cs.error,
  ),
  CodexPermissionsMode.custom => (
    _codexPermissionsIcon(mode),
    'Custom',
    cs.primary,
  ),
};

class AntigravityModelChip extends StatelessWidget {
  final String label;

  const AntigravityModelChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) => _ModeBarModelLabel(
    provider: Provider.antigravity,
    label: label,
    maxWidth: 170,
  );
}

class ClaudeModelChip extends StatelessWidget {
  final String label;
  final ClaudeEffort? effort;
  final bool fastMode;
  final bool ultracode;

  const ClaudeModelChip({
    super.key,
    required this.label,
    required this.effort,
    required this.fastMode,
    this.ultracode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final suffix = effort == null ? '' : ' ${effort!.label}';
    return _ModeBarModelLabel(
      provider: Provider.claude,
      label: '$label$suffix',
      indicators: [
        if (fastMode) ...[
          Icon(Icons.bolt, size: 13, color: cs.primary),
          const SizedBox(width: 2),
        ],
        if (ultracode) ...[
          Icon(
            Icons.account_tree_outlined,
            key: const ValueKey('claude_ultracode_indicator'),
            size: 13,
            color: cs.primary,
          ),
          const SizedBox(width: 2),
        ],
      ],
    );
  }
}

/// Plan mode of a Codex session, as an icon.
class PlanModeChip extends StatelessWidget {
  final bool enabled;

  const PlanModeChip({super.key, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final cs = Theme.of(context).colorScheme;
    return _ModeBarStatusIcon(
      icon: Icons.assignment_outlined,
      color: enabled
          ? appColors.statusPlan
          : cs.onSurfaceVariant.withValues(alpha: 0.45),
      tooltip: enabled ? 'Plan On' : 'Plan Off',
    );
  }
}

/// Sandbox of a Claude session, as an icon.
class SandboxModeChip extends StatelessWidget {
  final SandboxMode currentMode;
  final Provider? provider;

  const SandboxModeChip({super.key, required this.currentMode, this.provider});

  @override
  Widget build(BuildContext context) {
    final (icon, label, fg) = _sandboxModeStyle(
      currentMode,
      provider != Provider.codex,
      Theme.of(context).colorScheme,
    );
    return _ModeBarStatusIcon(
      icon: icon,
      color: fg,
      tooltip: label == 'Sandbox' ? 'Sandbox: On' : 'Sandbox: $label',
    );
  }
}

/// Lets Enter confirm a dialog on desktop, where the mode pickers are driven
/// by the keyboard.
///
/// Key repeats are ignored: the Enter that picked the mode in the palette is
/// often still held when the dialog appears, and must not confirm it unseen.
class _ConfirmOnEnter extends StatelessWidget {
  const _ConfirmOnEnter({
    required this.enabled,
    required this.onConfirm,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onConfirm;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled || !isDesktopPlatform) return child;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            onConfirm,
        const SingleActivator(
          LogicalKeyboardKey.numpadEnter,
          includeRepeats: false,
        ): onConfirm,
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
