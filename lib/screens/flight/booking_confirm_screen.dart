import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_profile.dart';

class BookingConfirmScreen extends StatefulWidget {
  const BookingConfirmScreen({super.key});
  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _couponCtrl = TextEditingController();
  final TextEditingController _paymentCtrl = TextEditingController(
    text: 'Thẻ thanh toán quốc tế',
  );
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    debugPrint('🔥 Current user: ${currentUser?.email}');

    if (currentUser == null) {
      debugPrint('❌ No user logged in');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final profileDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      debugPrint('📄 Profile exists: ${profileDoc.exists}');

      if (profileDoc.exists) {
        final profile = UserProfile.fromMap(
          currentUser.uid,
          profileDoc.data()!,
        );

        debugPrint('✅ Loaded profile: ${profile.name}');
        _nameCtrl.text = profile.name.toUpperCase();
        _emailCtrl.text = profile.email;
        _phoneCtrl.text = profile.phone;
        _addressCtrl.text = profile.address;
      } else {
        debugPrint('⚠️ Profile not found, using email only');
        _emailCtrl.text = currentUser.email ?? '';
      }
    } catch (e) {
      debugPrint('❌ Error loading profile: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final pkg =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?) ??
        {'name': 'Phòng tiêu chuẩn', 'price': 'đ 2.318.319'};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác nhận đơn hàng'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  pkg['name'],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '3 đêm • 12/5/2024 - 15/5/2024\n1 x Người',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    pkg['price'],
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _Group(
                  title: 'Thông tin nhận phòng',
                  children: [
                    _Field(controller: _nameCtrl, label: 'Họ tên'),
                    _Field(controller: _emailCtrl, label: 'Email'),
                    _Field(controller: _phoneCtrl, label: 'Số điện thoại'),
                    _Field(controller: _addressCtrl, label: 'Địa chỉ'),
                  ],
                ),
                const SizedBox(height: 16),
                _Field(controller: _couponCtrl, label: 'Mã giảm giá'),
                const SizedBox(height: 12),
                _Field(controller: _paymentCtrl, label: 'Hình thức thanh toán'),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tổng tiền',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      pkg['price'],
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Đã bao gồm các chi phí khác',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/booking-success'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Thanh toán'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  const _Field({required this.controller, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black26),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration.collapsed(hintText: label),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }
}
