part of '../city_detail_page.dart';

/// 圆形图标按钮：surface 底，36×36，用于头图上的返回/收藏。
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: color ?? scheme.onSurface),
      ),
    );
  }
}

/// 头图：surfaceVariant 底，左下城市名（24/bold）+ 罗马音（12/outline）。
class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.name, required this.roma});

  final String name;
  final String roma;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Stack(
        children: [
          Positioned(
            left: WSize.pagePadding,
            bottom: WSpace.x4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: WType.h1),
                const SizedBox(height: WSpace.x1),
                Text(roma,
                    style: WType.caption.copyWith(color: scheme.outline)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 信息条：前 3 个城市信息为静态标签，最后一个展示离线包下载状态。
class _InfoChipsRow extends StatelessWidget {
  const _InfoChipsRow();

  static const _keys = ['c_lang', 'c_tz', 'c_cur'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _keys.length; i++) ...[
            if (i > 0) const SizedBox(width: WSpace.x2),
            _InfoChip(label: context.tr(_keys[i])),
          ],
          const SizedBox(width: WSpace.x2),
          const _PackStatusChip(),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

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
      child: Text(label,
          style: WType.caption.copyWith(color: scheme.onSurface)),
    );
  }
}

class _PackStatusChip extends StatefulWidget {
  const _PackStatusChip();

  @override
  State<_PackStatusChip> createState() => _PackStatusChipState();
}

class _PackStatusChipState extends State<_PackStatusChip> {
  PackController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = ServicesScope.of(context).packs;
    if (controller != _controller) {
      _controller?.removeListener(_onChanged);
      _controller = controller;
      controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final state =
        _controller?.state(OfflinePacksPage.tokyoPackId) ??
            const PackState();
    final label = switch (state.status) {
      PackStatus.downloading => state.progress == null
          ? context.tr('pack_downloading')
          : '${(state.progress! * 100).round()}%',
      PackStatus.installed =>
        _formatSize(state.metadata?.sizeBytes ?? 0),
      PackStatus.failed => context.tr('pack_retry'),
      PackStatus.idle => context.tr('c_pack'),
    };

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        OfflinePacksPage.route,
      ),
      child: _InfoChip(label: label),
    );
  }
}

/// 三个等宽快捷按钮（btn-ghost），文字 ellipsis。
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onMap,
    required this.onPhrase,
    required this.onTools,
  });

  final VoidCallback onMap;
  final VoidCallback onPhrase;
  final VoidCallback onTools;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onMap,
            child: Text(context.tr('quick_map'),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: WSpace.x2),
        Expanded(
          child: OutlinedButton(
            onPressed: onPhrase,
            child: Text(context.tr('quick_phrase'),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: WSpace.x2),
        Expanded(
          child: OutlinedButton(
            onPressed: onTools,
            child: Text(context.tr('quick_tools'),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

/// 分类 Tab：三项等高，选中主色 + 2px 下划线，其余 outline + 1px 底线。
class _CategoryTabs extends StatefulWidget {
  const _CategoryTabs();

  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  int _selected = 0;

  static const _keys = ['tab_all', 'tab_must', 'tab_food'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < _keys.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: Container(
                height: WSize.tab,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: i == _selected ? scheme.primary : scheme.outline,
                      width: i == _selected ? 2 : 1,
                    ),
                  ),
                ),
                child: Text(
                  context.tr(_keys[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: WType.body.copyWith(
                    color: i == _selected ? scheme.primary : scheme.outline,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 点位列表行：左 48 缩略图，右标题/时段/标签，点进 /p5。
class _SpotTile extends StatelessWidget {
  const _SpotTile({
    required this.title,
    required this.hours,
    required this.cat,
    required this.tag,
    required this.divided,
    required this.onTap,
  });

  final String title;
  final String hours;
  final String cat;
  final String tag;
  final bool divided;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: WSpace.x3),
        decoration: divided
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: scheme.outline, width: 1),
                ),
              )
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const _Thumb(),
            const SizedBox(width: WSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: WType.title.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: WSpace.x1),
                  Text(hours,
                      style: WType.caption.copyWith(color: scheme.outline)),
                  const SizedBox(height: WSpace.x1),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _MiniChip(label: cat),
                        const SizedBox(width: WSpace.x2),
                        _MiniChip(label: tag),
                      ],
                    ),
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

/// 48×48 缩略图占位，圆角 8。
class _Thumb extends StatelessWidget {
  const _Thumb();

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.r2),
      ),
      child: Text(context.tr('img'),
          style: WType.caption.copyWith(color: scheme.outline)),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label});

  final String label;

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
      child: Text(label,
          style: WType.caption.copyWith(color: scheme.onSurface)),
    );
  }
}
