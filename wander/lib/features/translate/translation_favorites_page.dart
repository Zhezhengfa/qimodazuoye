import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_state.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';
import '../../core/translation_favorites.dart';

/// P16 · 收藏的翻译结果列表。
class TranslationFavoritesPage extends StatelessWidget {
  const TranslationFavoritesPage({super.key});

  static const route = '/translation-favorites';

  Future<void> _confirmRemove(
    BuildContext context,
    TranslationEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('remove')),
        content: Text(dialogContext.tr('remove_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.tr('remove')),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await TranslationFavoritesScope.of(context).remove(entry.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('removed'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, TranslationEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: entry.result));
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = TranslationFavoritesScope.of(context).entries;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('translation_fav_title'))),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(WSize.pagePadding * 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.translate_outlined,
                      size: WSpace.x6 * 2,
                      color: scheme.outline,
                    ),
                    const SizedBox(height: WSpace.x3),
                    Text(
                      context.tr('translation_fav_empty'),
                      style: WType.title.copyWith(color: scheme.onSurface),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: WSpace.x2),
                    Text(
                      context.tr('translation_fav_hint'),
                      style: WType.caption.copyWith(color: scheme.outline),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                WSize.pagePadding,
                WSpace.x3,
                WSize.pagePadding,
                WSpace.x5,
              ),
              itemCount: entries.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: WSpace.x2),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final targetName =
                    AppStrings.labels[entry.target] ?? entry.target;
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(WRadius.r3),
                    onTap: () => _copy(context, entry),
                    child: Padding(
                      padding: const EdgeInsets.all(WSpace.x3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.source,
                                  style: WType.body.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: WSpace.x2),
                              _LanguageChip(label: targetName),
                            ],
                          ),
                          const SizedBox(height: WSpace.x2),
                          Text(
                            entry.result,
                            style: WType.body.copyWith(
                              color: scheme.secondary,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: WSpace.x1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => _copy(context, entry),
                                icon: const Icon(Icons.copy_outlined, size: 18),
                                label: Text(
                                  context.tr('copy_success'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _confirmRemove(context, entry),
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: Text(
                                  context.tr('remove'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x2,
        vertical: WSpace.x1 / 2,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        label,
        style: WType.caption.copyWith(color: scheme.outline),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
