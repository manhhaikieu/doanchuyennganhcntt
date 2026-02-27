import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapFullScreen extends StatefulWidget {
  final List<String> locations;
  final String title;

  const MapFullScreen({
    super.key,
    required this.locations,
    required this.title,
  });

  @override
  State<MapFullScreen> createState() => _MapFullScreenState();
}

class _MapFullScreenState extends State<MapFullScreen> {
  // Simple location coordinate mapping
  Map<String, LatLng> get _locationCoords => {
    'Hà Nội': const LatLng(21.0285, 105.8542),
    'Hạ Long': const LatLng(20.9599, 107.0426),
    'Ninh Bình': const LatLng(20.2506, 105.9745),
    'Tràng An': const LatLng(20.2506, 105.9745),
    'Sapa': const LatLng(22.3364, 103.8438),
    'Lào Cai': const LatLng(22.4809, 103.9750),
    'Đồng Hới': const LatLng(17.4820, 106.6224),
    'Phong Nha': const LatLng(17.5500, 106.2833),
    'Đà Nẵng': const LatLng(16.0544, 108.2022),
    'Hội An': const LatLng(15.8801, 108.3380),
    'Bà Nà': const LatLng(15.9959, 108.0013),
    'TP.HCM': const LatLng(10.8231, 106.6297),
    'Phú Quốc': const LatLng(10.2899, 103.9840),
    'Nha Trang': const LatLng(12.2388, 109.1967),
    'Đà Lạt': const LatLng(11.9404, 108.4583),
    'Phan Thiết': const LatLng(10.9287, 108.1022),
    'Mũi Né': const LatLng(10.9333, 108.2833),
    'Cần Thơ': const LatLng(10.0452, 105.7469),
    'Mộc Châu': const LatLng(20.8333, 104.6667),
  };

  List<Marker> get _markers {
    final filteredLocs = widget.locations
        .where((loc) => _locationCoords.containsKey(loc))
        .toList();

    return filteredLocs.asMap().entries.map((entry) {
      final index = entry.key;
      final loc = entry.value;
      final coord = _locationCoords[loc]!;
      return Marker(
        width: 80,
        height: 80,
        point: coord,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const Icon(Icons.location_on, color: Colors.red, size: 40),
          ],
        ),
      );
    }).toList();
  }

  LatLng get _center {
    if (_markers.isEmpty) return const LatLng(16.0544, 108.2022);

    double lat = 0;
    double lng = 0;
    for (var marker in _markers) {
      lat += marker.point.latitude;
      lng += marker.point.longitude;
    }
    return LatLng(lat / _markers.length, lng / _markers.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _center,
                initialZoom: widget.locations.length > 2 ? 7.0 : 9.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.smart_travel_app',
                ),
                MarkerLayer(markers: _markers),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Các điểm đến',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.locations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final loc = entry.value;
                    return Chip(
                      avatar: CircleAvatar(
                        backgroundColor: Colors.red,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      label: Text(loc),
                      backgroundColor: Colors.grey[100],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
