import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/flight.dart';
import '../../models/user_profile.dart';
import '../../services/service_locator.dart';

class FlightConfirmScreen extends StatefulWidget {
  const FlightConfirmScreen({super.key});

  @override
  State<FlightConfirmScreen> createState() => _FlightConfirmScreenState();
}

class _FlightConfirmScreenState extends State<FlightConfirmScreen> {
  bool _isProcessing = false;
  UserProfile? _userProfile;
  bool _isLoadingProfile = true;
  Map<String, int> _baggagePrices = {};
  bool _isLoadingBaggagePrices = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadBaggagePrices();
  }

  Future<void> _loadBaggagePrices() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('baggage_options')
          .get();

      for (var doc in snapshot.docs) {
        _baggagePrices[doc.id] = doc.data()['price'] as int? ?? 0;
      }

      debugPrint('💰 Loaded baggage prices: $_baggagePrices');
    } catch (e) {
      debugPrint('Error loading baggage prices: $e');
    }

    setState(() => _isLoadingBaggagePrices = false);
  }

  Future<void> _loadUserProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      setState(() => _isLoadingProfile = false);
      return;
    }

    try {
      final profileDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (profileDoc.exists) {
        _userProfile = UserProfile.fromMap(currentUser.uid, profileDoc.data()!);
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }

    setState(() => _isLoadingProfile = false);
  }

  Future<int> _calculateTotalPriceAsync(Map? args, Flight? flight) async {
    int total = flight?.price ?? 0;

    // Add baggage cost
    final Map? selectedBaggage = args?['selectedBaggage'];
    if (selectedBaggage != null && selectedBaggage.isNotEmpty) {
      try {
        // Fetch baggage prices from Firestore
        for (var entry in selectedBaggage.entries) {
          final baggageId = entry.value;
          if (baggageId != null && baggageId.toString().isNotEmpty) {
            final baggageDoc = await FirebaseFirestore.instance
                .collection('baggage_options')
                .doc(baggageId.toString())
                .get();

            if (baggageDoc.exists) {
              final price = baggageDoc.data()?['price'] as int? ?? 0;
              total += price;
            }
          }
        }
      } catch (e) {
        debugPrint('Error calculating baggage price: $e');
      }
    }

    return total;
  }

  int _calculateTotalPrice(Map? args, Flight? flight) {
    int total = flight?.price ?? 0;
    final selectedBaggage = args?['selectedBaggage'];

    if (selectedBaggage != null && selectedBaggage is Map) {
      selectedBaggage.forEach((key, baggageId) {
        if (baggageId != null && baggageId.toString().isNotEmpty) {
          // Get actual price from cached prices
          final price = _baggagePrices[baggageId.toString()] ?? 0;
          total += price;
          debugPrint('🧳 Passenger $key: baggage $baggageId, price: $price');
        }
      });
    }

    debugPrint('💰 Flight price: ${flight?.price}, Total: $total');
    return total;
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  List<Widget> _buildPassengerCards(Map? args) {
    final int adultsCount = args?['adults'] ?? 1;
    final int childrenCount = args?['children'] ?? 0;
    final List? passengers = args?['passengers'];

    final List<Widget> cards = [];

    for (int i = 0; i < adultsCount + childrenCount; i++) {
      final passengerType = i < adultsCount ? 'Người lớn' : 'Trẻ em';
      final passengerData = passengers != null && i < passengers.length
          ? passengers[i] as Map<String, dynamic>
          : null;

      cards.add(
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$passengerType ${i + 1}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: 'Họ tên',
                  value:
                      passengerData?['name']?.toString().toUpperCase() ??
                      'Chưa có thông tin',
                ),
                _InfoRow(
                  label: 'Số điện thoại',
                  value: passengerData?['phone']?.toString() ?? 'Chưa có',
                ),
                _InfoRow(
                  label: 'Hành lý',
                  value: args?['isOneWay'] == true ? 'Một chiều' : 'Khứ hồi',
                ),
              ],
            ),
          ),
        ),
      );
    }

    return cards;
  }

  Future<void> _handlePayment() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final flight = args?['flight'] as Flight?;

    if (flight == null) return;

    setState(() => _isProcessing = true);

    try {
      // Create booking
      final currentUser = FirebaseAuth.instance.currentUser;
      final passengers = args?['passengers'] as List? ?? [];
      final selectedBaggage =
          args?['selectedBaggage'] as Map<int, String?>? ?? {};

      // Convert passengers list to proper format
      final passengersList = passengers.map((p) {
        return {
          'name': p['name']?.toString() ?? '',
          'phone': p['phone']?.toString() ?? '',
          'type': p['type']?.toString() ?? 'adult',
        };
      }).toList();

      final booking = Booking(
        id: '',
        userId: currentUser?.uid ?? 'demo_user',
        flightId: flight.id,
        passengerName: passengers.isNotEmpty
            ? passengers[0]['name']?.toString() ?? ''
            : (_userProfile?.name ?? args?['name'] ?? ''),
        email: _userProfile?.email ?? args?['email'] ?? '',
        phone: _userProfile?.phone ?? args?['phone'] ?? '',
        address: _userProfile?.address ?? args?['address'] ?? '',
        seats: List<String>.from(args?['seats'] ?? []),
        seatClass: args?['class'] ?? 'economy',
        totalPrice: _calculateTotalPrice(args, flight),
        status: 'confirmed',
        bookingDate: DateTime.now().toIso8601String(),
        paymentId: 'VN${DateTime.now().millisecondsSinceEpoch}',
        passengers: passengersList,
        selectedBaggage: selectedBaggage,
      );

      final result = await Services.flights.createBooking(booking);

      if (!mounted) return;

      if (result.isOk) {
        Navigator.pushNamed(context, '/payment-confirm', arguments: args);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${result.error}')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final flight = args?['flight'] as Flight?;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Xác nhận chuyến bay'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Thông tin hành khách',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Tổng: ${args?['adults'] ?? 1} người',
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          _isLoadingProfile
              ? const Center(child: CircularProgressIndicator())
              : Column(children: _buildPassengerCards(args)),
          const SizedBox(height: 24),
          const Text(
            'Thông tin chuyến bay',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _FlightInfoCard(flight: flight, args: args),
          const SizedBox(height: 24),
          _InfoCard(
            children: [
              _InfoRow(
                label: 'Mã giảm giá',
                value: '',
                trailing: Icons.keyboard_arrow_right,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoCard(
            children: [
              _InfoRow(
                label: 'Hình thức thanh toán',
                value: 'Thẻ thanh toán quốc tế',
                trailing: Icons.keyboard_arrow_right,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'Giá vé',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const Spacer(),
                    Text(
                      'đ ${flight?.formattedPrice ?? '0'}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                if (args?['selectedBaggage'] != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                        'Hành lý',
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                      const Spacer(),
                      Text(
                        'đ ${_formatPrice(_calculateTotalPrice(args, flight) - (flight?.price ?? 0))}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
                const Divider(height: 16),
                Row(
                  children: [
                    const Text(
                      'Tổng tiền',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'đ ${_formatPrice(_calculateTotalPrice(args, flight))}',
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
          const SizedBox(height: 8),
          const Text(
            'Đã bao gồm các chi phí khác',
            style: TextStyle(fontSize: 12, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _isProcessing ? null : _handlePayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1976D2),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _isProcessing
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Thanh toán',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? trailing;

  const _InfoRow({required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Icon(trailing, size: 20, color: Colors.black54),
          ],
        ],
      ),
    );
  }
}

class _FlightInfoCard extends StatelessWidget {
  final Flight? flight;
  final Map? args;

  const _FlightInfoCard({this.flight, this.args});

  String _getSeatClass() {
    final seatClass = args?['class'] ?? 'economy';
    switch (seatClass) {
      case 'economy':
        return 'Phổ thông';
      case 'premium':
        return 'Phổ thông cao cấp';
      case 'business':
        return 'Thương gia';
      case 'first':
        return 'Hạng nhất';
      default:
        return 'Phổ thông';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.network(
                flight?.logo ??
                    'https://upload.wikimedia.org/wikipedia/commons/4/42/Vietnam_Airlines_logo.svg',
                width: 32,
                height: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  flight?.airline ?? 'Vietnam Airlines',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                'đ ${flight?.formattedPrice ?? '1.250.000'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flight?.departureTime ?? '07:00 AM',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      flight?.from ?? 'Hà Nội',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.flight, color: Colors.blue, size: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      flight?.arrivalTime ?? '09:00 AM',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      flight?.to ?? 'Đà Nẵng',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _InfoRow(label: 'Hạng', value: flight?.airline ?? 'Vietnam Airlines'),
          _InfoRow(
            label: 'Ghế',
            value: (args?['seats'] as List?)?.join(', ') ?? 'Chưa chọn',
          ),
          _InfoRow(label: 'Số hiệu', value: flight?.flightNumber ?? 'N/A'),
          _InfoRow(label: 'Vé', value: _getSeatClass()),
        ],
      ),
    );
  }
}
