import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

import '../utils/platform_helper.dart';

/// Saves bytes to a location the user picks in the desktop save dialog.
class FileSaveService {
  static bool get supported => !kIsWeb && isDesktopPlatform;

  /// Replaces the save dialog in tests. Returns the chosen path, or null when
  /// the user cancels.
  @visibleForTesting
  static Future<String?> Function(String suggestedName)? debugPickLocation;

  /// Returns false when the user cancels the dialog.
  static Future<bool> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final pick = debugPickLocation;
    final path = pick != null
        ? await pick(fileName)
        : (await getSaveLocation(suggestedName: fileName))?.path;
    if (path == null) return false;
    await XFile.fromData(
      bytes,
      mimeType: mimeType,
      name: fileName,
    ).saveTo(path);
    return true;
  }
}
