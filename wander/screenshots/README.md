# 真机截图清单

建议使用 Android 真机截取竖屏全屏图，优先保持中文界面、浅色主题、系统字号为默认。截图不要包含开发索引页、调试边框、崩溃提示或测试 SnackBar；如要展示提示，可保留一次正常的成功反馈。

首批已归档 16 张：`android_01`、`android_02`、`android_03`、`android_03b`、`android_03c`、`android_04`、`android_04b`、`android_05`、`android_06`、`android_08`、`android_09b`、`android_10`、`android_11`、`android_12`、`android_13` 和 `android_13b`。有效搜索结果、设置、巴黎景点详情及系统 TTS 设置页仍可补拍；设置页请在 v1.0.2 或更新版本上截取。巴黎景点图若带有明显图库水印，不建议直接用于公开 README。

## 首屏与三城验证（建议 10 张）

| 文件名 | 页面 | 建议操作 |
| --- | --- | --- |
| `android_01_onboarding.png` | 引导页 | 展示中文标题、语言选择和开始按钮。 |
| `android_02_home.png` | 首页 | 展示搜索框、东京城市卡、城市包卡片和底部导航。 |
| `android_03_city.png` | 城市详情 | 展示东京头图、信息标签、快捷入口、分类 Tab 和景点列表。 |
| `android_03b_kyoto_city.png` | 京都详情 | 展示京都头图、伏见稻荷/金阁寺/锦市场各自的景点缩略图。 |
| `android_03c_paris_city.png` | 巴黎详情 | 展示巴黎头图、埃菲尔铁塔/卢浮宫/花神咖啡馆各自的景点缩略图。 |
| `android_04_spot.png` | 景点详情 | 展示浅草寺头图、标签、介绍、地址和底部操作。 |
| `android_04b_kyoto_spot.png` | 京都景点详情 | 建议截取伏见稻荷大社或金阁寺，证明详情图和城市图不同。 |
| `android_04c_paris_spot.png` | 巴黎景点详情 | 建议截取埃菲尔铁塔或卢浮宫，证明详情图和城市图不同。 |
| `android_05_trip.png` | 行程规划 | 展示按日期分组的行程卡片；如有时间、交通、备注更好。 |
| `android_06_profile.png` | 个人中心 | 展示本地档案、四项统计、菜单和语言/主题入口。 |

## 推荐补充 10 张（功能完整性证明）

| 文件名 | 页面 | 建议操作 |
| --- | --- | --- |
| `android_07_search.png` | 搜索结果 | 输入 `东京`、`Tokyo` 或 `とうきょう`，展示跨语言搜索。 |
| `android_08_map_route.png` | 地图路线 | 从景点或行程进入，展示路线、距离、用时和交通方式。 |
| `android_09_phrase.png` | 短语卡 | 展示分类、日语原文、中文释义和朗读按钮。 |
| `android_09b_phrase_tts.png` | 朗读反馈 | 若设备没有日语语音包，截取点击朗读后的 SnackBar 提示和“语音设置”按钮；正常朗读可截取播放中的停止按钮状态。 |
| `android_10_tools.png` | 工具中心 | 展示汇率、时区、翻译等入口。 |
| `android_11_currency.png` | 汇率页 | 最好保留一次成功换算结果；失败兜底也可另拍。 |
| `android_12_timezone.png` | 时区页 | 展示多个城市对照；如新增城市或删除城市，可展示交互结果。 |
| `android_13_translate.png` | 英语翻译 | 展示输入原文、英文译文、复制和收藏结果。 |
| `android_13b_translate_korean.png` | 韩语翻译 | 展示同一原文切换为韩语后的结果，用于证明三语翻译能力。 |
| `android_14_settings.png` | 设置与关于 | 展示三语、深浅主题、协议、隐私和版本信息；请使用 v1.0.2 或更新版本。 |

## 可选扩展截图

- `android_15_packs.png`：离线城市包下载、进度、大小和删除状态。
- `android_16_favorites.png`：收藏的城市或景点列表。
- `android_17_trip_backup.png`：行程 JSON 导出/导入或长图分享面板。
- `android_18_dark_home.png`：深色模式首页或城市详情。
- `android_19_dark_profile.png`：深色模式个人中心。
- `android_09c_tts_settings.png`：点击“语音设置”后打开的系统 TTS/语音引擎页面；不同机型界面可能不同。

## 截图要求

1. 尽量使用相同设备、分辨率、状态栏和导航栏，便于 README 排成统一网格。
2. 截图前清理无关通知、后台弹窗和占位数据；演示数据可保留东京、京都、巴黎和浅草寺等。
3. 若某张图包含手机号、姓名、地址、令牌、密钥或真实个人信息，请先替换为演示数据。
4. 文件名保持英文小写和两位序号，避免中文文件名在部分 GitHub 渲染环境中出现编码问题。
5. 放入本目录后，可在根 README 的“界面预览”中按文件名引用。
