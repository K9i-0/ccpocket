import 'package:ccpocket/utils/bridge_link_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classifies Bridge addresses by route', () {
    const cases = {
      'ws://localhost:8765': BridgeLinkKind.local,
      'ws://127.0.0.1:8766': BridgeLinkKind.local,
      'ws://[::1]:8765': BridgeLinkKind.local,
      'ws://192.168.1.20:8765': BridgeLinkKind.lan,
      'ws://10.0.0.5:8765': BridgeLinkKind.lan,
      'ws://172.20.1.1:8765': BridgeLinkKind.lan,
      'ws://macbook.local:8765': BridgeLinkKind.lan,
      'ws://macbook:8765': BridgeLinkKind.lan,
      'ws://[fe80::1]:8765': BridgeLinkKind.lan,
      'ws://100.101.102.103:8765': BridgeLinkKind.tailscale,
      'wss://mac.tail1234.ts.net': BridgeLinkKind.tailscale,
      'ws://[fd7a:115c:a1e0::1]:8765': BridgeLinkKind.tailscale,
      'ws://100.1.2.3:8765': BridgeLinkKind.other,
      'ws://172.32.0.1:8765': BridgeLinkKind.other,
      'wss://bridge.example.com': BridgeLinkKind.other,
      '': BridgeLinkKind.other,
    };
    cases.forEach((url, kind) {
      expect(bridgeLinkKindOf(url), kind, reason: url);
    });
    expect(bridgeLinkKindOf(null), BridgeLinkKind.other);
  });

  test('an SSH tunnel ends on loopback but is not local', () {
    expect(
      bridgeLinkKindOf('ws://127.0.0.1:8765', sshEnabled: true),
      BridgeLinkKind.ssh,
    );
    expect(
      bridgeLinkKindOf('ws://192.168.1.20:8765', sshEnabled: true),
      BridgeLinkKind.lan,
    );
  });
}
