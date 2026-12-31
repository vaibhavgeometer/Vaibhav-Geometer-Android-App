import 'dart:math' as math;

/// Pure-Dart recursive descent scientific calculator matching the GATE/JAM CBT calculator.
class SciCalculator {
  SciCalculator._();

  static double evaluate(String rawExpression, {bool useDegrees = true}) {
    var expr = rawExpression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', '(${math.pi})')
        .replaceAll(' ', '');

    if (expr.isEmpty) throw const FormatException('Empty expression');

    // Insert implicit multiplication: 2(3) -> 2*(3), )2 -> )*2, 2e -> 2*e
    expr = expr.replaceAllMapped(RegExp(r'(\d)(\()'), (m) => '${m[1]}*${m[2]}');
    expr = expr.replaceAllMapped(RegExp(r'(\))(\d|\()'), (m) => '${m[1]}*${m[2]}');
    expr = expr.replaceAllMapped(
      RegExp(r'(\d)(sin|cos|tan|asin|acos|atan|sinh|cosh|tanh|log|ln|sqrt|cbrt|abs)'),
      (m) => '${m[1]}*${m[2]}',
    );

    final parser = _Parser(expr, useDegrees: useDegrees);
    final value = parser.parseExpression();
    if (!parser.isAtEnd) {
      throw FormatException('Unexpected token at position ${parser.pos}');
    }
    if (value.isNaN || value.isInfinite) {
      throw const FormatException('Math error');
    }
    return value;
  }

  static String formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value.abs() < 1e-12) return '0';
    if (value.abs() >= 1e12 || (value.abs() > 0 && value.abs() < 1e-7)) {
      return value.toStringAsExponential(6).replaceFirst(RegExp(r'\.?0+e'), 'e');
    }
    var s = value.toStringAsPrecision(12);
    if (s.contains('.') && !s.contains('e') && !s.contains('E')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }
}

class _Parser {
  _Parser(this.input, {required this.useDegrees});

  final String input;
  final bool useDegrees;
  int pos = 0;

  bool get isAtEnd => pos >= input.length;
  String get peek => isAtEnd ? '' : input[pos];

  double _toRad(double x) => useDegrees ? x * math.pi / 180.0 : x;
  double _fromRad(double x) => useDegrees ? x * 180.0 / math.pi : x;

  double parseExpression() {
    var left = parseTerm();
    while (!isAtEnd && (peek == '+' || peek == '-')) {
      final op = input[pos++];
      final right = parseTerm();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  double parseTerm() {
    var left = parsePower();
    while (!isAtEnd && (peek == '*' || peek == '/' || peek == '%')) {
      final op = input[pos++];
      final right = parsePower();
      if (op == '*') {
        left *= right;
      } else if (op == '/') {
        if (right == 0) throw const FormatException('Division by zero');
        left /= right;
      } else {
        left %= right;
      }
    }
    return left;
  }

  double parsePower() {
    final base = parseUnary();
    if (!isAtEnd && peek == '^') {
      pos++;
      final exp = parsePower(); // right-associative
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double parseUnary() {
    if (!isAtEnd && peek == '+') {
      pos++;
      return parseUnary();
    }
    if (!isAtEnd && peek == '-') {
      pos++;
      return -parseUnary();
    }
    return parsePostfix();
  }

  double parsePostfix() {
    var value = parsePrimary();
    while (!isAtEnd && peek == '!') {
      pos++;
      if (value < 0 || value > 170 || (value - value.round()).abs() > 1e-9) {
        throw const FormatException('Invalid factorial');
      }
      var res = 1.0;
      for (var i = 2; i <= value.round(); i++) {
        res *= i;
      }
      value = res;
    }
    return value;
  }

  double parsePrimary() {
    if (isAtEnd) throw const FormatException('Unexpected end of expression');

    if (peek == '(') {
      pos++;
      final val = parseExpression();
      if (!isAtEnd && peek == ')') pos++;
      return val;
    }

    // Constants
    if (input.startsWith('pi', pos)) {
      pos += 2;
      return math.pi;
    }

    // Functions
    final fnMatch = RegExp(r'(asin|acos|atan|sinh|cosh|tanh|sin|cos|tan|log|ln|sqrt|cbrt|abs|exp)')
        .matchAsPrefix(input, pos);
    if (fnMatch != null) {
      final name = fnMatch.group(1)!;
      pos += name.length;
      final arg = (peek == '(') ? parsePrimary() : parseUnary();
      switch (name) {
        case 'sin':
          return math.sin(_toRad(arg));
        case 'cos':
          return math.cos(_toRad(arg));
        case 'tan':
          return math.tan(_toRad(arg));
        case 'asin':
          return _fromRad(math.asin(arg));
        case 'acos':
          return _fromRad(math.acos(arg));
        case 'atan':
          return _fromRad(math.atan(arg));
        case 'sinh':
          return (math.exp(arg) - math.exp(-arg)) / 2;
        case 'cosh':
          return (math.exp(arg) + math.exp(-arg)) / 2;
        case 'tanh':
          final ep = math.exp(arg);
          final em = math.exp(-arg);
          return (ep - em) / (ep + em);
        case 'log':
          if (arg <= 0) throw const FormatException('log domain error');
          return math.log(arg) / math.ln10;
        case 'ln':
          if (arg <= 0) throw const FormatException('ln domain error');
          return math.log(arg);
        case 'sqrt':
          if (arg < 0) throw const FormatException('sqrt domain error');
          return math.sqrt(arg);
        case 'cbrt':
          return arg < 0 ? -math.pow(-arg, 1 / 3).toDouble() : math.pow(arg, 1 / 3).toDouble();
        case 'abs':
          return arg.abs();
        case 'exp':
          return math.exp(arg);
      }
    }

    // Euler's number e
    if (peek == 'e') {
      pos++;
      return math.e;
    }

    // Number literal (supports scientific notation 1.5e-3)
    final numMatch = RegExp(r'(\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?').matchAsPrefix(input, pos);
    if (numMatch != null) {
      final token = numMatch.group(0)!;
      pos += token.length;
      return double.parse(token);
    }

    throw FormatException('Invalid character "$peek" at $pos');
  }
}
