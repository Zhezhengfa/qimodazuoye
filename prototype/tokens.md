# Wander 原型 Token 与 Flutter 映射表

> 对应文件：`prototype/wander.html` 的 `:root` 令牌与组件类。
> 画布固定 375×812，逻辑像素；Flutter 侧默认 `MediaQuery` 逻辑像素一致。
> 所有间距 / 圆角 / 字号只取自下方枚举；颜色只用一套 ColorScheme（浅/深同源）。

## 1. 画布与基础尺寸

| 项 | 值 | 来源 | Flutter 写法 |
|---|---|---|---|
| 画布 | 375 × 812 | `.stage{width:375;height:812}` | `MaterialApp(home:...)` + 真机逻辑像素 |
| 画布圆角 | 20 | `--r-4:20px` | 容器圆角，非系统项 |
| 状态栏 | 44 | `.statusbar{height:44}` | 系统状态栏，Flutter 由 `AppBar`/`SafeArea` 接管 |
| AppBar 高 | 56 | `.appbar{height:56}` | `AppBar(toolbarHeight: 56)` |
| 底部导航高 | 80（含安全区 34） | `.bottom-nav{height:80;padding-bottom:34}` | `NavigationBar` + `SafeArea` |
| 页面左右边距 | 20 | `padding:0 20px` | `EdgeInsets.symmetric(horizontal: 20)` |
| 有底部导航时滚动区底部留白 | 114（80+34） | `.stage[data-nav] .scroll{padding-bottom:114}` | 列表底部加 `EdgeInsets.only(bottom: 114)` 或 `SafeArea` |

## 2. ColorScheme（`ThemeData.colorScheme`）

| 令牌 | 浅色值 | 深色值（`body.dark` 覆盖） | M3 ColorScheme 角色 |
|---|---|---|---|
| `--primary` | `#C0432C` | `#E0715C` | `primary` / `onPrimary` 的底 |
| `--on-primary` | `#FFFDF7` | `#FFFDF7`（不变） | `onPrimary` |
| `--secondary` | `#2F5D50` | `#2F5D50`（不变） | `secondary` |
| `--surface` | `#FFFDF7` | `#1E1B18` | `surface` |
| `--on-surface` | `#1C1A17` | `#EFE9DB` | `onSurface` |
| `--surface-variant` | `#F4F1E8` | `#161310` | `surfaceContainerHighest` / `surfaceVariant` |
| `--outline` | `#C9C3B3` | `#4A443B` | `outline`（描边、分割线） |
| `--error` | `#B3261E` | `#B3261E`（不变） | `error` |

> 深色只在 Theme 级替换这 5 个角色（surface / surfaceVariant / onSurface / outline / primary），其余令牌不动；组件不写单元素深色样式。
> Flutter：`final lightScheme = ColorScheme(...)` 与 `darkScheme` 同源，`ThemeData(useMaterial3: true, colorScheme: scheme)`。

## 3. 间距（`EdgeInsets`，只取以下值）

| 令牌 | 值 | M3 间距栅格 | Flutter 示例 |
|---|---|---|---|
| `--sp-1` | 4 | 4 dp grid | `EdgeInsets.all(4)` |
| `--sp-2` | 8 | 8 dp grid | `EdgeInsets.all(8)` / `gap: 8` |
| `--sp-3` | 12 | 12 dp grid | `EdgeInsets.all(12)` |
| `--sp-4` | 16 | 16 dp grid | `EdgeInsets.symmetric(horizontal: 16)` |
| `--sp-5` | 24 | 24 dp grid | `EdgeInsets.all(24)` |
| `--sp-6` | 32 | 32 dp grid | `EdgeInsets.all(32)` |

## 4. 圆角（`BorderRadius`，只取以下值）

