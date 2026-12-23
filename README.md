# Wander · 环球漫游手册

一款离线优先的旅行手册 App：浏览城市与景点、下载城市包、查询短语和工具、规划行程，并把行程导出为图片或 JSON 备份。支持中文、English、한국어和浅色/深色主题，适合作为 Flutter 移动开发课程期末大作业。

## 界面预览

应用包含引导页、首页城市搜索、城市详情、景点详情、地图路线、短语卡、工具中心、汇率、时区、翻译、行程规划、个人中心和设置等页面。

当前仓库内置了东京、京都、巴黎的城市封面，以及浅草寺、筑地市场、涩谷十字路口等景点图片：

| 东京 | 京都 | 巴黎 |
| --- | --- | --- |
| ![东京城市封面](wander/assets/images/cities/tokyo.jpg) | ![京都城市封面](wander/assets/images/cities/kyoto.jpg) | ![巴黎城市封面](wander/assets/images/cities/paris.jpg) |

| 浅草寺 | 筑地市场 | 涩谷十字路口 |
| --- | --- | --- |
| ![浅草寺](wander/assets/images/spots/senso_ji.jpg) | ![筑地市场](wander/assets/images/spots/tsukiji.jpg) | ![涩谷十字路口](wander/assets/images/spots/shibuya.jpg) |

真机界面截图建议放入 `wander/screenshots/`，可按以下文件名补充：

```text
wander/screenshots/android_01_onboarding.png
wander/screenshots/android_02_home.png
wander/screenshots/android_03_city.png
wander/screenshots/android_04_spot.png
wander/screenshots/android_05_trip.png
wander/screenshots/android_06_profile.png
```

补图后可使用下面的网格：

```markdown
| 引导页 | 首页 | 城市详情 |
| --- | --- | --- |
| ![引导页](wander/screenshots/android_01_onboarding.png) | ![首页](wander/screenshots/android_02_home.png) | ![城市详情](wander/screenshots/android_03_city.png) |

| 景点详情 | 行程规划 | 个人中心 |
| --- | --- | --- |
| ![景点详情](wander/screenshots/android_04_spot.png) | ![行程规划](wander/screenshots/android_05_trip.png) | ![个人中心](wander/screenshots/android_06_profile.png) |
```

## 下载安装

当前提供 Android Debug APK 构建方式；仓库暂未发布正式 Release。

```bash
cd wander
flutter pub get
flutter build apk --debug
```

构建产物位于：

```text
wander/build/app/outputs/flutter-apk/app-debug.apk
```

将 APK 传到 Android 手机后安装；如系统提示未知来源，请在系统设置中允许当前文件管理器或浏览器安装应用。

也可以运行到已连接的真机、模拟器或桌面端：

```bash
cd wander
flutter devices
flutter run -d <device-id>
```

已在 Windows 中文项目路径下通过 `android.overridePathCheck=true` 放开 Android Gradle 路径检查，并成功生成 Debug APK。iOS 未纳入本次课程验收，未提供 iOS 签名和发布流程。

## 功能

- **城市探索**：首页城市卡、三语搜索、实时天气、城市收藏和离线包入口。
- **城市详情**：城市信息、分类筛选、景点列表、景点收藏、地址复制、地图和短语入口。
- **景点详情**：介绍、开放时间、分类标签、坐标、收藏、加入行程和路线规划。
- **离线城市包**：下载、重新下载、删除、进度展示、版本与大小记录；包内景点可离线浏览。
- **行程规划**：按日期分组，支持时间、交通、备注、同日排序、点击日期跨日移动。
- **行程导出**：导出文本、JSON 备份、合并/覆盖导入，以及生成行程长图并系统分享。
- **旅行工具**：地图路线估算、汇率、时区、翻译、日语短语 TTS、单位换算等。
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
  "addressKey": "p5_addr",
  "descriptionKeys": ["p5_desc1", "p5_desc2"],
  "lat": 35.7101,
  "lng": 139.7966,
  "imageUrl": "https://example.com/senso-ji.jpg",
  "imageAsset": "assets/images/spots/senso_ji.jpg"
}
```

图片优先级为：

1. `imageUrl` 以 `http` 开头时加载网络图；
2. 否则使用 `imageAsset` 本地资源；
3. 未提供字段时，按景点稳定 ID 或 `nameKey` 匹配内置演示图；
4. 加载失败时显示统一占位图标。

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
