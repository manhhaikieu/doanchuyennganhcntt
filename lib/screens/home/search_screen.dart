import 'package:flutter/material.dart';
import '../../services/places_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  final _queryCtrl = TextEditingController();
  final _service = PlacesService();

  late final TabController _tabCtrl = TabController(length: 4, vsync: this);
  bool _loading = false;
  List<Map<String, dynamic>> _results = [];
  String? _categoryFilter; // slug
  RangeValues _price = const RangeValues(0, 3000000); // placeholder

  final List<String> _history =
      <String>[]; // TODO: persist via SharedPreferences
  final List<String> _popular = const [
    'Vé show Ký Ức Hội An',
    'VinWonders Nha Trang',
    'Bảo tàng',
    'Tháp Rùa',
    'Food tour Hà Nội',
  ];

  Future<void> _runSearch({String? q}) async {
    final query = (q ?? _queryCtrl.text).trim();
    setState(() {
      _loading = true;
    });
    try {
      final res = await _service.query(
        keyword: query.isEmpty ? null : query,
        category: _categoryFilter,
      );
      if (!mounted) return;
      setState(() {
        _results = res;
      });
      if (query.isNotEmpty && !_history.contains(query)) {
        setState(() {
          _history.insert(0, query);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tìm kiếm: $e')));
    } finally {
      if (mounted)
        setState(() {
          _loading = false;
        });
    }
  }

  void _openFilter() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _FilterSheet(initialCategory: _categoryFilter, price: _price),
    );
    if (result != null) {
      setState(() {
        _categoryFilter = result.category;
        _price = result.price;
      });
      _runSearch();
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _queryCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm địa điểm, hoạt động...',
          ),
          onSubmitted: (_) => _runSearch(),
        ),
        actions: [
          IconButton(onPressed: _openFilter, icon: const Icon(Icons.tune)),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Tất cả'),
            Tab(text: 'Tour & Trải nghiệm'),
            Tab(text: 'Lưu trú'),
            Tab(text: 'Vé tham quan'),
          ],
          onTap: (i) {
            // Map tab index to category slug
            switch (i) {
              case 1:
                _categoryFilter = 'landmark';
                break; // placeholder mapping
              case 2:
                _categoryFilter = 'hotel';
                break;
              case 3:
                _categoryFilter = 'park';
                break;
              default:
                _categoryFilter = null;
            }
            _runSearch();
          },
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_results.isEmpty && _queryCtrl.text.isEmpty)
          ? _buildSuggestions()
          : _buildResults(),
    );
  }

  Widget _buildSuggestions() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        _sectionTitle(
          'Lịch sử tìm kiếm',
          action: _history.isNotEmpty ? 'Xoá hết' : null,
          onAction: () => setState(() => _history.clear()),
        ),
        const SizedBox(height: 8),
        if (_history.isEmpty)
          const Text('Chưa có lịch sử', style: TextStyle(color: Colors.black54))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _history
                .map(
                  (h) => ActionChip(
                    label: Text(h),
                    onPressed: () => _runSearch(q: h),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 16),
        _sectionTitle('Phổ biến hiện nay'),
        const SizedBox(height: 8),
        ..._popular.map(
          (p) => ListTile(
            leading: const Icon(Icons.trending_up),
            title: Text(p),
            onTap: () => _runSearch(q: p),
          ),
        ),
        const SizedBox(height: 16),
        _sectionTitle('Top tìm kiếm'),
        const SizedBox(height: 8),
        _hintCards(),
      ],
    );
  }

  Widget _buildResults() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final it = _results[i];
        final image =
            (it['image'] ??
                    'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800')
                as String;
        final title = (it['name'] ?? 'Địa điểm').toString();
        final subtitle = (it['category'] ?? '').toString();
        return _ResultCard(
          image: image,
          title: title,
          subtitle: subtitle,
          onTap: () {
            Navigator.pushNamed(context, '/place', arguments: it);
          },
        );
      },
    );
  }

  Widget _hintCards() {
    final hints = const [
      'Vé tham quan',
      'Tour trong ngày',
      'Công viên',
      'Bảo tàng',
      'Ẩm thực',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: hints
          .map(
            (h) => OutlinedButton(
              onPressed: () => _runSearch(q: h),
              child: Text(h),
            ),
          )
          .toList(),
    );
  }

  Widget _sectionTitle(String title, {String? action, VoidCallback? onAction}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ResultCard({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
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
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.network(
                image,
                width: 110,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  final String? initialCategory;
  final RangeValues price;
  const _FilterSheet({required this.initialCategory, required this.price});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _cat = widget.initialCategory;
  late RangeValues _price = widget.price;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, ctrl) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: ListView(
                controller: ctrl,
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Lọc',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Danh mục chính',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip('landmark', 'Tour & Trải nghiệm'),
                      _chip('park', 'Vé tham quan'),
                      _chip('hotel', 'Lưu trú'),
                      _chip('restaurant', 'Ẩm thực'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Giá',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  RangeSlider(
                    values: _price,
                    min: 0,
                    max: 5000000,
                    divisions: 10,
                    labels: RangeLabels(
                      '${_price.start.toInt()}',
                      '${_price.end.toInt()}',
                    ),
                    onChanged: (v) => setState(() => _price = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      _FilterResult(category: _cat, price: _price),
                    ),
                    child: const Text('Hiển thị'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String? value, String label) {
    final selected = _cat == value;
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) => setState(() => _cat = selected ? null : value),
    );
  }
}

class _FilterResult {
  final String? category;
  final RangeValues price;
  _FilterResult({required this.category, required this.price});
}
