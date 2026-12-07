import 'package:flutter/material.dart';
import '../logic/converters.dart';
import '../widgets/calculator_button.dart';

class ProgrammerScreen extends StatefulWidget {
  const ProgrammerScreen({super.key});
  @override
  State<ProgrammerScreen> createState() => _ProgrammerScreenState();
}

class _ProgrammerScreenState extends State<ProgrammerScreen> {
  final ProgrammerValue _p = ProgrammerValue();
  String _input = '0';

  void _digit(String d) {
    setState(() {
      if (_input == '0') _input = d;
      else if (_input.length < 18) _input += d;
      _p.setFrom(_input, _p.base);
    });
  }

  void _setBase(String b) {
    setState(() {
      // konversi tampilan input ke basis baru
      final v = _p.masked;
      _p.base = b;
      _input = b == 'HEX' ? v.toRadixString(16).toUpperCase() : b == 'OCT' ? v.toRadixString(8) : b == 'BIN' ? v.toRadixString(2) : v.toString();
    });
  }

  void _op(String op) {
    setState(() {
      switch (op) {
        case 'AND':
          _p.value = _p.masked & 0xFF;
          break;
        case 'OR':
          _p.value = _p.masked | 0xFF;
          break;
        case 'XOR':
          _p.value = _p.masked ^ 0xFF;
          break;
        case 'NOT':
          _p.value = ~_p.masked;
          break;
        case '<<':
          _p.value = _p.masked << 1;
          break;
        case '>>':
          _p.value = _p.masked >> 1;
          break;
      }
      _input = _p.base == 'HEX' ? _p.hex : _p.base == 'OCT' ? _p.oct : _p.base == 'BIN' ? _p.bin : _p.dec;
    });
  }

  bool _enabled(String d) {
    if (_p.base == 'BIN') return d == '0' || d == '1';
    if (_p.base == 'OCT') return RegExp(r'[0-7]').hasMatch(d);
    if (_p.base == 'DEC') return RegExp(r'[0-9]').hasMatch(d);
    return RegExp(r'[0-9A-F]').hasMatch(d);
  }

  @override
  Widget build(BuildContext context) {
    final digits = ['A', 'B', 'C', 'D', 'E', 'F'];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _baseRow('HEX', _p.hex),
              _baseRow('DEC', _p.dec),
              _baseRow('OCT', _p.oct),
              _baseRow('BIN', _p.bin),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: ['HEX', 'DEC', 'OCT', 'BIN'].map((b) {
              final active = _p.base == b;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(label: Text(b), selected: active, onSelected: (_) => _setBase(b)),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: ['QWORD', 'DWORD', 'WORD', 'BYTE'].map((w) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(w),
                  selected: _p.bitWidth == w,
                  onSelected: (_) => setState(() => _p.bitWidth = w),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                CalcRow(children: [
                  for (final d in digits)
                    CalcButton(label: d, onTap: _enabled(d) ? () => _digit(d) : () {}, fontSize: 18),
                ]),
                CalcRow(children: [
                  CalcButton(label: '7', onTap: () => _digit('7')),
                  CalcButton(label: '8', onTap: () => _digit('8')),
                  CalcButton(label: '9', onTap: () => _digit('9')),
                  CalcButton(label: 'AND', onTap: () => _op('AND'), fontSize: 16),
                  CalcButton(label: 'OR', onTap: () => _op('OR'), fontSize: 16),
                ]),
                CalcRow(children: [
                  CalcButton(label: '4', onTap: () => _digit('4')),
                  CalcButton(label: '5', onTap: () => _digit('5')),
                  CalcButton(label: '6', onTap: () => _digit('6')),
                  CalcButton(label: 'XOR', onTap: () => _op('XOR'), fontSize: 16),
                  CalcButton(label: 'NOT', onTap: () => _op('NOT'), fontSize: 16),
                ]),
                CalcRow(children: [
                  CalcButton(label: '1', onTap: () => _digit('1')),
                  CalcButton(label: '2', onTap: () => _digit('2')),
                  CalcButton(label: '3', onTap: () => _digit('3')),
                  CalcButton(label: '<<', onTap: () => _op('<<'), fontSize: 16),
                  CalcButton(label: '>>', onTap: () => _op('>>'), fontSize: 16),
                ]),
                CalcRow(children: [
                  CalcButton(label: 'C', onTap: () => setState(() { _p.value = 0; _input = '0'; })),
                  CalcButton(label: '0', onTap: () => _digit('0')),
                  CalcButton(label: '⌫', onTap: () => setState(() {
                    if (_input.length > 1) _input = _input.substring(0, _input.length - 1);
                    else _input = '0';
                    _p.setFrom(_input, _p.base);
                  })),
                  CalcButton(label: '255', onTap: () => setState(() { _p.value = 255; _input = '255'; _p.base = 'DEC'; })),
                  CalcButton(label: 'FF', onTap: () => setState(() { _p.value = 255; _input = 'FF'; _p.base = 'HEX'; })),
                ]),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Contoh: 255 DEC = FF HEX = 377 OCT = 11111111 BIN.', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _baseRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 44, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 18), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
