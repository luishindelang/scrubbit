import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../network/network.dart';
import '../theme/theme.dart';
import 'kategorie.dart';
import 'kategorien_provider.dart';

const _standardEmoji = '📁';
const _maxName = 100;

/// Öffnet den Dialog zum Verwalten der Kategorien.
Future<void> showKategorien(BuildContext context) {
  final appMessenger = ScaffoldMessenger.of(context);
  return showDialog<void>(
    context: context,
    // Eigener Messenger, sonst liegt die SnackBar hinter der Dialog-Abdunklung.
    builder: (_) => ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Der Scaffold verdeckt die Barriere der Route, daher eine eigene.
        body: Stack(
          children: [const ModalBarrier(), _KategorienDialog(appMessenger)],
        ),
      ),
    ),
  );
}

class _KategorienDialog extends ConsumerWidget {
  const _KategorienDialog(this.appMessenger);

  final ScaffoldMessengerState appMessenger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final titles = Theme.of(context).textTheme;
    void close() => Navigator.pop(context);

    Future<bool> save(Future<void> saving) async {
      final messenger = ScaffoldMessenger.of(context);
      final route = ModalRoute.of(context)!;
      try {
        await saving;
        return true;
      } on AppException catch (e) {
        (route.isActive ? messenger : appMessenger).showSnackBar(
          SnackBar(content: Text(e.text(l10n))),
        );
        return false;
      }
    }

    return PopScope(
      // Fokusverlust speichert einen noch offenen Namen.
      onPopInvokedWithResult: (_, _) =>
          FocusManager.instance.primaryFocus?.unfocus(),
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        constraints: const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.kategorienTitle, style: titles.titleLarge),
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: close,
                  ),
                ],
              ),
              _NeueKategorie(save),
              Text(l10n.kategorienListe, style: titles.titleMedium),
              ...ref
                  .watch(kategorienProvider)
                  .when(
                    loading: () => const [
                      Center(child: CircularProgressIndicator()),
                    ],
                    error: (error, _) => [
                      Text(
                        error is AppException
                            ? error.text(l10n)
                            : l10n.kategorienLoadError,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    data: (kategorien) => [
                      for (final k in kategorien)
                        _KategorieZeile(k, save, key: ValueKey(k.id)),
                    ],
                  ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: l10n.commonDone,
                  icon: Image.asset(
                    'assets/knoepfe/done-haken.png',
                    width: 56,
                    height: 56,
                  ),
                  onPressed: close,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Save = Future<bool> Function(Future<void> saving);

class _NeueKategorie extends ConsumerStatefulWidget {
  const _NeueKategorie(this.save);

  final _Save save;

  @override
  ConsumerState<_NeueKategorie> createState() => _NeueKategorieState();
}

class _NeueKategorieState extends ConsumerState<_NeueKategorie> {
  final _name = TextEditingController();
  String? _emoji;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _anlegen() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    _saving = true;
    final ok = await widget.save(
      ref
          .read(kategorienProvider.notifier)
          .anlegen(_emoji ?? _standardEmoji, name),
    );
    _saving = false;
    if (!ok || !mounted) return;
    _name.clear();
    setState(() => _emoji = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          IconButton(
            tooltip: l10n.kategorienEmojiNeu,
            icon: _emoji == null
                ? const Icon(Icons.add_reaction_outlined)
                : Text(_emoji!),
            onPressed: () async {
              final emoji = await _chooseEmoji(context);
              if (emoji != null && mounted) setState(() => _emoji = emoji);
            },
          ),
          Expanded(
            child: TextField(
              controller: _name,
              maxLength: _maxName,
              decoration: InputDecoration(
                hintText: l10n.kategorienNeuHint,
                counterText: '',
              ),
              onSubmitted: (_) => _anlegen(),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _name,
            builder: (context, value, _) {
              final button = value.text.trim().isEmpty
                  ? IconButton.filledTonal
                  : IconButton.filled;
              return button(
                tooltip: l10n.kategorienAnlegen,
                icon: const Icon(Icons.add_rounded),
                onPressed: _anlegen,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _KategorieZeile extends ConsumerStatefulWidget {
  const _KategorieZeile(this.kategorie, this.save, {super.key});

  final Kategorie kategorie;
  final _Save save;

  @override
  ConsumerState<_KategorieZeile> createState() => _KategorieZeileState();
}

class _KategorieZeileState extends ConsumerState<_KategorieZeile> {
  late final _name = TextEditingController(text: widget.kategorie.name);

  @override
  void didUpdateWidget(_KategorieZeile old) {
    super.didUpdateWidget(old);
    if (old.kategorie.name != widget.kategorie.name) {
      _name.text = widget.kategorie.name;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Name aus dem Feld; leer zählt als unverändert.
  String get _eingabe {
    final name = _name.text.trim();
    return name.isEmpty ? widget.kategorie.name : name;
  }

  Future<void> _aendern(String emoji) async {
    final alt = widget.kategorie;
    final name = _eingabe;
    _name.text = name;
    if (name == alt.name && emoji == alt.emoji) return;
    final ok = await widget.save(
      ref
          .read(kategorienProvider.notifier)
          .aendern(Kategorie(id: alt.id, name: name, emoji: emoji)),
    );
    if (!ok && mounted) _name.text = widget.kategorie.name;
  }

  Future<void> _loeschen() async {
    final l10n = context.l10n;
    var auchErledigte = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: Text(l10n.kategorienLoeschenTitle(widget.kategorie.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              Text(l10n.kategorienLoeschenText),
              SwitchListTile(
                title: Text(l10n.kategorienAuchErledigte),
                value: auchErledigte,
                onChanged: (v) => setState(() => auchErledigte = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.themeDelete),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await widget.save(
      ref
          .read(kategorienProvider.notifier)
          .loeschen(widget.kategorie.id, auchErledigte: auchErledigte),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        IconButton(
          tooltip: l10n.kategorienEmoji,
          icon: Text(widget.kategorie.emoji),
          onPressed: () async {
            final emoji = await _chooseEmoji(context);
            if (emoji != null && mounted) await _aendern(emoji);
          },
        ),
        Expanded(
          // Auch Enter nimmt den Fokus, ein onSubmitted würde doppelt speichern.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              if (!focused) _aendern(widget.kategorie.emoji);
            },
            child: TextField(
              controller: _name,
              maxLength: _maxName,
              decoration: const InputDecoration(counterText: ''),
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.kategorienLoeschen,
          color: Theme.of(context).colorScheme.error,
          icon: const Icon(Icons.delete_outlined),
          onPressed: _loeschen,
        ),
      ],
    );
  }
}

Future<String?> _chooseEmoji(BuildContext context) async {
  var input = '';
  final l10n = context.l10n;
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.nutzerIconChoose),
      content: TextField(autofocus: true, onChanged: (v) => input = v),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, input),
          child: Text(l10n.nutzerIconSave),
        ),
      ],
    ),
  );
  final emoji = result?.trim() ?? '';
  return emoji.isEmpty ? null : emoji.characters.first;
}
