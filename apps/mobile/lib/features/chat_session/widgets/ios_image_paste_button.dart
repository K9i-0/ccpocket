import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/ios_clipboard_image_availability.dart';
import '../../../widgets/app_toast.dart';

/// Height shared by `UIPasteControl` and sibling native-styled attachment buttons.
double iosAttachmentButtonHeight(BuildContext context) =>
    52 * MediaQuery.textScalerOf(context).scale(14) / 14;

/// Surface fill shared by `UIPasteControl` and sibling attachment buttons in the
/// attachment sheet so all choices read as a single native button stack.
Color iosAttachmentButtonBackgroundColor(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainer;

/// Capsule-shaped action button styled to match iOS's native `UIPasteControl`.
class IOSAttachmentActionButton extends StatelessWidget {
  const IOSAttachmentActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final effectiveEnabled = enabled && onPressed != null;
    final foregroundColor = effectiveEnabled
        ? colors.onSurface
        : colors.onSurface.withValues(alpha: 0.38);

    return SizedBox(
      width: double.infinity,
      height: iosAttachmentButtonHeight(context),
      child: Material(
        color: iosAttachmentButtonBackgroundColor(context),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: effectiveEnabled ? onPressed : null,
          customBorder: const StadiumBorder(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: foregroundColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: foregroundColor,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IOSImagePasteSheet extends StatelessWidget {
  const IOSImagePasteSheet({
    super.key,
    required this.onImage,
    required this.onLegacyPaste,
  });

  final void Function(Uint8List bytes, String mimeType) onImage;
  final VoidCallback onLegacyPaste;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            AppLocalizations.of(context).pasteImage,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IOSImagePasteButton(onImage: onImage, onLegacyPaste: onLegacyPaste),
      ],
    ),
  );
}

/// A genuine system paste control, not a Flutter button that reads the clipboard.
class IOSImagePasteButton extends StatefulWidget {
  const IOSImagePasteButton({
    super.key,
    required this.onImage,
    required this.onLegacyPaste,
    this.menuStyle = false,
  });

  final void Function(Uint8List bytes, String mimeType) onImage;
  final VoidCallback onLegacyPaste;
  final bool menuStyle;

  @override
  State<IOSImagePasteButton> createState() => _IOSImagePasteButtonState();
}

class _IOSImagePasteButtonState extends State<IOSImagePasteButton> {
  late final _supported = IOSClipboardImageAvailability.supportsPasteControl();
  MethodChannel? _channel;
  bool _delivered = false;

  void _onPlatformViewCreated(int id) {
    _channel?.setMethodCallHandler(null);
    _channel = MethodChannel('ccpocket/image_paste_button/$id')
      ..setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    // A dismissed sheet stays mounted during its reverse animation. Reject
    // results immediately so its callback cannot pop the underlying chat route.
    if (!mounted || _delivered || ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    switch (call.method) {
      case 'image':
        final args = call.arguments;
        if (args is Map &&
            args['bytes'] is Uint8List &&
            (args['bytes'] as Uint8List).isNotEmpty &&
            const {
              'image/gif',
              'image/webp',
              'image/png',
              'image/jpeg',
            }.contains(args['mimeType'])) {
          _delivered = true;
          widget.onImage(
            args['bytes'] as Uint8List,
            args['mimeType'] as String,
          );
        } else {
          _showError();
        }
      case 'error':
        _showError();
      default:
        throw MissingPluginException(
          'Unknown image paste event: ${call.method}',
        );
    }
  }

  void _showError() {
    AppToast.of(context)
        .show(AppLocalizations.of(context).failedToReadClipboard);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final buttonBackground = widget.menuStyle
        ? iosAttachmentButtonBackgroundColor(context)
        : colors.primary;
    final buttonForeground = widget.menuStyle
        ? colors.onSurface
        : colors.onPrimary;
    final padding = widget.menuStyle
        ? EdgeInsets.zero
        : const EdgeInsets.fromLTRB(16, 8, 16, 16);

    return FutureBuilder<bool>(
      future: _supported,
      builder: (context, snapshot) {
        if (snapshot.data == false) {
          return Padding(
            padding: padding,
            child: IOSAttachmentActionButton(
              icon: CupertinoIcons.doc_on_clipboard,
              label: AppLocalizations.of(context).pasteFromClipboard,
              onPressed: widget.onLegacyPaste,
            ),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: padding,
            child: IOSAttachmentActionButton(
              icon: CupertinoIcons.doc_on_clipboard,
              label: AppLocalizations.of(context).failedToReadClipboard,
              onPressed: null,
              enabled: false,
            ),
          );
        }
        return Padding(
          padding: padding,
          child: SizedBox(
            width: double.infinity,
            height: iosAttachmentButtonHeight(context),
            child: snapshot.data == true
                ? UiKitView(
                    key: const ValueKey('ios_image_paste_button'),
                    viewType: 'ccpocket/image_paste_button',
                    creationParamsCodec: const StandardMessageCodec(),
                    creationParams: {
                      'backgroundColor': buttonBackground.toARGB32(),
                      'foregroundColor': buttonForeground.toARGB32(),
                      'menuStyle': widget.menuStyle,
                      'dark': theme.brightness == Brightness.dark,
                    },
                    onPlatformViewCreated: _onPlatformViewCreated,
                  )
                : DecoratedBox(
                    decoration: ShapeDecoration(
                      color: buttonBackground,
                      shape: const StadiumBorder(),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
