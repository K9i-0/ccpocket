import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/image_paste_shortcut.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/utils/diff_parser.dart';
import 'package:ccpocket/widgets/chat_input_bar.dart';
import 'package:ccpocket/widgets/frosted_composer.dart';
import 'package:ccpocket/widgets/ios_image_paste_context_menu.dart';

void main() {
  const nativePasteBridgeChannel = MethodChannel(
    'ccpocket/native_paste_bridge',
  );
  late TextEditingController inputController;

  setUp(() {
    inputController = TextEditingController();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativePasteBridgeChannel, (_) async => null);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativePasteBridgeChannel, null);
    inputController.dispose();
  });

  Future<void> sendNativePaste(String text) async {
    final data = const StandardMethodCodec().encodeMethodCall(
      MethodCall('nativePaste', text),
    );
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage('ccpocket/native_paste_bridge', data, (_) {});
  }

  Widget buildSubject({
    ProcessStatus status = ProcessStatus.idle,
    bool hasInputText = false,
    bool isInputEmpty = true,
    bool isVoiceAvailable = false,
    bool isRecording = false,
    VoidCallback? onSend,
    VoidCallback? onStop,
    VoidCallback? onInterrupt,
    VoidCallback? onToggleVoice,
    VoidCallback? onAttachImage,
    VoidCallback? onShowAttachmentOptions,
    List<({Uint8List bytes, String mimeType})> attachedImages = const [],
    Set<int> editableSketchIndices = const {},
    ValueChanged<int>? onEditSketch,
    ValueChanged<Uint8List>? onAnnotateImage,
    VoidCallback? onIndent,
    VoidCallback? onDedent,
    bool canDedent = true,
    VoidCallback? onSlashCommand,
    VoidCallback? onMention,
    VoidCallback? onSkillButton,
    bool isInMentionContext = false,
    ComposerSkillButton? skillButton,
    DiffSelection? attachedDiffSelection,
    Future<bool> Function()? onPasteImage,
    Future<void> Function()? onPasteImageFromContextMenu,
    void Function(Uint8List bytes, String mimeType)? onNativePasteImage,
    Future<bool> Function()? hasImageInClipboard,
    bool supportsShowingSystemContextMenu = false,
    ImagePasteShortcut imagePasteShortcut = ImagePasteShortcut.ctrlV,
    KeyEventResult Function(KeyEvent event)? onCompletionKeyEvent,
    bool frosted = false,
  }) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: MediaQuery(
        data: MediaQueryData(
          supportsShowingSystemContextMenu: supportsShowingSystemContextMenu,
        ),
        child: Scaffold(
          body: FrostedComposer(
            enabled: frosted,
            child: ChatInputBar(
              inputController: inputController,
              status: status,
              hasInputText: hasInputText,
              isInputEmpty: isInputEmpty,
              isVoiceAvailable: isVoiceAvailable,
              isRecording: isRecording,
              onSend: onSend ?? () {},
              onStop: onStop ?? () {},
              onInterrupt: onInterrupt ?? () {},
              onToggleVoice: onToggleVoice ?? () {},
              onAttachImage: onAttachImage,
              onShowAttachmentOptions: onShowAttachmentOptions,
              attachedImages: attachedImages,
              editableSketchIndices: editableSketchIndices,
              onEditSketch: onEditSketch,
              onAnnotateImage: onAnnotateImage,
              onIndent: onIndent ?? () {},
              onDedent: onDedent ?? () {},
              canDedent: canDedent,
              onSlashCommand: onSlashCommand ?? () {},
              onMention: onMention ?? () {},
              onSkillButton: onSkillButton,
              isInMentionContext: isInMentionContext,
              skillButton: skillButton,
              attachedDiffSelection: attachedDiffSelection,
              onPasteImage: onPasteImage,
              onPasteImageFromContextMenu: onPasteImageFromContextMenu,
              onNativePasteImage: onNativePasteImage,
              hasImageInClipboard: hasImageInClipboard,
              imagePasteShortcut: imagePasteShortcut,
              onCompletionKeyEvent: onCompletionKeyEvent,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> probeClipboardForLongPress(WidgetTester tester) async {
    final listener = tester.widget<Listener>(
      find.byKey(const ValueKey('message_input_clipboard_listener')),
    );
    listener.onPointerDown?.call(const PointerDownEvent());
    await tester.pump();
  }

  group('ChatInputBar', () {
    testWidgets('switching to frosted glass keeps the text field and focus', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.showKeyboard(find.byType(TextField));
      final editable = tester.state(find.byType(EditableText));

      await tester.pumpWidget(buildSubject(frosted: true));
      expect(tester.state(find.byType(EditableText)), same(editable));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );

      await tester.pumpWidget(buildSubject());
      expect(tester.state(find.byType(EditableText)), same(editable));
    });

    testWidgets('photo preview offers drawing without replacing zoom or text', (
      tester,
    ) async {
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
      );
      Uint8List? selected;
      inputController.text = 'Change this area';
      await tester.pumpWidget(
        buildSubject(
          attachedImages: [(bytes: bytes, mimeType: 'image/png')],
          onAnnotateImage: (image) => selected = image,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('attached_image_0')));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(selected, isNull);
      await tester.tap(find.byKey(const ValueKey('annotate_image_button')));
      await tester.pumpAndSettle();
      expect(identical(selected, bytes), isTrue);
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(inputController.text, 'Change this area');
    });

    testWidgets('attachment long press opens options without picking images', (
      tester,
    ) async {
      var picked = 0;
      var options = 0;
      await tester.pumpWidget(
        buildSubject(
          onAttachImage: () => picked++,
          onShowAttachmentOptions: () => options++,
        ),
      );
      await tester.longPress(find.byKey(const ValueKey('attach_image_button')));
      await tester.pumpAndSettle();
      expect(options, 1);
      expect(picked, 0);
      await tester.tap(find.byKey(const ValueKey('attach_image_button')));
      expect(picked, 1);
      expect(options, 1);
    });

    testWidgets('sketch thumbnail opens editor and keeps composer text', (
      tester,
    ) async {
      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
      );
      inputController.text = 'Use this composition';
      int? editedIndex;
      await tester.pumpWidget(
        buildSubject(
          hasInputText: true,
          attachedImages: [(bytes: bytes, mimeType: 'image/png')],
          editableSketchIndices: {0},
          onEditSketch: (index) => editedIndex = index,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('attached_image_0')));
      expect(editedIndex, 0);
      expect(inputController.text, 'Use this composition');
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('shows send button when text is present', (tester) async {
      await tester.pumpWidget(buildSubject(hasInputText: true));

      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('stop_button')), findsNothing);
      expect(find.byKey(const ValueKey('voice_button')), findsNothing);
    });

    testWidgets('shows stop button when running and no text', (tester) async {
      await tester.pumpWidget(buildSubject(status: ProcessStatus.running));

      expect(find.byKey(const ValueKey('stop_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('send_button')), findsNothing);
    });

    testWidgets('shows voice button when idle, no text, and voice available', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(isVoiceAvailable: true));

      expect(find.byKey(const ValueKey('voice_button')), findsOneWidget);
      // Voice button is now in left toolbar, send button always shown on right
      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('stop_button')), findsNothing);
    });

    testWidgets('shows send button when idle, no text, no voice', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
    });

    testWidgets('voice button stays visible when text present', (tester) async {
      await tester.pumpWidget(
        buildSubject(hasInputText: true, isVoiceAvailable: true),
      );

      // Both voice (left toolbar) and send (right) are visible
      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('voice_button')), findsOneWidget);
    });

    testWidgets('send callback fires on button tap', (tester) async {
      var sent = false;
      await tester.pumpWidget(
        buildSubject(hasInputText: true, onSend: () => sent = true),
      );

      await tester.tap(find.byKey(const ValueKey('send_button')));
      expect(sent, isTrue);
    });

    testWidgets('interrupt callback fires on stop button tap', (tester) async {
      var interrupted = false;
      await tester.pumpWidget(
        buildSubject(
          status: ProcessStatus.running,
          onInterrupt: () => interrupted = true,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('stop_button')));
      expect(interrupted, isTrue);
    });

    testWidgets('stop callback fires on long press', (tester) async {
      var stopped = false;
      await tester.pumpWidget(
        buildSubject(
          status: ProcessStatus.running,
          onStop: () => stopped = true,
        ),
      );

      await tester.longPress(find.byKey(const ValueKey('stop_button')));
      expect(stopped, isTrue);
    });

    testWidgets('indent button fires callback', (tester) async {
      var indented = false;
      await tester.pumpWidget(buildSubject(onIndent: () => indented = true));

      await tester.tap(find.byKey(const ValueKey('indent_button')));
      expect(indented, isTrue);
    });

    testWidgets('dedent button fires callback when enabled', (tester) async {
      var dedented = false;
      await tester.pumpWidget(
        buildSubject(
          isInputEmpty: false,
          onDedent: () => dedented = true,
          canDedent: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('dedent_button')));
      expect(dedented, isTrue);
    });

    testWidgets('dedent button is disabled when canDedent is false', (
      tester,
    ) async {
      var dedented = false;
      await tester.pumpWidget(
        buildSubject(
          isInputEmpty: false,
          onDedent: () => dedented = true,
          canDedent: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('dedent_button')));
      expect(dedented, isFalse);
    });

    testWidgets('voice toggle callback fires', (tester) async {
      var toggled = false;
      await tester.pumpWidget(
        buildSubject(
          isVoiceAvailable: true,
          onToggleVoice: () => toggled = true,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('voice_button')));
      expect(toggled, isTrue);
    });

    Tooltip skillButtonTooltip(WidgetTester tester) => tester.widget<Tooltip>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('skill_button')),
            matching: find.byType(Tooltip),
          )
          .first,
    );

    testWidgets('hides the skill button without a spec', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byKey(const ValueKey('skill_button')), findsNothing);
    });

    testWidgets('Codex skill button shows \$ for skills and apps', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        buildSubject(
          skillButton: const ComposerSkillButton(
            trigger: r'$',
            target: ComposerSkillButtonTarget.skillOrApp,
          ),
          onSkillButton: () => tapped = true,
        ),
      );

      final button = find.byKey(const ValueKey('skill_button'));
      expect(
        find.descendant(of: button, matching: find.text(r'$')),
        findsOneWidget,
      );
      expect(skillButtonTooltip(tester).message, 'Insert skill or app');

      await tester.tap(button);
      expect(tapped, isTrue);
    });

    testWidgets('Claude skill button shows the skill icon for /', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          skillButton: const ComposerSkillButton(
            trigger: '/',
            target: ComposerSkillButtonTarget.skill,
          ),
        ),
      );

      final button = find.byKey(const ValueKey('skill_button'));
      expect(
        find.descendant(
          of: button,
          matching: find.byIcon(Icons.extension_outlined),
        ),
        findsOneWidget,
      );
      expect(skillButtonTooltip(tester).message, 'Insert skill');
    });

    testWidgets('Claude skill button shows \$ when skills are typed with it', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          skillButton: const ComposerSkillButton(
            trigger: r'$',
            target: ComposerSkillButtonTarget.skill,
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('skill_button')),
          matching: find.text(r'$'),
        ),
        findsOneWidget,
      );
      expect(skillButtonTooltip(tester).message, 'Insert skill');
    });

    testWidgets('Antigravity skill button covers commands and skills', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          skillButton: const ComposerSkillButton(
            trigger: '/',
            target: ComposerSkillButtonTarget.commandOrSkill,
          ),
        ),
      );

      expect(skillButtonTooltip(tester).message, 'Insert command or skill');
    });

    testWidgets('shows disabled send button when starting', (tester) async {
      await tester.pumpWidget(buildSubject(status: ProcessStatus.starting));

      // Send button is visible but stop button is not
      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('stop_button')), findsNothing);

      // Send button should be disabled (onPressed is null)
      final iconButton = tester.widget<IconButton>(
        find.byKey(const ValueKey('send_button')),
      );
      expect(iconButton.onPressed, isNull);
    });

    testWidgets('text field is disabled when starting', (tester) async {
      await tester.pumpWidget(buildSubject(status: ProcessStatus.starting));

      final textField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      expect(textField.enabled, isFalse);
    });

    testWidgets('message input field exists', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byKey(const ValueKey('message_input')), findsOneWidget);
    });

    testWidgets('fallback context menu pastes an image', (tester) async {
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          onPasteImageFromContextMenu: () async => pasteAttempts++,
          hasImageInClipboard: () async => true,
        ),
      );
      await probeClipboardForLongPress(tester);

      final textField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      final editableTextState = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final menu = textField.contextMenuBuilder!(
        editableTextState.context,
        editableTextState,
      );

      expect(menu, isA<AdaptiveTextSelectionToolbar>());
      final toolbar = menu as AdaptiveTextSelectionToolbar;
      final pasteImageItem = toolbar.buttonItems!.singleWhere(
        (item) => item.label == 'Paste Image',
      );
      expect(pasteImageItem.onPressed, isNotNull);
      pasteImageItem.onPressed?.call();
      await tester.pump();

      expect(pasteAttempts, 1);
    });

    testWidgets('iOS system context menu pastes an image', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          supportsShowingSystemContextMenu: true,
          onPasteImageFromContextMenu: () async => pasteAttempts++,
          hasImageInClipboard: () async => true,
        ),
      );
      await probeClipboardForLongPress(tester);

      final textField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      final editableTextState = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final menu = textField.contextMenuBuilder!(
        editableTextState.context,
        editableTextState,
      );

      expect(menu, isA<SystemContextMenu>());
      final systemMenu = menu as SystemContextMenu;
      final pasteImageItem = systemMenu.items
          .whereType<IOSSystemContextMenuItemCustom>()
          .singleWhere((item) => item.title == 'Paste Image');
      pasteImageItem.onPressed();
      await tester.pump();

      expect(pasteAttempts, 1);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('iOS image menu uses native paste instead of opening a sheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          supportsShowingSystemContextMenu: true,
          hasImageInClipboard: () async => true,
          onNativePasteImage: (_, _) {},
          onPasteImageFromContextMenu: () async {},
        ),
      );
      await probeClipboardForLongPress(tester);
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      expect(
        field.contextMenuBuilder!(editable.context, editable),
        isA<IOSImagePasteContextMenu>(),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('iOS system context menu hides image paste without an image', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        buildSubject(
          supportsShowingSystemContextMenu: true,
          onPasteImageFromContextMenu: () async {},
          hasImageInClipboard: () async => false,
          onNativePasteImage: (_, _) {},
        ),
      );
      await probeClipboardForLongPress(tester);

      final textField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      final editableTextState = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final menu = textField.contextMenuBuilder!(
        editableTextState.context,
        editableTextState,
      ) as SystemContextMenu;

      expect(
        menu.items.whereType<IOSSystemContextMenuItemCustom>().where(
          (item) => item.title == 'Paste Image',
        ),
        isEmpty,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('quick tap ignores an in-flight image clipboard result', (
      tester,
    ) async {
      final clipboardResult = Completer<bool>();
      await tester.pumpWidget(
        buildSubject(
          onPasteImageFromContextMenu: () async {},
          hasImageInClipboard: () => clipboardResult.future,
        ),
      );
      final listener = tester.widget<Listener>(
        find.byKey(const ValueKey('message_input_clipboard_listener')),
      );

      listener.onPointerDown?.call(const PointerDownEvent());
      listener.onPointerUp?.call(const PointerUpEvent());
      clipboardResult.complete(true);
      await tester.pump();

      final textField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      final editableTextState = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      final menu = textField.contextMenuBuilder!(
        editableTextState.context,
        editableTextState,
      ) as AdaptiveTextSelectionToolbar;

      expect(
        menu.buttonItems?.where((item) => item.label == 'Paste Image'),
        isEmpty,
      );
    });

    testWidgets('Android backgrounding repairs IME after focus closes first', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      addTearDown(tester.view.resetViewInsets);
      inputController.text = 'draft stays intact';
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      final input = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      expect(input.focusNode!.hasFocus, isTrue);

      input.focusNode!.unfocus();
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.testTextInput.log.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      expect(input.focusNode!.hasFocus, isFalse);
      expect(inputController.text, 'draft stays intact');
      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isTrue,
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('Android inactive resume keeps a focused keyboard open', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      final input = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      tester.testTextInput.log.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(input.focusNode!.hasFocus, isTrue);
      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isFalse,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('hidden chat does not hide another route keyboard', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: TextField(key: ValueKey('top_route_input')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('top_route_input')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      final topInput = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('top_route_input')),
          matching: find.byType(EditableText),
        ),
      );
      tester.testTextInput.log.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(topInput.focusNode.hasFocus, isTrue);
      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isFalse,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('Android resume repairs a stale inset if hidden was skipped', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(tester.view.resetViewInsets);
      inputController.text = 'draft stays intact';
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();

      final input = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      input.focusNode!.unfocus();
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.testTextInput.log.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(inputController.text, 'draft stays intact');
      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isTrue,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('completion handler suppresses Tab indentation', (
      tester,
    ) async {
      var indented = false;
      var handledTab = false;
      await tester.pumpWidget(
        buildSubject(
          onIndent: () => indented = true,
          onCompletionKeyEvent: (event) {
            if (event.logicalKey == LogicalKeyboardKey.tab) {
              handledTab = true;
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
        ),
      );

      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.tab);

      expect(handledTab, isTrue);
      expect(indented, isFalse);
    });

    testWidgets('Tab still indents when completion ignores key', (
      tester,
    ) async {
      var indented = false;
      await tester.pumpWidget(
        buildSubject(
          onIndent: () => indented = true,
          onCompletionKeyEvent: (_) => KeyEventResult.ignored,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.tab);

      expect(indented, isTrue);
    });

    testWidgets('completion handler suppresses Enter send', (tester) async {
      var sent = false;
      var handledEnter = false;
      await tester.pumpWidget(
        buildSubject(
          hasInputText: true,
          onSend: () => sent = true,
          onCompletionKeyEvent: (event) {
            if (event.logicalKey == LogicalKeyboardKey.enter) {
              handledEnter = true;
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
        ),
      );

      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

      expect(handledEnter, isTrue);
      expect(sent, isFalse);
    });

    testWidgets('Ctrl+K deletes from cursor to end of line', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      inputController.value = const TextEditingValue(
        text: 'first line\nsecond line',
        selection: TextSelection.collapsed(offset: 8),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(inputController.text, 'first li\nsecond line');
      expect(inputController.selection.baseOffset, 8);
    });

    testWidgets('Ctrl+K deletes selected text', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      inputController.value = const TextEditingValue(
        text: 'delete selected text',
        selection: TextSelection(baseOffset: 7, extentOffset: 15),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(inputController.text, 'delete  text');
      expect(inputController.selection.baseOffset, 7);
    });

    testWidgets('Ctrl+D deletes next character', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      inputController.value = const TextEditingValue(
        text: 'abc',
        selection: TextSelection.collapsed(offset: 1),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(inputController.text, 'ac');
      expect(inputController.selection.baseOffset, 1);
    });

    testWidgets('Ctrl+D deletes the whole next grapheme cluster', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byKey(const ValueKey('message_input')));
      inputController.value = const TextEditingValue(
        text: 'a\u{1F600}b\u{1F468}\u200D\u{1F469}\u200D\u{1F467}c',
        selection: TextSelection.collapsed(offset: 1),
      );
      Future<void> pressCtrlD() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }

      await pressCtrlD();
      expect(
        inputController.text,
        'ab\u{1F468}\u200D\u{1F469}\u200D\u{1F467}c',
      );
      expect(inputController.selection.baseOffset, 1);

      inputController.value = inputController.value.copyWith(
        selection: const TextSelection.collapsed(offset: 2),
      );
      await pressCtrlD();
      expect(inputController.text, 'abc');
      expect(inputController.selection.baseOffset, 2);
    });

    testWidgets('Ctrl+V probes image paste without consuming paste shortcut', (
      tester,
    ) async {
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          onPasteImage: () async {
            pasteAttempts++;
            return false;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      final handled = await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(handled, isTrue);
      expect(pasteAttempts, 1);
    });

    testWidgets('control-character V triggers image paste by default', (
      tester,
    ) async {
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          onPasteImage: () async {
            pasteAttempts++;
            return false;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(
        LogicalKeyboardKey.keyV,
        character: String.fromCharCode(0x16),
        platform: 'macos',
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV, platform: 'macos');
      await tester.pump();

      expect(pasteAttempts, 1);
    });

    testWidgets('Cmd+V is ignored for standard paste by default', (
      tester,
    ) async {
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          onPasteImage: () async {
            pasteAttempts++;
            return false;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();

      expect(pasteAttempts, 0);
    });

    testWidgets(
      'Cmd+V triggers image paste on macOS in default (Ctrl+V) mode',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var pasteAttempts = 0;
        await tester.pumpWidget(
          buildSubject(
            onPasteImage: () async {
              pasteAttempts++;
              return true;
            },
          ),
        );
        await tester.tap(find.byKey(const ValueKey('message_input')));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();

        // The input bar leaves the event unhandled, so the text field's own
        // Cmd+V paste shortcut still runs alongside the image paste.
        expect(pasteAttempts, 1);
        debugDefaultTargetPlatformOverride = null;
      },
    );

    testWidgets(
      'Cmd+Alt+V does not trigger image paste on macOS in default (Ctrl+V) mode',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var pasteAttempts = 0;
        await tester.pumpWidget(
          buildSubject(
            onPasteImage: () async {
              pasteAttempts++;
              return true;
            },
          ),
        );
        await tester.tap(find.byKey(const ValueKey('message_input')));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();

        expect(pasteAttempts, 0);
        debugDefaultTargetPlatformOverride = null;
      },
    );

    for (final hasImage in [false, true]) {
      testWidgets(
        'macOS Cmd+V preserves text paste when image probe returns $hasImage',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          var pasteAttempts = 0;
          final messenger =
              TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(SystemChannels.platform, (
            call,
          ) async {
            return switch (call.method) {
              'Clipboard.getData' => {'text': 'clipboard text'},
              'Clipboard.hasStrings' => {'value': true},
              _ => null,
            };
          });
          addTearDown(
            () => messenger.setMockMethodCallHandler(
              SystemChannels.platform,
              null,
            ),
          );
          await tester.pumpWidget(
            buildSubject(
              onPasteImage: () async {
                pasteAttempts++;
                return hasImage;
              },
            ),
          );
          await tester.tap(find.byKey(const ValueKey('message_input')));
          await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
          await tester.pumpAndSettle();
          expect(pasteAttempts, 1);
          expect(inputController.text, 'clipboard text');
          await tester.pumpWidget(const SizedBox.shrink());
          debugDefaultTargetPlatformOverride = null;
        },
      );
    }

    for (final modifier in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.controlLeft,
    ]) {
      testWidgets('macOS Cmd+V with $modifier does not attach images', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var pasteAttempts = 0;
        await tester.pumpWidget(
          buildSubject(
            onPasteImage: () async {
              pasteAttempts++;
              return true;
            },
          ),
        );
        await tester.tap(find.byKey(const ValueKey('message_input')));
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
        await tester.sendKeyUpEvent(modifier);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        expect(pasteAttempts, 0);
        await tester.pumpWidget(const SizedBox.shrink());
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets('Cmd+V triggers image paste in Cmd+V mode', (tester) async {
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          imagePasteShortcut: ImagePasteShortcut.commandV,
          onPasteImage: () async {
            pasteAttempts++;
            return true;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();

      expect(pasteAttempts, 1);
    });

    testWidgets('native paste bridge inserts text on macOS when focused', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      var pasteAttempts = 0;
      await tester.pumpWidget(
        buildSubject(
          onPasteImage: () async {
            pasteAttempts++;
            return false;
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.pump();

      await sendNativePaste('wispr text');
      await tester.pump();

      expect(inputController.text, 'wispr text');
      expect(pasteAttempts, 0);
      expect(inputController.selection.baseOffset, 'wispr text'.length);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('native paste bridge is disabled in Cmd+V image mode', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(
        buildSubject(imagePasteShortcut: ImagePasteShortcut.commandV),
      );
      await tester.tap(find.byKey(const ValueKey('message_input')));
      await tester.pump();

      await sendNativePaste('wispr text');
      await tester.pump();

      expect(inputController.text, isEmpty);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('text field supports multiline input', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(buildSubject());

      final mobileField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      expect(mobileField.maxLines, 6);
      expect(mobileField.minLines, 1);
      expect(mobileField.keyboardType, TextInputType.multiline);

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(buildSubject());

      final desktopField = tester.widget<TextField>(
        find.byKey(const ValueKey('message_input')),
      );
      expect(desktopField.maxLines, 12);
      expect(desktopField.minLines, 1);
      expect(desktopField.keyboardType, TextInputType.multiline);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('send button shows when running with text', (tester) async {
      // When hasInputText=true, the stop condition (!hasInputText) is false,
      // so it falls through to send button even when running.
      // SDK (Claude Code) accepts messages during processing.
      await tester.pumpWidget(
        buildSubject(status: ProcessStatus.running, hasInputText: true),
      );

      expect(find.byKey(const ValueKey('send_button')), findsOneWidget);
    });

    group('mention button (@)', () {
      testWidgets('mention button exists between indent and attach', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject());

        // All three buttons should be present
        final indentFinder = find.byKey(const ValueKey('indent_button'));
        final mentionFinder = find.byKey(const ValueKey('mention_button'));
        final attachFinder = find.byKey(const ValueKey('attach_image_button'));

        expect(indentFinder, findsOneWidget);
        expect(mentionFinder, findsOneWidget);
        expect(attachFinder, findsOneWidget);

        // Verify order: indent center.dx < mention center.dx < attach center.dx
        final indentCenter = tester.getCenter(indentFinder);
        final mentionCenter = tester.getCenter(mentionFinder);
        final attachCenter = tester.getCenter(attachFinder);
        expect(mentionCenter.dx, greaterThan(indentCenter.dx));
        expect(mentionCenter.dx, lessThan(attachCenter.dx));
      });

      testWidgets('mention button fires callback on tap', (tester) async {
        var tapped = false;
        await tester.pumpWidget(buildSubject(onMention: () => tapped = true));

        await tester.tap(find.byKey(const ValueKey('mention_button')));
        expect(tapped, isTrue);
      });

      testWidgets('mention button tooltip includes plugins', (tester) async {
        await tester.pumpWidget(buildSubject());

        final tooltip = tester.widget<Tooltip>(
          find
              .ancestor(
                of: find.byKey(const ValueKey('mention_button')),
                matching: find.byType(Tooltip),
              )
              .first,
        );
        expect(tooltip.message, 'Mention file or plugin');
      });

      testWidgets(
        'mention button is disabled when isInMentionContext is true',
        (tester) async {
          var tapped = false;
          await tester.pumpWidget(
            buildSubject(
              isInMentionContext: true,
              onMention: () => tapped = true,
            ),
          );

          await tester.tap(find.byKey(const ValueKey('mention_button')));
          expect(tapped, isFalse);
        },
      );
    });

    group('slash command button (input empty swap)', () {
      testWidgets('shows slash command button when input is empty', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject(isInputEmpty: true));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('slash_command_button')),
          findsOneWidget,
        );
        final tooltipMessages = tester
            .widgetList<Tooltip>(find.byType(Tooltip))
            .map((tooltip) => tooltip.message)
            .toList();
        expect(tooltipMessages, contains('Insert command or skill'));
        expect(find.byKey(const ValueKey('dedent_button')), findsNothing);
      });

      testWidgets('shows dedent button when input is not empty', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject(isInputEmpty: false));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('dedent_button')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('slash_command_button')),
          findsNothing,
        );
      });

      testWidgets('slash command button fires callback on tap', (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          buildSubject(isInputEmpty: true, onSlashCommand: () => tapped = true),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('slash_command_button')));
        expect(tapped, isTrue);
      });
    });

    testWidgets('diff preview shows hunk-focused summary and metadata', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          hasInputText: true,
          isInputEmpty: false,
          attachedDiffSelection: const DiffSelection(
            diffText:
                'diff --git a/lib/todo_list.dart b/lib/todo_list.dart\n'
                '--- a/lib/todo_list.dart\n'
                '+++ b/lib/todo_list.dart\n'
                '@@ -5,7 +5,7 @@ class TodoList {\n'
                ' List<Todo> get items => List.unmodifiable(_items);\n'
                '-void add(String title) {\n'
                '+void add(String title, {Priority priority = Priority.medium}) {\n'
                '   final id = DateTime.now().millisecondsSinceEpoch.toString();\n'
                '   _items.add(Todo(id: id, title: title));\n'
                ' }',
          ),
        ),
      );

      expect(find.text('2 changed lines · 1 hunk'), findsOneWidget);
      expect(find.textContaining('lib/todo_list.dart'), findsOneWidget);
      expect(
        find.textContaining('@@ -5,7 +5,7 @@ class TodoList {'),
        findsOneWidget,
      );
      expect(find.text('12 diff lines'), findsNothing);
      expect(
        find.textContaining('diff --git a/lib/todo_list.dart'),
        findsNothing,
      );
      expect(find.textContaining('@mentioned'), findsNothing);
    });

    testWidgets(
      'diff preview summarizes file request changes by changed lines and hunks',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            hasInputText: true,
            isInputEmpty: false,
            attachedDiffSelection: const DiffSelection(
              diffText:
                  'diff --git a/lib/a.dart b/lib/a.dart\n'
                  '--- a/lib/a.dart\n'
                  '+++ b/lib/a.dart\n'
                  '@@ -1,2 +1,2 @@\n'
                  '-old\n'
                  '+new\n'
                  ' same\n'
                  '@@ -10,2 +10,2 @@\n'
                  '-old2\n'
                  '+new2\n'
                  ' same2',
            ),
          ),
        );

        expect(find.text('4 changed lines · 2 hunks'), findsOneWidget);
        expect(find.textContaining('lib/a.dart'), findsOneWidget);
        expect(find.textContaining('@@ -1,2 +1,2 @@'), findsOneWidget);
        expect(find.textContaining('--- a/lib/a.dart'), findsNothing);
      },
    );
  });
}
