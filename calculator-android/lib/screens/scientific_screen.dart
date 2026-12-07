import 'package:flutter/material.dart';
import '../logic/calculator_engine.dart';
import '../logic/history_store.dart';
import '../widgets/calculator_button.dart';

class ScientificScreen extends StatefulWidget {
  const ScientificScreen({super.key});
  @override
  State<ScientificScreen> createState() => _ScientificScreenState();
}

class _ScientificScreenState extends State<ScientificScreen> {
  String _expr = '';
  String _display = '0';
  AngleMode _angle = AngleMode.deg;
  bool _inv = false;
  bool _fresh = true;

  void _tap(String t) {
    setState(() {
      if (_fresh && RegExp(r'[0-9.]').hasMatch(t)) {
        _expr = t;
        _fresh = false;
      } else if (_fresh && t == '(') {
        _expr = t;
        _fresh = false;
      } else {
        _expr += t;
      }
      _display = _expr;
    });
  }

  void _func(String fn) {
    setState(() {
      if (_fresh) _expr = '';
      _expr += '$fn(';
      _fresh = false;
      _display = _expr;
    });
  }

  Future<void> _equals() async {
    try {
      final v = CalculatorEngine.evaluate(_expr, angle: _angle);
      final result = CalculatorEngine.format(v);
      await HistoryStore.add('$_expr = $result');
      setState(() {
        _display = result;
        _expr = '$_expr =';
        _fresh = true;
      });
    } catch (_) {
      setState(() => _display = 'Tidak valid');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final angleLabel = _angle == AngleMode.deg ? 'DEG' : _angle == AngleMode.rad ? 'RAD' : 'GRAD';
    return Column(
      children: [
        DisplayPanel(expression: _expr, display: _display),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _angle = _angle == AngleMode.deg
                      ? AngleMode.rad
                      : _angle == AngleMode.rad
                          ? AngleMode.grad
                          : AngleMode.deg;
                }),
                child: Text(angleLabel),
              ),
              TextButton(
                onPressed: () => setState(() => _inv = !_inv),
                child: Text(_inv ? 'INV aktif' : 'INV'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() { _expr = ''; _display = '0'; _fresh = true; }),
                child: const Text('C'),
              ),
              TextButton(
                onPressed: () => setState(() {
                  if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
                  _display = _expr.isEmpty ? '0' : _expr;
                }),
                child: const Text('⌫'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CalcRow(children: [
                    CalcButton(label: _inv ? 'sin⁻¹' : 'sin', onTap: () => _func(_inv ? 'asin' : 'sin'), fontSize: 18),
                    CalcButton(label: _inv ? 'cos⁻¹' : 'cos', onTap: () => _func(_inv ? 'acos' : 'cos'), fontSize: 18),
                    CalcButton(label: _inv ? 'tan⁻¹' : 'tan', onTap: () => _func(_inv ? 'atan' : 'tan'), fontSize: 18),
                    CalcButton(label: 'π', onTap: () => _tap('pi')),
                    CalcButton(label: 'e', onTap: () => _tap('e')),
                  ]),
                  CalcRow(children: [
                    CalcButton(label: 'log', onTap: () => _func('log'), fontSize: 18),
                    CalcButton(label: 'ln', onTap: () => _func('ln'), fontSize: 18),
                    CalcButton(label: '√', onTap: () => _func('sqrt'), fontSize: 18),
                    CalcButton(label: 'x²', onTap: () => _tap('^2'), fontSize: 18),
                    CalcButton(label: 'xʸ', onTap: () => _tap('^'), fontSize: 18),
                  ]),
                  CalcRow(children: [
                    CalcButton(label: '(', onTap: () => _tap('(')),
                    CalcButton(label: ')', onTap: () => _tap(')')),
                    CalcButton(label: '!', onTap: () => _tap('!')),
                    CalcButton(label: '%', onTap: () => _tap('%')),
                    CalcButton(label: '÷', onTap: () => _tap('/'), background: accent.withOpacity(0.15)),
                  ]),
                  CalcRow(children: [
                    CalcButton(label: '7', onTap: () => _tap('7'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '8', onTap: () => _tap('8'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '9', onTap: () => _tap('9'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '×', onTap: () => _tap('*'), background: accent.withOpacity(0.15)),
                    CalcButton(label: '−', onTap: () => _tap('-'), background: accent.withOpacity(0.15)),
                  ]),
                  CalcRow(children: [
                    CalcButton(label: '4', onTap: () => _tap('4'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '5', onTap: () => _tap('5'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '6', onTap: () => _tap('6'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '+', onTap: () => _tap('+'), background: accent.withOpacity(0.15)),
                    CalcButton(label: '=', onTap: _equals, background: accent, foreground: Colors.white),
                  ]),
                  CalcRow(children: [
                    CalcButton(label: '1', onTap: () => _tap('1'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '2', onTap: () => _tap('2'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '3', onTap: () => _tap('3'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '0', onTap: () => _tap('0'), background: Theme.of(context).colorScheme.surface),
                    CalcButton(label: '.', onTap: () => _tap('.')),
                  ]),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Contoh: 2+3*4 = 14 (urutan operasi), sin(30) = 0.5 dalam DEG.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
