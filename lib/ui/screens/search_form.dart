import 'package:flutter/material.dart';

class SearchFormScreen extends StatefulWidget {
  const SearchFormScreen({super.key});

  @override
  State<SearchFormScreen> createState() => _SearchFormScreenState();
}

class _SearchFormScreenState extends State<SearchFormScreen> {
  final _locationCtrl = TextEditingController();
  DateTimeRange? _range;
  int _rooms = 1;
  int _adults = 1;
  int _children = 0;

  @override
  void dispose() {
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _range = picked);
  }

  void _search() {
    if (_locationCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập địa điểm')));
      return;
    }
    Navigator.pushNamed(
      context,
      '/search_results',
      arguments: {
        'location': _locationCtrl.text.trim(),
        'range': _range,
        'rooms': _rooms,
        'adults': _adults,
        'children': _children,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm phòng')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _locationCtrl,
              decoration: const InputDecoration(labelText: 'Địa điểm'),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text(
                _range == null
                    ? 'Chọn ngày'
                    : '${_range!.start.toLocal().toString().split(' ')[0]} - ${_range!.end.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDateRange,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Phòng: $_rooms'),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _rooms = (_rooms > 1 ? _rooms - 1 : 1),
                      ),
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _rooms++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Người lớn: $_adults'),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _adults = (_adults > 1 ? _adults - 1 : 1),
                      ),
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _adults++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trẻ em: $_children'),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _children = (_children > 0 ? _children - 1 : 0),
                      ),
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _children++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(onPressed: _search, child: const Text('Tìm phòng')),
          ],
        ),
      ),
    );
  }
}
