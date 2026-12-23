# Wander 开发与实现说明

本文是 Wander 的详细开发文档，包含技术栈、页面路由、数据存储、联网实现、测试与已知限制。项目简介、下载方式、功能概览和截图目录请查看仓库根目录的 [README.md](../../README.md)。

Wander 是一款离线优先的城市旅行手账 App：装进手机就能翻城市包、看点位、查短语、换算汇率与时区，全程不依赖后端与登录。本仓库为移动开发课程期末大作业，原型先行、再落地为可运行的 Flutter 工程。

## 一、项目简介

- **定位**：单人可完成的离线旅行手册，面向出国前的准备与途中查阅。
- **范围**：1 个城市包；无地图瓦片、无后端、无登录；保留离线浏览、收藏、三语切换、翻译、路线估算/路网规划与工具换算的完整界面和本地状态。
- **界面**：375×812 手机画布，Material 3 设计令牌，浅色 / 深色双主题，中 / 英 / 韩三语。
- **入口**：应用启动后进入 P1 引导页（`/p1`），完成语言选择或跳过引导后进入 P2 首页；开发索引页已移除。

## 二、技术栈

| 项 | 说明 |
| --- | --- |
| 框架 | Flutter（stable），Dart，Material 3 |
| 状态管理 | 自带 `InheritedWidget`（`WScope` 下发语言/主题、`FavoritesScope` 下发收藏、`TripScope` 下发行程），根 `WanderApp` 监听设置模型并重建 `MaterialApp`，确保主题模式即时生效；未引入额外状态管理库 |
| 本地存储 | `shared_preferences` 持久化收藏条目、行程条目（标题与三语键、经纬度、日期、时间、备注、交通方式、手动顺序；兼容旧版纯 ID 和旧版地点 JSON）、翻译收藏条目、短语收藏 ID、自定义时区城市、语言、主题设置、网络响应缓存、城市包元数据和 Web 端城市包正文；原生端城市包正文写入应用文档目录 |
| 联网能力 | `http` 访问汇率、天气、翻译、OSRM 路线接口与城市包清单/下载；统一超时、错误模型、过期缓存、下载进度、失败重试和离线兜底。路网请求失败时按交通方式的速度、绕行系数和 Haversine 距离生成估算路线 |
| 城市包 | `path_provider` 管理本地 JSON 文件；P12 进入离线包管理页，支持下载、重新下载、删除、版本/大小/时间展示。P3 优先读取包内 `spots` 渲染列表，未下载、解析失败或无点位时回退内置数据；点击点位携带稳定 ID 进入 P5。城市包点位还支持可选 `imageUrl` / `imageAsset` 字段，未提供时按稳定 ID、名称键映射内置演示图 |
| 图片资源 | `assets/images/cities/` 与 `assets/images/spots/` 内置东京、京都、巴黎及浅草寺、筑地市场、涩谷十字路口演示图；统一由 `TravelImage` 处理资源图、网络图、加载失败和无图兜底。图片仅用于课程演示，正式发布前应替换为已授权或自行拍摄的素材 |
| 国际化 | `core/i18n.dart` 内置中 / 英 / 韩三语词典，页面统一 `context.tr(key)` 取文案 |
| 主题 | `core/theme.dart` 浅 / 深两套 `ColorScheme`；颜色 / 间距 / 圆角 / 字级全部取自 `core/tokens.dart` |
| 测试 | `flutter_test` 组件测试 + golden 快照（`test/goldens/`）人工目检 |
| 第三方依赖 | `cupertino_icons`、`shared_preferences`、`http`、`path_provider`、`share_plus`、`file_selector`、`flutter_tts`；日期/时间选择器使用 Flutter SDK 自带的 `flutter_localizations` |

## 三、功能清单（12 屏）

