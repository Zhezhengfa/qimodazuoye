# Wander · 环球漫游手册

一款离线优先的旅行手册 App：浏览城市与景点、下载城市包、查询短语和工具、规划行程，并把行程导出为图片或 JSON 备份。支持中文、English、한국어和浅色/深色主题，适合作为 Flutter 移动开发课程期末大作业。

## 界面预览

应用包含引导页、首页城市搜索、城市详情、景点详情、地图路线、短语卡、工具中心、汇率、时区、翻译、行程规划、个人中心和设置等页面。东京、京都、巴黎均有独立的城市介绍、景点、美食/必去分类和坐标数据；京都与巴黎的离线城市包仍为课程演示数据，短语库目前以日语日常表达为主。

当前仓库内置东京、京都、巴黎的城市封面，以及九张对应景点图片；景点列表、详情、收藏和城市地图入口会优先使用这些独立素材：

| 东京城市封面 | 京都城市封面 | 巴黎城市封面 |
| --- | --- | --- |
| ![东京城市封面](wander/assets/images/cities/tokyo.jpg) | ![京都城市封面](wander/assets/images/cities/kyoto.jpg) | ![巴黎城市封面](wander/assets/images/cities/paris.jpg) |

| 浅草寺 | 筑地市场 | 涩谷十字路口 |
| --- | --- | --- |
| ![浅草寺](wander/assets/images/spots/senso_ji.jpg) | ![筑地市场](wander/assets/images/spots/tsukiji.jpg) | ![涩谷十字路口](wander/assets/images/spots/shibuya.jpg) |

| 伏见稻荷大社 | 金阁寺 | 锦市场 |
| --- | --- | --- |
| ![伏见稻荷大社](wander/assets/images/spots/fushimi.jpg) | ![金阁寺](wander/assets/images/spots/kinkaku.jpg) | ![锦市场](wander/assets/images/spots/nishiki.jpg) |

| 埃菲尔铁塔 | 卢浮宫 | 花神咖啡馆 |
| --- | --- | --- |
| ![埃菲尔铁塔](wander/assets/images/spots/eiffel.jpg) | ![卢浮宫](wander/assets/images/spots/louvre.jpg) | ![花神咖啡馆](wander/assets/images/spots/cafe_flore.jpg) |

完整截图清单、文件名和建议操作见 [真机截图目录](wander/screenshots/README.md)。首批已归档引导、首页、三城列表、京都景点详情、浅草寺详情、行程、地图、朗读反馈、个人中心、工具、汇率、时区和三语翻译截图。有效搜索结果、设置与关于、巴黎独立景点详情仍建议补拍；设置页建议安装 v1.0.2 后再截取，避免版本号仍显示旧版。巴黎景点截图若使用带明显图库水印的素材，不建议直接放入公开 README，可替换为授权图片、自行拍摄素材或重新截取无水印页面。

### 核心页面

| 引导页 | 首页 | 东京城市详情 |
| --- | --- | --- |
| ![引导页](wander/screenshots/android_01_onboarding.png) | ![首页](wander/screenshots/android_02_home.png) | ![东京城市详情](wander/screenshots/android_03_city.png) |

| 京都城市详情 | 巴黎城市详情 | 浅草寺详情 |
| --- | --- | --- |
| ![京都城市详情](wander/screenshots/android_03b_kyoto_city.png) | ![巴黎城市详情](wander/screenshots/android_03c_paris_city.png) | ![浅草寺详情](wander/screenshots/android_04_spot.png) |

| 地图路线 | 短语朗读反馈 | 个人中心 |
| --- | --- | --- |
| ![地图路线](wander/screenshots/android_08_map_route.png) | ![短语朗读反馈](wander/screenshots/android_09b_phrase_tts.png) | ![个人中心](wander/screenshots/android_06_profile.png) |

| 京都景点详情 | 行程规划 | 时区对照 |
| --- | --- | --- |
| ![京都景点详情](wander/screenshots/android_04b_kyoto_spot.png) | ![行程规划](wander/screenshots/android_05_trip.png) | ![时区对照](wander/screenshots/android_12_timezone.png) |

### 工具与翻译

| 工具中心 | 汇率换算 |
| --- | --- |
| ![工具中心](wander/screenshots/android_10_tools.png) | ![汇率换算](wander/screenshots/android_11_currency.png) |

| 英语翻译 | 韩语翻译 |
| --- | --- |
| ![英语翻译](wander/screenshots/android_13_translate.png) | ![韩语翻译](wander/screenshots/android_13b_translate_korean.png) |

## 下载安装

当前课程验收版本为 Android `arm64-v8a` Debug 分包，已发布到 GitHub Release；iOS 未纳入本次课程验收，暂未提供安装包。

