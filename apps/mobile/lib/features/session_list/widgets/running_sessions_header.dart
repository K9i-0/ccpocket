import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

/// Header of the Running section of the session list: the status label and,
/// to its right, the plan usage summary. The usage settings preview renders
/// this same widget so it matches the list.
class RunningSessionsHeader extends StatelessWidget {
  final String label;
  final String emptyLabel;
  final Color color;
  final Widget? usageSummary;
  final bool showEmptyMessage;

  /// Whether this is the header of the session list itself, whose width is
  /// kept in [lastListWidth].
  final bool recordWidth;

  const RunningSessionsHeader({
    super.key,
    required this.label,
    required this.emptyLabel,
    required this.color,
    required this.usageSummary,
    required this.showEmptyMessage,
    this.recordWidth = false,
  });

  /// Width the header last had in the session list, for the settings preview.
  /// Null until the list has been laid out.
  static double? lastListWidth;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final hasUsage = usageSummary != null;
    final headerRow = Padding(
      padding: EdgeInsets.only(
        left: 2,
        top: hasUsage ? 0 : 10,
        bottom: hasUsage ? 0 : 6,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: hasUsage ? 44 : 24),
        child: Row(
          key: const ValueKey('running_sessions_header'),
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _RunningHeaderIcon(color: color, animate: !showEmptyMessage),
            const SizedBox(width: 4),
            Text(
              label,
              key: const ValueKey('running_sessions_header_label'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: color,
              ),
            ),
            if (hasUsage) ...[
              const SizedBox(width: 10),
              Expanded(child: SizedBox(height: 44, child: usageSummary!)),
            ],
          ],
        ),
      ),
    );

    final header = recordWidth
        ? LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth.isFinite) {
                lastListWidth = constraints.maxWidth;
              }
              return headerRow;
            },
          )
        : headerRow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        if (showEmptyMessage)
          Padding(
            padding: EdgeInsets.only(left: 4, top: hasUsage ? 0 : 4),
            child: Text(
              emptyLabel,
              key: const ValueKey('running_sessions_empty_message'),
              style: TextStyle(fontSize: 12, color: appColors.subtleText),
            ),
          ),
      ],
    );
  }
}

/// Glowing play icon for the Running section header, echoing the glow and
/// breathing cadence of `SessionStatusDot` on running cards.
class _RunningHeaderIcon extends StatefulWidget {
  final Color color;
  final bool animate;

  const _RunningHeaderIcon({required this.color, required this.animate});

  @override
  State<_RunningHeaderIcon> createState() => _RunningHeaderIconState();
}

class _RunningHeaderIconState extends State<_RunningHeaderIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnimation = Tween(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _syncAnimation() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (widget.animate && !disableAnimations) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
      }
      _pulseController.value = 1.0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(_RunningHeaderIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        final pulse = widget.animate ? _pulseAnimation.value : 0.88;
        final glowAlpha = widget.animate ? pulse * 0.65 : 0.4;
        return Icon(
          Icons.play_arrow_rounded,
          key: const ValueKey('running_sessions_header_icon'),
          size: 17,
          color: widget.color.withValues(alpha: pulse),
          shadows: [
            Shadow(
              color: widget.color.withValues(alpha: glowAlpha),
              blurRadius: 8,
            ),
            Shadow(
              color: widget.color.withValues(alpha: glowAlpha * 0.55),
              blurRadius: 3,
            ),
          ],
        );
      },
    );
  }
}
