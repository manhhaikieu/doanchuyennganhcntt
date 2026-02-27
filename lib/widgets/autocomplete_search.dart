import 'dart:async';
import 'package:flutter/material.dart';
import '../services/location_service.dart';

class AutocompleteSearch extends StatefulWidget {
  final void Function(Map<String, dynamic>) onSelected;
  const AutocompleteSearch({super.key, required this.onSelected});

  @override
  State<AutocompleteSearch> createState() => _AutocompleteSearchState();
}

class _AutocompleteSearchState extends State<AutocompleteSearch> {
  final _ctrl = TextEditingController();
  final _loc = LocationService();
  Timer? _debounce;
  List<Map<String, dynamic>> _items = [];

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (v.trim().isEmpty) return setState(() => _items = []);
      try {
        final res = await _loc.autocomplete(v, limit: 6);
        if (mounted) setState(() => _items = res);
      } catch (e) {
        // ignore errors silently for autocomplete
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _ctrl,
          onChanged: _onChanged,
          decoration: const InputDecoration(hintText: 'Search places'),
        ),
        if (_items.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final item = _items[i];
                final name = item['display_name'] ?? item['name'] ?? '';
                return ListTile(
                  title: Text(name),
                  onTap: () => widget.onSelected(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
