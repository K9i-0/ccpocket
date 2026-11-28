import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/connect_deep_link_scope.dart';
import '../../../services/connection_url_parser.dart';
import '../../../widgets/app_toast.dart';

/// Reads plain text from the system clipboard on explicit user action.
typedef ClipboardTextReader = Future<String?> Function();

/// Default clipboard text reader. Must only be invoked from an explicit user
/// tap so iOS 16+ does not show unprompted paste permission alerts.
Future<String?> defaultClipboardTextReader() async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text;
}

/// Outcome of inspecting the clipboard for a CC Pocket Bridge connection link.
sealed class ClipboardConnectResult {
  const ClipboardConnectResult();
}

/// Clipboard contained a valid connection URL (`ccpocket://connect?...`,
/// `ws://...`, `wss://...`, or `host:port`).
class ClipboardConnectSuccess extends ClipboardConnectResult {
  const ClipboardConnectSuccess(this.params);

  final ConnectionParams params;
}

/// Clipboard had no text or could not be read.
class ClipboardConnectEmpty extends ClipboardConnectResult {
  const ClipboardConnectEmpty();
}

/// Clipboard text did not match any supported CC Pocket connection link format.
class ClipboardConnectInvalid extends ClipboardConnectResult {
  const ClipboardConnectInvalid();
}

/// Reads the clipboard once (on user tap) and parses connection parameters
/// using [ConnectionUrlParser.parse].
Future<ClipboardConnectResult> readConnectionParamsFromClipboard({
  ClipboardTextReader readClipboard = defaultClipboardTextReader,
}) async {
  String? rawText;
  try {
    rawText = await readClipboard();
  } catch (_) {
    return const ClipboardConnectEmpty();
  }

  if (rawText == null || rawText.trim().isEmpty) {
    return const ClipboardConnectEmpty();
  }

  final parsed = ConnectionUrlParser.parse(rawText);
  if (parsed is ConnectionParams) {
    return ClipboardConnectSuccess(parsed);
  }
  return const ClipboardConnectInvalid();
}

/// Handles a user-initiated "Connect from copied link" tap.
///
/// If the clipboard contains a valid Bridge connection link, forwards it to
/// [onConnect] (or [ConnectDeepLinkScope] if [onConnect] is omitted). Otherwise
/// shows a localized guidance toast via [AppToast].
Future<bool> handleClipboardConnect(
  BuildContext context, {
  ValueChanged<ConnectionParams>? onConnect,
  ClipboardTextReader readClipboard = defaultClipboardTextReader,
}) async {
  final result = await readConnectionParamsFromClipboard(
    readClipboard: readClipboard,
  );
  if (!context.mounted) return false;

  final l = AppLocalizations.of(context);
  switch (result) {
    case ClipboardConnectSuccess(:final params):
      if (onConnect != null) {
        onConnect(params);
      } else {
        ConnectDeepLinkScope.maybeOf(context)?.value = params;
      }
      return true;
    case ClipboardConnectEmpty():
      AppToast.maybeOf(context)?.show(l.clipboardConnectEmpty);
      return false;
    case ClipboardConnectInvalid():
      AppToast.maybeOf(context)?.show(l.clipboardConnectInvalid);
      return false;
  }
}