- **iOS**：暂未提供 App Store 或 TestFlight 安装包。
- **Android**：扫码下载，或从 [GitHub Releases](https://github.com/Zhezhengfa/qimodazuoye/releases/latest) 下载 `Wander-v1.0.2-android-arm64-debug.apk`。该包适用于近年的 64 位 ARM 真机；若使用较老的 32 位设备，可改用通用包构建。

<p align="center">
  <img src="wander/screenshots/download-qr.png" width="220" alt="Wander Android APK 下载二维码">
</p>

二维码指向 GitHub 最新 Release 页面；扫码后若微信或系统浏览器拦截下载，请点击右上角菜单选择“在浏览器打开”。下载完成后点击 APK 安装，并允许当前浏览器或文件管理器安装未知来源应用。

也可以在本地重新构建 64 位 ARM 分包：

```bash
cd wander
flutter pub get
flutter build apk --debug --split-per-abi --target-platform android-arm64
```

本地构建产物位于：

```text
wander/build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk
```

如需同时生成所有 ABI 的通用 Debug 包：

```bash
flutter build apk --debug
```

通用包产物为：

```text
wander/build/app/outputs/flutter-apk/app-debug.apk
```

也可以运行到已连接的真机、模拟器或桌面端：

```bash
cd wander
flutter devices
flutter run -d <device-id>
```

已在 Windows 中文项目路径下通过 `android.overridePathCheck=true` 放开 Android Gradle 路径检查，并成功生成 Debug APK。

## 功能

- **城市探索**：首页城市卡、三语搜索、实时天气、城市收藏和离线包入口。
- **城市详情**：东京/京都/巴黎独立资料、城市信息、全部/必去/美食分类筛选、景点列表、景点收藏、地址复制、城市点位地图和短语入口。
- **景点详情**：介绍、开放时间、分类标签、坐标、收藏、加入行程和路线规划。
- **离线城市包**：下载、重新下载、删除、进度展示、版本与大小记录；包内景点可离线浏览。
- **行程规划**：按日期分组，支持时间、交通、备注、同日排序、点击日期跨日移动。
- **行程导出**：导出文本、JSON 备份、合并/覆盖导入，以及生成行程长图并系统分享。
- **旅行工具**：地图路线估算、汇率、时区、翻译、日语短语 TTS、单位换算等。
- **短语朗读**：默认使用 `ja-JP`，设备缺少日语语音时会尝试 `ja` 等兼容语种；仍不可用时会显示提示，并提供“语音设置”操作直接跳转系统 TTS 设置页（厂商无独立页面时回退到应用详情页）。
- **个性化**：中/英/韩切换、浅色/深色/跟随系统、城市与景点收藏、短语和翻译收藏、本地统计。
- **本地优先**：收藏、行程、设置、时区、翻译缓存、城市包等数据保存在设备本地；网络不可用时保留缓存、本地数据或估算结果。

## 城市包与图片格式

城市包 JSON 的 `spots` 数组支持以下字段：

```json
{
  "id": "spot_demo_tokyo_1",
  "nameKey": "spot1",
  "localKey": "p5_local",
  "romaKey": "p5_roma",
  "hoursKey": "spot1_hours",
  "categoryKey": "spot1_cat",
  "tagKey": "tag_free",
  "filterKey": "must",
  "addressKey": "p5_addr",
  "descriptionKeys": ["p5_desc1", "p5_desc2"],
  "lat": 35.7101,
  "lng": 139.7966,
  "imageUrl": "https://example.com/senso-ji.jpg",
  "imageAsset": "assets/images/spots/senso_ji.jpg"
}
```

`filterKey` 为可选的分类筛选标识：`must` 表示“必去”，`food` 表示“美食”；未提供时，应用会结合 `tagKey`、`categoryKey` 中的市场/美食分类进行兼容判断。

图片优先级为：

1. `imageUrl` 以 `http` 开头时加载网络图；
2. 否则使用 `imageAsset` 本地资源；
3. 未提供字段时，按景点稳定 ID 或 `nameKey` 匹配内置演示图；
4. 仍未匹配时使用所属城市封面；
5. 加载失败时显示统一占位图标。

当前图片来自公开网页检索结果，仅用于课程演示和答辩截图。若用于公开发布、宣传或商业用途，应替换为已授权图片、自行拍摄照片或随城市包分发的素材。

## 开发

环境要求：Flutter stable、Dart SDK `^3.13.3`、Android SDK；Windows 桌面端或 Web 端也可作为调试平台。

```bash
cd wander
flutter pub get
flutter test
flutter run
```

三语文案统一维护在 `wander/lib/core/i18n.dart`。原型修改后可运行：

```powershell
cd wander
pwsh tool/gen_i18n.ps1
```

主要目录：

```text
wander/
├── assets/images/          # 城市与景点演示图片
├── lib/
│   ├── core/               # 数据模型、存储、网络、城市包、行程和国际化
│   ├── features/           # 12 个主页面及收藏、行程、离线包等扩展页
│   ├── ui/                 # 公共组件，包括统一图片组件
│   └── app.dart            # 路由表和应用入口
├── packs/                  # 城市包 JSON 示例
├── test/                   # 单元测试、组件测试和 Golden 快照
└── screenshots/            # 真机截图目录
```

详细架构、联网接口、本地存储、测试覆盖、已知限制和历史功能说明见 [开发与实现文档](wander/docs/DEVELOPMENT.md)。

## 隐私

收藏、行程、设置、城市包、翻译结果和其他本地数据仅存储在用户设备上。汇率、天气、翻译、路线和城市包下载需要访问对应在线服务；网络请求失败时会使用缓存、本地演示数据或离线估算结果。

## 后续可扩展

- 接入真实地图瓦片、定位、导航和实时路况；
- 增加更多城市包、景点图片和离线语音资源；
- 支持行程拖拽排序、PDF 导出、相册保存和多人共享；
- 增加地理编码、离线导航、住宿/餐饮预订联动；
- 为 Release 构建配置正式签名、版本更新和应用商店发布流程。
