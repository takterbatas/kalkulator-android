import 'dart:math' as math;

/// Mesin hitung murni — tanpa dependensi Flutter, jadi bisa diuji logikanya.
/// Mendukung: + - * / % ^, kurung, fungsi sin cos tan asin acos atan log ln
/// sqrt, !, konstanta pi dan e. Mode sudut: DEG / RAD / GRAD.
enum AngleMode { deg, rad, grad }

class CalculatorEngine {
  static double evaluate(String expr, {AngleMode angle = AngleMode.deg}) {
    final tokens = _tokenize(expr);
    final rpn = _toRpn(tokens);
    return _evalRpn(rpn, angle);
  }

  static String format(double v) {
    if (v.isNaN) return 'Tidak valid';
    if (v.isInfinite) return 'Tidak bisa dibagi nol';
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.truncate().toString();
    }
    String s = v.toStringAsFixed(10);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    if (s.length > 15) {
      s = v.toStringAsExponential(8);
    }
    return s;
  }

  // ---------- tokenizer ----------
  static List<String> _tokenize(String expr) {
    final out = <String>[];
    var i = 0;
    final s = expr.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
    while (i < s.length) {
      final c = s[i];
      if (c == ' ' || c == ',') {
        i++;
        continue;
      }
      if (RegExp(r'[0-9.]').hasMatch(c)) {
        var j = i;
        while (j < s.length && RegExp(r'[0-9.]').hasMatch(s[j])) {
          j++;
        }
        out.add(s.substring(i, j));
        i = j;
        continue;
      }
      if (RegExp(r'[a-zA-Z]').hasMatch(c)) {
        var j = i;
        while (j < s.length && RegExp(r'[a-zA-Z]').hasMatch(s[j])) {
          j++;
        }
        out.add(s.substring(i, j).toLowerCase());
        i = j;
        continue;
      }
      if (c == '-' &&
          (out.isEmpty || out.last == '(' || _isOperator(out.last))) {
        // minus unary: tempel ke angka berikutnya
        var j = i + 1;
        while (j < s.length && RegExp(r'[0-9.]').hasMatch(s[j])) {
          j++;
        }
        if (j > i + 1) {
          out.add(s.substring(i, j));
          i = j;
          continue;
        }
        out.add('0');
        out.add('-');
        i++;
        continue;
      }
      out.add(c);
      i++;
    }
    return out;
  }

  static bool _isOperator(String t) =>
      ['+', '-', '*', '/', '%', '^'].contains(t);

  static int _prec(String t) {
    if (t == '+' || t == '-') return 1;
    if (t == '*' || t == '/' || t == '%') return 2;
    if (t == '^') return 3;
    return 0;
  }

  static List<String> _toRpn(List<String> tokens) {
    final out = <String>[];
    final stack = <String>[];
    const funcs = {'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'log', 'ln', 'sqrt', 'abs'};
    for (final t in tokens) {
      if (double.tryParse(t) != null || t == 'pi' || t == 'e') {
        out.add(t);
      } else if (funcs.contains(t)) {
        stack.add(t);
      } else if (t == '!') {
        out.add(t);
      } else if (_isOperator(t)) {
        while (stack.isNotEmpty &&
            _isOperator(stack.last) &&
            ((_prec(stack.last) > _prec(t)) ||
                (_prec(stack.last) == _prec(t) && t != '^'))) {
          out.add(stack.removeLast());
        }
        stack.add(t);
      } else if (t == '(') {
        stack.add(t);
      } else if (t == ')') {
        while (stack.isNotEmpty && stack.last != '(') {
          out.add(stack.removeLast());
        }
        if (stack.isNotEmpty) stack.removeLast();
        if (stack.isNotEmpty && funcs.contains(stack.last)) {
          out.add(stack.removeLast());
        }
      }
    }
    while (stack.isNotEmpty) {
      out.add(stack.removeLast());
    }
    return out;
  }

  static double _toAngle(double v, AngleMode m) {
    if (m == AngleMode.deg) return v * math.pi / 180;
    if (m == AngleMode.grad) return v * math.pi / 200;
    return v;
  }

  static double _fromAngle(double v, AngleMode m) {
    if (m == AngleMode.deg) return v * 180 / math.pi;
    if (m == AngleMode.grad) return v * 200 / math.pi;
    return v;
  }

  static double _fact(double v) {
    if (v < 0 || v != v.truncateToDouble() || v > 170) return double.nan;
    var r = 1.0;
    for (var i = 2; i <= v.toInt(); i++) {
      r *= i;
    }
    return r;
  }

  static double _evalRpn(List<String> rpn, AngleMode angle) {
    final stack = <double>[];
    for (final t in rpn) {
      final num = double.tryParse(t);
      if (num != null) {
        stack.add(num);
      } else if (t == 'pi') {
        stack.add(math.pi);
      } else if (t == 'e') {
        stack.add(math.e);
      } else if (t == '!') {
        if (stack.isEmpty) return double.nan;
        stack.add(_fact(stack.removeLast()));
      } else if (_isOperator(t)) {
        if (stack.length < 2) return double.nan;
        final b = stack.removeLast();
        final a = stack.removeLast();
        switch (t) {
          case '+':
            stack.add(a + b);
            break;
          case '-':
            stack.add(a - b);
            break;
          case '*':
            stack.add(a * b);
            break;
          case '/':
            stack.add(b == 0 ? double.infinity : a / b);
            break;
          case '%':
            stack.add(a % b);
            break;
          case '^':
            stack.add(math.pow(a, b).toDouble());
            break;
        }
      } else {
        if (stack.isEmpty) return double.nan;
        final a = stack.removeLast();
        switch (t) {
          case 'sin':
            stack.add(math.sin(_toAngle(a, angle)));
            break;
          case 'cos':
            stack.add(math.cos(_toAngle(a, angle)));
            break;
          case 'tan':
            stack.add(math.tan(_toAngle(a, angle)));
            break;
          case 'asin':
            stack.add(_fromAngle(math.asin(a), angle));
            break;
          case 'acos':
            stack.add(_fromAngle(math.acos(a), angle));
            break;
          case 'atan':
            stack.add(_fromAngle(math.atan(a), angle));
            break;
          case 'log':
            stack.add(math.log(a) / math.ln10);
            break;
          case 'ln':
            stack.add(math.log(a));
            break;
          case 'sqrt':
            stack.add(math.sqrt(a));
            break;
          case 'abs':
            stack.add(a.abs());
            break;
          default:
            return double.nan;
        }
      }
    }
    return stack.isEmpty ? double.nan : stack.last;
  }
}

