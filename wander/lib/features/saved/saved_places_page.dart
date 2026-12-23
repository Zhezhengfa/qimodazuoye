import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/favorites.dart';
import '../../core/saved_places.dart';
import '../../core/tokens.dart';
import '../../core/travel_images.dart';
import '../../ui/travel_image.dart';
import 'saved_place_navigation.dart';

/// 收藏列表使用的通用地点列表。行程页因包含日期、备注和排序，单独实现。
class SavedPlacesPage extends StatelessWidget {
  const SavedPlacesPage({
    super.key,
    required this.titleKey,
    required this.emptyTitleKey,
    required this.emptyHintKey,
    required this.collection,
    required this.removeMessageKey,
  });

  final String titleKey;
  final String emptyTitleKey;
  final String emptyHintKey;
  final SavedPlaceSource collection;
  final String removeMessageKey;

  Future<void> _confirmRemove(BuildContext context, SavedPlace place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('remove')),
        content: Text(context.tr('remove_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('remove')),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await collection.remove(place.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(removeMessageKey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final places = collection.places;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr(titleKey))),
      body: places.isEmpty
          ? _EmptyState(
              title: context.tr(emptyTitleKey),
              hint: context.tr(emptyHintKey),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                WSize.pagePadding,
                WSpace.x3,
                WSize.pagePadding,
                WSpace.x5,
              ),
              itemCount: places.length,
              separatorBuilder: (_, __) => const SizedBox(height: WSpace.x2),
              itemBuilder: (context, index) {
                final place = places[index];
                final imagePath = place.type == SavedPlaceType.city
                    ? TravelImages.cityForNameKey(place.titleKey)
                    : TravelImages.spotFor(
                        id: place.id,
                        titleKey: place.titleKey,
                      );
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: WSpace.x3,
                      vertical: WSpace.x1,
                    ),
                    leading: SizedBox(
                      width: WSize.button,
                      height: WSize.button,
                      child: TravelImage(
                        assetPath: imagePath,
                        icon: place.type == SavedPlaceType.city
                            ? Icons.location_city_outlined
                            : Icons.place_outlined,
                        radius: WRadius.r2,
                      ),
                    ),
                    title: Text(
                      context.tr(place.titleKey),
                      style: WType.body.copyWith(color: scheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: place.romaKey == null
                        ? null
                        : Text(
                            context.tr(place.romaKey!),
                            style: WType.caption.copyWith(
                              color: scheme.outline,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: IconButton(
                      tooltip: context.tr('remove'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmRemove(context, place),
                    ),
                    onTap: () => openSavedPlace(context, place),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WSize.pagePadding * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: WSpace.x6 * 2,
              color: scheme.outline,
            ),
            const SizedBox(height: WSpace.x3),
            Text(
              title,
              style: WType.title.copyWith(color: scheme.onSurface),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: WSpace.x2),
            Text(
              hint,
              style: WType.caption.copyWith(color: scheme.outline),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// P15 · 收藏列表。
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  static const route = '/favorites';

  @override
  Widget build(BuildContext context) {
    return SavedPlacesPage(
      titleKey: 'favorites_title',
      emptyTitleKey: 'favorites_empty',
      emptyHintKey: 'favorites_empty_hint',
      collection: FavoritesScope.of(context),
      removeMessageKey: 'removed',
    );
  }
}
