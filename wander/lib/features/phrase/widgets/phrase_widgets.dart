import 'package:flutter/material.dart';

import '../../../core/tokens.dart';

/// P6 单条短语。
class PhraseRow extends StatelessWidget {
  const PhraseRow({
    super.key,
    required this.local,
    required this.romanization,
    required this.meaning,
    required this.divider,
    required this.isFavorite,
    required this.isPlaying,
    required this.playTooltip,
    required this.stopTooltip,
    required this.favoriteTooltip,
    required this.onPlay,
    required this.onFavorite,
  });

  final String local;
  final String romanization;
  final String meaning;
  final bool divider;
  final bool isFavorite;
  final bool isPlaying;
  final String playTooltip;
  final String stopTooltip;
  final String favoriteTooltip;
  final VoidCallback onPlay;
  final VoidCallback onFavorite;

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
        crossAxisAlignment: CrossAxisAlignment.center,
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
                  romanization,
                  style: WType.caption.copyWith(color: scheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: WSpace.x1),
                Text(
                  meaning,
                  style: WType.caption.copyWith(color: scheme.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: WSpace.x2),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CompactAction(
                icon: isPlaying
                    ? Icons.pause_circle_outline
                    : Icons.play_arrow,
                onTap: onPlay,
                tooltip: isPlaying ? stopTooltip : playTooltip,
              ),
              _CompactAction(
                icon: isFavorite ? Icons.star : Icons.star_border,
                color: scheme.primary,
                onTap: onFavorite,
                tooltip: favoriteTooltip,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactAction extends StatelessWidget {
  const _CompactAction({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: WSpace.x5,
        minHeight: WSpace.x5,
      ),
      iconSize: WSpace.x4 + 2,
      color: color ?? Theme.of(context).colorScheme.primary,
      onPressed: onTap,
      icon: Icon(icon),
    );
  }
}

/// 分类或语速筛选标签。
class PhraseFilterTag extends StatelessWidget {
  const PhraseFilterTag({
    super.key,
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

/// 短语搜索或收藏为空时的状态。
class PhraseEmptyState extends StatelessWidget {
  const PhraseEmptyState({
    super.key,
    required this.message,
    required this.icon,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WSpace.x5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: WSpace.x6 * 2, color: scheme.outline),
            const SizedBox(height: WSpace.x3),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WType.body.copyWith(color: scheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}
