import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/i18n.dart';
import '../../core/phrase_favorites.dart';
import '../../core/phrase_tts.dart';
import '../../core/tokens.dart';
import '../../core/travel_catalog.dart';
import 'widgets/phrase_widgets.dart';

/// p6 · 短语卡
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P6:START --> 段。
class PhraseCardPage extends StatefulWidget {
  const PhraseCardPage({super.key, this.ttsService});

  static const route = '/p6';

  final PhraseTtsService? ttsService;

  @override
  State<PhraseCardPage> createState() => _PhraseCardPageState();
}

class _PhraseCardPageState extends State<PhraseCardPage> {
  static final List<String> _groups = PhraseCatalog.groups;
  static const _speeds = ['sp_slow', 'sp_normal', 'sp_fast'];
  static const _speechRates = [0.7, 1.0, 1.25];

  late final PhraseTtsService _tts;

  final TextEditingController _searchController = TextEditingController();
  int _group = 0;
  int _speed = 1;
  bool _searching = false;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _tts = widget.ttsService ?? PhraseTtsService();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tts.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _searchController.clear();
    });
  }

  bool _matches(PhraseEntry phrase, String query) {
    if (query.isEmpty) return true;
    for (final lang in AppStrings.supported) {
      final values = [
        AppStrings.of(lang, phrase.localKey),
        AppStrings.of(lang, phrase.romaKey),
        AppStrings.of(lang, phrase.meaningKey),
      ];
      if (values.any((value) => value.toLowerCase().contains(query))) {
        return true;
      }
    }
    return false;
  }

  List<PhraseEntry> _visiblePhrases(PhraseFavoritesModel favorites) {
    final query = _searchController.text.trim().toLowerCase();
    return PhraseCatalog.phrases.where((phrase) {
      if (!_favoritesOnly && phrase.groupIndex != _group) return false;
      if (_favoritesOnly && !favorites.contains(phrase.id)) return false;
      return _matches(phrase, query);
    }).toList();
  }

  Future<void> _toggleFavorite(
    PhraseFavoritesModel favorites,
    PhraseEntry phrase,
  ) async {
    final added = await favorites.toggle(phrase.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(added ? 'phrase_saved' : 'phrase_removed'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<void> _playPhrase(PhraseEntry phrase, String text) async {
    final activeId = _tts.speakingId.value;
    if (activeId == phrase.id) {
      await _tts.stop();
      return;
    }

    final success = await _tts.speak(
      text: text,
      id: phrase.id,
      rate: _speechRates[_speed],
    );
    if (!mounted) return;

    if (!success) {
      final messageKey =
          _tts.failureKey ?? PhraseTtsService.genericFailureKey;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(messageKey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          action: SnackBarAction(
            key: const ValueKey('phrase-open-tts-settings'),
            label: context.tr('phrase_open_settings'),
            onPressed: () {
              _tts.openSystemSettings();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final favorites = PhraseFavoritesScope.of(context);
    final visible = _visiblePhrases(favorites);
    final isSearching = _searching;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: context.tr('phrase_search_hint'),
                  border: InputBorder.none,
                  hintStyle: WType.body.copyWith(color: scheme.outline),
                ),
                style: WType.body.copyWith(color: scheme.onSurface),
              )
            : Text(context.tr('p6_title')),
        actions: [
          IconButton(
            key: const ValueKey('phrase-favorite-filter'),
            tooltip: context.tr('phrase_fav_filter'),
            color: _favoritesOnly ? scheme.primary : null,
            icon: Icon(_favoritesOnly ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
          IconButton(
            tooltip: context.tr('search_hint'),
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WSize.pagePadding,
              WSpace.x2,
              WSize.pagePadding,
              0,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _groups.length; i++) ...[
                    if (i > 0) const SizedBox(width: WSpace.x2),
                    PhraseFilterTag(
                      text: context.tr(_groups[i]),
                      selected: !_favoritesOnly && i == _group,
                      onTap: () => setState(() {
                        _group = i;
                        _favoritesOnly = false;
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? PhraseEmptyState(
                    icon: _favoritesOnly ? Icons.star_border : Icons.search_off,
                    message: _favoritesOnly
                        ? context.tr('phrase_fav_empty')
                        : context.tr('phrase_search_empty'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      WSize.pagePadding,
                      WSpace.x3,
                      WSize.pagePadding,
                      WSpace.x3,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: scheme.outline),
                    itemBuilder: (context, index) {
                      final phrase = visible[index];
                      final localText = context.tr(phrase.localKey);
                      return ValueListenableBuilder<String?>(
                        valueListenable: _tts.speakingId,
                        builder: (context, speakingId, _) {
                          final isPlaying = speakingId == phrase.id;
                          return PhraseRow(
                            key: ValueKey('phrase-row-${phrase.id}'),
                            local: localText,
                            romanization: context.tr(phrase.romaKey),
                            meaning: context.tr(phrase.meaningKey),
                            divider: index < visible.length - 1,
                            isFavorite: favorites.contains(phrase.id),
                            isPlaying: isPlaying,
                            playTooltip: context.tr('phrase_play'),
                            stopTooltip: context.tr('phrase_stop'),
                            favoriteTooltip: context.tr(
                              favorites.contains(phrase.id)
                                  ? 'phrase_unfavorite'
                                  : 'phrase_favorite',
                            ),
                            onPlay: () => _playPhrase(phrase, localText),
                            onFavorite: () =>
                                _toggleFavorite(favorites, phrase),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              WSize.pagePadding,
              WSpace.x3,
              WSize.pagePadding,
              WSpace.x3,
            ),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    context.tr('speed'),
                    style: WType.caption.copyWith(color: scheme.outline),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: WSpace.x2),
                for (var i = 0; i < _speeds.length; i++) ...[
                  if (i > 0) const SizedBox(width: WSpace.x2),
                  Expanded(
                    child: PhraseFilterTag(
                      text: context.tr(_speeds[i]),
                      selected: i == _speed,
                      centered: true,
                      onTap: () => setState(() => _speed = i),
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
