import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/baggage.dart';

class BaggageSelectionScreen extends StatefulWidget {
  const BaggageSelectionScreen({super.key});

  @override
  State<BaggageSelectionScreen> createState() => _BaggageSelectionScreenState();
}

class _BaggageSelectionScreenState extends State<BaggageSelectionScreen> {
  List<BaggageOption> _baggageOptions = [];
  bool _isLoading = true;
  final Map<int, String?> _selectedBaggagePerPassenger = {};

  @override
  void initState() {
    super.initState();
    _loadBaggageOptions();
  }

  Future<void> _loadBaggageOptions() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('baggage_options')
          .orderBy('price')
          .get();

      setState(() {
        _baggageOptions = snapshot.docs
            .map((doc) => BaggageOption.fromMap(doc.id, doc.data()))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading baggage options: $e');
      setState(() => _isLoading = false);
    }
  }

  int _calculateTotal() {
    int total = 0;
    _selectedBaggagePerPassenger.forEach((passenger, baggageId) {
      if (baggageId != null) {
        final baggage = _baggageOptions.firstWhere((b) => b.id == baggageId);
        total += baggage.price;
      }
    });
    return total;
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final int adultsCount = args?['adults'] ?? 1;
    final int childrenCount = args?['children'] ?? 0;
    final int totalPassengers = adultsCount + childrenCount;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Chọn hành lý'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        elevation: 0,
                        color: Colors.blue.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade700,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Chọn hành lý cho $totalPassengers hành khách',
                                  style: TextStyle(
                                    color: Colors.blue.shade900,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...List.generate(totalPassengers, (index) {
                        final passengerType = index < adultsCount
                            ? 'Người lớn'
                            : 'Trẻ em';
                        return _PassengerBaggageCard(
                          passengerIndex: index,
                          passengerType: passengerType,
                          baggageOptions: _baggageOptions,
                          selectedBaggageId:
                              _selectedBaggagePerPassenger[index],
                          onBaggageSelected: (baggageId) {
                            setState(() {
                              _selectedBaggagePerPassenger[index] = baggageId;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                ),
                Container(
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
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Tổng chi phí hành lý:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              'đ ${_formatPrice(_calculateTotal())}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/passenger-info',
                                arguments: {
                                  ...args ?? {},
                                  'selectedBaggage':
                                      _selectedBaggagePerPassenger,
                                },
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1976D2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Tiếp theo',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PassengerBaggageCard extends StatelessWidget {
  final int passengerIndex;
  final String passengerType;
  final List<BaggageOption> baggageOptions;
  final String? selectedBaggageId;
  final ValueChanged<String?> onBaggageSelected;

  const _PassengerBaggageCard({
    required this.passengerIndex,
    required this.passengerType,
    required this.baggageOptions,
    required this.selectedBaggageId,
    required this.onBaggageSelected,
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
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    '${passengerIndex + 1}',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$passengerType ${passengerIndex + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...baggageOptions.map((baggage) {
              final isSelected = selectedBaggageId == baggage.id;
              return GestureDetector(
                onTap: () => onBaggageSelected(baggage.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.blue.shade50
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        baggage.type == 'cabin'
                            ? Icons.work_outline
                            : Icons.luggage,
                        color: isSelected ? Colors.blue : Colors.grey.shade600,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              baggage.name,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.blue.shade900
                                    : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              baggage.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tối đa ${baggage.maxWeight} kg',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            baggage.price == 0
                                ? 'Miễn phí'
                                : 'đ ${baggage.formattedPrice}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: baggage.price == 0
                                  ? Colors.green
                                  : Colors.orange.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: isSelected ? Colors.blue : Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
