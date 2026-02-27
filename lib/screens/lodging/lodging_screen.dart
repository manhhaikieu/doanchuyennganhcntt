import 'package:flutter/material.dart';
import '../../models/lodging.dart';
import '../../services/service_locator.dart';
import '../../services/search_history_service.dart';

class LodgingScreen extends StatefulWidget {
  const LodgingScreen({super.key});
  @override
  State<LodgingScreen> createState() => _LodgingScreenState();
}

class _LodgingScreenState extends State<LodgingScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _selectedCategory = 0; // 0: Khách sạn, 1: Homestay, 2: Nhà nghỉ
  final _historyService = SearchHistoryService();
  List<String> _history = [];
  final List<String> _serviceSuggestions = const [
    'Khách sạn',
    'Homestay',
    'Nhà nghỉ',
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Lưu trú'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SearchBar(
              ctrl: _searchCtrl,
              onSearch: _performSearch,
              onTapSuggestions: _showSuggestions,
            ),
          ),
          const SizedBox(height: 12),
          _CategoryChips(
            selected: _selectedCategory,
            onChanged: (i) => setState(() => _selectedCategory = i),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Ưu đãi đặc biệt',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          const _RandomRecommendations(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _performSearch() {
    final text = _searchCtrl.text.trim();
    if (text.isEmpty) return;
    _historyService.add(text);
    final detected = _detectCategoryFromInput(text);
    final category = detected ?? _categoryName(_selectedCategory);
    Navigator.pushNamed(
      context,
      '/lodging-results',
      arguments: {'category': category},
    );
    _loadHistory();
  }

  String? _detectCategoryFromInput(String text) {
    final t = _normalize(text.toLowerCase());
    if (t.contains('khach san') || t.contains('hotel')) return 'hotel';
    if (t.contains('homestay') || t.contains('home stay')) return 'homestay';
    if (t.contains('nha nghi') || t.contains('motel') || t.contains('nha tro'))
      return 'motel';
    return null;
  }

  String _normalize(String input) {
    const map = {
      'á': 'a',
      'à': 'a',
      'ả': 'a',
      'ã': 'a',
      'ạ': 'a',
      'ă': 'a',
      'ắ': 'a',
      'ằ': 'a',
      'ẳ': 'a',
      'ẵ': 'a',
      'ặ': 'a',
      'â': 'a',
      'ấ': 'a',
      'ầ': 'a',
      'ẩ': 'a',
      'ẫ': 'a',
      'ậ': 'a',
      'é': 'e',
      'è': 'e',
      'ẻ': 'e',
      'ẽ': 'e',
      'ẹ': 'e',
      'ê': 'e',
      'ế': 'e',
      'ề': 'e',
      'ể': 'e',
      'ễ': 'e',
      'ệ': 'e',
      'í': 'i',
      'ì': 'i',
      'ỉ': 'i',
      'ĩ': 'i',
      'ị': 'i',
      'ó': 'o',
      'ò': 'o',
      'ỏ': 'o',
      'õ': 'o',
      'ọ': 'o',
      'ô': 'o',
      'ố': 'o',
      'ồ': 'o',
      'ổ': 'o',
      'ỗ': 'o',
      'ộ': 'o',
      'ơ': 'o',
      'ớ': 'o',
      'ờ': 'o',
      'ở': 'o',
      'ỡ': 'o',
      'ợ': 'o',
      'ú': 'u',
      'ù': 'u',
      'ủ': 'u',
      'ũ': 'u',
      'ụ': 'u',
      'ư': 'u',
      'ứ': 'u',
      'ừ': 'u',
      'ử': 'u',
      'ữ': 'u',
      'ự': 'u',
      'ý': 'y',
      'ỳ': 'y',
      'ỷ': 'y',
      'ỹ': 'y',
      'ỵ': 'y',
      'đ': 'd',
    };
    final sb = StringBuffer();
    for (final r in input.runes) {
      final ch = String.fromCharCode(r);
      sb.write(map[ch] ?? ch);
    }
    return sb.toString();
  }

  String _categoryName(int index) {
    switch (index) {
      case 0:
        return 'hotel';
      case 1:
        return 'homestay';
      case 2:
        return 'motel';
      default:
        return 'hotel';
    }
  }

  void _showSuggestions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final filteredCities = _serviceSuggestions
            .where(
              (c) => c.toLowerCase().contains(_searchCtrl.text.toLowerCase()),
            )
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
                        title: Text(h),
                        leading: const Icon(Icons.history),
                        onTap: () {
                          _searchCtrl.text = h;
                          Navigator.pop(context);
                          _performSearch();
                        },
                      ),
                    ),
                  const Divider(),
                  const Text(
                    'Gợi ý dịch vụ',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  ...filteredCities.map(
                    (c) => ListTile(
                      title: Text(c),
                      leading: const Icon(Icons.apartment),
                      onTap: () {
                        _searchCtrl.text = c;
                        Navigator.pop(context);
                        _performSearch();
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

class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final VoidCallback onSearch;
  final VoidCallback onTapSuggestions;
  const _SearchBar({
    required this.ctrl,
    required this.onSearch,
    required this.onTapSuggestions,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.search, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: ctrl,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Tìm dịch vụ (Khách sạn, Homestay, Nhà nghỉ)',
                border: InputBorder.none,
              ),
              onTap: onTapSuggestions,
              onSubmitted: (_) => onSearch(),
            ),
          ),
          IconButton(
            onPressed: onSearch,
            icon: const Icon(Icons.arrow_forward, color: Colors.black54),
            tooltip: 'Tìm kiếm',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.mic_none, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _CategoryChips({required this.selected, required this.onChanged});

  String _getCategoryName(int index) {
    switch (index) {
      case 0:
        return 'hotel';
      case 1:
        return 'homestay';
      case 2:
        return 'motel';
      default:
        return 'hotel';
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['Khách sạn', 'Homestay', 'Nhà nghỉ'];
    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, i) => ChoiceChip(
          label: Text(labels[i]),
          selected: selected == i,
          onSelected: (_) {
            onChanged(i);
            // Navigate to search screen with selected category
            Navigator.pushNamed(
              context,
              '/lodging-search',
              arguments: {'category': _getCategoryName(i)},
            );
          },
        ),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: labels.length,
      ),
    );
  }
}

class _RandomRecommendations extends StatelessWidget {
  const _RandomRecommendations();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Services.lodging.search(city: '', limit: 20),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Có lỗi xảy ra: ${snapshot.error}'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final allLodgings = snapshot.data?.data ?? [];

        if (allLodgings.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Chưa có địa điểm nào',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          );
        }

        // Shuffle and take 5
        allLodgings.shuffle();
        final recommendations = allLodgings.take(5).toList();

        return Column(
          children: recommendations
              .map(
                (lodging) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RecommendationCard(lodging: lodging),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final Lodging lodging;
  const _RecommendationCard({required this.lodging});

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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        height: 180,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Image
              Positioned.fill(
                child: Image.network(
                  lodging.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
              ),
              // Info overlay
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lodging.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${lodging.rating}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
