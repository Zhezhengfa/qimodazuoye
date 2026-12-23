import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';
import '../../core/translation_favorites.dart';

/// p10 · 翻译
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P10:START --> 段。
class TranslatePage extends StatefulWidget {
  const TranslatePage({super.key});

  static const route = '/p10';

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  static const _langs = ['zh', 'en', 'ko'];
  static const _langKeys = ['lang_zh', 'lang_en', 'lang_ko'];

  final _controller = TextEditingController();
  Timer? _debounce;
  String? _onlineResult;
  bool _loading = false;
  bool _hasError = false;

  String _target = 'en';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    setState(() {});
    _debounce?.cancel();
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() {
        _onlineResult = null;
        _hasError = false;
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _translate(query);
    });
  }

  void _switchTarget(String lang) {
    if (lang == _target) return;
    setState(() => _target = lang);
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      _debounce?.cancel();
      _translate(query);
    }
  }

  Future<void> _translate(String query) async {
    final favorites = TranslationFavoritesScope.of(context);
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final result = await ServicesScope.of(context).translation.translate(
        text: query,
        targetLang: _target,
      );
      if (!mounted) return;
      final resultText = result.text;
      setState(() {
        _onlineResult = resultText;
        _hasError = false;
      });
      final entry = TranslationEntry.create(
        source: query,
        target: _target,
        result: resultText,
      );
      if (favorites.containsId(entry.id)) {
        await favorites.upsert(entry);
      }
    } on Object {
      if (!mounted) return;
      setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _resultText(String query) {
    if (query.isEmpty) return AppStrings.of(_target, 'tr_result');
    return _onlineResult ?? '';
  }

  bool _canCopy(String query) =>
      !_loading && !_hasError && _resultText(query).trim().isNotEmpty;

  TranslationEntry? _currentEntry(String query) {
    if (!_canCopy(query)) return null;
    return TranslationEntry.create(
      source: query,
      target: _target,
      result: _resultText(query),
    );
  }

  Future<void> _toggleFavorite(TranslationEntry entry) async {
    final favorites = TranslationFavoritesScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = !favorites.containsId(entry.id);
    unawaited(favorites.toggle(entry));
    if (!mounted) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved ? context.tr('translation_saved') : context.tr('removed'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<void> _copyResult(String query) async {
    if (!_canCopy(query)) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = _resultText(query);
    try {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            context.tr('copy_success'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    } on Object {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            context.tr('copy_failed'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }
  }

  void _fill(String text) => _controller.text = text;

  Widget _buildResult(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final query = _controller.text.trim();

    if (_loading && _onlineResult == null) {
      return Text(
        context.tr('loading'),
        style: WType.title.copyWith(color: scheme.outline),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    if (_hasError && _onlineResult == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('error_msg'),
            style: WType.body.copyWith(color: scheme.error),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          TextButton(
            onPressed: _loading
                ? null
                : () => _translate(query),
            child: Text(context.tr('retry')),
          ),
        ],
      );
    }

    final text = _resultText(query);
    return Text(
      text,
      style: WType.title.copyWith(color: scheme.onSurface),
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = _controller.text.characters.length;
    final query = _controller.text.trim();
    final favorites = TranslationFavoritesScope.of(context);
    final favoriteEntry = _currentEntry(query);
    final isFavorite = favoriteEntry != null &&
        favorites.containsId(favoriteEntry.id);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('p10_title')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x2, WSize.pagePadding, WSpace.x5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _langs.length; i++) ...[
                  if (i > 0) const SizedBox(width: WSpace.x3),
                  Flexible(
                    child: _Pill(
                      text: context.tr(_langKeys[i]),
                      selected: _langs[i] == _target,
                      onTap: () => _switchTarget(_langs[i]),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: _controller,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 500,
                      style: WType.body.copyWith(color: scheme.onSurface),
                      cursorColor: scheme.primary,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        counterText: '',
                        hintText: context.tr('input_hint'),
                        hintStyle:
                            WType.body.copyWith(color: scheme.outline),
                      ),
                    ),
                    Text(
                      '$count/500',
                      style: WType.caption.copyWith(color: scheme.outline),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x4),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildResult(context)),
                        if (!_hasError) ...[
                          const SizedBox(width: WSpace.x2),
                          _StaticPill(
                            text: _loading
                                ? context.tr('loading')
                                : context.tr('result_online'),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: WSpace.x3),
                    Divider(color: scheme.outline, height: 1),
                    const SizedBox(height: WSpace.x2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: _canCopy(query)
                              ? () => _copyResult(query)
                              : null,
                          icon: Icon(
                            Icons.copy_outlined,
                            size: WSpace.x5,
                            color: scheme.outline,
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.volume_up_outlined,
                              size: WSpace.x5, color: scheme.outline),
                        ),
                        IconButton(
                          onPressed: favoriteEntry == null
                              ? null
                              : () => _toggleFavorite(favoriteEntry),
                          icon: Icon(
                            isFavorite ? Icons.star : Icons.star_border,
                            size: WSpace.x5,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x5),
            Text(
              context.tr('quick'),
              style: WType.title.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: WSpace.x3),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: WSpace.x2),
                  Flexible(
                    child: _Pill(
                      text: context.tr('s${i + 1}'),
                      selected: false,
                      onTap: () => _fill(context.tr('s${i + 1}')),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: WSpace.x3, vertical: WSpace.x1),
          child: Text(
            text,
            style: WType.caption.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _StaticPill extends StatelessWidget {
  const _StaticPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x2, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: scheme.outline),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
