import 'package:flutter/material.dart';

class LodgingDetailScreen extends StatelessWidget {
  const LodgingDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?) ??
        _mockResults.first;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text('Khách sạn'),
      ),
      body: ListView(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: Image.network(
              data['image'],
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.orange, size: 18),
                    const SizedBox(width: 4),
                    Text('${data['rating']}/5 • ${data['booked']}+ đánh giá'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  data['location'] ?? '',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Mô tả',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(data['description']),
                const SizedBox(height: 12),
                const Text(
                  'Các gói dịch vụ',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...(data['packages'] as List<dynamic>? ?? []).map((p) {
            final pkg = p is Map<String, dynamic>
                ? p
                : {
                    'name': p['name']?.toString() ?? '',
                    'desc': p['desc']?.toString() ?? '',
                    'price': p['price']?.toString() ?? '',
                  };
            return _PackageCard(pkg: pkg, lodgingData: data);
          }).toList(),
          if ((data['packages'] as List<dynamic>? ?? []).isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Chưa có gói dịch vụ',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final Map<String, dynamic> pkg;
  final Map<String, dynamic> lodgingData;
  const _PackageCard({required this.pkg, required this.lodgingData});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pkg['name'],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(pkg['desc'], style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pkg['price'],
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        _openPackageDetail(context, pkg, lodgingData),
                    child: const Text('Chi tiết'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPackageDetail(
    BuildContext context,
    Map<String, dynamic> pkg,
    Map<String, dynamic> lodgingData,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          builder: (context, scrollCtrl) {
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Chi tiết gói',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1501117716987-c8e3f7f1d9f4?w=1200',
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Thông tin phòng',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      _InfoTile('Diện tích 18.0 m²'),
                      _InfoTile('Bữa sáng miễn phí'),
                      _InfoTile('1 giường queen'),
                      const SizedBox(height: 12),
                      const Text(
                        'Tiện ích phòng',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          _Chip('Không hút thuốc'),
                          _Chip('TV'),
                          _Chip('Điều hoà'),
                          _Chip('Vòi sen'),
                          _Chip('Ban công'),
                          _Chip('Máy sấy tóc'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Chính sách chỗ lưu trú',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      _InfoTile('Xác nhận tức thì'),
                      _InfoTile('Nhận phòng 2:00 PM / Trả phòng 12:00 PM'),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: const Text(''),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushNamed(
                              context,
                              '/lodging-booking',
                              arguments: {
                                'package': pkg,
                                'lodging': lodgingData,
                              },
                            );
                          },
                          child: const Text('Đặt ngay'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String text;
  const _InfoTile(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(text),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text),
    );
  }
}

// Default data if none passed
final _mockResults = [
  {
    'title': 'Khách sạn Delica Hà Nội',
    'image': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800',
    'rating': 4.5,
    'booked': '1K+',
    'price': 'đ 772.775',
    'oldPrice': 'đ 880.429',
    'location': 'Trung tâm thành phố',
    'description': 'Khách sạn Delica Hà Nội ở Phố Cổ, Hà Nội...',
    'packages': [
      {
        'name': 'Phòng tiêu chuẩn',
        'desc': '1 giường đơn • Bữa sáng miễn phí',
        'price': 'đ 772.775',
      },
      {
        'name': 'Phòng Deluxe',
        'desc': '1 giường đôi hoặc 2 giường đơn • Bữa sáng miễn phí',
        'price': 'đ 1.200.593',
      },
      {
        'name': 'Phòng gia đình',
        'desc': 'Loại giường được sắp xếp lúc nhận phòng',
        'price': 'đ 2.702.288',
      },
    ],
  },
];
