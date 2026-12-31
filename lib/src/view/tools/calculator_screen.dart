import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/model/calculator/sci_calculator.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';

/// Opens the scientific calculator as a sleek bottom sheet (used inside the CBT Simulator).
Future<void> showCalculatorSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.78,
        child: const _CalculatorBody(embedded: true),
      ),
    ),
  );
}

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scientific Calculator')),
      body: const _CalculatorBody(embedded: false),
    );
  }
}

class _CalculatorBody extends StatefulWidget {
  const _CalculatorBody({required this.embedded});

  final bool embedded;

  @override
  State<_CalculatorBody> createState() => _CalculatorBodyState();
}

class _CalculatorBodyState extends State<_CalculatorBody> {
  String _expression = '';
  String _result = '0';
  bool _useDegrees = true;
  bool _isError = false;
  double _memory = 0;
  final List<String> _history = [];

  void _onKey(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      _isError = false;
      switch (key) {
        case 'AC':
          _expression = '';
          _result = '0';
        case '⌫':
          if (_expression.isNotEmpty) {
            _expression = _expression.substring(0, _expression.length - 1);
          }
          _previewEval();
        case '=':
          _evaluateNow(pushHistory: true);
        case 'DEG/RAD':
          _useDegrees = !_useDegrees;
          _previewEval();
        case 'MC':
          _memory = 0;
        case 'MR':
          _expression += SciCalculator.formatResult(_memory);
          _previewEval();
        case 'M+':
          final v = _safeCurrentValue();
          if (v != null) _memory += v;
        case 'M-':
          final v = _safeCurrentValue();
          if (v != null) _memory -= v;
        case 'x²':
          _expression += '^2';
          _previewEval();
        case 'x³':
          _expression += '^3';
          _previewEval();
        case 'eˣ':
          _expression += 'exp(';
        case '10ˣ':
          _expression += '10^(';
        case '1/x':
          _expression = _expression.isEmpty ? '1/(' : '1/($_expression)';
          _previewEval();
        case '√':
          _expression += 'sqrt(';
        case '∛':
          _expression += 'cbrt(';
        case 'n!':
          _expression += '!';
          _previewEval();
        default:
          _expression += key;
          _previewEval();
      }
    });
  }

  double? _safeCurrentValue() {
    if (_expression.trim().isEmpty) return double.tryParse(_result);
    try {
      return SciCalculator.evaluate(_expression, useDegrees: _useDegrees);
    } catch (_) {
      return double.tryParse(_result);
    }
  }

  void _previewEval() {
    if (_expression.trim().isEmpty) {
      _result = '0';
      return;
    }
    try {
      final val = SciCalculator.evaluate(_expression, useDegrees: _useDegrees);
      _result = SciCalculator.formatResult(val);
    } catch (_) {
      // Keep last valid preview while typing incomplete expression
    }
  }

  void _evaluateNow({bool pushHistory = false}) {
    if (_expression.trim().isEmpty) return;
    try {
      final val = SciCalculator.evaluate(_expression, useDegrees: _useDegrees);
      final formatted = SciCalculator.formatResult(val);
      if (pushHistory) {
        _history.insert(0, '$_expression = $formatted');
        if (_history.length > 20) _history.removeLast();
      }
      _result = formatted;
      _expression = formatted;
    } catch (_) {
      _isError = true;
      _result = 'Syntax / Domain Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final rows = <List<String>>[
      ['MC', 'MR', 'M+', 'M-', 'DEG/RAD'],
      ['sin(', 'cos(', 'tan(', 'ln(', 'log('],
      ['asin(', 'acos(', 'atan(', 'eˣ', '10ˣ'],
      ['sinh(', 'cosh(', 'tanh(', '√', '∛'],
      ['x²', 'x³', '1/x', 'n!', '^'],
      ['(', ')', 'π', 'e', 'abs('],
      ['7', '8', '9', '÷', 'AC'],
      ['4', '5', '6', '×', '⌫'],
      ['1', '2', '3', '−', '%'],
      ['0', '.', '00', '+', '='],
    ];

    return Column(
      children: [
        // Display
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _useDegrees ? 'DEG' : 'RAD',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.cyan,
                      ),
                    ),
                  ),
                  if (_memory != 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'M=${SciCalculator.formatResult(_memory)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Copy result',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _result));
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Copied $_result')));
                    },
                    icon: const Icon(Icons.copy, size: 17),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  _expression.isEmpty ? '0' : _expression,
                  style: TextStyle(
                    fontSize: 17,
                    fontFamily: 'monospace',
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _result,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: _isError ? 17 : 28,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                  color: _isError ? AppColors.danger : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
        if (_history.isNotEmpty)
          SizedBox(
            height: 28,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: _history.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, idx) => ActionChip(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                label: Text(
                  _history[idx],
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
                onPressed: () {
                  final parts = _history[idx].split(' = ');
                  setState(() {
                    _expression = parts.first;
                    _previewEval();
                  });
                },
              ),
            ),
          ),
        const SizedBox(height: 6),
        // Keypad
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Column(
              children: [
                for (final row in rows)
                  Expanded(
                    child: Row(
                      children: [
                        for (final k in row)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(2.5),
                              child: _CalcButton(
                                label: k == 'DEG/RAD' ? (_useDegrees ? 'DEG' : 'RAD') : k,
                                rawKey: k,
                                onTap: () => _onKey(k),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({required this.label, required this.rawKey, required this.onTap});

  final String label;
  final String rawKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isEq = rawKey == '=';
    final isClear = rawKey == 'AC' || rawKey == '⌫';
    final isOp = const ['+', '−', '×', '÷', '%', '^'].contains(rawKey);
    final isNum = RegExp(r'^[\d.]+$').hasMatch(rawKey);

    final Color bg;
    final Color fg;
    if (isEq) {
      bg = cs.primary;
      fg = cs.onPrimary;
    } else if (isClear) {
      bg = AppColors.danger.withValues(alpha: 0.16);
      fg = AppColors.danger;
    } else if (isOp) {
      bg = AppColors.indigo.withValues(alpha: 0.18);
      fg = cs.onSurface;
    } else if (isNum) {
      bg = cs.surfaceContainerHighest;
      fg = cs.onSurface;
    } else {
      bg = cs.surface;
      fg = cs.onSurfaceVariant;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: cs.outline.withValues(alpha: 0.65)),
          ),
          alignment: Alignment.center,
          child: Text(
            label.replaceAll('(', ''),
            maxLines: 1,
            style: TextStyle(
              fontSize: isNum || isOp || isEq ? 15.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
