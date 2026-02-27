import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PlaceDetailScreen extends StatefulWidget {
  const PlaceDetailScreen({super.key});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final data =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final name = data?['name'] ?? 'Địa điểm';
    final lat = (data?['lat'] ?? 21.0278).toDouble();
    final lng = (data?['lng'] ?? 105.8342).toDouble();
    final category = data?['category'] ?? '';

    final description =
        'Hà Nội - thủ đô của Việt Nam, là một thành phố giàu lịch sử với văn hóa phong phú, kiến trúc thuộc địa Pháp và di tích cổ. ' *
        2;
    final gallery = [
      'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800',
      'https://images.unsplash.com/photo-1597258059654-87d3d3f99db0?w=800',
      'https://images.unsplash.com/photo-1504754524776-8f4f37790ca0?w=800',
      'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gallery.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  gallery[i],
                  width: 220,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(name)),
              if (category.toString().isNotEmpty)
                Chip(label: Text(category.toString())),
              const Chip(label: Text('Hoạt động nổi bật')),
              const Chip(label: Text('Ẩm thực')), // demo keywords
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Giới thiệu',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          AnimatedCrossFade(
            firstChild: Text(description.substring(0, 180) + '...'),
            secondChild: Text(description),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
          ),
          const SizedBox(height: 16),
          const Text(
            'Vị trí địa lý',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: ll.LatLng(lat, lng),
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.locationiq.com/v3/streets/{z}/{x}/{y}.png?key={key}',
                  subdomains: const ['a', 'b', 'c'],
                  additionalOptions: {
                    'key': dotenv.env['LOCATIONIQ_API_KEY'] ?? '',
                  },
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: ll.LatLng(lat, lng),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        size: 34,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Điểm tham quan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _nearbyPlaces.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _NearbyCard(place: _nearbyPlaces[i]),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Địa điểm gần đây',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ..._recentPlaces.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RecentPlaceItem(place: p),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

const _nearbyPlaces = [
  _NearbyPlace(
    name: 'Hồ Hoàn Kiếm',
    image: 'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
  ),
  _NearbyPlace(
    name: 'Chùa Một Cột',
    image: 'https://images.unsplash.com/photo-1555993539-1732b0258235?w=800',
  ),
  _NearbyPlace(
    name: 'Văn Miếu - Quốc Tử Giám',
    image: 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800',
  ),
];

const _recentPlaces = [
  _RecentPlace(
    name: 'Phố cổ Hà Nội',
    subtitle: 'Khu phố cổ',
    distance: '2.5 km',
  ),
  _RecentPlace(
    name: 'Nhà hát Lớn',
    subtitle: 'Kiến trúc Pháp',
    distance: '1.8 km',
  ),
  _RecentPlace(
    name: 'Cầu Long Biên',
    subtitle: 'Di tích lịch sử',
    distance: '3.2 km',
  ),
];

class _NearbyPlace {
  final String name;
  final String image;
  const _NearbyPlace({required this.name, required this.image});
}

class _RecentPlace {
  final String name;
  final String subtitle;
  final String distance;
  const _RecentPlace({
    required this.name,
    required this.subtitle,
    required this.distance,
  });
}

class _NearbyCard extends StatelessWidget {
  final _NearbyPlace place;
  const _NearbyCard({required this.place});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              place.image,
              width: 150,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            place.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _RecentPlaceItem extends StatelessWidget {
  final _RecentPlace place;
  const _RecentPlaceItem({required this.place});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.teal.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.place, color: Colors.teal),
      ),
      title: Text(
        place.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(place.subtitle),
      trailing: Text(
        place.distance,
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }
}
