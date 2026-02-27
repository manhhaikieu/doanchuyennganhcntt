import 'package:flutter/material.dart';
import '../../models/flight.dart';
import '../../services/service_locator.dart';
import '../../services/api_result.dart';

class FlightListScreen extends StatelessWidget {
  const FlightListScreen({super.key});

  Future<ApiResult<List<Flight>>> _loadFlights(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final from = args?['from'] ?? 'Hà Nội';
    final to = args?['to'] ?? 'Đà Nẵng';
    final departureDateStr = args?['departureDate'] as String?;

    // Convert date from dd/MM/yyyy to yyyy-MM-dd for Firestore
    String? firestoreDate;
    if (departureDateStr != null && departureDateStr.isNotEmpty) {
      try {
        final parts = departureDateStr.split('/');
        if (parts.length == 3) {
          final day = parts[0].padLeft(2, '0');
          final month = parts[1].padLeft(2, '0');
          final year = parts[2];
          firestoreDate = '$year-$month-$day';
        }
      } catch (e) {
        debugPrint('Error parsing date: $e');
      }
    }

    return Services.flights.search(from: from, to: to, date: firestoreDate);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final from = args?['from'] ?? 'Hà Nội';
    final to = args?['to'] ?? 'Đà Nẵng';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('$from - $to'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: FutureBuilder<ApiResult<List<Flight>>>(
        future: _loadFlights(context),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final result = snap.data;
          if (result == null || !result.isOk) {
            return Center(
              child: Text('Lỗi tải dữ liệu: ${result?.error ?? "Unknown"}'),
            );
          }
          final flights = result.data ?? [];
          if (flights.isEmpty) {
            return const Center(child: Text('Không tìm thấy chuyến bay'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: flights.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _FlightCard(
              flight: flights[i],
              onTap: () => Navigator.pushNamed(
                context,
                '/seat-selection',
                arguments: {
                  'flight': flights[i],
                  'from': args?['from'],
                  'to': args?['to'],
                  'departureDate': args?['departureDate'],
                  'returnDate': args?['returnDate'],
                  'isOneWay': args?['isOneWay'],
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FlightCard extends StatelessWidget {
  final Flight flight;
  final VoidCallback onTap;

  const _FlightCard({required this.flight, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  flight.logo,
                  width: 40,
                  height: 40,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1976D2).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.flight,
                        color: Color(0xFF1976D2),
                        size: 24,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flight.airline,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        flight.flightNumber,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'đ ${flight.formattedPrice}',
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
                        flight.departureTime,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        flight.from,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(Icons.flight, color: Colors.blue, size: 20),
                    Text(
                      flight.duration,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        flight.arrivalTime,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        flight.to,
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
          ],
        ),
      ),
    );
  }
}
