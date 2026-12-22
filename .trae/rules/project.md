# Project Rules — Wander

## 两个阶段
- **原型阶段**：产物在 `prototype/wander.html`，依据 `Wander-原型规范.md`。**已完成，不再改。**
- **Flutter 阶段（当前）**：产物在 `wander/lib/`，一屏对应一个文件，视觉照抄 `prototype/wander.html` 对应的 `<!-- PAGE:Pn -->` 段。
- 不要读取 `Wander-开发方案-必做精简版.html`、`Wander-设计草图*.html`，那是给人看的长文档，读了只会挤占上下文。

## Flutter 阶段铁律
- 颜色/间距/圆角/字号只取 `lib/core/tokens.dart` 的 `WColor` `WSpace` `WRadius` `WSize` `WType`，禁止裸数值、禁止 `Color(0x…)` 写在页面里。
- 文案一律 `context.tr('key')`，禁止中文字面量；缺键就补 `lib/core/i18n.dart`（zh/en/ko 三份一起补）。
- 主题一律走 `Theme.of(context)`，禁止页面内写死颜色或自己造 `ThemeData`。
- 只用 Material 3 组件，不引入第三方 UI 库。
- 一个页面文件控制在 200 行内；超了就拆 widget 到同目录 `widgets/` 子文件（用 `part` 或独立文件均可）。
- **Row 里的每个 Text 必须包 `Expanded` 或 `Flexible`，并加 `maxLines:1 + TextOverflow.ellipsis`**。英文文案比中文长约 1.8 倍，`en` + 1.3 倍字号是必测场景，裸 `Text` 在 Row 里 100% 溢出。
- 每次只做一个页面，做完回复「Pn 完成」，不要顺手改别的页面。

## 输出纪律
1. 只写文件。不在回复中复述代码、不贴 Markdown 代码围栏、不复述文件内容。
2. 单次输出控制在 120 行以内。接近上限立即停止并回复「本步完成，待继续」，禁止截断标签或留半行。
3. 一次只执行一个批次，做完就停。
4. 追加/局部替换优先，不重写整个文件。

## 编辑纪律
5. 页面内容只能写在 `<!-- PAGE:Pn:START -->` 与 `<!-- PAGE:Pn:END -->` 之间，锚点外一行都不改。
6. 颜色、间距、圆角、字号只能取 `:root` 令牌，不新增变量、不新增 section 级类名。
7. 禁用 `rem` / `vw` / `vh` / `@media`；禁用外链资源与任何网络请求。
8. 可见文字一律经 `DICT` 取，不写死中文。

## 自检
9. 每次改完核对：标签成对闭合、`#/p1`–`#/p12` 路由仍在、无禁用单位、无外链。
