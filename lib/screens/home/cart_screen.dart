import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<_CartItem> _items = [
    _CartItem(
      id: '1',
      title: 'Vé Xem Múa Rối Nước Thăng Long Tại Hà Nội',
      subtitle: 'Vé tiêu chuẩn',
      date: 'Ngày: 4/5/2024',
      quantity: 1,
      price: 120000,
      image:
          'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800',
    ),
  ];

  final List<_RelatedItem> _relatedItems = const [
    _RelatedItem(
      title: 'Vé Vào Cửa Đài Quan Sát Lotte Hà Nội Sky',
      rating: 4.1,
      reviews: 134,
      oldPrice: 210000,
      newPrice: 230000,
      image: 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800',
    ),
    _RelatedItem(
      title: 'Trải nghiệm Orient Spa ở Hà Nội',
      rating: 4.6,
      reviews: 481,
      oldPrice: 271900,
      newPrice: 250000,
      image:
          'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=800',
    ),
    _RelatedItem(
      title: 'Vé Xe Buýt 2 Tầng Hà Nội Hop - on Hop Off',
      rating: 4.7,
      reviews: 29,
      oldPrice: 150000,
      price: 150000,
      image:
          'https://images.unsplash.com/photo-1570125909232-eb263c188f7e?w=800',
    ),
    _RelatedItem(
      title: 'Vé Xe Buýt 2 Tầng Hà Nội Hà Nội City Sightseeing',
      rating: 4.1,
      reviews: 207,
      oldPrice: 185000,
      newPrice: 150000,
      image: 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=800',
    ),
  ];

  void _updateQuantity(String id, int delta) {
    setState(() {
      final idx = _items.indexWhere((item) => item.id == id);
      if (idx != -1) {
        final newQty = _items[idx].quantity + delta;
        if (newQty > 0) {
          _items[idx] = _items[idx].copyWith(quantity: newQty);
        } else {
          _items.removeAt(idx);
        }
      }
    });
  }

  void _removeItem(String id) {
    setState(() {
      _items.removeWhere((item) => item.id == id);
    });
  }

  int get _totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Giỏ hàng'),
      ),
      body: _items.isEmpty
          ? const Center(child: Text('Giỏ hàng trống'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      onDismissed: (_) => _removeItem(item.id),
                      child: _CartCard(
                        item: item,
                        onQuantityChanged: (delta) =>
                            _updateQuantity(item.id, delta),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Liên quan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _relatedItems.length,
                  itemBuilder: (_, i) => _RelatedCard(item: _relatedItems[i]),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tổng cộng (VNĐ)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'đ ${_totalPrice.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Thanh toán',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _CartCard extends StatelessWidget {
  final _CartItem item;
  final Function(int) onQuantityChanged;
  const _CartCard({required this.item, required this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.confirmation_number, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.date,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => onQuantityChanged(-1),
                        icon: const Icon(Icons.remove),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: const CircleBorder(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(
                        onPressed: () => onQuantityChanged(1),
                        icon: const Icon(Icons.add),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: const CircleBorder(),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'đ ${item.price.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.red,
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
    );
  }
}

class _RelatedCard extends StatelessWidget {
  final _RelatedItem item;
  const _RelatedCard({required this.item});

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
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              item.image,
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      '${item.rating}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${item.reviews})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (item.newPrice != null) ...[
                  Text(
                    'đ ${item.oldPrice.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    style: const TextStyle(
                      fontSize: 11,
                      decoration: TextDecoration.lineThrough,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'đ ${item.newPrice.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.red,
                    ),
                  ),
                ] else
                  Text(
                    'đ ${item.price!.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.red,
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

class _CartItem {
  final String id;
  final String title;
  final String subtitle;
  final String date;
  final int quantity;
  final int price;
  final String image;

  _CartItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.quantity,
    required this.price,
    required this.image,
  });

  _CartItem copyWith({int? quantity}) {
    return _CartItem(
      id: id,
      title: title,
      subtitle: subtitle,
      date: date,
      quantity: quantity ?? this.quantity,
      price: price,
      image: image,
    );
  }
}

class _RelatedItem {
  final String title;
  final double rating;
  final int reviews;
  final int oldPrice;
  final int? newPrice;
  final int? price;
  final String image;

  const _RelatedItem({
    required this.title,
    required this.rating,
    required this.reviews,
    required this.oldPrice,
    this.newPrice,
    this.price,
    required this.image,
  });
}
