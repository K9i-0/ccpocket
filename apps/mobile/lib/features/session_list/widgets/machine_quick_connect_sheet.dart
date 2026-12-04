import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../services/clipboard_connect_helper.dart';
import '../services/quick_connect_input.dart';

/// What the Bridge at a target answered before connecting.
class QuickConnectCheck {
  const QuickConnectCheck({required this.reachable, this.authRequired = false});

  final bool reachable;

  /// The Bridge reported that it needs an API key.
  final bool authRequired;
}

/// One-field sheet for connecting to a Bridge on another machine.
///
/// Takes a pairing link, a Bridge URL, or a bare address. Input that carries
/// an API key is never shown: it collapses into a summary with the address
/// only. An API key field appears only when the Bridge asks for a key the
/// input did not carry.
class MachineQuickConnectSheet extends StatefulWidget {
  const MachineQuickConnectSheet({
    super.key,
    required this.onCheck,
    required this.onConnect,
    this.onOpenAdvanced,
    this.readClipboard = defaultClipboardTextReader,
  });

  /// Asks the Bridge at [QuickConnectTarget.target] whether it is reachable
  /// and whether it needs an API key.
  final Future<QuickConnectCheck> Function(String target) onCheck;

  /// Called after the sheet closed, with the target and the API key if any.
  final void Function(String target, String? apiKey) onConnect;

  /// Opens the full machine form (SSH startup, jump host, connection mode).
  final VoidCallback? onOpenAdvanced;

  final ClipboardTextReader readClipboard;

  @override
  State<MachineQuickConnectSheet> createState() =>
      _MachineQuickConnectSheetState();
}

class _MachineQuickConnectSheetState extends State<MachineQuickConnectSheet> {
  final _inputController = TextEditingController();
  final _keyController = TextEditingController();
  final _inputFocus = FocusNode();
  final _keyFocus = FocusNode();
  final _submitFocus = FocusNode();

  /// Set when the input carried an API key; replaces the text field.
  QuickConnectTarget? _hidden;
  String _previousInput = '';
  bool _needsKey = false;
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _inputController.dispose();
    _keyController.dispose();
    _inputFocus.dispose();
    _keyFocus.dispose();
    _submitFocus.dispose();
    super.dispose();
  }

  void _onInputChanged(String value) {
    // Anything but a single typed or deleted character is a paste, including
    // one that replaces a selection. Pasted text that carries an API key
    // leaves the field right away.
    final pasted = (value.length - _previousInput.length).abs() != 1;
    _previousInput = value;
    if (pasted) {
      final parsed = parseQuickConnectInput(value);
      if (parsed != null && parsed.hasToken) {
        _hide(parsed);
        return;
      }
    }
    if (_error != null) setState(() => _error = null);
  }

  void _hide(QuickConnectTarget target) {
    _inputController.clear();
    _previousInput = '';
    setState(() {
      _hidden = target;
      _needsKey = false;
      _error = null;
    });
    // The field is gone; keep Enter working by moving focus to the button.
    _submitFocus.requestFocus();
  }

  void _clearHidden() {
    setState(() {
      _hidden = null;
      _error = null;
    });
    _inputFocus.requestFocus();
  }

  Future<void> _paste() async {
    final l = AppLocalizations.of(context);
    String? text;
    try {
      text = await widget.readClipboard();
    } catch (_) {
      text = null;
    }
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      setState(() => _error = l.clipboardConnectEmpty);
      return;
    }
    final parsed = parseQuickConnectInput(text);
    if (parsed == null) {
      // The clipboard may hold anything; it never reaches the field.
      setState(() => _error = l.clipboardConnectInvalid);
      return;
    }
    if (parsed.hasToken) {
      _hide(parsed);
    } else {
      _inputController.text = parsed.target;
      _previousInput = parsed.target;
      setState(() {
        _hidden = null;
        _error = null;
      });
    }
    await _submit();
  }

  Future<void> _submit() async {
    if (_checking) return;
    final l = AppLocalizations.of(context);
    final target = _hidden ?? parseQuickConnectInput(_inputController.text);
    if (target == null) {
      setState(() => _error = l.quickConnectInvalid);
      return;
    }
    final typedKey = _keyController.text.trim();
    final apiKey = target.token ?? (typedKey.isEmpty ? null : typedKey);

    setState(() {
      _checking = true;
      _error = null;
    });
    QuickConnectCheck check;
    try {
      check = await widget.onCheck(target.target);
    } catch (_) {
      check = const QuickConnectCheck(reachable: false);
    }
    if (!mounted) return;
    setState(() => _checking = false);

    if (!check.reachable) {
      setState(() => _error = l.quickConnectUnreachable(target.label));
      return;
    }
    if (check.authRequired && apiKey == null) {
      setState(() => _needsKey = true);
      _keyFocus.requestFocus();
      return;
    }
    Navigator.of(context).pop();
    widget.onConnect(target.target, apiKey);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final hidden = _hidden;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        key: const ValueKey('quick_connect_sheet'),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.quickConnectTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l.quickConnectDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (hidden != null)
                  _HiddenLinkSummary(
                    target: hidden,
                    onClear: _checking ? null : _clearHidden,
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('quick_connect_input'),
                          controller: _inputController,
                          focusNode: _inputFocus,
                          autofocus: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.go,
                          enabled: !_checking,
                          onChanged: _onInputChanged,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: l.quickConnectFieldLabel,
                            hintText: '192.168.1.10:8765',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: OutlinedButton.icon(
                          key: const ValueKey('quick_connect_paste_button'),
                          onPressed: _checking ? null : _paste,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(
                            Icons.content_paste_rounded,
                            size: 18,
                          ),
                          label: Text(l.quickConnectPaste),
                        ),
                      ),
                    ],
                  ),
                if (_needsKey) ...[
                  const SizedBox(height: 12),
                  Text(
                    l.quickConnectKeyRequired,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('quick_connect_api_key_input'),
                    controller: _keyController,
                    focusNode: _keyFocus,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.go,
                    enabled: !_checking,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l.machineEditApiKey,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                if (_error case final error?) ...[
                  const SizedBox(height: 10),
                  Text(
                    error,
                    key: const ValueKey('quick_connect_error'),
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('quick_connect_submit_button'),
                  focusNode: _submitFocus,
                  onPressed: _checking ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: Text(_checking ? l.quickConnectChecking : l.connect),
                ),
                const SizedBox(height: 12),
                Text(
                  l.quickConnectLinkHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                if (widget.onOpenAdvanced case final onOpenAdvanced?) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const ValueKey('quick_connect_advanced_button'),
                      onPressed: _checking
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              onOpenAdvanced();
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: cs.onSurfaceVariant,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 17),
                      label: Text(l.quickConnectAdvanced),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands in for the text field once the input carried an API key: shows the
/// address only.
class _HiddenLinkSummary extends StatelessWidget {
  const _HiddenLinkSummary({required this.target, required this.onClear});

  final QuickConnectTarget target;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      key: const ValueKey('quick_connect_hidden_summary'),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.key_rounded, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  target.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l.quickConnectLinkWithKey} ••••••••',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('quick_connect_clear_button'),
            tooltip: l.quickConnectClear,
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
