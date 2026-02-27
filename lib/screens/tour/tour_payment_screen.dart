import 'package:flutter/material.dart';
import '../../models/tour_booking.dart';
import '../../services/service_locator.dart';
import '../../services/api_service.dart';

class TourPaymentScreen extends StatefulWidget {
  const TourPaymentScreen({super.key});

  @override
  State<TourPaymentScreen> createState() => _TourPaymentScreenState();
}

class _TourPaymentScreenState extends State<TourPaymentScreen> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;
  bool _isProcessing = false;

  Future<void> _processPayment(TourBooking bookingData) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // Tạo booking với phương thức thanh toán đã chọn
      final bookingWithPayment = TourBooking(
        id: bookingData.id,
        userId: bookingData.userId,
        tourId: bookingData.tourId,
        tourTitle: bookingData.tourTitle,
        tourImage: bookingData.tourImage,
        startDate: bookingData.startDate,
        numberOfGuests: bookingData.numberOfGuests,
        guestName: bookingData.guestName,
        guestEmail: bookingData.guestEmail,
        guestPhone: bookingData.guestPhone,
        totalPrice: bookingData.totalPrice,
        status: bookingData.status,
        paymentMethod: _selectedPaymentMethod,
        createdAt: bookingData.createdAt,
      );

      // Lưu vào SQL Server qua API
      if (Services.tourBookings == null) {
        throw Exception('Tour booking service not available');
      }

      final result = await Services.tourBookings!.createBooking(
        bookingWithPayment,
      );

      if (!result.isOk) {
        throw Exception(result.error ?? 'Failed to create booking');
      }

      // Get the saved booking with ID from server
      final savedBooking = result.data!;

      // VNPay now treated as offline: no redirect, just show success dialog.

      if (!mounted) return;

      // Hiển thị dialog thành công
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 12),
              Text('Đặt tour thành công!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cảm ơn bạn đã đặt tour. Chúng tôi sẽ liên hệ với bạn sớm nhất.',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phương thức thanh toán:',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedPaymentMethod.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (_selectedPaymentMethod == PaymentMethod.bankTransfer) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin chuyển khoản:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ngân hàng: Vietcombank\nSố TK: 0123456789\nChủ TK: CONG TY SMART TRAVEL\nNội dung: ${bookingData.tourId.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Pop dialog
                Navigator.pop(context);
                // Pop payment screen
                Navigator.pop(context);
                // Pop booking screen
                Navigator.pop(context);
                // Pop tour detail screen
                Navigator.pop(context);
              },
              child: const Text('Về trang chủ'),
            ),
            FilledButton(
              onPressed: () {
                // Pop dialog
                Navigator.pop(context);
                // Pop payment screen
                Navigator.pop(context);
                // Pop booking screen
                Navigator.pop(context);
                // Pop tour detail screen
                Navigator.pop(context);
                // Navigate to notifications
                Navigator.pushNamed(context, '/notifications');
              },
              child: const Text('Xem đơn đặt'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingData =
        ModalRoute.of(context)!.settings.arguments as TourBooking;

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tour Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            bookingData.tourImage,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bookingData.tourTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Ngày đi: ${bookingData.startDate}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Số khách: ${bookingData.numberOfGuests} người',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng tiền:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_formatPrice(bookingData.totalPrice)}đ',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method Section
            const Text(
              'Chọn phương thức thanh toán',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Payment Options
            ...PaymentMethod.values.map((method) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: RadioListTile<PaymentMethod>(
                  value: method,
                  groupValue: _selectedPaymentMethod,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedPaymentMethod = value;
                      });
                    }
                  },
                  title: Text(method.displayName),
                  subtitle: _getPaymentMethodSubtitle(method),
                  secondary: _getPaymentMethodIcon(method),
                ),
              );
            }).toList(),

            const SizedBox(height: 24),

            // Payment Instructions
            if (_selectedPaymentMethod == PaymentMethod.cash) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.green),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Bạn sẽ thanh toán bằng tiền mặt khi bắt đầu tour.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_selectedPaymentMethod ==
                PaymentMethod.bankTransfer) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Thông tin chuyển khoản sẽ được gửi sau khi xác nhận đặt tour.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_selectedPaymentMethod == PaymentMethod.vnpay ||
                _selectedPaymentMethod == PaymentMethod.momo) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Thanh toán ví điện tử sẽ được xác nhận thủ công. Nhân viên sẽ liên hệ để hướng dẫn.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tổng thanh toán:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '${_formatPrice(bookingData.totalPrice)}đ',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isProcessing
                      ? null
                      : () => _processPayment(bookingData),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Xác nhận thanh toán',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _getPaymentMethodSubtitle(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return const Text('Thanh toán trực tiếp khi bắt đầu tour');
      case PaymentMethod.bankTransfer:
        return const Text('Chuyển khoản qua ngân hàng');
      case PaymentMethod.vnpay:
        return const Text('VNPay (xác nhận thủ công)');
      case PaymentMethod.momo:
        return const Text('Thanh toán qua ví điện tử MoMo');
    }
  }

  Widget _getPaymentMethodIcon(PaymentMethod method) {
    IconData iconData;
    Color iconColor;

    switch (method) {
      case PaymentMethod.cash:
        iconData = Icons.payments;
        iconColor = Colors.green;
        break;
      case PaymentMethod.bankTransfer:
        iconData = Icons.account_balance;
        iconColor = Colors.blue;
        break;
      case PaymentMethod.vnpay:
        iconData = Icons.wallet;
        iconColor = Colors.blue[800]!;
        break;
      case PaymentMethod.momo:
        iconData = Icons.account_balance_wallet;
        iconColor = Colors.pink;
        break;
    }

    return Icon(iconData, color: iconColor, size: 32);
  }
}
