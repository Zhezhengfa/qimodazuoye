import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/app.dart';
import 'package:wander/core/travel_images.dart';

/// 桌面尺寸下渲染整个 App，验证手机画框与整体首帧。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('整机 · 1440×900 桌面尺寸渲染', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WanderApp());
    await tester.runAsync(() async {
      final context = tester.element(find.byType(WanderApp));
      for (final asset in [
        TravelImages.cityTokyo,
        TravelImages.cityKyoto,
        TravelImages.cityParis,
        TravelImages.spotSensoJi,
        TravelImages.spotTsukiji,
        TravelImages.spotShibuya,
      ]) {
        await precacheImage(AssetImage(asset), context);
      }
    });
    await tester.pumpAndSettle();

    final err = tester.takeException();
    debugPrint('FIRST FRAME EXCEPTION: $err');

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/app_desktop.png'),
    );

    // 必须在测试体结束前复位，否则框架会判定「调试变量被改动」。
    debugDefaultTargetPlatformOverride = null;
  });
}
