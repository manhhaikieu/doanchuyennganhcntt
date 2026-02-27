import 'package:flutter/material.dart';
import '../../models/flight.dart';

class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key});

  String _getAirlineIcon(String? airline) {
    final airlineName = airline?.toLowerCase() ?? '';
    if (airlineName.contains('vietnam')) return '🇻🇳';
    if (airlineName.contains('vietjet')) return '✈️';
    if (airlineName.contains('bamboo')) return '🎋';
    return '✈️';
  }

  Widget _buildTicketCard({
    required BuildContext context,
    required String passengerName,
    required String seat,
    required Flight? flight,
    required String className,
    required String departureDate,
    required int ticketNumber,
    required int totalTickets,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with ticket number badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1976D2),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vé máy bay',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Vé $ticketNumber/$totalTickets',
                    style: const TextStyle(
                      color: Color(0xFF1976D2),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Passenger info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.grey.shade50),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.person, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passengerName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        flight?.airline ?? 'Vietnam Airlines',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      _getAirlineIcon(flight?.airline),
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Flight details
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            flight?.from ?? 'Hà Nội',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ngày\n${departureDate.isNotEmpty ? departureDate : 'Th5 04, 2024'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.flight, color: Colors.blue, size: 32),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            flight?.to ?? 'Đà Nẵng',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Thời gian\n${flight?.departureTime ?? '07:00'} - ${flight?.arrivalTime ?? '09:00'}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _InfoBox(label: 'Hạng', value: flight?.airline ?? 'VN'),
                    const SizedBox(width: 12),
                    _InfoBox(label: 'Ghế', value: seat),
                    const SizedBox(width: 12),
                    _InfoBox(
                      label: 'Số hiệu',
                      value: flight?.flightNumber ?? 'R7957',
                    ),
                    const SizedBox(width: 12),
                    _InfoBox(label: 'Vé', value: className),
                  ],
                ),
                const SizedBox(height: 24),
                // Barcode
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 50,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: CustomPaint(painter: _BarcodePainter()),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'E7899L2KNA${ticketNumber.toString().padLeft(6, '0')}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final flight = args?['flight'] as Flight?;
    final passengers = args?['passengers'] as List? ?? [];
    final seats = args?['seats'] as List<String>? ?? [];
    final className = args?['class'] as String? ?? 'Economy';
    final departureDate = args?['departureDate'] as String? ?? '';
    final selectedBaggage =
        args?['selectedBaggage'] as Map<int, String?>? ?? {};

    return Scaffold(
      backgroundColor: const Color(0xFF1976D2),
      appBar: AppBar(
        title: Text('Vé máy bay (${passengers.length})'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: passengers.isEmpty
          ? const Center(
              child: Text(
                'Không có thông tin vé',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: passengers.length,
              itemBuilder: (context, index) {
                final passenger = passengers[index];
                final passengerName = passenger['name'] ?? 'HÀNH KHÁCH';
                final seat = index < seats.length
                    ? seats[index]
                    : '${index + 1}A';

                return _buildTicketCard(
                  context: context,
                  passengerName: passengerName,
                  seat: seat,
                  flight: flight,
                  className: className,
                  departureDate: departureDate,
                  ticketNumber: index + 1,
                  totalTickets: passengers.length,
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Show passenger count and baggage info
            if (passengers.isNotEmpty || selectedBaggage.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.people, color: Colors.white, size: 20),
                        const SizedBox(height: 4),
                        Text(
                          '${passengers.length} hành khách',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    if (selectedBaggage.isNotEmpty)
                      Column(
                        children: [
                          const Icon(
                            Icons.luggage,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${selectedBaggage.length} hành lý',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ElevatedButton(
              onPressed: () {
                // Simulate download and navigate back to home screen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('Đã tải ${passengers.length} vé thành công!'),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
                // Navigate back to home screen (first screen)
                Future.delayed(const Duration(milliseconds: 800), () {
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1976D2),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.download),
                  const SizedBox(width: 8),
                  Text(
                    'Tải ${passengers.length} vé',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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

class _InfoBox extends StatelessWidget {
  final String label;
  final String value;

  const _InfoBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    // Generate simple barcode pattern
    final barWidth = size.width / 40;
    for (int i = 0; i < 40; i++) {
      if (i % 3 == 0 || i % 5 == 0) {
        canvas.drawRect(
          Rect.fromLTWH(i * barWidth, 0, barWidth * 0.8, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
