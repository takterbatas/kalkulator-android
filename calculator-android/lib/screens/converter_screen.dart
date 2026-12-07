import 'package:flutter/material.dart';
import '../logic/converters.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});
  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  ConverterCategory _cat = converterCategories[0];
  String _from = 'Meter';
  String _to = 'Kilometer';
  String _input = '1';

  double get _value {
    final v = double.tryParse(_input) ?? 0;
    return convertValue(_cat, v, _from, _to);
  }

  String _fmt(double v) {
    if (v == v.truncateToDouble() && v.abs() < 1e12) return v.truncate().toString();
    final s = v.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Konverter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<ConverterCategory>(
            value: _cat,
            decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
            items: converterCategories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
            onChanged: (c) {
              if (c == null) return;
              setState(() {
                _cat = c;
                _from = c.units.first;
                _to = c.units.length > 1 ? c.units[1] : c.units.first;
              });
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: _input,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Nilai ($_from)', border: const OutlineInputBorder()),
            onChanged: (v) => setState(() => _input = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _from,
                  decoration: const InputDecoration(labelText: 'Dari', border: OutlineInputBorder()),
                  items: _cat.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                  onChanged: (v) => setState(() => _from = v ?? _from),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: () => setState(() { final t = _from; _from = _to; _to = t; }),
              ),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _to,
                  decoration: const InputDecoration(labelText: 'Ke', border: OutlineInputBorder()),
                  items: _cat.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                  onChanged: (v) => setState(() => _to = v ?? _to),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$_input $_from =', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('${_fmt(_value)} $_to', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Contoh: 1 Kilometer = 1000 Meter, 100 Celsius = 212 Fahrenheit.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
