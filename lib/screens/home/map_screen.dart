import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../services/location_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocationService _loc = LocationService();
  final TextEditingController _searchCtrl = TextEditingController();
  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  ll.LatLng _center = ll.LatLng(21.0278, 105.8342); // default Hanoi

  Timer? _debounce;
  bool _loading = false;
  String? _errorMessage; // lưu thông báo lỗi tile hoặc search

  Marker _markerFromResult(Map<String, dynamic> item) {
    final lat = double.tryParse(item['lat']?.toString() ?? '') ?? 0.0;
    final lon = double.tryParse(item['lon']?.toString() ?? '') ?? 0.0;
    final title = item['display_name'] ?? item['name'] ?? '';
    return Marker(
      point: ll.LatLng(lat, lon),
      width: 40,
      height: 40,
      child: Tooltip(
        message: title,
        child: const Icon(Icons.location_on, color: Colors.red, size: 30),
      ),
    );
  }

  void _goToLocation(ll.LatLng pos) {
    _mapController.move(pos, 14);
  }

  Future<void> _searchAndMark(String q) async {
    final query = q.trim();
    if (query.isEmpty) return;
    // debounce: huỷ request cũ nếu user tiếp tục gõ
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        setState(() {
          _loading = true;
          _errorMessage = null;
        });
        final res = await _loc.search(query, limit: 5);
        if (!mounted) return; // tránh lỗi unmounted
        if (res.isNotEmpty) {
          final newMarkers = <Marker>[];
          for (var item in res) {
            newMarkers.add(_markerFromResult(item));
          }
          setState(() {
            _markers
              ..clear()
              ..addAll(newMarkers);
            final first = newMarkers.first.point;
            _center = first;
          });
          _goToLocation(_center);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Không có kết quả')));
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = 'Tìm kiếm lỗi: $e';
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Tìm kiếm lỗi: $e')));
        }
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Tìm địa điểm...',
                      suffixIcon: _loading
                          ? const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    onChanged: (v) => _searchAndMark(v),
                    onSubmitted: (v) => _searchAndMark(v),
                  ),
                ),
                IconButton(
                  onPressed: () => _searchAndMark(_searchCtrl.text),
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 12,
                interactionOptions: const InteractionOptions(
                  flags: ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.locationiq.com/v3/streets/{z}/{x}/{y}.png?key={key}',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  additionalOptions: {
                    'key': dotenv.env['LOCATIONIQ_API_KEY'] ?? '',
                  },
                  userAgentPackageName: 'com.example.smart_travel_app',
                  tileBuilder: (context, widget, tile) {
                    return widget; // giữ nguyên nhưng có thể dùng để debug sau này
                  },
                  errorTileCallback: (tile, error, stackTrace) {
                    // Lưu lỗi tile đầu tiên để hiển thị (không spam UI)
                    if (_errorMessage == null && mounted) {
                      setState(() {
                        _errorMessage = 'Lỗi tải tile: ${error.toString()}';
                      });
                    }
                  },
                ),
                MarkerLayer(markers: _markers),
                if (_errorMessage != null)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
