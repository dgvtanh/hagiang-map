import 'dart:async';
import 'dart:math' as math;
import 'dart:math' show Point;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'offline.dart';
import 'place_sheet.dart';

class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.trip, required this.trips, required this.onSwitch});
  final Trip trip;
  final List<TripRef> trips;
  final void Function(TripRef) onSwitch;

  @override
  State<TripScreen> createState() => _TripScreenState();
}

enum Mode { plan, nearby }

class _TripScreenState extends State<TripScreen> {
  Trip get trip => widget.trip;
  MapLibreMapController? map;
  bool styleReady = false;
  int? day = 1; // null = cả chuyến
  Mode mode = Mode.plan;
  Cat? cat;
  List<double>? me;
  bool locationOk = false;
  StreamSubscription<Position>? posSub;
  late final OfflineManager offline = OfflineManager(trip);
  final sheet = DraggableScrollableController();
  static const sheetInitial = .42;

  @override
  void initState() {
    super.initState();
    _startLocation();
  }

  @override
  void dispose() {
    posSub?.cancel();
    offline.dispose();
    sheet.dispose();
    super.dispose();
  }

  // ---------- GPS ----------
  Future<void> _startLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled() && !kIsWeb) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
      setState(() => locationOk = true);
      posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 25),
      ).listen((p) {
        if (mounted) setState(() => me = [p.latitude, p.longitude]);
      }, onError: (_) {});
    } catch (_) {}
  }

  // ---------- Bản đồ ----------
  List<Place> get visiblePlaces => [
        for (final p in trip.places)
          if (trip.onDay(p, day) && (mode == Mode.plan || cat == null || p.cat == cat)) p
      ];

  Map<String, dynamic> _placesGeo() => {
        'type': 'FeatureCollection',
        'features': [
          for (final p in visiblePlaces)
            {
              'type': 'Feature',
              'id': p.id,
              'properties': {
                'pid': p.id,
                'name': p.name.replaceAll(RegExp(r'\s*\(.*?\)'), ''),
                'color': hex(p.cat.color),
                'stay': p.cat == Cat.stay ? 1 : 0,
              },
              'geometry': {'type': 'Point', 'coordinates': [p.lng, p.lat]},
            }
        ],
      };

  Map<String, dynamic> _routesGeo() => {
        'type': 'FeatureCollection',
        'features': [
          for (final e in trip.routes.entries)
            {
              'type': 'Feature',
              'properties': {
                'color': hex(dayColors[e.key] ?? Colors.red),
                'active': day == null || day == e.key ? 1 : 0,
              },
              'geometry': {
                'type': 'LineString',
                'coordinates': [for (final pt in e.value) [pt[1], pt[0]]],
              },
            }
        ],
      };

  Future<void> _onStyleLoaded() async {
    final c = map;
    if (c == null) return;
    try {
      await c.addGeoJsonSource('routes', _routesGeo());
      await c.addLineLayer(
        'routes', 'routes-line',
        const LineLayerProperties(
          lineColor: ['get', 'color'],
          lineWidth: ['interpolate', ['linear'], ['zoom'], 8, 3, 13, 6],
          lineOpacity: ['case', ['==', ['get', 'active'], 1], 0.85, 0.15],
          lineDasharray: [1.6, 1.2],
          lineCap: 'round',
          lineJoin: 'round',
        ),
        enableInteraction: false,
      );
      await c.addGeoJsonSource('places', _placesGeo(), promoteId: 'pid');
      await c.addCircleLayer(
        'places', 'places-dot',
        const CircleLayerProperties(
          circleColor: ['get', 'color'],
          circleRadius: ['interpolate', ['linear'], ['zoom'], 8, ['case', ['==', ['get', 'stay'], 1], 8, 6], 14, ['case', ['==', ['get', 'stay'], 1], 13, 10]],
          circleStrokeColor: '#ffffff',
          circleStrokeWidth: 2.5,
        ),
      );
      await c.addSymbolLayer(
        'places', 'places-label',
        const SymbolLayerProperties(
          textField: ['get', 'name'],
          textFont: ['Noto Sans Bold'],
          textSize: ['interpolate', ['linear'], ['zoom'], 9, 10, 14, 13],
          textAnchor: 'top',
          textOffset: [0, 1.0],
          textMaxWidth: 8,
          textColor: '#1d2b24',
          textHaloColor: '#ffffff',
          textHaloWidth: 1.6,
          textOptional: true,
        ),
        minzoom: 10,
        enableInteraction: false,
      );
      c.onFeatureTapped.add(_onFeatureTap);
      setState(() => styleReady = true);
      _fitDay();
    } catch (e) {
      debugPrint('style error $e');
    }
  }

  void _onFeatureTap(Point<double> _, LatLng _, String id, String layerId, Annotation? _) {
    final p = trip.place(id);
    if (p != null) _openPlace(p);
  }

  Future<void> _refreshMap() async {
    if (!styleReady || map == null) return;
    try {
      await map!.setGeoJsonSource('places', _placesGeo());
      await map!.setGeoJsonSource('routes', _routesGeo());
    } catch (_) {}
  }

  double get _bottomPadding {
    final h = MediaQuery.sizeOf(context).height;
    final size = sheet.isAttached ? sheet.size : sheetInitial;
    return h * size.clamp(.15, .6) + 16;
  }

  void _fitDay() {
    final c = map;
    if (c == null) return;
    final pts = <List<double>>[
      for (final p in visiblePlaces) [p.lat, p.lng],
      if (day != null) ...?trip.routes[day],
    ];
    if (pts.isEmpty) return;
    var s = pts.first[0], n = s, w = pts.first[1], e = w;
    for (final p in pts) {
      if (p[0] < s) s = p[0];
      if (p[0] > n) n = p[0];
      if (p[1] < w) w = p[1];
      if (p[1] > e) e = p[1];
    }
    c.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(southwest: LatLng(s, w), northeast: LatLng(n, e)),
      left: 40, right: 40, top: 120, bottom: _bottomPadding,
    ));
  }

  void _openPlace(Place p) {
    // Khung chi tiết che ~72% màn hình: đẩy tâm bản đồ xuống để ghim nằm ở phần còn hở phía trên
    const zoom = 13.0;
    final h = MediaQuery.sizeOf(context).height;
    final shiftPx = h * (0.5 - 0.16);
    final degPerPx = 360 / (512 * math.pow(2, zoom)) * math.cos(p.lat * math.pi / 180);
    map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.lat - shiftPx * degPerPx, p.lng), zoom));
    showPlaceSheet(context, trip, p, me: me);
  }

  void _setDay(int? d) {
    setState(() => day = d);
    _refreshMap();
    _fitDay();
  }

  void _setMode(Mode m) {
    setState(() => mode = m);
    _refreshMap();
  }

  void _locate() {
    if (me == null) {
      _startLocation();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đang tìm vị trí… Nhớ bật GPS và cho phép app dùng vị trí.'),
      ));
      return;
    }
    map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(me![0], me![1]), 14));
  }

  void _showOffline() => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) => OfflineSheet(manager: offline),
      );

  void _showTrips() => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Chuyến đi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
            ),
            for (final t in widget.trips)
              ListTile(
                leading: const Icon(Icons.terrain_rounded),
                title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(t.subtitle),
                trailing: t.id == trip.id ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  Navigator.pop(context);
                  if (t.id != trip.id) widget.onSwitch(t);
                },
              ),
            const ListTile(
              leading: Icon(Icons.add_location_alt_outlined),
              title: Text('Tỉnh khác'),
              subtitle: Text('Sắp có'),
              enabled: false,
            ),
            const SizedBox(height: 8),
          ]),
        ),
      );

  // ---------- Giao diện ----------
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: Stack(children: [
        MapLibreMap(
          styleString: mapStyleUrl,
          initialCameraPosition: CameraPosition(target: LatLng(trip.centerLat, trip.centerLng), zoom: trip.zoom),
          onMapCreated: (c) => map = c,
          onStyleLoadedCallback: _onStyleLoaded,
          myLocationEnabled: locationOk && !kIsWeb,
          myLocationRenderMode: MyLocationRenderMode.compass,
          compassEnabled: true,
          compassViewPosition: CompassViewPosition.topRight,
          compassViewMargins: const Point(16, 120),
          attributionButtonPosition: AttributionButtonPosition.topLeft,
          attributionButtonMargins: const Point(8, 110),
          logoEnabled: false,
          minMaxZoomPreference: const MinMaxZoomPreference(5, 17),
        ),
        // Thanh trên cùng
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(children: [
              Expanded(
                child: Material(
                  color: t.colorScheme.surface,
                  elevation: 3,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _showTrips,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
                      child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(color: t.colorScheme.primary, borderRadius: BorderRadius.circular(11)),
                          child: Icon(Icons.terrain_rounded, color: t.colorScheme.onPrimary, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            Text(trip.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                          ]),
                        ),
                        const Icon(Icons.expand_more_rounded),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<OfflineState>(
                valueListenable: offline,
                builder: (_, s, _) => _RoundButton(
                  icon: s.done ? Icons.offline_pin_rounded : Icons.download_for_offline_outlined,
                  tooltip: 'Tải để dùng offline',
                  onTap: _showOffline,
                  highlight: s.done,
                ),
              ),
              const SizedBox(width: 8),
              _RoundButton(icon: Icons.my_location_rounded, tooltip: 'Vị trí của tôi', onTap: _locate),
            ]),
          ),
        ),
        // Khung kéo lên
        DraggableScrollableSheet(
          controller: sheet,
          initialChildSize: sheetInitial,
          minChildSize: .14,
          maxChildSize: .92,
          snap: true,
          snapSizes: const [.14, sheetInitial, .92],
          builder: (context, scroll) => Material(
            color: t.colorScheme.surface,
            elevation: 10,
            shadowColor: Colors.black38,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            clipBehavior: Clip.antiAlias,
            child: CustomScrollView(controller: scroll, slivers: [
              SliverToBoxAdapter(child: _sheetHeader(t)),
              if (mode == Mode.plan) ..._planSlivers(t) else ..._nearbySlivers(t),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _sheetHeader(ThemeData t) {
    final days = [null, ...trip.schedule.keys.where((d) => d > 0)];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(
        child: Container(
          margin: const EdgeInsets.only(top: 10, bottom: 10),
          width: 42, height: 5,
          decoration: BoxDecoration(color: t.colorScheme.outlineVariant, borderRadius: BorderRadius.circular(5)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<Mode>(
            segments: const [
              ButtonSegment(value: Mode.plan, icon: Icon(Icons.schedule_rounded), label: Text('Lịch trình')),
              ButtonSegment(value: Mode.nearby, icon: Icon(Icons.near_me_rounded), label: Text('Gần tôi')),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => _setMode(s.first),
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 40,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final d in days)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(d == null ? 'Cả chuyến' : 'Ngày $d'),
                  selected: day == d,
                  avatar: d == null
                      ? null
                      : CircleAvatar(backgroundColor: dayColors[d], radius: 5),
                  showCheckmark: false,
                  onSelected: (_) => _setDay(d),
                ),
              ),
          ],
        ),
      ),
      if (mode == Mode.nearby)
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            children: [
              for (final c in [null, ...Cat.all])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(c?.name ?? 'Tất cả'),
                    avatar: c == null ? null : Icon(c.icon, size: 16, color: cat == c ? Colors.white : c.color),
                    selected: cat == c,
                    selectedColor: c?.color ?? t.colorScheme.primary,
                    labelStyle: TextStyle(color: cat == c ? Colors.white : null, fontWeight: FontWeight.w600),
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => cat = c);
                      _refreshMap();
                    },
                  ),
                ),
            ],
          ),
        ),
      const SizedBox(height: 4),
    ]);
  }

  // Lịch trình theo giờ
  List<Widget> _planSlivers(ThemeData t) {
    final days = day == null ? trip.schedule.keys.toList() : [if (day == 1) 0, day!];
    final out = <Widget>[];
    for (final d in days) {
      final items = trip.schedule[d] ?? const [];
      if (items.isEmpty) continue;
      out.add(SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Text(trip.days[d] ?? 'Ngày $d',
              style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: dayColors[d] ?? t.colorScheme.onSurface)),
        ),
      ));
      out.add(SliverList.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => _TimelineRow(
          item: items[i],
          place: trip.place(items[i].placeId),
          trip: trip,
          me: me,
          color: dayColors[d] ?? t.colorScheme.primary,
          first: i == 0,
          last: i == items.length - 1,
          onTap: _openPlace,
        ),
      ));
    }
    return out;
  }

  // Danh sách gần tôi
  List<Widget> _nearbySlivers(ThemeData t) {
    final list = visiblePlaces.toList();
    final m = me;
    if (m != null) {
      list.sort((a, b) => distanceKm(m[0], m[1], a.lat, a.lng).compareTo(distanceKm(m[0], m[1], b.lat, b.lng)));
    }
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Text(
            m == null
                ? 'Chưa có vị trí: bật GPS để xếp theo khoảng cách.'
                : '${list.where((p) => distanceKm(m[0], m[1], p.lat, p.lng) < 10).length} địa điểm trong bán kính 10 km',
            style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: list.length,
        itemBuilder: (_, i) => _PlaceRow(trip: trip, place: list[i], me: m, onTap: _openPlace),
      ),
    ];
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap, this.highlight = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Material(
      color: highlight ? t.colorScheme.primary : t.colorScheme.surface,
      elevation: 3,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        iconSize: 24,
        padding: const EdgeInsets.all(13),
        icon: Icon(icon, color: highlight ? t.colorScheme.onPrimary : t.colorScheme.primary),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.item, required this.place, required this.trip, required this.me,
    required this.color, required this.first, required this.last, required this.onTap,
  });
  final ScheduleItem item;
  final Place? place;
  final Trip trip;
  final List<double>? me;
  final Color color;
  final bool first, last;
  final void Function(Place) onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = place;
    return InkWell(
      onTap: p == null ? null : () => onTap(p),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 66,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, top: 12),
              child: Text(item.time,
                  style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
            ),
          ),
          // Đường nối dòng thời gian
          SizedBox(
            width: 22,
            child: Column(children: [
              Container(width: 2.5, height: 15, color: first ? Colors.transparent : color.withValues(alpha: .35)),
              Container(
                width: 13, height: 13,
                decoration: BoxDecoration(
                  color: p == null ? t.colorScheme.surface : color,
                  border: Border.all(color: color, width: 2.5),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(child: Container(width: 2.5, color: last ? Colors.transparent : color.withValues(alpha: .35))),
            ]),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 16, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.text, style: t.textTheme.bodyMedium?.copyWith(height: 1.3)),
                if (p != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: .6)),
                    ),
                    child: Row(children: [
                      PlaceThumb(trip: trip, place: p, size: 52),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
                          const SizedBox(height: 3),
                          Row(children: [
                            Icon(p.cat.icon, size: 14, color: p.cat.color),
                            const SizedBox(width: 4),
                            Text(p.cat.name, style: TextStyle(color: p.cat.color, fontSize: 12, fontWeight: FontWeight.w600)),
                            if (me != null) ...[
                              const Text('  ·  ', style: TextStyle(fontSize: 12)),
                              Text(fmtKm(distanceKm(me![0], me![1], p.lat, p.lng)), style: const TextStyle(fontSize: 12)),
                            ],
                          ]),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: t.colorScheme.onSurfaceVariant),
                    ]),
                  ),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.trip, required this.place, required this.me, required this.onTap});
  final Trip trip;
  final Place place;
  final List<double>? me;
  final void Function(Place) onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = place;
    final km = me == null ? null : distanceKm(me![0], me![1], p.lat, p.lng);
    return InkWell(
      onTap: () => onTap(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          PlaceThumb(trip: trip, place: p, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text(p.desc, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant, height: 1.3)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(p.cat.icon, size: 14, color: p.cat.color),
                const SizedBox(width: 4),
                Text(p.cat.name, style: TextStyle(color: p.cat.color, fontSize: 12, fontWeight: FontWeight.w600)),
                if (p.day > 0) Text('  ·  Ngày ${p.day}', style: const TextStyle(fontSize: 12)),
              ]),
            ]),
          ),
          if (km != null) ...[
            const SizedBox(width: 8),
            Text(fmtKm(km), style: const TextStyle(fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()])),
          ],
        ]),
      ),
    );
  }
}
