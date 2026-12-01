import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Kiểu bản đồ (vector, nhãn tiếng Việt) đặt trên GitHub Pages để sửa không cần cài lại app.
const mapStyleUrl = String.fromEnvironment(
  'MAP_STYLE',
  defaultValue: 'https://dgvtanh.github.io/hagiang-map/map/style-vi.json',
);

class OfflineState {
  const OfflineState({this.map = 0, this.photos = 0, this.running = false, this.message = '', this.done = false});
  final double map;
  final double photos;
  final bool running;
  final bool done;
  final String message;
}

/// Tải bản đồ vùng chuyến đi và toàn bộ ảnh về máy.
class OfflineManager extends ValueNotifier<OfflineState> {
  OfflineManager(this.trip) : super(const OfflineState()) {
    _loadFlag();
  }
  final Trip trip;

  String get _key => 'offline-done-${trip.id}';

  Future<void> _loadFlag() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (p.getBool(_key) == true) {
        value = const OfflineState(map: 1, photos: 1, done: true, message: 'Đã tải về máy');
      }
    } catch (_) {}
  }

  Future<void> start() async {
    if (value.running) return;
    if (kIsWeb) {
      value = const OfflineState(message: 'Bản web không tải offline được, hãy dùng app Android.');
      return;
    }
    value = const OfflineState(running: true, message: 'Đang tải bản đồ…');
    var mapOk = false;
    try {
      await setOfflineTileCountLimit(50000);
      // Xoá vùng cũ của chuyến này để tải lại bản mới
      for (final r in await getListOfRegions()) {
        if (r.metadata['trip'] == trip.id) await deleteOfflineRegion(r.id);
      }
      final done = Completer<bool>();
      await downloadOfflineRegion(
        OfflineRegionDefinition(
          bounds: LatLngBounds(
            southwest: LatLng(trip.south, trip.west),
            northeast: LatLng(trip.north, trip.east),
          ),
          mapStyleUrl: mapStyleUrl,
          minZoom: trip.offlineMinZoom,
          maxZoom: trip.offlineMaxZoom,
        ),
        metadata: {'trip': trip.id, 'name': trip.title},
        onEvent: (e) {
          if (e is InProgress) {
            value = OfflineState(running: true, map: e.progress / 100, message: 'Đang tải bản đồ… ${e.progress.round()}%');
          } else if (e is Success) {
            if (!done.isCompleted) done.complete(true);
          } else if (e is Error) {
            if (!done.isCompleted) done.complete(false);
          }
        },
      );
      mapOk = await done.future;
    } catch (e) {
      mapOk = false;
    }

    // Ảnh: tải 2 cỡ (ảnh lớn và ảnh nhỏ trong danh sách)
    final photos = trip.photos.values.toList();
    var ok = 0;
    for (var i = 0; i < photos.length; i++) {
      for (final w in [800, 200]) {
        try {
          await DefaultCacheManager().downloadFile(photos[i].url(w), authHeaders: imageHeaders);
          if (w == 800) ok++;
        } catch (_) {}
      }
      value = OfflineState(
          running: true, map: mapOk ? 1 : value.map, photos: (i + 1) / photos.length,
          message: 'Đang tải ảnh ${i + 1}/${photos.length}…');
    }

    final allOk = mapOk && ok == photos.length;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_key, allOk);
    } catch (_) {}
    value = OfflineState(
      map: mapOk ? 1 : value.map,
      photos: 1,
      done: allOk,
      message: allOk
          ? 'Xong! Bản đồ và ${photos.length} ảnh đã lưu trong máy.'
          : 'Chưa xong: bản đồ ${mapOk ? "OK" : "lỗi"}, ảnh $ok/${photos.length}. Bấm tải lại khi có mạng.',
    );
  }
}

class OfflineSheet extends StatelessWidget {
  const OfflineSheet({super.key, required this.manager});
  final OfflineManager manager;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: ValueListenableBuilder<OfflineState>(
          valueListenable: manager,
          builder: (context, s, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dùng khi mất sóng', style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'Tải bản đồ cả vùng ${manager.trip.title} và ${manager.trip.photos.length} ảnh về máy, khoảng 30–60 MB. Nên tải lúc có wifi.',
                style: t.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text('Danh sách, lịch trình, GPS và khoảng cách luôn chạy được khi offline.',
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 18),
              _bar(context, Icons.map_rounded, 'Bản đồ', s.map),
              const SizedBox(height: 12),
              _bar(context, Icons.photo_library_rounded, 'Ảnh', s.photos),
              const SizedBox(height: 12),
              if (s.message.isNotEmpty) Text(s.message, style: t.textTheme.bodyMedium),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: s.running ? null : manager.start,
                  icon: Icon(s.done ? Icons.refresh_rounded : Icons.download_rounded),
                  label: Text(s.running ? 'Đang tải…' : s.done ? 'Tải lại bản mới' : 'Bắt đầu tải'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, IconData icon, String label, double v) => Row(children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        SizedBox(width: 64, child: Text(label)),
        Expanded(child: LinearProgressIndicator(value: v, minHeight: 8, borderRadius: BorderRadius.circular(8))),
        const SizedBox(width: 8),
        SizedBox(width: 40, child: Text('${(v * 100).round()}%', textAlign: TextAlign.right)),
      ]);
}
