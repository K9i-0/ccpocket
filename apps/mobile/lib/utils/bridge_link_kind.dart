/// How the app reaches the connected Bridge, guessed from its address.
enum BridgeLinkKind {
  /// Loopback: the Bridge runs on this device.
  local,

  /// Private address or a name of the local network.
  lan,

  /// Tailscale address (100.64.0.0/10, its IPv6 range, or a `.ts.net` name).
  tailscale,

  /// SSH tunnel (ends on loopback but leads to another machine).
  ssh,

  /// Anything else, such as a public host name. Shown without a route.
  other,
}

BridgeLinkKind bridgeLinkKindOf(String? url, {bool sshEnabled = false}) {
  if (url == null || url.isEmpty) return BridgeLinkKind.other;
  final uri = Uri.tryParse(
    url.replaceFirst('ws://', 'http://').replaceFirst('wss://', 'https://'),
  );
  final host = uri?.host.toLowerCase() ?? '';
  if (host.isEmpty) return BridgeLinkKind.other;

  final v4 = _parseIPv4(host);
  final v6 = v4 == null ? _parseIPv6(host) : null;
  final loopback =
      host == 'localhost' ||
      (v4 != null && v4[0] == 127) ||
      (v6 != null && v6.take(15).every((b) => b == 0) && v6[15] == 1);
  if (loopback) return sshEnabled ? BridgeLinkKind.ssh : BridgeLinkKind.local;

  if (v4 != null) {
    final a = v4[0];
    final b = v4[1];
    if (a == 100 && b >= 64 && b <= 127) return BridgeLinkKind.tailscale;
    if (a == 10 ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 168) ||
        (a == 169 && b == 254)) {
      return BridgeLinkKind.lan;
    }
    return BridgeLinkKind.other;
  }
  if (v6 != null) {
    // fd7a:115c:a1e0::/48 is Tailscale; the rest of fc00::/7 and fe80::/10
    // are local.
    const tailscale = [0xfd, 0x7a, 0x11, 0x5c, 0xa1, 0xe0];
    if (Iterable<int>.generate(6).every((i) => v6[i] == tailscale[i])) {
      return BridgeLinkKind.tailscale;
    }
    if ((v6[0] & 0xfe) == 0xfc || (v6[0] == 0xfe && (v6[1] & 0xc0) == 0x80)) {
      return BridgeLinkKind.lan;
    }
    return BridgeLinkKind.other;
  }

  if (host.endsWith('.ts.net')) return BridgeLinkKind.tailscale;
  // A bare name or mDNS name only resolves on the local network.
  if (!host.contains('.') || host.endsWith('.local')) return BridgeLinkKind.lan;
  return BridgeLinkKind.other;
}

List<int>? _parseIPv4(String host) {
  final parts = host.split('.');
  if (parts.length != 4) return null;
  final bytes = <int>[];
  for (final part in parts) {
    final value = int.tryParse(part);
    if (value == null || value < 0 || value > 255) return null;
    bytes.add(value);
  }
  return bytes;
}

List<int>? _parseIPv6(String host) {
  if (!host.contains(':')) return null;
  try {
    return Uri.parseIPv6Address(host.split('%').first);
  } on FormatException {
    return null;
  }
}