| 路由 | 页面 | 文件 |
| --- | --- | --- |
| `/p1` | 引导页 | `lib/features/onboarding/onboarding_page.dart` |
| `/p2` | 首页 · 城市卡列表 | `lib/features/home/home_page.dart` |
| `/p3` | 城市详情 | `lib/features/city/city_detail_page.dart` |
| `/p4` | 地图 · 坐标路线、交通切换、路段摘要与离线估算 | `lib/features/map/map_page.dart` |
| `/p5` | 点位详情 | `lib/features/spot/spot_detail_page.dart` |
| `/p6` | 短语卡 · 16 条高频短语、四分类、三语搜索、收藏筛选与语速选择 | `lib/features/phrase/phrase_card_page.dart` |
| `/p7` | 工具中心 | `lib/features/tools/tools_page.dart` |
| `/p8` | 汇率换算 · 真实汇率、键盘与失败重试 | `lib/features/currency/currency_page.dart` |
| `/p9` | 时区 · 多城对照、滑块、自定义城市增删与本地持久化 | `lib/features/timezone/timezone_page.dart` |
| `/p10` | 翻译 · 防抖请求、缓存、复制/收藏结果、失败重试与本地示例兜底 | `lib/features/translate/translate_page.dart` |
| `/p11` | 我的 · 资料 / 统计 / 菜单 | `lib/features/profile/profile_page.dart` |
| `/p12` | 设置与关于 | `lib/features/settings/settings_page.dart` |
| `/terms`、`/privacy` | 用户协议、隐私政策 | `lib/features/settings/legal_pages.dart` |
| `/packs` | 扩展页 · 离线城市包管理 | `lib/features/packs/offline_packs_page.dart` |
| `/trips` | 扩展页 · P14 按日期分组的行程规划（时间、交通、备注、排序、文本/JSON/图片导出、备份导入、进入路线地图） | `lib/features/trip/trip_page.dart`、`trip_image_page.dart` |
| `/favorites` | 扩展页 · 我的收藏列表 | `lib/features/saved/saved_places_page.dart` |
| `/translation-favorites` | 扩展页 · 翻译收藏列表 | `lib/features/translate/translation_favorites_page.dart` |

已实现的能力：三语切换、深浅/跟随系统主题切换（设置页与我的页均可操作并持久化）、城市与点位收藏、P5 加入/移出行程、P14 行程按日期分组、时间/交通/备注编辑、同日拖拽排序、系统分享或复制为文本、JSON 文件备份与合并/覆盖导入、行程长图预览与 PNG 系统分享并本地持久化、P14 一键进入 P4 路线视图、P5 携带当前点位进入地图、P4 按行程顺序绘制坐标路线并切换步行/地铁/公交/出租车/自驾、在线 OSRM 路网与缓存/离线估算兜底、收藏与行程列表查看/删除/重新进入详情、翻译结果收藏与独立列表、P9 自定义时区城市增删与持久化、P6 短语三语搜索/分类筛选/收藏筛选与本地持久化、日语原文 TTS 朗读/停止/语速切换和失败提示、P11 城市/短语/收藏/行程统计联动、首页城市搜索（三语名称/副标题索引、空结果与一键清空）、首页实时天气、汇率在线换算、在线翻译与缓存兜底、翻译结果复制、用户协议/隐私政策/开源许可/关于信息、城市包清单/下载/文件缓存/删除/进度与重试、P3 离线点位渲染及点位参数跳转、底部导航四项（首页 / 城市 / 工具 / 我的）、列表与详情跳转闭环。

## 四、目录结构

