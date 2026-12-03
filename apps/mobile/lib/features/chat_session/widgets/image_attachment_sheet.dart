import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'ios_image_paste_button.dart';

/// Image sources stay available while clipboard availability is being checked.
class ImageAttachmentSheet extends StatelessWidget {
  const ImageAttachmentSheet({
    super.key,
    required this.clipboardHasImage,
    required this.onGallery,
    required this.onClipboard,
    required this.onSketch,
    this.onNativeImage,
  });

  final Future<bool> clipboardHasImage;
  final VoidCallback onGallery;
  final VoidCallback onClipboard;
  final VoidCallback onSketch;
  final void Function(Uint8List bytes, String mimeType)? onNativeImage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (onNativeImage != null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IOSAttachmentActionButton(
                key: const ValueKey('attach_from_gallery'),
                icon: CupertinoIcons.photo_on_rectangle,
                label: l.selectFromGallery,
                onPressed: onGallery,
              ),
              const SizedBox(height: 10),
              IOSImagePasteButton(
                key: const ValueKey('attach_from_clipboard'),
                menuStyle: true,
                onImage: onNativeImage!,
                onLegacyPaste: onClipboard,
              ),
              const SizedBox(height: 10),
              IOSAttachmentActionButton(
                key: const ValueKey('attach_sketch'),
                icon: CupertinoIcons.scribble,
                label: l.drawSketch,
                onPressed: onSketch,
              ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const ValueKey('attach_from_gallery'),
            leading: const Icon(Icons.photo_library),
            title: Text(l.selectFromGallery),
            onTap: onGallery,
          ),
          FutureBuilder<bool>(
            future: clipboardHasImage,
            builder: (context, snapshot) => ListTile(
              key: const ValueKey('attach_from_clipboard'),
              leading: const Icon(Icons.content_paste),
              title: Text(l.pasteFromClipboard),
              enabled: snapshot.data == true,
              onTap: snapshot.data == true ? onClipboard : null,
            ),
          ),
          ListTile(
            key: const ValueKey('attach_sketch'),
            leading: const Icon(Icons.draw_outlined),
            title: Text(l.drawSketch),
            onTap: onSketch,
          ),
        ],
      ),
    );
  }
}
