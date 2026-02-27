import 'package:flutter/material.dart';
import '../../models/lodging.dart';
import '../../services/service_locator.dart';
import '../../services/api_result.dart';

class LodgingResultsScreen extends StatefulWidget {
  const LodgingResultsScreen({super.key});

  @override
  State<LodgingResultsScreen> createState() => _LodgingResultsScreenState();
}

enum _PriceSort { none, asc, desc }

class _LodgingResultsScreenState extends State<LodgingResultsScreen> {
  _PriceSort _sort = _PriceSort.none;

  Future<ApiResult<List<Lodging>>> _load(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final rawCity = args != null ? (args['city']?.toString() ?? '') : '';
    final category = args != null ? (args['category']?.toString() ?? '') : '';
    final city = rawCity.isNotEmpty ? rawCity.split(',').first.trim() : '';
    return Services.lodging.search(
      city: city,
      category: category.isNotEmpty ? category : null,
    );
  }

  int _priceValue(Lodging l) {
    final digits = l.priceText.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  void _openSortSheet() async {
    final selected = await showModalBottomSheet<_PriceSort>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Sắp xếp theo giá',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const Divider(),
              _SortOption(
                label: 'Mặc định',
                active: _sort == _PriceSort.none,
                onTap: () => Navigator.pop(context, _PriceSort.none),
              ),
              _SortOption(
                label: 'Giá thấp đến cao',
                active: _sort == _PriceSort.asc,
                onTap: () => Navigator.pop(context, _PriceSort.asc),
              ),
              _SortOption(
                label: 'Giá cao đến thấp',
                active: _sort == _PriceSort.desc,
                onTap: () => Navigator.pop(context, _PriceSort.desc),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
    if (selected != null && selected != _sort) {
      setState(() => _sort = selected);
    }
  }

  String _categoryLabel(String slug) {
    switch (slug) {
      case 'hotel':
        return 'Khách sạn';
      case 'homestay':
        return 'Homestay';
      case 'motel':
        return 'Nhà nghỉ';
      default:
        return 'Tất cả';
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final rawCity = args != null ? (args['city']?.toString() ?? '') : '';
    final category = args != null ? (args['category']?.toString() ?? '') : '';
    String displayHint;
    if (rawCity.isNotEmpty) {
      displayHint = rawCity.split(',').first.trim();
    } else if (category.isNotEmpty) {
      displayHint = _categoryLabel(category);
    } else {
      displayHint = 'Tìm kiếm';
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: SizedBox(
          height: 40,
          child: TextField(
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              hintText: displayHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.tune),
                onPressed: _openSortSheet,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: const Color(0xFFF1F3F6),
            ),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<ApiResult<List<Lodging>>>(
        future: _load(context),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final result = snap.data;
          if (result == null) {
            return const Center(child: Text('Không có dữ liệu'));
          }
          if (!result.isOk) {
            return Center(child: Text('Lỗi tải dữ liệu: ${result.error}'));
          }
          var items = result.data ?? const [];
          // Apply sorting
          if (_sort == _PriceSort.asc) {
            items = [...items]
              ..sort((a, b) => _priceValue(a).compareTo(_priceValue(b)));
          } else if (_sort == _PriceSort.desc) {
            items = [...items]
              ..sort((a, b) => _priceValue(b).compareTo(_priceValue(a)));
          }
          if (items.isEmpty) {
            return const Center(child: Text('Không tìm thấy kết quả'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, i) => _ResultItem(lodging: items[i]),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _SortOption({
    required this.label,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: active ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: onTap,
    );
  }
}

class _ResultItem extends StatelessWidget {
  final Lodging lodging;
  const _ResultItem({required this.lodging});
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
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
                lodging.image,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 110,
                  height: 110,
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lodging.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text('${lodging.rating}/5'),
                        const SizedBox(width: 6),
                        if (lodging.bookedLabel != null)
                          Text(
                            '${lodging.bookedLabel}+ khách đã đặt',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lodging.location,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                        children: [
                          TextSpan(
                            text: lodging.priceText,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (lodging.oldPriceText != null) ...[
                            const TextSpan(text: '  '),
                            TextSpan(
                              text: lodging.oldPriceText,
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.black38,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Giá 1 đêm đã bao gồm thuế',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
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
