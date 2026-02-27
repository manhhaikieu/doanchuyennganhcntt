import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/service_locator.dart';
import 'package:intl/intl.dart';
import '../../models/lodging_booking.dart';

class LodgingBookingScreen extends StatefulWidget {
  const LodgingBookingScreen({super.key});

  @override
  State<LodgingBookingScreen> createState() => _LodgingBookingScreenState();
}

class _LodgingBookingScreenState extends State<LodgingBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _numberOfGuests = 1;
  int _numberOfRooms = 1;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectCheckInDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _checkInDate = picked);
    }
  }

  Future<void> _selectCheckOutDate() async {
    final firstDate =
        _checkInDate ?? DateTime.now().add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: firstDate.add(const Duration(days: 1)),
      firstDate: firstDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _checkOutDate = picked);
    }
  }

  int _calculateNights() {
    if (_checkInDate == null || _checkOutDate == null) return 0;
    return _checkOutDate!.difference(_checkInDate!).inDays;
  }

  String _calculateTotalPrice(String pricePerNight) {
    final nights = _calculateNights();
    if (nights == 0) return pricePerNight;

    // Extract number from price string like "đ 772.775"
    final priceStr = pricePerNight.replaceAll(RegExp(r'[^\d]'), '');
    if (priceStr.isEmpty) return pricePerNight;

    final price = int.tryParse(priceStr) ?? 0;
    final total = price * nights * _numberOfRooms;

    return 'đ ${NumberFormat('#,###').format(total)}';
  }

  Future<void> _submitBooking(
    Map<String, dynamic> packageData,
    Map<String, dynamic> lodgingData,
  ) async {
    if (!_formKey.currentState!.validate()) return;
    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày nhận và trả phòng')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Vui lòng đăng nhập để đặt phòng');
      }

      final booking = LodgingBooking(
        id: '',
        userId: user.uid,
        lodgingId: lodgingData['id']?.toString() ?? '',
        lodgingTitle: lodgingData['title']?.toString() ?? '',
        lodgingImage: lodgingData['image']?.toString() ?? '',
        packageName: packageData['name']?.toString() ?? '',
        packageDesc: packageData['desc']?.toString() ?? '',
        packagePrice: packageData['price']?.toString() ?? '',
        guestName: _nameController.text.trim(),
        guestEmail: _emailController.text.trim(),
        guestPhone: _phoneController.text.trim(),
        checkInDate: _checkInDate!,
        checkOutDate: _checkOutDate!,
        numberOfGuests: _numberOfGuests,
        numberOfRooms: _numberOfRooms,
        totalPrice: _calculateTotalPrice(
          packageData['price']?.toString() ?? '',
        ),
        status: 'confirmed',
        createdAt: DateTime.now(),
      );

      if (Services.lodgingBookings == null) {
        throw Exception('Lodging booking service not available');
      }

      final result = await Services.lodgingBookings!.createBooking(booking);

      if (!result.isOk) {
        throw Exception(result.error ?? 'Failed to create booking');
      }

      if (!mounted) return;

      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Đặt phòng thành công! ✅'),
          content: const Text('Đặt phòng của bạn đã được xác nhận.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Back to detail
                Navigator.of(context).pop(); // Back to search/results
              },
              child: const Text('Đóng'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/home', (route) => false);
              },
              child: const Text('Về trang chủ'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: ${e.toString()}')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final packageData = args?['package'] as Map<String, dynamic>? ?? {};
    final lodgingData = args?['lodging'] as Map<String, dynamic>? ?? {};

    final nights = _calculateNights();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Xác nhận đặt phòng'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Lodging info card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F8FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      lodgingData['image']?.toString() ?? '',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.hotel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lodgingData['title']?.toString() ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          packageData['name']?.toString() ?? '',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          packageData['price']?.toString() ?? '',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Guest information
            const Text(
              'Thông tin khách',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Họ và tên *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (v) =>
                  v?.trim().isEmpty ?? true ? 'Vui lòng nhập họ tên' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v?.trim().isEmpty ?? true) return 'Vui lòng nhập email';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v!)) {
                  return 'Email không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Số điện thoại *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => v?.trim().isEmpty ?? true
                  ? 'Vui lòng nhập số điện thoại'
                  : null,
            ),
            const SizedBox(height: 24),

            // Booking details
            const Text(
              'Chi tiết đặt phòng',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Check-in date
            InkWell(
              onTap: _selectCheckInDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Ngày nhận phòng *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _checkInDate != null
                      ? DateFormat('dd/MM/yyyy').format(_checkInDate!)
                      : 'Chọn ngày',
                  style: TextStyle(
                    color: _checkInDate != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Check-out date
            InkWell(
              onTap: _selectCheckOutDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Ngày trả phòng *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _checkOutDate != null
                      ? DateFormat('dd/MM/yyyy').format(_checkOutDate!)
                      : 'Chọn ngày',
                  style: TextStyle(
                    color: _checkOutDate != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Number of guests
            DropdownButtonFormField<int>(
              value: _numberOfGuests,
              decoration: InputDecoration(
                labelText: 'Số khách',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: List.generate(10, (i) => i + 1)
                  .map(
                    (n) => DropdownMenuItem(value: n, child: Text('$n khách')),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _numberOfGuests = v ?? 1),
            ),
            const SizedBox(height: 12),

            // Number of rooms
            DropdownButtonFormField<int>(
              value: _numberOfRooms,
              decoration: InputDecoration(
                labelText: 'Số phòng',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: List.generate(5, (i) => i + 1)
                  .map(
                    (n) => DropdownMenuItem(value: n, child: Text('$n phòng')),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _numberOfRooms = v ?? 1),
            ),
            const SizedBox(height: 24),

            // Price summary
            if (nights > 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng kết',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [const Text('Số đêm:'), Text('$nights đêm')],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Số phòng:'),
                        Text('$_numberOfRooms phòng'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Giá mỗi đêm:'),
                        Text(packageData['price']?.toString() ?? ''),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng cộng:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _calculateTotalPrice(
                            packageData['price']?.toString() ?? '',
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Submit button
            FilledButton(
              onPressed: _isLoading
                  ? null
                  : () => _submitBooking(packageData, lodgingData),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Xác nhận đặt phòng',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
