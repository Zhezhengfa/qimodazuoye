import 'package:flutter/material.dart';

import '../../../core/app_state.dart';
import '../../../core/geo.dart';
import '../../../core/tokens.dart';
import '../map_arguments.dart';

/// P4 路线画布：保留离线网格，同时按真实坐标绘制顺序和路线。
class RouteMapCanvas extends StatelessWidget {
  const RouteMapCanvas({super.key, required this.stops, this.plan});

  final List<MapStop> stops;
  final RoutePlan? plan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final points = stops
        .where((stop) => stop.point != null)
        .map((stop) => stop.point!)
        .toList();
    return CustomPaint(
      size: Size.infinite,
      painter: _RoutePainter(
        gridColor: scheme.outline.withValues(alpha: 0.28),
        routeColor: scheme.primary,
        markerColor: scheme.primary,
        markerHaloColor: scheme.surface,
        onMarkerColor: scheme.onPrimary,
        points: points,
        geometry: plan?.geometry ?? const [],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.gridColor,
    required this.routeColor,
    required this.markerColor,
    required this.markerHaloColor,
    required this.onMarkerColor,
    required this.points,
    required this.geometry,
  });

  final Color gridColor;
  final Color routeColor;
  final Color markerColor;
  final Color markerHaloColor;
  final Color onMarkerColor;
  final List<GeoPoint> points;
  final List<GeoPoint> geometry;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += WSpace.x6) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += WSpace.x6) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    if (points.length < 2) return;

    final bounds = _bounds();
    final padding = WSpace.x7;
    final top = WSpace.x10;
    final bottom = size.height * 0.48;
    final rect = Rect.fromLTWH(
      padding,
      top,
      (size.width - padding * 2).clamp(1.0, double.infinity),
      (size.height - top - bottom).clamp(1.0, double.infinity),
    );

    Offset project(GeoPoint point) {
      final lngSpan = bounds.lngSpan == 0 ? 1.0 : bounds.lngSpan;
      final latSpan = bounds.latSpan == 0 ? 1.0 : bounds.latSpan;
      final dx = (point.longitude - bounds.minLng) / lngSpan;
      final dy = (point.latitude - bounds.minLat) / latSpan;
      return Offset(
        rect.left + dx * rect.width,
        rect.bottom - dy * rect.height,
      );
    }

    final routePoints = geometry.length >= 2 ? geometry : points;
    if (routePoints.length >= 2) {
      final path = Path()
        ..moveTo(project(routePoints.first).dx, project(routePoints.first).dy);
      for (final point in routePoints.skip(1)) {
        final offset = project(point);
        path.lineTo(offset.dx, offset.dy);
      }
      final halo = Paint()
        ..color = markerHaloColor.withValues(alpha: 0.82)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final line = Paint()
        ..color = routeColor
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, halo);
      canvas.drawPath(path, line);
    }

    for (var i = 0; i < points.length; i++) {
      final center = project(points[i]);
      canvas.drawCircle(
        center,
        WSpace.x4 + 1,
        Paint()..color = markerHaloColor,
      );
      canvas.drawCircle(center, WSpace.x3 + 2, Paint()..color = markerColor);
      final painter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: WType.caption.copyWith(
            color: onMarkerColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
    }
  }

  _GeoBounds _bounds() {
    var minLat = points.first.latitude;
    var maxLat = minLat;
    var minLng = points.first.longitude;
    var maxLng = minLng;
    for (final point in points.skip(1)) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLng = minLng < point.longitude ? minLng : point.longitude;
      maxLng = maxLng > point.longitude ? maxLng : point.longitude;
    }
    return _GeoBounds(minLat, maxLat, minLng, maxLng);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) {
    return oldDelegate.gridColor != gridColor ||
        oldDelegate.routeColor != routeColor ||
        oldDelegate.markerHaloColor != markerHaloColor ||
        oldDelegate.points != points ||
        oldDelegate.geometry != geometry;
  }
}

class _GeoBounds {
  const _GeoBounds(this.minLat, this.maxLat, this.minLng, this.maxLng);

  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  double get latSpan => maxLat - minLat;
  double get lngSpan => maxLng - minLng;
}

/// 路线底部信息面板。
class RouteSummarySheet extends StatelessWidget {
  const RouteSummarySheet({
    super.key,
    required this.controller,
    required this.stops,
    required this.modeKey,
    required this.loading,
    required this.error,
    required this.missingCount,
    required this.isDemo,
    this.plan,
    required this.onModeChanged,
    required this.onRetry,
    this.onOpenLeg,
  });

