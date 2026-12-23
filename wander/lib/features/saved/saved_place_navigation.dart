import 'package:flutter/material.dart';

import '../../core/saved_places.dart';
import '../../core/travel_images.dart';
import '../city/city_detail_page.dart';
import '../spot/spot_detail_page.dart';

/// 从收藏或行程列表打开对应城市/点位详情。
void openSavedPlace(BuildContext context, SavedPlace place) {
  if (place.type == SavedPlaceType.city) {
    Navigator.of(context).pushNamed(
      CityDetailPage.route,
      arguments: CityDetailArguments(cityKey: place.id),
    );
    return;
  }

  Navigator.of(context).pushNamed(
    SpotDetailPage.route,
    arguments: SpotDetailArguments(
      spotId: place.id,
      titleKey: place.titleKey,
      localKey: place.localKey ?? 'p5_local',
      romaKey: place.romaKey ?? 'p5_roma',
      latitude: place.latitude,
      longitude: place.longitude,
      imagePath: TravelImages.spotFor(
        id: place.id,
        titleKey: place.titleKey,
      ),
    ),
  );
}