| 令牌 | 值 | M3 shape 角色 | Flutter 写法 |
|---|---|---|---|
| `--r-1` | 4 | extraSmall | `BorderRadius.circular(4)` |
| `--r-2` | 8 | small | `BorderRadius.circular(8)` |
| `--r-3` | 12 | medium | `BorderRadius.circular(12)` |
| `--r-4` | 20 | large / extraLarge 之间 | `BorderRadius.circular(20)` |
| `--r-5` | 999（全圆角） | full | `BorderRadius.circular(999)` |

## 5. 文字字级（`TextStyle`）

| 令牌 | 字号 / 行高 | M3 类型近似 | Flutter `TextStyle` |
|---|---|---|---|
| `--fs-1 / --lh-1` | 24 / 32 | `headlineSmall` | `TextStyle(fontSize: 24, height: 32 / 24)` |
| `--fs-2 / --lh-2` | 22 / 30 | `titleLarge` | `TextStyle(fontSize: 22, height: 30 / 22)` |
| `--fs-3 / --lh-3` | 16 / 24 | `bodyLarge` | `TextStyle(fontSize: 16, height: 24 / 16)` |
| `--fs-4 / --lh-4` | 14 / 20 | `bodyMedium` | `TextStyle(fontSize: 14, height: 20 / 14)` |
| `--fs-5 / --lh-5` | 12 / 16 | `bodySmall` / `labelSmall` | `TextStyle(fontSize: 12, height: 16 / 12)` |

> 字重：标题用 `FontWeight.w700`，正文 `FontWeight.w400`，不新增其它字重。

## 6. 组件映射表

| HTML 组件 / 类 | 使用值 | M3 token | Flutter Widget 与参数 |
|---|---|---|---|
| AppBar (`.appbar`) | 高 56，左右内边距 12，gap 8；标题 16/24 粗体 | small top app bar | `AppBar(toolbarHeight: 56, titleSpacing: 0, backgroundColor: surface, foregroundColor: onSurface, title: Text(title, style: TextStyle(fontSize:16, height:1.5, fontWeight:w700)), actions: [IconButton(...)])` |
| Card (`.card`) | 背景 surface，1px outline 描边，圆角 12，无阴影 | `md.sys.color.surface` + outline | `Card(elevation: 0, color: surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: outline, width: 1)), child: ...)` |
| ListTile (`.list-item`) | 高 72，左内边距 16，分割线 1px outline | one-line list (with leading) | `ListTile(contentPadding: EdgeInsets.symmetric(horizontal: 16), leading: Icon(...), title: Text(...));` 或 `SizedBox(height: 72, child: Row(...))` |
| FilledButton (`.btn .btn-primary`) | 高 40，左右内边距 16，全圆角，背景 primary，文字 onPrimary | filled button | `FilledButton(onPressed: onTap, style: FilledButton.styleFrom(backgroundColor: primary, foregroundColor: onPrimary, minimumSize: Size(0, 40), shape: StadiumBorder()), child: Text(label))` |
| OutlinedButton (`.btn .btn-ghost`) | 高 40，全圆角，1px outline 描边 | outlined button | `OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(foregroundColor: onSurface, minimumSize: Size(0, 40), shape: StadiumBorder(), side: BorderSide(color: outline)), child: Text(label))` |
| TabBar (P3 分类 Tab) | 高 48，3 等分，选中文字 primary + 下划线，未选中 onSurface | primary tab bar | `TabBar(tabs: [Tab(text: ...),...], labelColor: primary, unselectedLabelColor: onSurface, indicatorColor: primary, indicatorSize: TabBarIndicatorSize.label, labelStyle: TextStyle(fontSize:14))` |
| BottomNavigationBar (`.bottom-nav`) | 高 80，背景 surface，顶部 1px outline；图标 24，选中 primary / 未选中 outline，文字 12 | navigation bar (M3) | `NavigationBar(backgroundColor: surface, selectedIndex: idx, onDestinationSelected: (i)=>..., destinations: [NavigationDestination(icon: Icon(Icons.home, size:24), label: '探索'),...])` 外层包 `SafeArea` |
| TextField (P2 搜索框) | 高 56，背景 surfaceVariant，圆角 12，无边框，左图标 24，提示字 14 outline | filled text field | `TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: hint, hintStyle: TextStyle(color: outline, fontSize:14), filled: true, fillColor: surfaceVariant, contentPadding: EdgeInsets.symmetric(horizontal: 16), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))` |
| IconButton (`.icon-btn`) | 40×40，图标 24×24，颜色 onSurface | icon button | `IconButton(onPressed: ..., icon: Icon(Icons.arrow_back, size: 24), color: onSurface)` |
| Chip (`.chip`) | 高 24，左右内边距 12，全圆角，1px outline；选中态背景 primary / 文字 onPrimary | assist / filter chip | `FilterChip(label: Text(label), selected: isOn, selectedColor: primary, labelStyle: TextStyle(color: isOn ? onPrimary : onSurface), shape: StadiumBorder(), side: BorderSide(color: isOn ? primary : outline), showCheckmark: false)` |
| Divider (`.divider`) | 高 1，颜色 outline | divider | `Divider(height: 1, color: outline)` |
| Image 占位 (`.img`) | 背景 surfaceVariant，居中文字 12 outline | — | `Container(color: surfaceVariant, alignment: Alignment.center, child: Text('图片', style: TextStyle(color: outline, fontSize: 12)))` |
| 骨架条 (`.skel`) | 高 14，圆角 4，背景 surfaceVariant | shimmer placeholder | `Container(height: 14, decoration: BoxDecoration(color: surfaceVariant, borderRadius: BorderRadius.circular(4)))`（加 shimmer 动效包） |

