import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/models/usage_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _claude = UsageInfo(
  provider: 'claude',
  fiveHour: UsageWindow(utilization: 20, resetsAt: ''),
);

const _codex = UsageInfo(
  provider: 'codex',
  fiveHour: UsageWindow(utilization: 30, resetsAt: ''),
);

const _agyGemini = UsageInfo(
  provider: 'antigravity',
  label: 'Gemini Models',
  fiveHour: UsageWindow(utilization: 10, resetsAt: ''),
);

const _agyOthers = UsageInfo(
  provider: 'antigravity',
  label: 'Claude and GPT models',
  fiveHour: UsageWindow(utilization: 40, resetsAt: ''),
);

void main() {
  group('usage_visibility helpers', () {
    test('matches exact usageKey and provider-wide keys', () {
      expect(isUsageInfoHidden(_codex, const {'codex'}), isTrue);
      expect(isUsageInfoHidden(_claude, const {'codex'}), isFalse);
      expect(
        isUsageInfoHidden(_agyOthers, const {
          'antigravity:Claude and GPT models',
        }),
        isTrue,
      );
      expect(
        isUsageInfoHidden(_agyGemini, const {
          'antigravity:Claude and GPT models',
        }),
        isFalse,
      );
      expect(isUsageInfoHidden(_agyGemini, const {'antigravity'}), isTrue);
      expect(isUsageInfoHidden(_agyOthers, const {'antigravity'}), isTrue);
    });

    test('formats persisted usage keys for display', () {
      expect(usageKeyDisplayLabel('claude'), 'Claude');
      expect(usageKeyDisplayLabel('codex'), 'Codex');
      expect(usageKeyDisplayLabel('antigravity'), 'Antigravity');
      expect(
        usageKeyDisplayLabel('antigravity:Gemini Models'),
        'Antigravity · Gemini',
      );
      expect(
        usageKeyDisplayLabel('antigravity:Claude and GPT models'),
        'Antigravity · Claude · GPT',
      );
    });

    test(
      'builds toggleable items in provider order and preserves hidden keys',
      () {
        final items = buildUsageVisibilityItems(
          providers: const [_agyOthers, _codex, _claude, _agyGemini],
          hiddenUsageKeys: const {'antigravity'},
          hasAntigravityCatalog: true,
        );

        // Provider-wide 'antigravity' key is omitted because individual groups
        // are present.
        expect(items.map((item) => item.key).toList(), [
          'claude',
          'codex',
          'antigravity:Claude and GPT models',
          'antigravity:Gemini Models',
        ]);
        expect(items.map((item) => item.label).toList(), [
          'Claude',
          'Codex',
          'Antigravity · Claude · GPT',
          'Antigravity · Gemini',
        ]);
      },
    );

    test('includes Antigravity fallback item when catalog exists without usage rows', () {
      final items = buildUsageVisibilityItems(
        providers: const [_claude],
        hiddenUsageKeys: const {},
        hasAntigravityCatalog: true,
      );

      expect(items.map((item) => item.key).toList(), ['claude', 'antigravity']);
    });

    test(
      'includes stale persisted hidden keys so users can re-enable them',
      () {
        final items = buildUsageVisibilityItems(
          providers: const [_claude],
          hiddenUsageKeys: const {'codex', 'antigravity:Claude and GPT models'},
          hasAntigravityCatalog: false,
        );

        expect(items.map((item) => item.key).toList(), [
          'claude',
          'antigravity:Claude and GPT models',
          'codex',
        ]);
      },
    );

    test('replaces provider-wide hide key when editing per-group items', () {
      final items = buildUsageVisibilityItems(
        providers: const [_claude, _agyGemini, _agyOthers],
        hiddenUsageKeys: const {'antigravity'},
        hasAntigravityCatalog: true,
      );

      final updated = computeUpdatedHiddenUsageKeys(
        items: items,
        visibleKeys: const {'claude', 'antigravity:Gemini Models'},
        previousHiddenKeys: const {'antigravity'},
      );

      expect(updated, {'antigravity:Claude and GPT models'});
    });
  });

  group('SettingsCubit hiddenUsageKeys persistence', () {
    test('persists and reloads hiddenUsageKeys', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final cubit = SettingsCubit(prefs);
      expect(cubit.state.hiddenUsageKeys, isEmpty);

      cubit.setHiddenUsageKeys(const {
        'codex',
        'antigravity:Claude and GPT models',
      });
      expect(cubit.state.hiddenUsageKeys, {
        'codex',
        'antigravity:Claude and GPT models',
      });
      await cubit.close();

      final reloaded = SettingsCubit(prefs);
      expect(reloaded.state.hiddenUsageKeys, {
        'codex',
        'antigravity:Claude and GPT models',
      });

      reloaded.setHiddenUsageKeys(const {});
      expect(reloaded.state.hiddenUsageKeys, isEmpty);
      await reloaded.close();

      final cleared = SettingsCubit(prefs);
      expect(cleared.state.hiddenUsageKeys, isEmpty);
      await cleared.close();
    });
  });
}
