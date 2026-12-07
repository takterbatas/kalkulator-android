import 'package:flutter/material.dart';
import '../logic/calculator_engine.dart';
import '../logic/history_store.dart';
import '../widgets/calculator_button.dart';

class StandardScreen extends StatefulWidget {
  const StandardScreen({super.key});
  @override
  State<StandardScreen> createState() => _StandardScreenState();
}

class _StandardScreenState extends State<StandardScreen> {
  final StandardState _s = StandardState();
  double _memory = 0;

  void _set(void Function() fn) => setState(fn);

  Future<void> _equals() async {
    final before = '${_s.expression} ${_s.display}';
    final oldPending = _s.pendingOp;
    final oldAcc = _s.accumulator;
    _set(() => _s.equals());
    if (oldPending != null && oldAcc != null) {
      await HistoryStore.add('$before = ${_s.display}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        DisplayPanel(expression: _s.expression, display: _s.display),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(onPressed: () => _set(() => _memory = 0), child: const Text('MC')),
              TextButton(onPressed: () => _set(() { _s.display = CalculatorEngine.format(_memory); _s.fresh = true; }), child: const Text('MR')),
              TextButton(onPressed: () => _set(() => _memory = double.tryParse(_s.display) ?? 0), child: const Text('MS')),
              TextButton(onPressed: () => _set(() => _memory += double.tryParse(_s.display) ?? 0), child: const Text('M+')),
              TextButton(onPressed: () => _set(() => _memory -= double.tryParse(_s.display) ?? 0), child: const Text('M-')),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                CalcRow(children: [
                  CalcButton(label: '%', onTap: () => _set(() => _s.percent())),
                  CalcButton(label: 'CE', onTap: () => _set(() => _s.clearEntry())),
                  CalcButton(label: 'C', onTap: () => _set(() => _s.clearAll())),
                  CalcButton(label: '⌫', onTap: () => _set(() => _s.backspace())),
                ]),
                CalcRow(children: [
                  CalcButton(label: '1/x', onTap: () => _set(() => _s.applyFunction('inverse')), fontSize: 18),
                  CalcButton(label: 'x²', onTap: () => _set(() => _s.applyFunction('square')), fontSize: 18),
                  CalcButton(label: '√x', onTap: () => _set(() => _s.applyFunction('sqrt')), fontSize: 18),
                  CalcButton(label: '÷', onTap: () => _set(() => _s.inputOperator('÷')), background: accent.withOpacity(0.15)),
                ]),
                CalcRow(children: [
                  CalcButton(label: '7', onTap: () => _set(() => _s.inputDigit('7')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '8', onTap: () => _set(() => _s.inputDigit('8')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '9', onTap: () => _set(() => _s.inputDigit('9')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '×', onTap: () => _set(() => _s.inputOperator('×')), background: accent.withOpacity(0.15)),
                ]),
                CalcRow(children: [
                  CalcButton(label: '4', onTap: () => _set(() => _s.inputDigit('4')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '5', onTap: () => _set(() => _s.inputDigit('5')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '6', onTap: () => _set(() => _s.inputDigit('6')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '−', onTap: () => _set(() => _s.inputOperator('−')), background: accent.withOpacity(0.15)),
                ]),
                CalcRow(children: [
                  CalcButton(label: '1', onTap: () => _set(() => _s.inputDigit('1')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '2', onTap: () => _set(() => _s.inputDigit('2')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '3', onTap: () => _set(() => _s.inputDigit('3')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '+', onTap: () => _set(() => _s.inputOperator('+')), background: accent.withOpacity(0.15)),
                ]),
                CalcRow(children: [
                  CalcButton(label: '+/-', onTap: () => _set(() => _s.negate()), fontSize: 18),
                  CalcButton(label: '0', onTap: () => _set(() => _s.inputDigit('0')), background: Theme.of(context).colorScheme.surface),
                  CalcButton(label: '.', onTap: () => _set(() => _s.inputDigit('.'))),
                  CalcButton(label: '=', onTap: _equals, background: accent, foreground: Colors.white),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
