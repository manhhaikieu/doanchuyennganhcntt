import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen>
    with TickerProviderStateMixin {
  late final TabController _tabCtrl = TabController(length: 3, vsync: this);

  // Mock data
  final List<_Trip> _upcoming = [
    _Trip(
      id: '1',
      name: 'Đà Nẵng',
      dates: '5/3 - 9/3',
      duration: 'Sẽ bắt đầu được trong 17 ngày',
      image: 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=800',
      isFavorite: true,
    ),
    _Trip(
      id: '2',
      name: 'Vé Thủy Cung SEA LIFE',
      dates: '1/4 - 7 ngày',
      duration: 'Sẽ bắt đầu được trong 52 ngày',
      price: 'đ 678,000',
      image: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
      isFavorite: false,
    ),
  ];

  final List<_Trip> _canceled = [
    _Trip(
      id: '3',
      name: 'Phú Quốc',
      dates: '28/3 - 1/4',
      duration: 'Đã hủy',
      image:
          'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
      isFavorite: false,
    ),
    _Trip(
      id: '4',
      name: 'Đà Lạt',
      dates: '20/3 - 22/3',
      duration: 'Đã hủy',
      image: 'https://images.unsplash.com/photo-1555881603-2d39f6c0bc89?w=800',
      isFavorite: false,
    ),
  ];

  final List<_Trip> _completed = [
    _Trip(
      id: '5',
      name: 'Nha Trang',
      dates: '10/3 - 14/3',
      duration: 'Đã hoàn tất',
      image:
          'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
      isFavorite: true,
    ),
    _Trip(
      id: '6',
      name: 'Hội An',
      dates: '28/2 - 2/3',
      duration: 'Đã hoàn tất',
      image:
          'https://images.unsplash.com/photo-1587165199632-f83e338ea2a2?w=800',
      isFavorite: false,
    ),
  ];

  void _toggleFavorite(String id) {
    setState(() {
      for (final list in [_upcoming, _canceled, _completed]) {
        final idx = list.indexWhere((t) => t.id == id);
        if (idx != -1) {
          list[idx] = list[idx].copyWith(isFavorite: !list[idx].isFavorite);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chuyến đi'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Sắp tới'),
            Tab(text: 'Đã hủy'),
            Tab(text: 'Hoàn tất'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _TripList(trips: _upcoming, onToggleFavorite: _toggleFavorite),
          _TripList(trips: _canceled, onToggleFavorite: _toggleFavorite),
          _CompletedTab(trips: _completed, onToggleFavorite: _toggleFavorite),
        ],
      ),
    );
  }
}

class _TripList extends StatelessWidget {
  final List<_Trip> trips;
  final Function(String) onToggleFavorite;
  const _TripList({required this.trips, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const Center(child: Text('Chưa có chuyến đi nào'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) =>
          _TripCard(trip: trips[i], onToggleFavorite: onToggleFavorite),
    );
  }
}

class _TripCard extends StatelessWidget {
  final _Trip trip;
  final Function(String) onToggleFavorite;
  const _TripCard({required this.trip, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  trip.image,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(
                      trip.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: trip.isFavorite ? Colors.red : Colors.black54,
                    ),
                    onPressed: () => onToggleFavorite(trip.id),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trip.dates,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  trip.duration,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                if (trip.price != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    trip.price!,
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedTab extends StatelessWidget {
  final List<_Trip> trips;
  final Function(String) onToggleFavorite;
  const _CompletedTab({required this.trips, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return const Center(child: Text('Chưa có chuyến đi hoàn tất'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...(trips.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TripCard(trip: t, onToggleFavorite: onToggleFavorite),
          ),
        )),
        const SizedBox(height: 8),
        _RouteMapSection(),
      ],
    );
  }
}

class _RouteMapSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Mock route: Hà Nội → Đà Nẵng
    final route = [
      ll.LatLng(21.0285, 105.8542), // Hà Nội
      ll.LatLng(19.8563, 105.6882), // Vinh (waypoint)
      ll.LatLng(18.3, 105.9), // Hue (waypoint)
      ll.LatLng(16.0544, 108.2022), // Đà Nẵng
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Lịch trình',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            height: 250,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: ll.LatLng(18.5, 106.5),
                initialZoom: 6,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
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
                PolylineLayer(
                  polylines: [
                    Polyline(points: route, strokeWidth: 3, color: Colors.blue),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: route.first,
                      width: 30,
                      height: 30,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.green,
                        size: 30,
                      ),
                    ),
                    Marker(
                      point: route.last,
                      width: 30,
                      height: 30,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ngày 1: 05/05/24',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 6),
                _TimelineItem(
                  icon: Icons.flight_takeoff,
                  label: 'PTH',
                  subtitle: 'GA-Tây Hồ-Phú Xá-Lạc Long Quân-Đê Tây Hồ',
                  time: '',
                ),
                _TimelineItem(
                  icon: Icons.beach_access,
                  label: 'Biển Đẹp Sầm Sơn',
                  subtitle: 'Sầm Sơn, Thanh Hoá',
                  time: '',
                ),
                _TimelineItem(
                  icon: Icons.pool,
                  label: 'Biển Đẹp Cửa Lò',
                  subtitle: 'Tp. Vinh',
                  time: '',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final String time;
  const _TimelineItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.teal.shade50,
            child: Icon(icon, size: 16, color: Colors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Trip {
  final String id;
  final String name;
  final String dates;
  final String duration;
  final String image;
  final bool isFavorite;
  final String? price;

  _Trip({
    required this.id,
    required this.name,
    required this.dates,
    required this.duration,
    required this.image,
    required this.isFavorite,
    this.price,
  });

  _Trip copyWith({bool? isFavorite}) {
    return _Trip(
      id: id,
      name: name,
      dates: dates,
      duration: duration,
      image: image,
      isFavorite: isFavorite ?? this.isFavorite,
      price: price,
    );
  }
}
