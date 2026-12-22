$ErrorActionPreference = "Stop"
$lib = "C:\Users\zzf29\Desktop\期末大作业\wander\lib\features"
$enc = New-Object System.Text.UTF8Encoding($false)

$pages = @(
  @{dir='onboarding'; file='onboarding_page.dart'; cls='OnboardingPage'; route='/p1';  key='p1'},
  @{dir='home';       file='home_page.dart';       cls='HomePage';       route='/p2';  key='p2'},
  @{dir='city';       file='city_detail_page.dart';cls='CityDetailPage'; route='/p3';  key='p3'},
  @{dir='map';        file='map_page.dart';        cls='MapPage';        route='/p4';  key='p4'},
  @{dir='spot';       file='spot_detail_page.dart';cls='SpotDetailPage'; route='/p5';  key='p5'},
  @{dir='phrase';     file='phrase_card_page.dart';cls='PhraseCardPage'; route='/p6';  key='p6'},
  @{dir='tools';      file='tools_page.dart';      cls='ToolsPage';      route='/p7';  key='p7'},
  @{dir='currency';   file='currency_page.dart';   cls='CurrencyPage';   route='/p8';  key='p8'},
  @{dir='timezone';   file='timezone_page.dart';   cls='TimezonePage';   route='/p9';  key='p9'},
  @{dir='translate';  file='translate_page.dart';  cls='TranslatePage';  route='/p10'; key='p10'},
  @{dir='profile';    file='profile_page.dart';    cls='ProfilePage';    route='/p11'; key='p11'},
  @{dir='settings';   file='settings_page.dart';   cls='SettingsPage';   route='/p12'; key='p12'}
)

foreach ($p in $pages) {
  $dir = Join-Path $lib $p.dir
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $code = @"
import 'package:flutter/material.dart';

import '../../core/app_state.dart';

/// $($p.key) · 骨架占位，等待实现。
/// 对应原型 prototype/wander.html 的 <!-- PAGE:$($p.key):START --> 段。
class $($p.cls) extends StatelessWidget {
  const $($p.cls)({super.key});

  static const route = '$($p.route)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(context.tr('$($p.key)')),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('$($p.key)'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('$($p.key) · 待实现',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
"@
  $path = Join-Path $dir $p.file
  [System.IO.File]::WriteAllText($path, $code, $enc)
  "wrote " + $path
}