```
wander/
├── assets/
│   └── images/
│       ├── cities/                # 城市封面
│       └── spots/                # 景点缩略图与详情头图
├── lib/
│   ├── main.dart                  # 入口
│   ├── app.dart                   # 路由表 + 主题/语言/本地化下发
│   ├── core/
│   │   ├── tokens.dart            # 设计令牌（颜色 / 间距 / 圆角 / 字级 / 尺寸）
│   │   ├── theme.dart             # 浅 / 深两套 ColorScheme
│   │   ├── app_state.dart         # AppSettingsModel + WScope + context.tr 扩展
│   │   ├── favorites.dart         # 收藏模型 + FavoritesScope
│   │   ├── trips.dart             # 行程条目、日期/时间/备注/交通/排序、迁移与 TripScope
│   │   ├── date_format.dart       # 中/英/韩日期与时间格式
│   │   ├── trip_exporter.dart     # 行程纯文本导出
│   │   ├── trip_backup.dart       # 行程 JSON 备份编解码、旧格式兼容与导入结果
│   │   ├── trip_backup_files.dart # JSON 文件选择、系统分享与文件名生成
│   │   ├── trip_image_share.dart # 行程卡片 PNG 渲染、文件命名与图片分享
│   │   ├── trip_share.dart        # 系统分享面板与剪贴板兜底
│   │   ├── translation_favorites.dart # 翻译收藏条目、持久化与作用域
│   │   ├── phrase_favorites.dart  # 短语收藏 ID、持久化与作用域
│   │   ├── phrase_tts.dart       # 短语日语朗读、语速、播放状态和失败降级
│   │   ├── timezone_cities.dart   # 时区城市、偏移计算、持久化与作用域
│   │   ├── travel_catalog.dart    # 城市与短语静态目录
│   │   ├── travel_images.dart     # 城市/景点内置图片映射与可选城市包图片字段
│   │   ├── saved_places.dart      # 收藏/行程共用的地点条目、经纬度、迁移与持久化
│   │   ├── geo.dart               # 坐标、Haversine 距离、交通方式与路线模型
│   │   ├── data/network.dart      # HTTP 客户端、汇率/天气/翻译仓库与服务注入
│   │   ├── data/route_repository.dart # OSRM 路网请求、缓存和离线估算
│   │   ├── data/packs.dart        # 城市包清单、下载进度、点位坐标、元数据与状态管理
│   │   ├── data/pack_file_*.dart  # 原生文件存储与 Web 本地缓存的平台实现
│   │   └── i18n.dart              # 中 / 英 / 韩三语词典
│   ├── ui/
│   │   ├── w_bottom_nav.dart      # 公共底部导航
│   │   ├── travel_image.dart      # 资源/网络图片、圆角、加载与失败兜底
│   │   └── w_device_frame.dart    # 桌面 / 宽屏下的手机画框
│   ├── features/                  # 12 个主页面、P4 路线组件、协议/隐私/离线包/行程（含长图分享）/地点收藏/翻译收藏扩展页
│   └── ...
├── test/
│   ├── widget_test.dart           # 三语言 × 字号、P6 TTS、P14 跨日移动/JSON/图片导出、路线入口交互与 golden 快照用例
│   ├── trip_backup_test.dart      # JSON 备份、旧 ID 格式、损坏文件、合并/覆盖导入与跨日移动测试
│   ├── route_test.dart            # 距离、交通估算、OSRM 解析/缓存和错误兜底
│   ├── app_render_test.dart       # 整机桌面尺寸渲染
│   └── goldens/                   # 快照目检图
├── tool/                          # i18n 抽取 / 屏幕占位生成脚本
└── pubspec.yaml
```

仓库根目录另有原型与文档：

```
prototype/wander.html      # 12 屏 HTML 原型（三语词典内嵌）
prototype/tokens.md        # 令牌与 Flutter 映射表
Wander-开发方案-必做精简版.html
Wander-原型规范.md
```

## 五、运行与测试

环境要求：Flutter stable（Dart SDK ^3.13.3），已配置 Android SDK / Chrome 或 Windows 桌面运行端。

```bash
# 拉取依赖
flutter pub get

# 运行（可选 -d chrome / -d windows / -d <android 设备>）
flutter run

# 跑全部组件测试、仓库测试与快照（最近一次全量运行通过；用例数以 flutter test 末尾计数为准）
flutter test

# 更新 golden 快照（布局改动后）
flutter test --update-goldens
```

> 说明：`flutter analyze` 在当前中文路径下可能触发 analysis server 的编码异常；编译与布局以 `flutter test` 和 `flutter build web` 为准。Web 端若白屏，多为 CanvasKit CDN 拉取失败，可加 `--no-web-resources-cdn` 或改跑桌面端。当前项目已通过 `android.overridePathCheck=true` 放开 Windows 中文路径检查，并成功生成 Debug APK；课程演示优先使用 `flutter build apk --debug --split-per-abi --target-platform android-arm64` 生成 `arm64-v8a` 分包。若后续 NDK、原生插件或 Release 签名在该路径下异常，建议把工程复制或映射到纯英文路径后再构建。

## 六、屏幕预览

交付截图可在真机或模拟器运行后获取；当前已通过 Debug APK 在真机上确认启动、P1 引导与 P3 城市详情渲染。也可运行后按 `/p1` ~ `/p14` 路由逐屏截图，或使用 `test/goldens/` 中的桌面与核心页面快照。

