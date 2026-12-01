import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';

/// Ảnh địa điểm, lấy từ bộ nhớ máy nếu đã tải offline.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.photo, this.width = 800, this.fit = BoxFit.cover, this.fallback});
  final Photo photo;
  final int width;
  final BoxFit fit;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
        imageUrl: photo.url(width),
        httpHeaders: imageHeaders,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        placeholder: (_, _) => Container(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        errorWidget: (_, _, _) => fallback ?? _NoPhoto(),
      );
}

class _NoPhoto extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: const Text('Ảnh chưa tải về máy', textAlign: TextAlign.center),
      );
}

/// Ô vuông nhỏ đầu mỗi dòng: ảnh, hoặc biểu tượng loại địa điểm.
class PlaceThumb extends StatelessWidget {
  const PlaceThumb({super.key, required this.trip, required this.place, this.size = 56});
  final Trip trip;
  final Place place;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photos = trip.photosOf(place);
    final icon = Container(
      color: place.cat.color,
      alignment: Alignment.center,
      child: Icon(place.cat.icon, color: Colors.white, size: size * .45),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: size,
        child: photos.isEmpty ? icon : PlacePhoto(photo: photos.first, width: 200, fallback: icon),
      ),
    );
  }
}

Future<void> openDirections(Place p) async {
  // Ưu tiên app Google Maps, chế độ xe máy; không được thì mở bản web
  final query = Uri.encodeComponent('${p.name.replaceAll(RegExp(r'\(.*?\)'), '').trim()} Hà Giang');
  final candidates = p.approx
      ? ['https://www.google.com/maps/search/?api=1&query=$query']
      : ['google.navigation:q=${p.lat},${p.lng}&mode=l',
         'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}&travelmode=two-wheeler'];
  for (final u in candidates) {
    try {
      if (await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
  }
}

Future<void> showPlaceSheet(BuildContext context, Trip trip, Place p, {List<double>? me}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .72,
      minChildSize: .4,
      maxChildSize: .95,
      builder: (context, ctrl) => _PlaceDetail(trip: trip, place: p, me: me, controller: ctrl),
    ),
  );
}

class _PlaceDetail extends StatefulWidget {
  const _PlaceDetail({required this.trip, required this.place, required this.me, required this.controller});
  final Trip trip;
  final Place place;
  final List<double>? me;
  final ScrollController controller;

  @override
  State<_PlaceDetail> createState() => _PlaceDetailState();
}

class _PlaceDetailState extends State<_PlaceDetail> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = widget.place;
    final photos = widget.trip.photosOf(p);
    final me = widget.me;
    return ListView(
      controller: widget.controller,
      padding: EdgeInsets.zero,
      children: [
        // Ảnh vuốt ngang
        SizedBox(
          height: 280,
          child: Stack(fit: StackFit.expand, children: [
            if (photos.isEmpty)
              Container(
                color: p.cat.color,
                child: Icon(p.cat.icon, color: Colors.white54, size: 96),
              )
            else
              PageView.builder(
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (_, i) => PlacePhoto(photo: photos[i]),
              ),
            // lớp tối phía dưới để chữ dễ đọc
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0x00000000), Color(0x00000000), Color(0x99000000)],
                    stops: [0, .25, .6, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
            if (photos.isNotEmpty)
              Positioned(
                left: 16, right: 16, bottom: 10,
                child: Row(children: [
                  Expanded(
                    child: Text(
                      'Ảnh: ${photos[page].author} · ${photos[page].license}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ),
                  if (photos.length > 1)
                    Row(children: [
                      for (var i = 0; i < photos.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(left: 5),
                          width: i == page ? 18 : 7, height: 7,
                          decoration: BoxDecoration(
                            color: i == page ? Colors.white : Colors.white54,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                    ]),
                ]),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              _Pill(color: p.cat.color, icon: p.cat.icon, text: p.cat.name),
              if (widget.trip.days[p.day] != null)
                Text(widget.trip.days[p.day]!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ]),
            const SizedBox(height: 10),
            Text(p.name, style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.15)),
            const SizedBox(height: 10),
            Text(p.desc, style: t.textTheme.bodyLarge?.copyWith(height: 1.45)),
            if (p.tip.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.lightbulb_rounded, size: 20, color: t.colorScheme.onSecondaryContainer),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.tip, style: TextStyle(color: t.colorScheme.onSecondaryContainer))),
                ]),
              ),
            ],
            if (me != null) ...[
              const SizedBox(height: 14),
              _DistanceRow(me: me, place: p),
            ],
            if (p.approx) ...[
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.info_outline_rounded, size: 18, color: Colors.orange.shade800),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Vị trí gần đúng: nút chỉ đường sẽ tìm theo tên trên Google Maps.',
                      style: t.textTheme.bodySmall?.copyWith(color: Colors.orange.shade900)),
                ),
              ]),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => openDirections(p),
                icon: const Icon(Icons.directions_rounded),
                label: const Text('Chỉ đường bằng Google Maps', style: TextStyle(fontSize: 16)),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

class _DistanceRow extends StatelessWidget {
  const _DistanceRow({required this.me, required this.place});
  final List<double> me;
  final Place place;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final km = distanceKm(me[0], me[1], place.lat, place.lng);
    final deg = bearingDeg(me[0], me[1], place.lat, place.lng);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: t.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Transform.rotate(
          angle: deg * 3.1415926535 / 180,
          child: Icon(Icons.navigation_rounded, color: t.colorScheme.primary, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(TextSpan(children: [
            TextSpan(text: fmtKm(km), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            TextSpan(text: '  đường chim bay, hướng ${compassName(deg)}'),
          ])),
        ),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.icon, required this.text});
  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
      );
}
