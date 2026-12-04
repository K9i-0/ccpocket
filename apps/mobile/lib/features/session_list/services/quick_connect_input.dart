import '../../../services/connection_url_parser.dart';

/// What the one-field "connect to a machine" sheet understood from its input.
class QuickConnectTarget {
  const QuickConnectTarget({
    required this.target,
    required this.label,
    this.token,
  });

  /// Value to hand to the connection flow: a `ws://` / `wss://` URL when the
  /// input named a transport, otherwise `host` or `host:port` so the flow
  /// picks the transport itself. Never contains the API key.
  final String target;

  /// `host` or `host:port`, safe to show on screen.
  final String label;

  /// API key carried by the input, if any.
  final String? token;

  bool get hasToken => token != null;
}

final _hostPattern = RegExp(r'^[\w.\-]+$');
final _bracketedIpv6Pattern = RegExp(
  r'^\[[0-9a-fA-F:.%\w]*:[0-9a-fA-F:.%\w]*\]$',
);

/// Reads a pairing link, a Bridge URL, or a bare address.
///
/// Accepts `sozoro://connect?...` (and legacy `ccpocket://`), `ws://`,
/// `wss://`, `http://`, `https://`, `host:port`, `host`, and bracketed IPv6.
/// A `token` query parameter is moved into [QuickConnectTarget.token].
/// Returns null when the input is not a connection target.
QuickConnectTarget? parseQuickConnectInput(String raw) {
  final input = raw.trim();
  if (input.isEmpty || input.contains(RegExp(r'\s'))) return null;

  if (input.startsWith('sozoro://') || input.startsWith('ccpocket://')) {
    final parsed = ConnectionUrlParser.parse(input);
    if (parsed is! ConnectionParams) return null;
    final inner = _fromUrl(parsed.serverUrl);
    if (inner == null) return null;
    return QuickConnectTarget(
      target: inner.target,
      label: inner.label,
      token: parsed.token ?? inner.token,
    );
  }

  if (input.contains('://')) return _fromUrl(input);

  // Bare `host`, `host:port`, `[v6]`, `[v6]:port`.
  final String host;
  final String? portText;
  if (input.startsWith('[')) {
    final close = input.indexOf(']');
    if (close == -1) return null;
    host = input.substring(0, close + 1);
    final rest = input.substring(close + 1);
    if (rest.isEmpty) {
      portText = null;
    } else if (rest.startsWith(':')) {
      portText = rest.substring(1);
    } else {
      return null;
    }
    if (!_bracketedIpv6Pattern.hasMatch(host)) return null;
  } else {
    final colon = input.indexOf(':');
    host = colon == -1 ? input : input.substring(0, colon);
    portText = colon == -1 ? null : input.substring(colon + 1);
    if (!_hostPattern.hasMatch(host)) return null;
  }
  if (portText != null &&
      (!RegExp(r'^\d+$').hasMatch(portText) ||
          !_isValidPort(int.tryParse(portText)))) {
    return null;
  }
  return QuickConnectTarget(target: input, label: input);
}

QuickConnectTarget? _fromUrl(String value) {
  final Uri uri;
  try {
    uri = Uri.parse(value);
  } on FormatException {
    return null;
  }
  final scheme = switch (uri.scheme) {
    'ws' || 'http' => 'ws',
    'wss' || 'https' => 'wss',
    _ => null,
  };
  if (scheme == null || uri.host.isEmpty) return null;
  if (uri.hasPort && !_isValidPort(uri.port)) return null;

  final query = Map<String, String>.of(uri.queryParameters);
  final token = query.remove('token');
  final target = Uri(
    scheme: scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: uri.path == '/' ? '' : uri.path,
    queryParameters: query.isEmpty ? null : query,
  );
  final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
  return QuickConnectTarget(
    target: target.toString(),
    label: uri.hasPort ? '$host:${uri.port}' : host,
    token: (token != null && token.isNotEmpty) ? token : null,
  );
}

bool _isValidPort(int? port) => port != null && port > 0 && port <= 65535;
