import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateScreen extends StatefulWidget {
  const DateScreen({super.key});
  @override
  State<DateScreen> createState() => _DateScreenState();
}

class _DateScreenState extends State<DateScreen> {
  DateTime _from = DateTime(2026, 1, 1);
  DateTime _to = DateTime(2026, 12, 7);
  DateTime _base = DateTime(2026, 12, 7);
  int _years = 0, _months = 0, _days = 0;
  bool _add = true;
  final _fmt = DateFormat('dd MMM yyyy', 'id');

  Future<void> _pick(Function(DateTime) set) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => set(d));
  }

  DateTime _calcAdd() {
    var y = _base.year + (_add ? _years : -_years);
    var m = _base.month + (_add ? _months : -_months);
    while (m > 12) { m -= 12; y++; }
    while (m < 1) { m += 12; y--; }
    var day = _base.day;
    final lastDay = DateTime(y, m + 1, 0).day;
    if (day > lastDay) day = lastDay;
    return DateTime(y, m, day).add(Duration(days: _add ? _days : -_days));
  }

  @override
  Widget build(BuildContext context) {
    final diff = _to.difference(_from).inDays;
    final result = _calcAdd();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selisih dua tanggal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ListTile(title: const Text('Dari'), subtitle: Text(_fmt.format(_from)), trailing: const Icon(Icons.calendar_today), onTap: () => _pick((d) => _from = d)),
          ListTile(title: const Text('Sampai'), subtitle: Text(_fmt.format(_to)), trailing: const Icon(Icons.calendar_today), onTap: () => _pick((d) => _to = d)),
          Card(
            child: ListTile(
              title: const Text('Selisih'),
              subtitle: Text('$diff hari'),
              trailing: Text('${(diff / 7).toStringAsFixed(1)} minggu', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Tambah / kurangi tanggal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ListTile(title: const Text('Tanggal awal'), subtitle: Text(_fmt.format(_base)), trailing: const Icon(Icons.calendar_today), onTap: () => _pick((d) => _base = d)),
          Row(
            children: [
              ChoiceChip(label: const Text('Tambah'), selected: _add, onSelected: (_) => setState(() => _add = true)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Kurangi'), selected: !_add, onSelected: (_) => setState(() => _add = false)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TextFormField(initialValue: '0', keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tahun'), onChanged: (v) => setState(() => _years = int.tryParse(v) ?? 0))),
              const SizedBox(width: 8),
              Expanded(child: TextFormField(initialValue: '0', keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bulan'), onChanged: (v) => setState(() => _months = int.tryParse(v) ?? 0))),
              const SizedBox(width: 8),
              Expanded(child: TextFormField(initialValue: '0', keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hari'), onChanged: (v) => setState(() => _days = int.tryParse(v) ?? 0))),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(title: const Text('Hasil'), subtitle: Text(_fmt.format(result), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          ),
        ],
      ),
    );
  }
}