## 七、设计规范与已知限制

**规范约束**（见 `.trae/rules/project.md`）：

- 颜色 / 间距 / 圆角 / 字级只取 `tokens.dart`，页面禁止裸色值与自定义 `ThemeData`。
- 界面文案一律 `context.tr(key)`，禁止中文硬编码；`Row` 内 `Text` 必须 `Expanded` / `Flexible` + `maxLines: 1` + `ellipsis`。
- 单页尽量不超过 200 行，超出部分拆到 `widgets/` 子目录。

**联网实现与边界**：

- 汇率：`https://open.er-api.com/v6/latest/CNY`；成功后更新换算率和时间，失败时优先读取过期缓存，没有缓存则保留本地演示汇率并显示重试。
- 天气：`https://api.open-meteo.com/v1/forecast`；当前只展示东京实时温度，失败时保留首页原有天气文案。
- 翻译：`https://api.mymemory.translated.net/get`；输入停顿 500ms 后请求，按“目标语言 + 原文”缓存 1 天，失败时优先读取旧缓存，空输入仍展示内置短语示例。
- 路线：步行/驾车请求 `https://router.project-osrm.org/route/v1/{profile}`，缓存 12 小时；地铁、公交和网络失败时使用 Haversine 距离、绕行系数与交通速度估算。
- 所有请求统一 10 秒超时；网络层位于 `lib/core/data/`，页面通过 `ServicesScope.of(context)` 获取仓库、`RouteRepository` 或 `PackController`。
- 城市包：先拉取 `packs/index.json` 清单，再按版本化 URL 下载 JSON；原生端保存到应用文档目录的 `wander_packs/`，Web 端保存到 `SharedPreferences`，元数据记录版本、大小、下载时间和存储位置。
- 城市包当前已打通下载、缓存、删除、重试、P3 状态展示和包内点位渲染：P3 会优先读取已安装 JSON 的 `spots`，点位名称、外文原名、时间、分类、标签、地址、简介和经纬度均由城市包字段与三语键共同驱动；删除城市包或包内无有效点位时回退内置示例。P5 地址复制、加入/移出行程、携带坐标进入 P4 已接通；P14 支持日期分组、点击卡片日期跨日移动、时间/交通/备注编辑、同日排序、系统分享、复制文本、导出带版本号的 JSON 备份文件、选择 JSON 文件后合并或覆盖导入、生成行程长图预览并分享 PNG；导入会兼容旧版纯 ID 数组，跳过无效记录并反馈新增、更新和跳过数量。P14 还可一键进入按行程顺序规划的 P4 路线页。P4 对步行和驾车使用 OSRM 路网几何/耗时，对地铁、公交等公共交通使用经验速度与绕行系数；网络失败、接口异常或缓存过期时回退直线估算和本地缓存，缺少坐标的点位会跳过并提示。行程和收藏均可在独立列表中删除并重新进入对应页面。

**已知限制**：已在中文路径下成功构建 Debug APK，并生成 `arm64-v8a` 分包（`build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk`）；当前已在真机确认应用可启动、P1/P3 可渲染及部分修复流程。Android 权限弹窗、系统分享、网络请求、本地持久化、TTS 语音包和其余交互仍建议在最终答辩前用真机完整走查。TTS 已实现日语语种回退、失败提示和通过 `wander/tts_settings` MethodChannel 跳转系统 TTS 设置（厂商无独立页面时回退应用详情页）；若设备本身没有日语语音数据，仍需用户在系统设置中安装或启用。内置图片来自公开检索结果，仅用于课程演示；若用于公开上架、宣传或商用，应替换为拥有合法授权的图片、自行拍摄照片或随城市包分发的素材。P4 仍使用坐标投影的离线示意画布，未接入真实地图瓦片、实时路况、转向语音和公共交通班次，OSRM 公共交通模式也只是经验估算；更多短语内容、行程跨日拖拽、PDF 排版导出、真实地理编码和离线导航仍待增强；行程长图通过系统分享面板保存或发送，未单独提供直接写入系统相册的入口；首页搜索范围为内置城市与已下载城市包；翻译接口存在免费调用额度，频繁请求可能返回限流错误，当前会进入失败/缓存兜底。
