import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/data/network.dart';
import '../../core/geo.dart';
import '../../core/saved_places.dart';
import '../../core/tokens.dart';
import '../../core/trips.dart';
import '../saved/saved_place_navigation.dart';
import '../trip/trip_page.dart';
import 'map_arguments.dart';
export 'map_arguments.dart';
import 'widgets/route_map_view.dart';

/// P4 · 路线地图。
/// 有行程时按行程顺序规划；从 P5 进入时把当前点位作为终点或追加停靠点。
class MapPage extends StatefulWidget {
  const MapPage({super.key, this.arguments});

  static const route = '/p4';

  final MapArguments? arguments;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _demoIds = ['tokyo_spot_1', 'tokyo_spot_2', 'tokyo_spot_3'];
  static const _demoTitles = ['spot1', 'spot2', 'spot3'];

  late AppServices _services;
  late TripModel _trips;
  MapArguments? _routeArguments;
  String _modeKey = RouteMode.walk.key;
  List<MapStop> _stops = const [];
  RoutePlan? _plan;
  String? _errorKey;
  int _missingCount = 0;
  bool _isDemo = true;
  bool _loading = false;
  bool _initialized = false;
  int _requestId = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    _services = ServicesScope.of(context);
    _trips = TripScope.of(context);
    _trips.addListener(_onTripsChanged);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is MapArguments) _routeArguments = routeArgs;
    _routeArguments ??= widget.arguments;

    _rebuildAndLoad();
  }

  @override
  void dispose() {
    _trips.removeListener(_onTripsChanged);
    super.dispose();
  }

  void _onTripsChanged() => _rebuildAndLoad();

  Future<void> _rebuildAndLoad({bool forceNetwork = false}) async {
    final data = _buildStops();
    setState(() {
      _stops = data.stops;
      _missingCount = data.missingCount;
      _isDemo = data.isDemo;
      _errorKey = null;
    });

    final requestId = ++_requestId;
    if (data.points.length < 2) {
      setState(() {
        _plan = null;
        _loading = false;
        _errorKey = 'route_no_points';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorKey = null;
    });

    try {
      final plan = await _services.routes.plan(
        data.points,
        modeKey: _modeKey,
        forceNetwork: forceNetwork,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _plan = plan;
        _loading = false;
      });
    } on RouteException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _plan = null;
        _loading = false;
        _errorKey = error.message;
      });
    } on Object {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _plan = null;
        _loading = false;
        _errorKey = 'route_error';
      });
    }
  }

  _ResolvedStops _buildStops() {
    final entries = _trips.sortedEntries;
    final raw = <MapStop>[];
    var missing = 0;

    for (final entry in entries) {
      final place = entry.place;
      final point = _coordinate(place);
      if (point == null) missing++;
      raw.add(
        MapStop(
          id: place.id,
          titleKey: place.titleKey,
          localKey: place.localKey,
          romaKey: place.romaKey,
          point: point,
        ),
      );
    }

    final target = _routeArguments;
    if (target != null) {
      final index = raw.indexWhere((stop) => stop.id == target.targetId);
      if (index >= 0) {
        final current = raw[index];
        raw[index] = current.copyWith(point: current.point ?? target.point);
      } else {
        if (target.point == null) missing++;
        raw.add(
          MapStop(
            id: target.targetId ?? 'target',
            titleKey: target.titleKey ?? 'spot1',
            localKey: target.localKey,
            romaKey: target.romaKey,
            point: target.point,
          ),
        );
      }
    }

    var located = raw.where((stop) => stop.point != null).toList();
    final initialStops = _routeArguments?.initialStops ?? const <MapStop>[];
    var isDemo = entries.isEmpty &&
        target == null &&
        initialStops.isEmpty;

    if (entries.isEmpty && target != null && target.point != null) {
      located = [
        MapStop(
          id: 'demo_origin',
          titleKey: 'route_origin_demo',
          point: GeoCatalog.tokyoStation,
        ),
        ...located,
      ];
      isDemo = true;
    }

    if (located.isEmpty && initialStops.isNotEmpty) {
      located = initialStops
          .where((stop) => stop.point != null)
          .toList(growable: false);
      isDemo = false;
    }

    if (located.isEmpty) {
      for (var i = 0; i < _demoIds.length; i++) {
        located.add(
          MapStop(
            id: _demoIds[i],
            titleKey: _demoTitles[i],
            point: GeoCatalog.forId(_demoIds[i]),
          ),
        );
      }
      isDemo = true;
    }

    return _ResolvedStops(
      stops: located,
      points: located.map((stop) => stop.point!).toList(),
      missingCount: missing,
      isDemo: isDemo,
    );
  }

  GeoPoint? _coordinate(SavedPlace place) {
    if (place.latitude != null && place.longitude != null) {
      return GeoPoint(place.latitude!.toDouble(), place.longitude!.toDouble());
    }
    return GeoCatalog.forId(place.id);
  }

  void _changeMode(String key) {
    if (key == _modeKey) return;
    setState(() => _modeKey = key);
    _rebuildAndLoad();
  }

  void _openLeg(int index) {
    if (index >= _stops.length) return;
    final stop = _stops[index];
    openSavedPlace(
      context,
      SavedPlace(
        id: stop.id,
        titleKey: stop.titleKey,
        localKey: stop.localKey,
        romaKey: stop.romaKey,
        latitude: stop.point?.latitude,
        longitude: stop.point?.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('map_title')),
        actions: [
          IconButton(
            tooltip: context.tr('route_open_trip'),
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.of(context).pushNamed(TripPage.route),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: RouteMapCanvas(stops: _stops, plan: _plan),
            ),
            Positioned(
              top: WSpace.x3,
              left: WSpace.x3,
              child: _MapChip(
                label: _stops.isEmpty
                    ? context.tr('offline_map')
                    : context.tr('route_demo'),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.42,
              minChildSize: 0.34,
              maxChildSize: 0.82,
              builder: (context, controller) => RouteSummarySheet(
                controller: controller,
                stops: _stops,
                plan: _plan,
                loading: _loading,
                error: _errorKey,
                missingCount: _missingCount,
                isDemo: _isDemo,
                modeKey: _modeKey,
                onModeChanged: _changeMode,
                onRetry: () => _rebuildAndLoad(forceNetwork: true),
                onOpenLeg: _openLeg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResolvedStops {
  const _ResolvedStops({
    required this.stops,
    required this.points,
    required this.missingCount,
    required this.isDemo,
  });

  final List<MapStop> stops;
  final List<GeoPoint> points;
  final int missingCount;
  final bool isDemo;
}

class _MapChip extends StatelessWidget {
  const _MapChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WSpace.x3,
        vertical: WSpace.x1,
      ),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.92),
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(WRadius.pill),
      ),
      child: Text(
        label,
        style: WType.caption.copyWith(color: scheme.onSurface),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
