import 'package:flutter/material.dart';
import '../../services/flight_search_history_service.dart';

class FlightSearchScreen extends StatefulWidget {
  const FlightSearchScreen({super.key});

  @override
  State<FlightSearchScreen> createState() => _FlightSearchScreenState();
}

class _FlightSearchScreenState extends State<FlightSearchScreen> {
  bool _isOneWay = true;
  final TextEditingController _fromCtrl = TextEditingController(text: 'Hà Nội');
  final TextEditingController _toCtrl = TextEditingController(text: 'Đà Nẵng');
  final TextEditingController _departureDateCtrl = TextEditingController();
  final TextEditingController _returnDateCtrl = TextEditingController();
  int _passengers = 1;
  final _historyService = FlightSearchHistoryService();
  List<FlightSearchHistory> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    // Set default departure date to today
    final now = DateTime.now();
    _departureDateCtrl.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  Future<void> _loadHistory() async {
    final h = await _historyService.load();
    if (!mounted) return;
    setState(() => _history = h);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Vé máy bay'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _ToggleButton(
                  label: 'Một chiều',
                  isSelected: _isOneWay,
                  onTap: () => setState(() => _isOneWay = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ToggleButton(
                  label: 'Khứ hồi',
                  isSelected: !_isOneWay,
                  onTap: () => setState(() => _isOneWay = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _InputField(
            label: 'Điểm đi',
            controller: _fromCtrl,
            icon: Icons.flight_takeoff,
          ),
          const SizedBox(height: 16),
          _InputField(
            label: 'Điểm đến',
            controller: _toCtrl,
            icon: Icons.flight_land,
          ),
          const SizedBox(height: 16),
          _InputField(
            label: 'Ngày đi',
            controller: _departureDateCtrl,
            icon: Icons.calendar_today,
            readOnly: true,
            onTap: () async {
              final selectedDate =
                  await Navigator.pushNamed(context, '/date-selection')
                      as DateTime?;

              if (selectedDate != null && mounted) {
                // Format date as "dd/MM/yyyy"
                final formattedDate =
                    '${selectedDate.day.toString().padLeft(2, '0')}/'
                    '${selectedDate.month.toString().padLeft(2, '0')}/'
                    '${selectedDate.year}';
                setState(() => _departureDateCtrl.text = formattedDate);
              }
            },
          ),
          if (!_isOneWay) ...[
            const SizedBox(height: 16),
            _InputField(
              label: 'Ngày về',
              controller: _returnDateCtrl,
              icon: Icons.calendar_today,
              readOnly: true,
              onTap: () async {
                final selectedDate =
                    await Navigator.pushNamed(context, '/date-selection')
                        as DateTime?;

                if (selectedDate != null && mounted) {
                  // Format date as "dd/MM/yyyy"
                  final formattedDate =
                      '${selectedDate.day.toString().padLeft(2, '0')}/'
                      '${selectedDate.month.toString().padLeft(2, '0')}/'
                      '${selectedDate.year}';
                  setState(() => _returnDateCtrl.text = formattedDate);
                }
              },
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              // Save to history
              if (_departureDateCtrl.text.isNotEmpty) {
                await _historyService.add(
                  FlightSearchHistory(
                    from: _fromCtrl.text,
                    to: _toCtrl.text,
                    date: _departureDateCtrl.text,
                    passengers: _passengers,
                    timestamp: DateTime.now(),
                  ),
                );
                _loadHistory();
              }

              Navigator.pushNamed(
                context,
                '/flight-list',
                arguments: {
                  'from': _fromCtrl.text,
                  'to': _toCtrl.text,
                  'departureDate': _departureDateCtrl.text,
                  'returnDate': _isOneWay ? null : _returnDateCtrl.text,
                  'isOneWay': _isOneWay,
                  'passengers': _passengers,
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
              'Tìm chuyến bay',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tìm kiếm gần đây',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              if (_history.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    await _historyService.clear();
                    _loadHistory();
                  },
                  child: const Text('Xóa tất cả'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_history.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Chưa có lịch sử tìm kiếm',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ..._history.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RecentSearch(
                  from: h.from,
                  to: h.to,
                  date: h.date,
                  passengers: h.passengers,
                  onTap: () {
                    setState(() {
                      _fromCtrl.text = h.from;
                      _toCtrl.text = h.to;
                      _departureDateCtrl.text = h.date;
                    });
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1976D2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF1976D2) : Colors.grey.shade300,
          ),
        ),
        alignment: Alignment.center,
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

class _InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool readOnly;
  final VoidCallback? onTap;

  const _InputField({
    required this.label,
    required this.controller,
    required this.icon,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            prefixIcon: Icon(icon),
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

class _RecentSearch extends StatelessWidget {
  final String from;
  final String to;
  final String date;
  final int passengers;
  final VoidCallback? onTap;

  const _RecentSearch({
    required this.from,
    required this.to,
    required this.date,
    required this.passengers,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        from,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.flight, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        to,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              '$passengers người',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
