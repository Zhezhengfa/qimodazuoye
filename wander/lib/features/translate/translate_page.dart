import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/i18n.dart';
import '../../core/tokens.dart';

/// p10 · 翻译
/// 对应原型 prototype/wander.html 的 <!-- PAGE:P10:START --> 段。
class TranslatePage extends StatefulWidget {
  const TranslatePage({super.key});

  static const route = '/p10';

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  static const _langs = ['zh', 'en', 'ko'];
  static const _langKeys = ['lang_zh', 'lang_en', 'lang_ko'];

  final _controller = TextEditingController();

  String _target = 'en';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fill(String text) => _controller.text = text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = _controller.text.characters.length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('p10_title')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            WSize.pagePadding, WSpace.x2, WSize.pagePadding, WSpace.x5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _langs.length; i++) ...[
                  if (i > 0) const SizedBox(width: WSpace.x3),
                  Flexible(
                    child: _Pill(
                      text: context.tr(_langKeys[i]),
                      selected: _langs[i] == _target,
                      onTap: () => setState(() => _target = _langs[i]),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: _controller,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 500,
                      style: WType.body.copyWith(color: scheme.onSurface),
                      cursorColor: scheme.primary,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        counterText: '',
                        hintText: context.tr('input_hint'),
                        hintStyle:
                            WType.body.copyWith(color: scheme.outline),
                      ),
                    ),
                    Text(
                      '$count/500',
                      style: WType.caption.copyWith(color: scheme.outline),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(WSpace.x4),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            // TODO: 接翻译接口后替换为在线结果。
                            AppStrings.of(_target, 'tr_result'),
                            style:
                                WType.title.copyWith(color: scheme.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: WSpace.x2),
                        _StaticPill(text: context.tr('result_online')),
                      ],
                    ),
                    const SizedBox(height: WSpace.x3),
                    Divider(color: scheme.outline, height: 1),
                    const SizedBox(height: WSpace.x2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.copy_outlined,
                              size: WSpace.x5, color: scheme.outline),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.volume_up_outlined,
                              size: WSpace.x5, color: scheme.outline),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.star_border,
                              size: WSpace.x5, color: scheme.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: WSpace.x5),
            Text(
              context.tr('quick'),
              style: WType.title.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: WSpace.x3),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: WSpace.x2),
                  Flexible(
                    child: _Pill(
                      text: context.tr('s${i + 1}'),
                      selected: false,
                      onTap: () => _fill(context.tr('s${i + 1}')),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: WSpace.x3, vertical: WSpace.x1),
          child: Text(
            text,
            style: WType.caption.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _StaticPill extends StatelessWidget {
  const _StaticPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: WSpace.x2, vertical: WSpace.x1),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        text,
        style: WType.caption.copyWith(color: scheme.outline),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