  final ScrollController controller;
  final List<MapStop> stops;
  final RoutePlan? plan;
  final String modeKey;
  final bool loading;
  final String? error;
  final int missingCount;
  final bool isDemo;
  final ValueChanged<String> onModeChanged;
  final VoidCallback onRetry;
  final ValueChanged<int>? onOpenLeg;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(WRadius.r4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          WSize.pagePadding,
          WSpace.x3,
          WSize.pagePadding,
          WSpace.x5,
        ),
        children: [
          Center(
            child: Container(
              width: WSpace.x6,
              height: WSpace.x1,
              decoration: BoxDecoration(
                color: scheme.outline,
                borderRadius: BorderRadius.circular(WRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: WSpace.x3),
          Row(
            children: [
              Expanded(
                child: Text(
                  isDemo
                      ? context.tr('route_demo')
                      : '${stops.length} ${context.tr('route_stops')}',
                  style: WType.title.copyWith(color: scheme.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: WSpace.x2),
              _StatusChip(plan: plan, loading: loading),
            ],
          ),
          const SizedBox(height: WSpace.x3),
          Text(
            context.tr('route_transport'),
            style: WType.caption.copyWith(color: scheme.outline),
          ),
          const SizedBox(height: WSpace.x2),
          Wrap(
            spacing: WSpace.x1,
            runSpacing: WSpace.x1,
            children: [
              for (final mode in RouteMode.values)
                ChoiceChip(
                  label: Text(
                    context.tr(mode.key),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: mode.key == modeKey,
                  onSelected: (_) => onModeChanged(mode.key),
                ),
            ],
          ),
          const SizedBox(height: WSpace.x4),
          if (loading && plan == null)
            const _RouteLoading()
          else if (error != null)
            _RouteError(message: error!, onRetry: onRetry)
          else if (plan != null)
            _SummaryCard(plan: plan!),
          if (missingCount > 0) ...[
            const SizedBox(height: WSpace.x2),
            _Notice(
              icon: Icons.info_outline,
              text: context.tr('route_no_coords'),
            ),
          ],
          if (plan != null && stops.length >= 2) ...[
            const SizedBox(height: WSpace.x4),
            Text(
              context.tr('route_leg'),
              style: WType.title.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: WSpace.x2),
            for (var i = 0; i < plan!.legs.length; i++)
              _LegTile(
                index: i,
                from: stops[i].titleKey,
                to: stops[i + 1].titleKey,
                distance: plan!.legs[i].distanceMeters,
                duration: plan!.legs[i].durationSeconds,
                onTap: onOpenLeg == null ? null : () => onOpenLeg!(i),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({this.plan, required this.loading});

  final RoutePlan? plan;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String key;
    final Color color;
    if (loading) {
      key = 'route_loading';
      color = scheme.primary;
    } else if (plan?.source == 'osrm') {
      key = 'route_online';
      color = scheme.primary;
    } else if (plan?.cached == true) {
      key = 'route_cached';
      color = scheme.tertiary;
    } else {
      key = 'route_estimate';
      color = scheme.secondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x2,
        vertical: WSpace.x1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        context.tr(key),
        style: WType.caption.copyWith(color: color),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _RouteLoading extends StatelessWidget {
  const _RouteLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WSpace.x4),
      child: Row(
        children: [
          const SizedBox(
            width: WSpace.x4,
            height: WSpace.x4,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: WSpace.x2),
          Expanded(
            child: Text(
              context.tr('route_loading'),
              style: WType.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteError extends StatelessWidget {
  const _RouteError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _Notice(
      icon: Icons.error_outline,
      text: context.tr(message),
      action: TextButton(
        onPressed: onRetry,
        child: Text(context.tr('route_retry')),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(WSpace.x3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(WRadius.r3),
      ),
      child: Row(
        children: [
          Icon(icon, size: WSpace.x4, color: scheme.onSurfaceVariant),
          const SizedBox(width: WSpace.x2),
          Expanded(
            child: Text(
              text,
              style: WType.caption.copyWith(color: scheme.onSurface),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.plan});

  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(WSpace.x4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(WRadius.r3),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Metric(
              label: context.tr('route_distance'),
              value: RouteFormat.distance(context, plan.totalDistanceMeters),
            ),
          ),
          Container(width: 1, height: WSpace.x7, color: scheme.outline),
          Expanded(
            child: _Metric(
              label: context.tr('route_duration'),
              value: RouteFormat.duration(context, plan.totalDurationSeconds),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: WType.caption.copyWith(color: scheme.onSurfaceVariant),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: WSpace.x1),
        Text(
          value,
          style: WType.h2.copyWith(color: scheme.onSurface),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _LegTile extends StatelessWidget {
  const _LegTile({
    required this.index,
    required this.from,
    required this.to,
    required this.distance,
    required this.duration,
    this.onTap,
  });

  final int index;
  final String from;
  final String to;
  final double distance;
  final double duration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(WRadius.r3),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WSpace.x2),
        child: Row(
          children: [
            CircleAvatar(
              radius: WSpace.x3,
              backgroundColor: scheme.primary,
              child: Text(
                '${index + 1}',
                style: WType.caption.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: WSpace.x2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.tr(from)} → ${context.tr(to)}',
                    style: WType.body.copyWith(color: scheme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: WSpace.x1),
                  Text(
                    '${RouteFormat.distance(context, distance)} · '
                    '${RouteFormat.duration(context, duration)}',
                    style: WType.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null) Icon(Icons.chevron_right, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}

/// 路线数值的本地化格式。
class RouteFormat {
  RouteFormat._();

  static String distance(BuildContext context, double meters) {
    if (meters >= 1000) {
      final value = (meters / 1000).toStringAsFixed(1);
      return '$value ${context.tr('unit_km')}';
    }
    return '${meters.round()} ${context.tr('unit_m')}';
  }

  static String duration(BuildContext context, double seconds) {
    final minutes = (seconds / 60).round();
    final hours = minutes ~/ 60;
    final remain = minutes % 60;
    if (hours > 0) {
      return '$hours ${context.tr('unit_hour')} '
          '$remain ${context.tr('unit_min')}';
    }
    return '$minutes ${context.tr('unit_min')}';
  }
}