/// State kalkulator Standard — eksekusi langsung seperti Windows Calculator.
class StandardState {
  String display = '0';
  String expression = '';
  double? accumulator;
  String? pendingOp;
  bool fresh = true;
  double memory = 0;

  void inputDigit(String d) {
    if (fresh) {
      display = d == '.' ? '0.' : d;
      fresh = false;
    } else {
      if (d == '.' && display.contains('.')) return;
      if (display == '0' && d != '.') {
        display = d;
      } else if (display.length < 16) {
        display += d;
      }
    }
  }

  void inputOperator(String op) {
    final v = double.tryParse(display) ?? 0;
    if (accumulator != null && pendingOp != null && !fresh) {
      accumulator = _apply(accumulator!, v, pendingOp!);
      display = CalculatorEngine.format(accumulator!);
    } else {
      accumulator = v;
    }
    pendingOp = op;
    expression = '${CalculatorEngine.format(accumulator!)} $op';
    fresh = true;
  }

  double _apply(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
      case '-':
        return a - b;
      case '×':
      case '*':
        return a * b;
      case '÷':
      case '/':
        return b == 0 ? double.infinity : a / b;
      default:
        return b;
    }
  }

  void equals() {
    if (pendingOp == null || accumulator == null) return;
    final v = double.tryParse(display) ?? 0;
    final result = _apply(accumulator!, v, pendingOp!);
    expression = '${CalculatorEngine.format(accumulator!)} $pendingOp ${CalculatorEngine.format(v)} =';
    display = CalculatorEngine.format(result);
    accumulator = null;
    pendingOp = null;
    fresh = true;
  }

  void clearAll() {
    display = '0';
    expression = '';
    accumulator = null;
    pendingOp = null;
    fresh = true;
  }

  void clearEntry() {
    display = '0';
    fresh = true;
  }

  void backspace() {
    if (fresh) return;
    if (display.length <= 1) {
      display = '0';
      fresh = true;
    } else {
      display = display.substring(0, display.length - 1);
    }
  }

  void negate() {
    if (display.startsWith('-')) {
      display = display.substring(1);
    } else if (display != '0') {
      display = '-$display';
    }
  }

  void percent() {
    final v = double.tryParse(display) ?? 0;
    display = CalculatorEngine.format(v / 100);
    fresh = true;
  }

  void applyFunction(String fn) {
    final v = double.tryParse(display) ?? 0;
    double r;
    switch (fn) {
      case 'sqrt':
        r = v < 0 ? double.nan : math.sqrt(v);
        break;
      case 'square':
        r = v * v;
        break;
      case 'inverse':
        r = v == 0 ? double.infinity : 1 / v;
        break;
      default:
        return;
    }
    expression = '$fn($display) =';
    display = CalculatorEngine.format(r);
    fresh = true;
  }
}
