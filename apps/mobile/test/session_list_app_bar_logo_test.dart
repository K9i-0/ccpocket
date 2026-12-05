import 'package:ccpocket/features/session_list/widgets/connect_form.dart';
import 'package:ccpocket/features/session_list/widgets/session_list_app_bar.dart';
import 'package:ccpocket/features/settings/widgets/logo_style_tile.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/logo_style.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/sozoro_logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget home, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.darkTheme,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

Widget _sliver(Widget child) => CustomScrollView(slivers: [child]);

SozoroLogoLook _lookOf(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(SozoroLogo),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as SozoroLogoPainter).look;
}

void main() {
  testWidgets('shows the logo instead of the app name', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _sliver(
          SessionListSliverAppBar(onTitleTap: () {}, onDisconnect: () {}),
        ),
      ),
    );

    final l = AppLocalizations.of(
      tester.element(find.byType(SessionListSliverAppBar)),
    );
    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(find.text(l.appTitle), findsNothing);
    expect(find.bySemanticsLabel(l.appTitle), findsOneWidget);
    expect(find.text(l.supporterTitle), findsNothing);
  });

  testWidgets('shows the Bridge name next to the logo', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        _sliver(
          SessionListSliverAppBar(
            onTitleTap: () => taps++,
            onDisconnect: () {},
            bridgeLabel: 'MacBook Pro',
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(find.text('MacBook Pro'), findsOneWidget);
    await tester.tap(find.byType(SozoroLogo));
    expect(taps, 1);
  });

  testWidgets('shows the connection status under the Bridge name', (
    tester,
  ) async {
    Widget header({required bool reconnecting}) => _wrap(
      _sliver(
        SessionListSliverAppBar(
          onTitleTap: () {},
          onDisconnect: () {},
          bridgeLabel: 'MacBook Pro',
          statusLabel: reconnecting ? 'Reconnecting' : 'Connected over LAN',
          reconnecting: reconnecting,
        ),
      ),
    );

    await tester.pumpWidget(header(reconnecting: false));
    expect(find.text('MacBook Pro'), findsOneWidget);
    expect(find.text('Connected over LAN'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpWidget(header(reconnecting: true));
    expect(find.text('Reconnecting'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the status alone when the Bridge name is hidden', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        _sliver(
          SessionListSliverAppBar(
            onTitleTap: () {},
            onDisconnect: () {},
            statusLabel: 'Connected over LAN',
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(find.text('Connected over LAN'), findsOneWidget);
  });

  testWidgets('does not repeat the Bridge name beside the Bridge menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        _sliver(
          SessionListSliverAppBar(
            onTitleTap: () {},
            onDisconnect: () {},
            bridgeLabel: 'MacBook Pro',
            showActions: false,
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(find.text('MacBook Pro'), findsOneWidget);
  });

  testWidgets('pane header shows the logo and the Bridge name', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SessionListPaneHeader(
            onTitleTap: () {},
            onOpenSettings: () {},
            bridgeLabel: 'MacBook Pro',
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(find.text('MacBook Pro'), findsOneWidget);
  });

  testWidgets('pane header hides the logo while disconnected', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SessionListPaneHeader(
            onTitleTap: () {},
            onOpenSettings: () {},
            showLogo: false,
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsNothing);
    expect(find.byKey(const ValueKey('settings_button')), findsOneWidget);
  });

  testWidgets('connect screen shows the logo above the title', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: ConnectForm(
            onScanQrCode: () {},
            logoStyle: LogoStyle.mono,
            onLogoTap: () => taps++,
          ),
        ),
      ),
    );

    expect(find.byType(SozoroLogo), findsOneWidget);
    expect(_lookOf(tester), SozoroLogoLook.mono);
    expect(find.byIcon(Icons.terminal), findsNothing);
    await tester.tap(find.byKey(const ValueKey('connect_hero_logo')));
    expect(taps, 1);
  });

  group('logo style', () {
    Future<void> pumpLogo(
      WidgetTester tester,
      LogoStyle style,
      ThemeData theme,
    ) {
      return tester.pumpWidget(
        _wrap(
          Scaffold(body: SozoroLogo(style: style)),
          theme: theme,
        ),
      );
    }

    testWidgets('standard glows on dark and uses theme colors on light', (
      tester,
    ) async {
      await pumpLogo(tester, LogoStyle.standard, AppTheme.darkTheme);
      expect(_lookOf(tester), SozoroLogoLook.glow);

      await pumpLogo(tester, LogoStyle.standard, AppTheme.lightTheme);
      await tester.pumpAndSettle();
      expect(_lookOf(tester), SozoroLogoLook.themeColor);
    });

    testWidgets('theme color and mono keep their look on both themes', (
      tester,
    ) async {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        await pumpLogo(tester, LogoStyle.themeColor, theme);
        await tester.pumpAndSettle();
        expect(_lookOf(tester), SozoroLogoLook.themeColor);

        await pumpLogo(tester, LogoStyle.mono, theme);
        await tester.pumpAndSettle();
        expect(_lookOf(tester), SozoroLogoLook.mono);
      }
    });

    testWidgets('the settings tile reports the tapped style', (tester) async {
      LogoStyle? picked;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: LogoStyleTile(
              value: LogoStyle.standard,
              onChanged: (style) => picked = style,
            ),
          ),
        ),
      );

      expect(find.byType(SozoroLogo), findsNWidgets(3));
      await tester.tap(find.byKey(const ValueKey('logo_style_option_mono')));
      expect(picked, LogoStyle.mono);
    });

    test('unknown ids fall back to standard', () {
      expect(logoStyleFromId('theme_color'), LogoStyle.themeColor);
      expect(logoStyleFromId('mono'), LogoStyle.mono);
      expect(logoStyleFromId(null), LogoStyle.standard);
      expect(logoStyleFromId('neon'), LogoStyle.standard);
    });
  });
}
