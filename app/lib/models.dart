import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Loại địa điểm và màu tương ứng.
class Cat {
  const Cat(this.id, this.name, this.color, this.icon);
  final String id;
  final String name;
  final Color color;
  final IconData icon;

  static const stay = Cat('stay', 'Nơi ở', Color(0xFFD9480F), Icons.bed_rounded);
  static const sight = Cat('sight', 'Tham quan', Color(0xFF2B8A3E), Icons.landscape_rounded);
  static const food = Cat('food', 'Quán ăn', Color(0xFFE67700), Icons.restaurant_rounded);
  static const cafe = Cat('cafe', 'Cà phê', Color(0xFF7B5232), Icons.local_cafe_rounded);
  static const all = [stay, sight, food, cafe];
  static Cat of(String id) => all.firstWhere((c) => c.id == id, orElse: () => sight);
}

/// Màu tuyến đường từng ngày.
const dayColors = {
  1: Color(0xFFE8590C),
  2: Color(0xFF1C7ED6),
  3: Color(0xFF7048E8),
};

String hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

class Photo {
  const Photo(this.key, this.file, this.author, this.license);
  final String key;
  final String file;
  final String author;
  final String license;

  /// Ảnh Wikimedia Commons, thu nhỏ theo chiều rộng.
  String url([int width = 800]) =>
      'https://commons.wikimedia.org/wiki/Special:FilePath/${Uri.encodeComponent(file)}?width=$width';
  String get page =>
      'https://commons.wikimedia.org/wiki/File:${Uri.encodeComponent(file.replaceAll(' ', '_'))}';
}

/// Wikimedia yêu cầu User-Agent mô tả rõ ứng dụng.
const imageHeaders = {'User-Agent': 'DuLichMap/0.1 (personal travel map app)'};

class Place {
  Place.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        name = j['name'],
        cat = Cat.of(j['cat']),
        day = j['day'],
        lat = (j['lat'] as num).toDouble(),
        lng = (j['lng'] as num).toDouble(),
        desc = j['desc'] ?? '',
        tip = j['tip'] ?? '',
        photoKeys = List<String>.from(j['photos'] ?? const []),
        approx = j['approx'] == true;

  final String id;
  final String name;
  final Cat cat;
  final int day;
  final double lat;
  final double lng;
  final String desc;
  final String tip;
  final List<String> photoKeys;
  final bool approx;
}

class ScheduleItem {
  ScheduleItem(this.time, this.text, this.placeId);
  final String time;
  final String text;
  final String? placeId;
}

class Trip {
  Trip.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        title = j['title'],
        subtitle = j['subtitle'] ?? '',
        centerLat = (j['center'][0] as num).toDouble(),
        centerLng = (j['center'][1] as num).toDouble(),
        zoom = (j['zoom'] as num).toDouble(),
        south = (j['bounds']['south'] as num).toDouble(),
        west = (j['bounds']['west'] as num).toDouble(),
        north = (j['bounds']['north'] as num).toDouble(),
        east = (j['bounds']['east'] as num).toDouble(),
        offlineMinZoom = (j['offlineZoom']['min'] as num).toDouble(),
        offlineMaxZoom = (j['offlineZoom']['max'] as num).toDouble(),
        days = {
          for (final e in (j['days'] as Map).entries) int.parse(e.key): e.value as String
        },
        photos = {
          for (final e in (j['photos'] as Map).entries)
            e.key as String: Photo(e.key, e.value['f'], e.value['a'], e.value['l'])
        },
        places = [for (final p in j['places']) Place.fromJson(p)],
        routes = {
          for (final e in (j['routes'] as Map).entries)
            int.parse(e.key): [
              for (final pt in e.value) [(pt[0] as num).toDouble(), (pt[1] as num).toDouble()]
            ]
        },
        schedule = {
          for (final e in (j['schedule'] as Map).entries)
            int.parse(e.key): [
              for (final s in e.value) ScheduleItem(s['time'], s['text'], s['place'])
            ]
        };

  final String id;
  final String title;
  final String subtitle;
  final double centerLat, centerLng, zoom;
  final double south, west, north, east;
  final double offlineMinZoom, offlineMaxZoom;
  final Map<int, String> days;
  final Map<String, Photo> photos;
  final List<Place> places;
  final Map<int, List<List<double>>> routes;
  final Map<int, List<ScheduleItem>> schedule;

  Place? place(String? id) {
    if (id == null) return null;
    for (final p in places) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Photo> photosOf(Place p) =>
      [for (final k in p.photoKeys) if (photos[k] != null) photos[k]!];

  /// Ngày 0 (đêm đi xe) gộp vào ngày 1 cho gọn.
  bool onDay(Place p, int? day) => day == null || p.day == day || (day == 1 && p.day == 0);
}

class TripRef {
  TripRef(this.id, this.title, this.subtitle, this.file, this.cover);
  final String id, title, subtitle, file, cover;
}

Future<List<TripRef>> loadTripIndex() async {
  final j = jsonDecode(await rootBundle.loadString('assets/trips/index.json'));
  return [
    for (final t in j['trips']) TripRef(t['id'], t['title'], t['subtitle'], t['file'], t['cover'])
  ];
}

Future<Trip> loadTrip(TripRef ref) async =>
    Trip.fromJson(jsonDecode(await rootBundle.loadString(ref.file)));

// ---- Khoảng cách và hướng ----

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = math.pi / 180;
  final a = math.pow(math.sin((lat2 - lat1) * r / 2), 2) +
      math.cos(lat1 * r) * math.cos(lat2 * r) * math.pow(math.sin((lng2 - lng1) * r / 2), 2);
  return 12742 * math.asin(math.sqrt(a));
}

double bearingDeg(double lat1, double lng1, double lat2, double lng2) {
  const r = math.pi / 180;
  final y = math.sin((lng2 - lng1) * r) * math.cos(lat2 * r);
  final x = math.cos(lat1 * r) * math.sin(lat2 * r) -
      math.sin(lat1 * r) * math.cos(lat2 * r) * math.cos((lng2 - lng1) * r);
  return (math.atan2(y, x) / r + 360) % 360;
}

String compassName(double deg) => const [
      'Bắc', 'Đông Bắc', 'Đông', 'Đông Nam', 'Nam', 'Tây Nam', 'Tây', 'Tây Bắc'
    ][((deg / 45).round()) % 8];

String fmtKm(double km) => km < 1
    ? '${(km * 1000).round()} m'
    : km < 10
        ? '${km.toStringAsFixed(1)} km'
        : '${km.round()} km';
