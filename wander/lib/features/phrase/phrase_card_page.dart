import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/tokens.dart';
import '../../core/travel_catalog.dart';

/// p6 · 短语卡
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P6:START --> 段。
class PhraseCardPage extends StatefulWidget {
  const PhraseCardPage({super.key});

  static const route = '/p6';

  @override
  State<PhraseCardPage> createState() => _PhraseCardPageState();
}

class _PhraseCardPageState extends State<PhraseCardPage> {
  static final List<String> _groups = PhraseCatalog.groups;
  static const _speeds = ['sp_slow', 'sp_normal', 'sp_fast'];

  int _group = 0;
  int _speed = 1;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('p6_title')),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.search))],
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
                    _Tag(
                      text: context.tr(_groups[i]),
                      selected: i == _group,
                      onTap: () => setState(() => _group = i),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                WSize.pagePadding,
                WSpace.x3,
                WSize.pagePadding,
                WSpace.x3,
              ),
              child: Column(
                children: [
                  for (var i = 0; i < PhraseCatalog.phrases.length; i++)
                    _PhraseRow(
                      local: context.tr(PhraseCatalog.phrases[i].localKey),
                      roma: context.tr(PhraseCatalog.phrases[i].romaKey),
                      zh: context.tr(PhraseCatalog.phrases[i].meaningKey),
                      divider: i < PhraseCatalog.phrases.length - 1,
                    ),
                ],
              ),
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
                    child: _Tag(
                      text: context.tr(_speeds[i]),
                      selected: i == _speed,
                      onTap: () => setState(() => _speed = i),
                      centered: true,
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

class _PhraseRow extends StatelessWidget {
  const _PhraseRow({
    required this.local,
    required this.roma,
    required this.zh,
    required this.divider,
  });

  final String local;
  final String roma;
  final String zh;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: WSize.listItem),
      padding: const EdgeInsets.symmetric(vertical: WSpace.x3),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: scheme.outline))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  local,
                  style: WType.title.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  roma,
                  style: WType.caption.copyWith(color: scheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  zh,
                  style: WType.caption.copyWith(color: scheme.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: WSpace.x3),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow, size: WSpace.x5, color: scheme.primary),
              const SizedBox(height: WSpace.x2),
              Icon(Icons.star_border, size: WSpace.x4, color: scheme.primary),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.text,
    required this.selected,
    required this.onTap,
    this.centered = false,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: WSpace.x3,
            vertical: WSpace.x1,
          ),
          child: Text(
            text,
            textAlign: centered ? TextAlign.center : TextAlign.start,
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
