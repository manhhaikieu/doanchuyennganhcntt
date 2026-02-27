import 'package:flutter/material.dart';
import '../../models/flight.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  String _selectedClass = 'economy';
  final Map<String, bool> _selectedSeats = {};
  int _adultsCount = 1;
  int _childrenCount = 0;
  int _infantsCount = 0;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final flight = args?['flight'] as Flight?;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(flight?.airline ?? 'Vietnam Airlines'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _ClassTab(
                  label: 'Phổ thông',
                  isSelected: _selectedClass == 'economy',
                  onTap: () => setState(() => _selectedClass = 'economy'),
                ),
                const SizedBox(width: 8),
                _ClassTab(
                  label: 'Phổ thông cao cấp',
                  isSelected: _selectedClass == 'premium',
                  onTap: () => setState(() => _selectedClass = 'premium'),
                ),
                const SizedBox(width: 8),
                _ClassTab(
                  label: 'Thương gia',
                  isSelected: _selectedClass == 'business',
                  onTap: () => setState(() => _selectedClass = 'business'),
                ),
                const SizedBox(width: 8),
                _ClassTab(
                  label: 'Hạng nhất',
                  isSelected: _selectedClass == 'first',
                  onTap: () => setState(() => _selectedClass = 'first'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Số lượng',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                _PassengerCounter(
                  label: 'Người lớn (> 11 tuổi)',
                  count: _adultsCount,
                  onChanged: (value) => setState(() => _adultsCount = value),
                ),
                _PassengerCounter(
                  label: 'Trẻ em (2 - 11 tuổi)',
                  count: _childrenCount,
                  onChanged: (value) => setState(() => _childrenCount = value),
                ),
                _PassengerCounter(
                  label: 'Trẻ sơ sinh (< 2 tuổi)',
                  count: _infantsCount,
                  onChanged: (value) => setState(() => _infantsCount = value),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Ghế ngồi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                _SeatGrid(
                  selectedSeats: _selectedSeats,
                  onSeatTap: (seat) {
                    setState(() {
                      _selectedSeats[seat] = !(_selectedSeats[seat] ?? false);
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(
            context,
            '/baggage-selection',
            arguments: {
              'flight': flight,
              'from': args?['from'],
              'to': args?['to'],
              'departureDate': args?['departureDate'],
              'returnDate': args?['returnDate'],
              'isOneWay': args?['isOneWay'],
              'seats': _selectedSeats.keys
                  .where((k) => _selectedSeats[k]!)
                  .toList(),
              'class': _selectedClass,
              'adults': _adultsCount,
              'children': _childrenCount,
              'infants': _infantsCount,
            },
          ),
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

class _ClassTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ClassTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1976D2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF1976D2) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _PassengerCounter extends StatelessWidget {
  final String label;
  final int count;
  final ValueChanged<int>? onChanged;

  const _PassengerCounter({
    required this.label,
    required this.count,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton(
            onPressed: count > 0 ? () => onChanged?.call(count - 1) : null,
            icon: const Icon(Icons.remove),
            style: IconButton.styleFrom(backgroundColor: Colors.grey.shade200),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '$count',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            onPressed: () => onChanged?.call(count + 1),
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(backgroundColor: Colors.grey.shade200),
          ),
        ],
      ),
    );
  }
}

class _SeatGrid extends StatelessWidget {
  final Map<String, bool> selectedSeats;
  final Function(String) onSeatTap;

  const _SeatGrid({required this.selectedSeats, required this.onSeatTap});

  @override
  Widget build(BuildContext context) {
    final rows = ['1', '2', '3', '4', '5', '6'];
    final cols = ['A', 'B', 'C', 'D'];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: cols.map((col) {
              final seat = '$row$col';
              final isSelected = selectedSeats[seat] ?? false;
              final isOccupied = seat == '2B' || seat == '3C';

              return GestureDetector(
                onTap: isOccupied ? null : () => onSeatTap(seat),
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isOccupied
                        ? Colors.grey.shade300
                        : isSelected
                        ? const Color(0xFF1976D2)
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF1976D2)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    seat,
                    style: TextStyle(
                      color: isOccupied
                          ? Colors.black38
                          : isSelected
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
