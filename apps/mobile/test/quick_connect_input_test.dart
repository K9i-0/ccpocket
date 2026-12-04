import 'package:ccpocket/features/session_list/services/quick_connect_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseQuickConnectInput', () {
    // input -> (target, label, token)
    final accepted = <String, (String, String, String?)>{
      'sozoro://connect?url=ws%3A%2F%2F192.168.1.5%3A8765&token=abc': (
        'ws://192.168.1.5:8765',
        '192.168.1.5:8765',
        'abc',
      ),
      'ccpocket://connect?url=ws%3A%2F%2F192.168.1.5%3A8765&token=abc': (
        'ws://192.168.1.5:8765',
        '192.168.1.5:8765',
        'abc',
      ),
      'ccpocket://connect?url=wss://bridge.example.com': (
        'wss://bridge.example.com',
        'bridge.example.com',
        null,
      ),
      'ccpocket://connect?url=ws%3A%2F%2Fh%3A1%3Ftoken%3Dinner': (
        'ws://h:1',
        'h:1',
        'inner',
      ),
      'ws://10.0.0.2:8765': ('ws://10.0.0.2:8765', '10.0.0.2:8765', null),
      'wss://bridge.example.com/': (
        'wss://bridge.example.com',
        'bridge.example.com',
        null,
      ),
      'ws://10.0.0.2:8765?token=secret': (
        'ws://10.0.0.2:8765',
        '10.0.0.2:8765',
        'secret',
      ),
      'wss://example.com/bridge?token=secret&x=1': (
        'wss://example.com/bridge?x=1',
        'example.com',
        'secret',
      ),
      'http://10.0.0.2:8765': ('ws://10.0.0.2:8765', '10.0.0.2:8765', null),
      'https://bridge.example.com': (
        'wss://bridge.example.com',
        'bridge.example.com',
        null,
      ),
      'ws://[fe80::1]:8765': ('ws://[fe80::1]:8765', '[fe80::1]:8765', null),
      '10.0.0.2:8765': ('10.0.0.2:8765', '10.0.0.2:8765', null),
      'studio.local': ('studio.local', 'studio.local', null),
      'my-mac': ('my-mac', 'my-mac', null),
      '[fe80::1]:8765': ('[fe80::1]:8765', '[fe80::1]:8765', null),
      '[::1]': ('[::1]', '[::1]', null),
      '  10.0.0.2:8765 \n': ('10.0.0.2:8765', '10.0.0.2:8765', null),
    };

    for (final entry in accepted.entries) {
      test('accepts ${entry.key.trim()}', () {
        final parsed = parseQuickConnectInput(entry.key);
        expect(parsed, isNotNull);
        expect(parsed!.target, entry.value.$1);
        expect(parsed.label, entry.value.$2);
        expect(parsed.token, entry.value.$3);
        expect(parsed.target, isNot(contains('token')));
        expect(parsed.label, isNot(contains('token')));
      });
    }

    for (final input in [
      '',
      '   ',
      'sozoro://session/abc123',
      'ccpocket://connect',
      'ccpocket://connect?url=ftp://host',
      'ftp://host:21',
      'host:port',
      'host:0',
      'host:70000',
      'host:80:90',
      'two words',
      'ws://',
      '[fe80::1',
      '[fe80::1]x',
      'host/path',
    ]) {
      test('rejects "$input"', () {
        expect(parseQuickConnectInput(input), isNull);
      });
    }
  });
}
