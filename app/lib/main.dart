import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'trip_screen.dart';

/// Chỉ dùng khi chạy thử bản web: nạp maplibre-gl từ máy chủ cục bộ thay vì CDN.
const _webMapJs = String.fromEnvironment('MAPLIBRE_JS');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb && _webMapJs.isNotEmpty) {
    MapLibreMap.webLibrarySource = const MapLibreJsSource.urls(
      scriptUrl: '$_webMapJs/maplibre-gl.mjs',
      styleUrl: '$_webMapJs/maplibre-gl.css',
    );
  }
  runApp(const DuLichApp());
}

class DuLichApp extends StatelessWidget {
  const DuLichApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Xanh rừng núi làm màu chính
    const seed = Color(0xFF14532D);
    ThemeData theme(Brightness b) {
      final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b);
      return ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Du lịch',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: const Home(),
    );
  }
}

/// Nạp danh sách chuyến đi, mở chuyến gần nhất.
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<TripRef>? trips;
  Trip? trip;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await loadTripIndex();
      var ref = list.first;
      try {
        final last = (await SharedPreferences.getInstance()).getString('last-trip');
        ref = list.firstWhere((t) => t.id == last, orElse: () => list.first);
      } catch (_) {}
      final t = await loadTrip(ref);
      setState(() {
        trips = list;
        trip = t;
      });
    } catch (e) {
      setState(() => error = '$e');
    }
  }

  Future<void> _switch(TripRef ref) async {
    final t = await loadTrip(ref);
    try {
      (await SharedPreferences.getInstance()).setString('last-trip', ref.id);
    } catch (_) {}
    setState(() => trip = t);
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Lỗi dữ liệu: $error'))));
    }
    final t = trip;
    if (t == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return TripScreen(key: ValueKey(t.id), trip: t, trips: trips!, onSwitch: _switch);
  }
}
