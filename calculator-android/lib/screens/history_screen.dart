import 'package:flutter/material.dart';
import '../logic/history_store.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<String> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await HistoryStore.load();
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada riwayat.\nHitung sesuatu di Standard atau Scientific, lalu kembali ke sini.', textAlign: TextAlign.center),
        ),
      );
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () async { await HistoryStore.clear(); _load(); },
            icon: const Icon(Icons.delete),
            label: const Text('Hapus semua'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(_items[i], style: const TextStyle(fontSize: 16)),
              leading: const Icon(Icons.history),
            ),
          ),
        ),
      ],
    );
  }
}
