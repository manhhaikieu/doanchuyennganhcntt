import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/flight.dart';
import '../../models/user_profile.dart';

class PassengerInfoScreen extends StatefulWidget {
  const PassengerInfoScreen({super.key});

  @override
  State<PassengerInfoScreen> createState() => _PassengerInfoScreenState();
}

class _PassengerInfoScreenState extends State<PassengerInfoScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _isLoading = true;

  // Controllers for each passenger
  final Map<int, Map<String, TextEditingController>> _passengerControllers = {};

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    // Dispose all passenger controllers
    _passengerControllers.forEach((key, controllers) {
      controllers.forEach((k, controller) => controller.dispose());
    });
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final profileDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (profileDoc.exists) {
        final profile = UserProfile.fromMap(
          currentUser.uid,
          profileDoc.data()!,
        );

        _nameCtrl.text = profile.name.toUpperCase();
        _emailCtrl.text = profile.email;
        _phoneCtrl.text = profile.phone;
        _addressCtrl.text = profile.address;
      } else {
        _emailCtrl.text = currentUser.email ?? '';
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final flight = args?['flight'] as Flight?;
    final int adultsCount = args?['adults'] ?? 1;
    final int childrenCount = args?['children'] ?? 0;
    final int totalPassengers = adultsCount + childrenCount;

    // Initialize controllers for each passenger if not already done
    for (int i = 0; i < totalPassengers; i++) {
      if (!_passengerControllers.containsKey(i)) {
        _passengerControllers[i] = {
          'name': TextEditingController(),
          'phone': TextEditingController(),
        };
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Thông tin đặt vé'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Thông tin liên hệ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                _InfoField(label: 'Họ tên', controller: _nameCtrl),
                const SizedBox(height: 12),
                _InfoField(label: 'Email', controller: _emailCtrl),
                const SizedBox(height: 12),
                _InfoField(label: 'Số điện thoại', controller: _phoneCtrl),
                const SizedBox(height: 12),
                _InfoField(label: 'Địa chỉ', controller: _addressCtrl),
                const SizedBox(height: 24),
                const Text(
                  'Thông tin hành khách bay',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tổng: $totalPassengers hành khách',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 16),
                ...List.generate(totalPassengers, (index) {
                  final passengerType = index < adultsCount
                      ? 'Người lớn'
                      : 'Trẻ em';
                  return _PassengerForm(
                    index: index,
                    type: passengerType,
                    nameController: _passengerControllers[index]!['name']!,
                    phoneController: _passengerControllers[index]!['phone']!,
                  );
                }),
                _InfoField(
                  label: 'Loại vé',
                  controller: TextEditingController(
                    text: args?['isOneWay'] == true ? 'Một chiều' : 'Khứ hồi',
                  ),
                ),
              ],
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {
            final int adultsCount = args?['adults'] ?? 1;
            final int childrenCount = args?['children'] ?? 0;

            // Collect all passenger info
            final List<Map<String, String>> passengers = [];
            for (int i = 0; i < adultsCount + childrenCount; i++) {
              passengers.add({
                'name': _passengerControllers[i]?['name']?.text ?? '',
                'phone': _passengerControllers[i]?['phone']?.text ?? '',
              });
            }

            Navigator.pushNamed(
              context,
              '/flight-confirm',
              arguments: {
                'flight': flight,
                'from': args?['from'],
                'to': args?['to'],
                'departureDate': args?['departureDate'],
                'returnDate': args?['returnDate'],
                'isOneWay': args?['isOneWay'],
                'seats': args?['seats'],
                'class': args?['class'],
                'adults': adultsCount,
                'children': childrenCount,
                'passengers': passengers,
                'selectedBaggage': args?['selectedBaggage'],
                'name': _nameCtrl.text,
                'email': _emailCtrl.text,
                'phone': _phoneCtrl.text,
                'address': _addressCtrl.text,
              },
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1976D2),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Tiếp theo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _PassengerForm extends StatelessWidget {
  final int index;
  final String type;
  final TextEditingController nameController;
  final TextEditingController phoneController;

  const _PassengerForm({
    required this.index,
    required this.type,
    required this.nameController,
    required this.phoneController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$type ${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _InfoField(label: 'Họ tên', controller: nameController),
            const SizedBox(height: 12),
            _InfoField(label: 'Số điện thoại', controller: phoneController),
          ],
        ),
      ),
    );
  }
}

class _InfoField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _InfoField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
