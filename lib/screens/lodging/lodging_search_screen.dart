import 'package:flutter/material.dart';
import '../../models/lodging.dart';
import '../../services/service_locator.dart';
import '../../services/api_result.dart';
import '../../services/search_history_service.dart';

class LodgingSearchScreen extends StatefulWidget {
  const LodgingSearchScreen({super.key});

  @override
  State<LodgingSearchScreen> createState() => _LodgingSearchScreenState();
}

class _LodgingSearchScreenState extends State<LodgingSearchScreen> {
  final TextEditingController _placeCtrl = TextEditingController();
  DateTimeRange? _range;
  int _adults = 1;
  int _rooms = 1;
  final _historyService = SearchHistoryService();
  List<String> _history = [];
  final List<String> _citySuggestions = const [
    'Hà Nội, Việt Nam',
    'Đà Nẵng, Việt Nam',
    'TP. Hồ Chí Minh, Việt Nam',
    'Huế, Việt Nam',
    'Hội An, Việt Nam',
    'Nha Trang, Việt Nam',
    'Đà Lạt, Việt Nam',
    'Phú Quốc, Việt Nam',
    'Vũng Tàu, Việt Nam',
    'Hạ Long, Việt Nam',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final h = await _historyService.load();
    if (!mounted) return;
    setState(() => _history = h);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final type = (args?['category'] as String?) ?? 'hotel';
    final title = type == 'hotel'
        ? 'Khách sạn'
        : (type == 'homestay' ? 'Homestay' : 'Nhà nghỉ');

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InputTile(
            label: 'Địa điểm',
            icon: Icons.place_outlined,
            child: TextField(
              controller: _placeCtrl,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Nhập địa điểm (ví dụ: Hà Nội, Đà Nẵng)',
              ),
              onTap: _showPlaceSuggestions,
            ),
          ),
          const SizedBox(height: 12),
          _InputTile(
            label: 'Ngày nhận / trả phòng',
            icon: Icons.calendar_today_outlined,
            onTap: _pickRange,
            child: Text(
              _range == null
                  ? 'Chọn ngày'
                  : '${_fmtDate(_range!.start)} - ${_fmtDate(_range!.end)}',
            ),
          ),
          const SizedBox(height: 12),
          _InputTile(
            label: 'Số lượng Phòng và Khách',
            icon: Icons.person_outline,
            onTap: _pickGuests,
            child: Text('${_adults} Người lớn, ${_rooms} Phòng'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                final term = _placeCtrl.text.trim();
                if (term.isNotEmpty) {
                  await _historyService.add(term);
                  await _loadHistory();
                }
                final args =
                    ModalRoute.of(context)?.settings.arguments as Map? ?? {};
                final category = args['category']?.toString();
                Navigator.pushNamed(
                  context,
                  '/lodging-results',
                  arguments: {
                    'city': term,
                    if (category != null && category.isNotEmpty)
                      'category': category,
                  },
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Tìm kiếm'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            type == 'hotel'
                ? 'Khách sạn hot đề xuất'
                : type == 'homestay'
                ? 'Homestay hot đề xuất'
                : 'Nhà nghỉ đề xuất',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _HotRecommendations(cityText: _placeCtrl.text, category: type),
        ],
      ),
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final next = now.add(const Duration(days: 3));
    final r = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _range ?? DateTimeRange(start: now, end: next),
    );
    if (!mounted) return;
    if (r != null) setState(() => _range = r);
  }

  Future<void> _pickGuests() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) {
        int adults = _adults;
        int rooms = _rooms;
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CounterRow(
                    label: 'Người lớn',
                    value: adults,
                    onChanged: (v) => setModal(() => adults = v),
                  ),
                  const SizedBox(height: 8),
                  _CounterRow(
                    label: 'Phòng',
                    value: rooms,
                    onChanged: (v) => setModal(() => rooms = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _adults = adults;
                          _rooms = rooms;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Xong'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  void _showPlaceSuggestions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final query = _placeCtrl.text.toLowerCase();
        final filtered = _citySuggestions
            .where((c) => c.toLowerCase().contains(query))
            .toList();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Lịch sử tìm kiếm',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_history.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Chưa có'),
                    )
                  else
                    ..._history.map(
                      (h) => ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(h),
                        onTap: () {
                          _placeCtrl.text = h;
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  const Divider(),
                  const Text(
                    'Gợi ý địa điểm',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  ...filtered.map(
                    (c) => ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text(c),
                      onTap: () {
                        _placeCtrl.text = c;
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () async {
                      await _historyService.clear();
                      if (!mounted) return;
                      setState(() => _history = []);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Xóa lịch sử'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HotRecommendations extends StatelessWidget {
  final String cityText;
  final String category; // 'hotel' | 'homestay' | 'motel'
  const _HotRecommendations({required this.cityText, required this.category});

  String _cityFromText(String raw) {
    if (raw.isEmpty) return 'Hà Nội';
    return raw.split(',').first.trim();
  }

  @override
  Widget build(BuildContext context) {
    final city = _cityFromText(cityText);
    return FutureBuilder<ApiResult<List<Lodging>>>(
      future: Services.lodging.search(city: '', limit: 20, category: category),
      builder: (context, snap) {
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Lỗi tải đề xuất: ${snap.error}'),
          );
        }
        if (!snap.hasData || snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final result = snap.data!;
        if (!result.isOk) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Lỗi tải đề xuất: ${result.error}'),
          );
        }
        var items = result.data ?? [];
        items.sort((a, b) => b.rating.compareTo(a.rating));
        items = items.take(5).toList();
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Chưa có đề xuất cho "$city"',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          );
        }
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _HotItem(lodging: items[i]),
        );
      },
    );
  }
}

class _HotItem extends StatelessWidget {
  final Lodging lodging;
  const _HotItem({required this.lodging});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/lodging-detail',
        arguments: {
          'id': lodging.id,
          'title': lodging.title,
          'image': lodging.image,
          'rating': lodging.rating,
          'booked': lodging.bookedLabel ?? '',
          'price': lodging.priceText,
          'oldPrice': lodging.oldPriceText ?? '',
          'location': lodging.location,
          'description': lodging.description ?? '',
          'packages':
              lodging.packages
                  ?.map(
                    (p) => {
                      'name': p.name,
                      'desc': p.desc,
                      'price': p.priceText,
                    },
                  )
                  .toList() ??
              [],
        },
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                lodging.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        lodging.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          lodging.rating.toStringAsFixed(1),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  final VoidCallback? onTap;
  const _InputTile({
    required this.label,
    required this.icon,
    required this.child,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black54),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black87)),
        const SizedBox(height: 6),
        onTap == null ? content : GestureDetector(onTap: onTap, child: content),
      ],
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _CounterRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: () => onChanged(value > 1 ? value - 1 : 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$value'),
        IconButton(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
