part of '../home_page.dart';

/// 搜索框：高 56，surfaceVariant 底 + 圆角 12（照抄原型 .card 半径）。
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: WSize.field,
      padding: const EdgeInsets.symmetric(horizontal: WSpace.x4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.r3),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: WSpace.x5, color: scheme.outline),
          const SizedBox(width: WSpace.x2),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: scheme.primary,
              style: WType.body.copyWith(color: scheme.onSurface),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: context.tr('search_hint'),
                hintStyle: WType.body.copyWith(color: scheme.outline),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.cancel, size: WSpace.x4, color: scheme.outline),
              onPressed: onClear,
            ),
        ],
      ),
    );
  }
}

/// 无搜索结果：图标 + 说明 + 清空操作。
class _SearchEmpty extends StatelessWidget {
  const _SearchEmpty({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WSpace.x6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: WSpace.x6 * 2, color: scheme.outline),
          const SizedBox(height: WSpace.x3),
          Text(
            context.tr('search_no_result'),
            textAlign: TextAlign.center,
            style: WType.body.copyWith(color: scheme.outline),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: WSpace.x2),
          TextButton(onPressed: onClear, child: Text(context.tr('k_clear'))),
        ],
      ),
    );
  }
}

/// 我的城市卡：高 96，surfaceVariant 底 + 描边，右上角离线 chip，点进 /p3。
class _MyCityCard extends StatelessWidget {
  const _MyCityCard({
    required this.label,
    required this.weather,
    required this.offline,
    required this.onTap,
    this.imagePath,
  });

  final String label;
  final String weather;
  final String offline;
  final VoidCallback onTap;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: WSize.card,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(WRadius.r3),
          border: Border.all(color: scheme.outline),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imagePath != null)
              TravelImage(assetPath: imagePath, radius: 0)
            else
              ColoredBox(color: scheme.surfaceContainerHighest),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    WColor.onSurface.withValues(alpha: 0.04),
                    WColor.onSurface.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
            if (offline.isNotEmpty)
              Positioned(
                top: WSpace.x3,
                right: WSpace.x3,
                child: _MiniChip(label: offline),
              ),
            Positioned(
              left: WSpace.x4,
              right: WSpace.x4,
              bottom: WSpace.x6 + WSpace.x2,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WType.h2.copyWith(color: WColor.onPrimary),
              ),
            ),
            if (weather.isNotEmpty)
              Positioned(
                left: WSpace.x4,
                right: WSpace.x4,
                bottom: WSpace.x3,
                child: Text(
                  weather,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WType.caption.copyWith(
                    color: WColor.onPrimary.withValues(alpha: 0.82),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 小标签：高 24、全圆角、surface 底 + outline 描边。
class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, this.foreground});

  final String label;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: WSize.chip,
      padding: const EdgeInsets.symmetric(horizontal: WSpace.x3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(WRadius.pill),
        border: Border.all(color: scheme.outline),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: WType.caption.copyWith(
          color: foreground ?? scheme.onSurface,
        ),
      ),
    );
  }
}

/// 城市包卡片：72 高图位 + 名称/语言，点进 /p3。
class _CityPackCard extends StatelessWidget {
  const _CityPackCard({
    required this.city,
    required this.lang,
    required this.onTap,
    this.imagePath,
  });

  final String city;
  final String lang;
  final VoidCallback onTap;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(WRadius.r3),
          border: Border.all(color: scheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: WSize.listItem,
              width: double.infinity,
              child: imagePath == null
                  ? ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: Center(
                        child: Icon(Icons.image_outlined,
                            color: scheme.outline),
                      ),
                    )
                  : TravelImage(
                      assetPath: imagePath,
                      radius: 0,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                WSpace.x3,
                WSpace.x2,
                WSpace.x3,
                WSpace.x2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WType.title.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: WSpace.x1),
                  if (lang.isNotEmpty)
                    Text(
                      lang,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WType.caption.copyWith(color: scheme.outline),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 虚线「＋城市」卡：跨整行、高 64。
class _AddCityCard extends StatelessWidget {
  const _AddCityCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {},
      child: CustomPaint(
        painter: _DashedRectPainter(color: scheme.outline, radius: WRadius.r3),
        child: Container(
          height: WSize.cardSmall,
          alignment: Alignment.center,
          child: Text(
            label,
            style: WType.caption.copyWith(color: scheme.outline),
          ),
        ),
      ),
    );
  }
}

/// 无第三方库的圆角虚线描边（原型 border-style:dashed）。
class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0, gap = 4.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) => old.color != color;
}