## 7. 高级组件（原型呈现 → Flutter 真实实现）

| 原型用法 | 所在屏 | Flutter 对应写法 |
|---|---|---|
| 折叠头图（头图 + 上滑收缩） | P3 | `CustomScrollView(slivers: [SliverAppBar(expandedHeight: 160, pinned: true, flexibleSpace: FlexibleSpaceBar(background: ..., title: Text(cityName))), ...])` |
| 底部可拖抽屉 | P4 | `DraggableScrollableSheet(initialChildSize: 0.4, minChildSize: 0.25, maxChildSize: 0.9, builder: (ctx, scroll) => ListView(controller: scroll, children: ...))`，嵌在 `Stack` 地图层之上 |
| 点位大图转场 | P3 → P5 | `Hero(tag: spot.id, child: Image(...))`，两端 tag 一致 |
| 收藏态 / 三态切换 | P2/P6/P5 | `GestureDetector` / `StatefulWidget` 切换本地状态；三态用枚举 `enum ViewState { normal, empty, loading, error }` 分支渲染 |
| 深浅色切换 | P11 | `ThemeData(brightness: ...)` + `Provider`/`ChangeNotifier` 暴露主题模式，`localStorage` 对应 `SharedPreferences` 持久化 |
| 中英文案（含 ko） | 全局 | `flutter_localizations` + `intl`，ARB 文件按 `DICT` 键对齐；`setLang` 对应切换 `Locale` |
| 离线数据 / 网络 | 数据层 | `dio` 拉取 `city.json`，`SharedPreferences` / 本地文件缓存；原型仅内联 mock，不写真实实现 |
| 自绘元素（手绘地图底、滑块轨道） | P4/P9 | `CustomPaint` + `CustomPainter`；滑块用 `Slider` 或 `GestureDetector` + 自绘 |

## 8. 自检对照

- 间距只出现 4 / 8 / 12 / 16 / 24 / 32（页面级额外用 20 作为画布边距，固定常量，不进入组件间距枚举）。
- 圆角只出现 4 / 8 / 12 / 20 / 999。
- 字号只出现 24 / 22 / 16 / 14 / 12，行高一一对应 32 / 30 / 24 / 20 / 16。
- 主色 primary 只用于一处主动作（FilledButton / 选中态 / 导航激活），其余为中性色。
- 所有可见文字走 `DICT[lang]`，Flutter 转写时按相同键名落入 ARB。
