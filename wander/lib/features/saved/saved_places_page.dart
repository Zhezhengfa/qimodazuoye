import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/favorites.dart';
import '../../core/saved_places.dart';
import '../../core/tokens.dart';
import '../../core/trips.dart';
import '../city/city_detail_page.dart';
import '../spot/spot_detail_page.dart';

/// 收藏与行程共用的地点列表。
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
  final PlaceCollection collection;
  final String removeMessageKey;

  Future<void> _confirmRemove(
    BuildContext context,
    SavedPlace place,
  ) async {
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

  void _openPlace(BuildContext context, SavedPlace place) {
    if (place.type == SavedPlaceType.city) {
      Navigator.of(context).pushNamed(CityDetailPage.route);
      return;
    }

    Navigator.of(context).pushNamed(
      SpotDetailPage.route,
      arguments: SpotDetailArguments(
        spotId: place.id,
        titleKey: place.titleKey,
        localKey: place.localKey ?? 'p5_local',
        romaKey: place.romaKey ?? 'p5_roma',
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
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: WSpace.x3,
                      vertical: WSpace.x1,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: scheme.surfaceContainerHighest,
                      child: Icon(
                        place.type == SavedPlaceType.city
                            ? Icons.location_city_outlined
                            : Icons.place_outlined,
                        color: scheme.secondary,
                        size: WSpace.x5,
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
                    onTap: () => _openPlace(context, place),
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

/// P14 · 行程列表。
class TripPage extends StatelessWidget {
  const TripPage({super.key});

  static const route = '/trips';

  @override
  Widget build(BuildContext context) {
    return SavedPlacesPage(
      titleKey: 'trip_title',
      emptyTitleKey: 'trip_empty',
      emptyHintKey: 'trip_empty_hint',
      collection: TripScope.of(context),
      removeMessageKey: 'removed',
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
