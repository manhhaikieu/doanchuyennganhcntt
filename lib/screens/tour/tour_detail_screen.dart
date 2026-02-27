import 'package:flutter/material.dart';
import '../../models/tour.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/map_preview.dart';
import 'map_full_screen.dart';

class TourDetailScreen extends StatefulWidget {
  const TourDetailScreen({super.key});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  int _dayIndex = 0;
  Tour? _tour;
  List<String> _dayKeys = [];
  int _dayNumberFromKey(String k) {
    final m = RegExp(r'day(\d+)', caseSensitive: false).firstMatch(k);
    return int.tryParse(m?.group(1) ?? '') ?? 0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tour == null) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['tour'] != null) {
        _tour = args['tour'] as Tour;
        // Get sorted day keys (day1, day2, day3, ...)
        if (_tour?.itinerary != null) {
          _dayKeys = _tour!.itinerary!.keys.toList()
            ..sort(
              (a, b) => _dayNumberFromKey(a).compareTo(_dayNumberFromKey(b)),
            );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_tour == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tour & Trải nghiệm')),
        body: const Center(child: Text('Không tìm thấy thông tin tour')),
      );
    }

    final tour = _tour!;
    final hasItinerary = tour.itinerary != null && _dayKeys.isNotEmpty;
    final isDestination = (tour.categories?.contains('destination') ?? false);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Tour & Trải nghiệm'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Cover image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                tour.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              tour.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (tour.description != null && tour.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                tour.description!,
                style: const TextStyle(color: Colors.black87),
              ),
            ),
          ],
          // Non-destination tours
          if (!isDestination) ...[
            if (hasItinerary) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Thông tin chuyến đi',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              _DayStepper(
                days: tour.days ?? _dayKeys.length,
                current: _dayIndex,
                onChanged: (i) => setState(() => _dayIndex = i),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MapPreview(
                  locations: tour.locations,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MapFullScreen(
                          locations: tour.locations,
                          title: tour.title,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      'Lịch trình',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Xem chi tiết'),
                    ),
                  ],
                ),
              ),
              if (_dayIndex < _dayKeys.length)
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, i) {
                      final dayKey = _dayKeys[_dayIndex];
                      final activities = tour.itinerary![dayKey] ?? const [];
                      if (i >= activities.length)
                        return const SizedBox.shrink();
                      final item = activities[i];
                      print(
                        'Itinerary[$dayKey][$i]: ${item.title} - image: ${item.image}',
                      );
                      return _ItineraryChip(
                        title: item.title,
                        time: item.time,
                        image: item.image ?? '',
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount:
                        (tour.itinerary![_dayKeys[_dayIndex]] ?? const [])
                            .length,
                  ),
                ),
            ] else ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Chưa có lịch trình chi tiết cho tour này.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ),
            ],
          ],
          // Destination suggestions
          if (isDestination) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Các tour gợi ý tại ${tour.title}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 250,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('tours')
                    .where('locations', arrayContains: tour.title)
                    .limit(8)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Không tải được gợi ý'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = (snapshot.data?.docs ?? [])
                      .map(
                        (d) => Tour.fromMap(
                          d.id,
                          d.data() as Map<String, dynamic>,
                        ),
                      )
                      .where(
                        (t) =>
                            !(t.categories?.contains('destination') ?? false),
                      )
                      .toList();
                  if (items.isEmpty) {
                    return const Center(child: Text('Chưa có tour liên quan'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, i) {
                      final t = items[i];
                      return GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/tour-detail',
                          arguments: {'tour': t},
                        ),
                        child: SizedBox(
                          width: 220,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.network(
                                    t.image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                t.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.priceText,
                                style: const TextStyle(
                                  color: Colors.teal,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount: items.length,
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: !isDestination
          ? Container(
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
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Giá từ',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            tour.priceText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/tour-booking',
                            arguments: {'tour': tour},
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Đặt tour',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _DayStepper extends StatelessWidget {
  final int days;
  final int current;
  final ValueChanged<int> onChanged;
  const _DayStepper({
    required this.days,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'Ngày ${current + 1}',
            style: const TextStyle(color: Colors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                days,
                (i) => _StepCircle(
                  index: i,
                  active: i <= current,
                  onTap: () => onChanged(i),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text('Kết thúc', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int index;
  final bool active;
  final VoidCallback onTap;
  const _StepCircle({
    required this.index,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: active ? Colors.teal : Colors.white,
              border: Border.all(color: active ? Colors.teal : Colors.black26),
              shape: BoxShape.circle,
            ),
          ),
          if (index < 3) // draw connector for first 3 circles
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 40,
              height: 2,
              color: active ? Colors.teal : Colors.black12,
            ),
        ],
      ),
    );
  }
}

class _ItineraryChip extends StatelessWidget {
  final String title;
  final String time;
  final String image;
  const _ItineraryChip({
    required this.title,
    required this.time,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (image.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.network(
                image,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    print('✅ Image loaded successfully: $image');
                    return child;
                  }
                  final progress = loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null;
                  print(
                    '⏳ Loading image: $image (${progress != null ? (progress * 100).toStringAsFixed(0) : '?'}%)',
                  );
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  print('❌ Image load error: $image');
                  print('Error: $error');
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image,
                      size: 32,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
