import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../history/data/history_repository.dart';
import '../../history/domain/history_item.dart';
import '../../monetization/domain/feature_gate.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/calculation_result.dart';
import '../domain/calculator_engine.dart';
import '../domain/angle_mode.dart';
import 'calculator_state.dart';

final calculatorEngineProvider = Provider<CalculatorEngine>((ref) {
  return MathExpressionsCalculatorEngine();
});

final calculatorControllerProvider =
    NotifierProvider<CalculatorController, CalculatorState>(
      CalculatorController.new,
    );

class CalculatorController extends Notifier<CalculatorState> {
  @override
  CalculatorState build() {
    return const CalculatorState();
  }

  CalculatorEngine get _engine => ref.read(calculatorEngineProvider);
  HistoryRepository get _history => ref.read(historyRepositoryProvider);
  FeatureGate get _featureGate => ref.read(featureGateProvider);
  AppSettings get _settings => ref.read(settingsControllerProvider);

  bool get _isRpn => _settings.inputMethod == CalculatorInputMethod.rpn;
  bool get _isComplex => _settings.dataRange == CalculatorDataRange.complex;

  void inputDigit(String digit) {
    if (!RegExp(r'^[0-9.]$').hasMatch(digit)) {
      return;
    }
    if (_isRpn) {
      _setRpnEntry('${state.rpnEntry}$digit');
      return;
    }
    _append(digit);
  }

  void inputOperator(String operator) {
    final normalized = switch (operator) {
      '*' => '×',
      '/' => '÷',
      '-' => '-',
      '+' => '+',
      '%' => '%',
      '^' => '^',
      '(' => '(',
      ')' => ')',
      _ => operator,
    };

    if (!RegExp(r'^[+\-×÷%^()]$').hasMatch(normalized)) {
      return;
    }
    if (_isRpn) {
      _applyRpnOperator(normalized);
      return;
    }
    _append(normalized);
  }

  void inputFunction(String functionName) {
    const supported = {
      'sin',
      'cos',
      'tan',
      'asin',
      'acos',
      'atan',
      'sqrt',
      'log',
      'ln',
      'abs',
    };
    if (!supported.contains(functionName)) {
      return;
    }
    if (_isRpn) {
      _applyRpnFunction(functionName);
      return;
    }
    _append('$functionName(');
  }

  void inputConstant(String constant) {
    final normalized = switch (constant) {
      'pi' || 'π' => 'π',
      'e' => 'e',
      'i' => 'i',
      _ => null,
    };
    if (normalized == null) {
      return;
    }
    if (_isRpn) {
      if (normalized == 'i') {
        _pushRpnValue(_formatComplex(_Complex(0, 1)));
      } else {
        _appendRpnToken(normalized);
      }
      return;
    }
    _append(normalized);
  }

  void inputToken(String token) {
    if (token.isEmpty) {
      return;
    }
    if (_isRpn) {
      // RPN: treat token as literal entry append.
      _setRpnEntry('${state.rpnEntry}$token');
      return;
    }
    _append(token);
  }

  void inputAnswer() {
    final answer = state.lastAnswer;
    if (answer == null || answer.isEmpty) {
      state = state.copyWith(
        errorMessage: 'No previous answer.',
        clearPreview: true,
      );
      return;
    }
    if (_isRpn) {
      _setRpnEntry(answer);
      return;
    }
    _append(_numberToken(answer));
  }

  void inputPercent() {
    final value = _currentRealValue();
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Enter a real value first.',
        clearPreview: true,
      );
      return;
    }
    final formatted = _format(value / 100);
    if (_isRpn) {
      _setRpnEntry(formatted);
      return;
    }
    _setExpression(_numberToken(formatted));
  }

  void inputFactorial() {
    final value = _currentRealValue();
    if (value == null || value < 0 || value.roundToDouble() != value) {
      state = state.copyWith(
        errorMessage: 'Factorial needs a whole number.',
        clearPreview: true,
      );
      return;
    }
    if (value > 170) {
      state = state.copyWith(
        errorMessage: 'Factorial is too large.',
        clearPreview: true,
      );
      return;
    }

    var result = 1.0;
    for (var i = 2; i <= value.toInt(); i++) {
      result *= i;
    }
    final formatted = _format(result);
    if (_isRpn) {
      _setRpnEntry(formatted);
      return;
    }
    state = state.copyWith(
      expression: _numberToken(formatted),
      evaluatedResult: formatted,
      lastAnswer: formatted,
      clearError: true,
      clearPreview: true,
    );
  }

  void convertToFraction() {
    final value = _currentRealValue();
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Enter a real value first.',
        clearPreview: true,
      );
      return;
    }
    state = state.copyWith(
      evaluatedResult: _formatFraction(value),
      lastAnswer: _format(value),
      clearError: true,
      clearPreview: true,
    );
  }

  void convertToDms() {
    final value = _currentRealValue();
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Enter decimal degrees first.',
        clearPreview: true,
      );
      return;
    }
    state = state.copyWith(
      evaluatedResult: _formatDms(value),
      lastAnswer: _format(value),
      clearError: true,
      clearPreview: true,
    );
  }

  void inputRandom() {
    final formatted = _format(math.Random().nextDouble());
    if (_isRpn) {
      _setRpnEntry(formatted);
      return;
    }
    _append(_numberToken(formatted));
  }

  void toggleSign() {
    if (_isRpn) {
      final entry = state.rpnEntry.trim();
      if (entry.isEmpty) {
        return;
      }
      _setRpnEntry(entry.startsWith('-') ? entry.substring(1) : '-$entry');
      return;
    }

    final value = _currentRealValue();
    if (value == null) {
      _setExpression(
        state.expression.startsWith('-')
            ? state.expression.substring(1)
            : '-${state.expression}',
      );
      return;
    }
    _setExpression(_numberToken(_format(-value)));
  }

  void toggleShift() {
    state = state.copyWith(shiftActive: !state.shiftActive, clearError: true);
  }

  void clearShift() {
    if (state.shiftActive) {
      state = state.copyWith(shiftActive: false);
    }
  }

  void storeMemory() {
    final value = _currentRealValue();
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Memory needs a real value.',
        clearPreview: true,
      );
      return;
    }
    state = state.copyWith(memoryValue: _format(value), clearError: true);
  }

  void recallMemory() {
    final memory = state.memoryValue;
    if (memory == null) {
      state = state.copyWith(errorMessage: 'Memory is empty.');
      return;
    }
    if (_isRpn) {
      _setRpnEntry(memory);
      return;
    }
    _append(_numberToken(memory));
  }

  void addToMemory() {
    _changeMemory((memory, value) => memory + value);
  }

  void subtractFromMemory() {
    _changeMemory((memory, value) => memory - value);
  }

  void clearMemory() {
    state = state.copyWith(clearMemory: true, clearError: true);
  }

  void delete() {
    if (_isRpn) {
      if (state.rpnEntry.isNotEmpty) {
        _setRpnEntry(state.rpnEntry.substring(0, state.rpnEntry.length - 1));
      } else if (state.rpnStack.isNotEmpty) {
        state = state.copyWith(
          rpnStack: state.rpnStack.sublist(0, state.rpnStack.length - 1),
        );
      }
      _refreshPreview();
      return;
    }

    if (state.expression.isEmpty) {
      return;
    }

    final next = state.expression.substring(0, state.expression.length - 1);
    _setExpression(next);
  }

  void clear() {
    state = CalculatorState(
      angleMode: state.angleMode,
      lastAnswer: state.lastAnswer,
      memoryValue: state.memoryValue,
    );
  }

  void useExpression(String expression) {
    if (_isRpn) {
      // Best-effort: if user taps a history item while in RPN, put it into entry.
      _setRpnEntry(expression);
      return;
    }
    _setExpression(expression);
  }

  Future<void> evaluate() async {
    if (_isRpn) {
      _rpnEnter();
      // In RPN, "evaluate" is enter; result is top of stack.
      state = state.copyWith(
        evaluatedResult: state.rpnStack.isEmpty ? null : state.rpnStack.last,
        lastAnswer: state.rpnStack.isEmpty ? null : state.rpnStack.last,
        clearError: true,
      );
      return;
    }

    final result = _engine.evaluate(
      state.expression,
      angleMode: state.angleMode,
    );

    if (result.isFailure && _isComplex) {
      final complex = _tryEvaluateComplex(
        state.expression,
        angleMode: state.angleMode,
      );
      if (complex != null) {
        state = state.copyWith(
          evaluatedResult: complex,
          lastAnswer: complex,
          clearError: true,
          clearPreview: true,
        );
        await _saveHistoryItem(
          HistoryItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            expression: state.expression,
            result: complex,
            timestamp: DateTime.now(),
            angleMode: state.angleMode,
          ),
        );
        return;
      }
    }

    if (result.isFailure) {
      state = state.withResult(result, '');
      return;
    }

    final formatted = _format(result.value!);
    state = state.withResult(result, formatted).copyWith(lastAnswer: formatted);

    await _saveHistoryItem(
      HistoryItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        expression: state.expression,
        result: formatted,
        timestamp: DateTime.now(),
        angleMode: state.angleMode,
      ),
    );
  }

  void toggleAngleMode() {
    state = state.copyWith(
      angleMode: state.angleMode.toggled,
      clearError: true,
      clearPreview: true,
    );
    _refreshPreview();
  }

  void _append(String value) {
    _setExpression('${state.expression}$value');
  }

  void _setExpression(String expression) {
    state = state.copyWith(
      expression: expression,
      clearError: true,
      clearEvaluatedResult: true,
    );
    _refreshPreview();
  }

  Future<void> _saveHistoryItem(HistoryItem item) async {
    if (!ref.read(saveHistoryEnabledProvider)) {
      return;
    }

    await _history.add(item);
    final maxHistoryItems = _featureGate.maxHistoryItems;
    if (maxHistoryItems != null) {
      await _history.trimToMostRecent(maxHistoryItems);
    }
    ref.invalidate(historyItemsProvider);
  }

  void _refreshPreview() {
    if (_isRpn) {
      // Classic "preview" in RPN is just top-of-stack.
      final preview = state.rpnStack.isEmpty ? null : state.rpnStack.last;
      state = state.copyWith(livePreview: preview, clearError: true);
      return;
    }

    if (state.expression.trim().isEmpty) {
      state = state.copyWith(clearPreview: true);
      return;
    }

    final result = _engine.evaluate(
      state.expression,
      angleMode: state.angleMode,
    );

    if (result.isSuccess) {
      state = state.copyWith(
        livePreview: _format(result.value!),
        clearError: true,
      );
    } else if (result.errorType == CalculationErrorType.emptyInput) {
      state = state.copyWith(clearPreview: true);
    } else if (_isComplex) {
      final complex = _tryEvaluateComplex(
        state.expression,
        angleMode: state.angleMode,
      );
      if (complex != null) {
        state = state.copyWith(livePreview: complex, clearError: true);
      } else {
        state = state.copyWith(clearPreview: true);
      }
    } else {
      state = state.copyWith(clearPreview: true);
    }
  }

  String _format(double value) {
    final settings = _settings;
    if (settings.scientificNotation) {
      return value
          .toStringAsExponential(settings.decimalPrecision)
          .replaceFirst(RegExp(r'\.?0+e'), 'e');
    }

    final decimals = List.filled(
      settings.decimalPrecision.clamp(0, 15),
      '#',
    ).join();
    final pattern = settings.thousandsSeparators
        ? '#,##0${decimals.isEmpty ? '' : '.$decimals'}'
        : '0${decimals.isEmpty ? '' : '.$decimals'}';
    return NumberFormat(pattern).format(value);
  }

  String _numberToken(String value) => value.replaceAll(',', '');

  double? _currentRealValue() {
    final candidates = <String?>[
      state.evaluatedResult,
      state.livePreview,
      if (_isRpn && state.rpnEntry.isNotEmpty) state.rpnEntry,
      if (_isRpn && state.rpnStack.isNotEmpty) state.rpnStack.last,
    ];
    for (final candidate in candidates) {
      final value = _parseFormattedReal(candidate);
      if (value != null) {
        return value;
      }
    }

    if (!_isRpn && state.expression.trim().isNotEmpty) {
      final result = _engine.evaluate(
        state.expression,
        angleMode: state.angleMode,
      );
      if (result.isSuccess) {
        return result.value;
      }
    }
    return null;
  }

  double? _parseFormattedReal(String? value) {
    if (value == null) {
      return null;
    }
    final normalized = value.replaceAll(',', '').trim();
    if (normalized.contains('i')) {
      return null;
    }
    return double.tryParse(normalized);
  }

  void _changeMemory(double Function(double memory, double value) change) {
    final value = _currentRealValue();
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Memory needs a real value.',
        clearPreview: true,
      );
      return;
    }
    final memory = _parseFormattedReal(state.memoryValue) ?? 0;
    state = state.copyWith(
      memoryValue: _format(change(memory, value)),
      clearError: true,
    );
  }

  String _formatFraction(double value) {
    if (!value.isFinite) {
      return 'Invalid value';
    }

    const maxDenominator = 100000;
    final sign = value < 0 ? '-' : '';
    final absolute = value.abs();
    final whole = absolute.floor();
    final fraction = absolute - whole;

    if (fraction.abs() < 1e-12) {
      return '$sign$whole';
    }

    var lowerN = 0;
    var lowerD = 1;
    var upperN = 1;
    var upperD = 1;

    while (true) {
      final middleN = lowerN + upperN;
      final middleD = lowerD + upperD;
      if (middleD > maxDenominator) {
        break;
      }

      final middle = middleN / middleD;
      if ((middle - fraction).abs() < 1e-12) {
        lowerN = middleN;
        lowerD = middleD;
        break;
      }
      if (middle < fraction) {
        lowerN = middleN;
        lowerD = middleD;
      } else {
        upperN = middleN;
        upperD = middleD;
      }
    }

    final lowerValue = lowerN / lowerD;
    final upperValue = upperN / upperD;
    final useUpper =
        upperD <= maxDenominator &&
        (upperValue - fraction).abs() < (fraction - lowerValue).abs();
    final numerator = useUpper ? upperN : lowerN;
    final denominator = useUpper ? upperD : lowerD;
    final improperNumerator = whole * denominator + numerator;

    return '$sign$improperNumerator/$denominator';
  }

  String _formatDms(double value) {
    final sign = value < 0 ? '-' : '';
    var remaining = value.abs();
    var degrees = remaining.floor();
    remaining = (remaining - degrees) * 60;
    var minutes = remaining.floor();
    var seconds = (remaining - minutes) * 60;

    seconds = double.parse(seconds.toStringAsFixed(2));
    if (seconds >= 60) {
      seconds -= 60;
      minutes += 1;
    }
    if (minutes >= 60) {
      minutes -= 60;
      degrees += 1;
    }

    final secondText = NumberFormat('0.##').format(seconds);
    return '$sign$degrees°$minutes′$secondText″';
  }

  // -------------------------
  // RPN mode (stack calculator)
  // -------------------------

  void _setRpnEntry(String entry) {
    state = state.copyWith(
      rpnEntry: entry,
      clearError: true,
      clearEvaluatedResult: true,
    );
    _refreshPreview();
  }

  void _appendRpnToken(String token) {
    // For constants like π/e we just inject into entry.
    _setRpnEntry('${state.rpnEntry}$token');
  }

  void _rpnEnter() {
    final entry = state.rpnEntry.trim();
    if (entry.isEmpty) {
      return;
    }

    // Try parse as complex first when complex mode is on, else real.
    if (_isComplex) {
      final c = _parseComplexLiteral(entry);
      if (c != null) {
        _pushRpnValue(_formatComplex(c));
        state = state.copyWith(rpnEntry: '');
        return;
      }
    }

    final value = double.tryParse(entry);
    if (value == null) {
      state = state.copyWith(
        errorMessage: 'Invalid number.',
        clearPreview: true,
      );
      return;
    }
    _pushRpnValue(_format(value));
    state = state.copyWith(rpnEntry: '');
  }

  void _pushRpnValue(String formatted) {
    final next = [...state.rpnStack, formatted];
    state = state.copyWith(
      rpnStack: next,
      clearError: true,
      clearEvaluatedResult: true,
    );
  }

  _Complex? _popRpnComplex() {
    if (state.rpnStack.isEmpty) return null;
    final token = state.rpnStack.last;
    final nextStack = state.rpnStack.sublist(0, state.rpnStack.length - 1);
    state = state.copyWith(rpnStack: nextStack);

    final c = _parseComplexLiteral(token);
    if (c != null) return c;
    final r = double.tryParse(token);
    if (r != null) return _Complex(r, 0);
    return null;
  }

  void _applyRpnOperator(String op) {
    if (op == '(' || op == ')') {
      // Not meaningful in RPN.
      return;
    }

    _rpnEnter();
    if (state.rpnStack.length < 2) {
      state = state.copyWith(
        errorMessage: 'RPN needs two values.',
        clearPreview: true,
      );
      return;
    }

    if (_isComplex) {
      final b = _popRpnComplex();
      final a = _popRpnComplex();
      if (a == null || b == null) {
        state = state.copyWith(
          errorMessage: 'Invalid stack values.',
          clearPreview: true,
        );
        return;
      }
      final out = switch (op) {
        '+' => a + b,
        '-' => a - b,
        '×' => a * b,
        '÷' => a / b,
        '^' => a.pow(b),
        '%' => _Complex(a.re % b.re, 0),
        _ => null,
      };
      if (out == null) return;
      _pushRpnValue(_formatComplex(out));
      _refreshPreview();
      return;
    }

    final b = double.tryParse(state.rpnStack.last);
    final a = double.tryParse(state.rpnStack[state.rpnStack.length - 2]);
    if (a == null || b == null) {
      state = state.copyWith(
        errorMessage: 'Invalid stack values.',
        clearPreview: true,
      );
      return;
    }
    final out = switch (op) {
      '+' => a + b,
      '-' => a - b,
      '×' => a * b,
      '÷' => b == 0 ? double.nan : a / b,
      '^' => math.pow(a, b).toDouble(),
      '%' => a % b,
      _ => null,
    };
    if (out == null || out.isNaN || out.isInfinite) {
      state = state.copyWith(
        errorMessage: 'Invalid operation.',
        clearPreview: true,
      );
      return;
    }
    final next = state.rpnStack.sublist(0, state.rpnStack.length - 2);
    state = state.copyWith(rpnStack: [...next, _format(out)], clearError: true);
    _refreshPreview();
  }

  void _applyRpnFunction(String fn) {
    _rpnEnter();
    if (state.rpnStack.isEmpty) {
      state = state.copyWith(
        errorMessage: 'RPN needs a value.',
        clearPreview: true,
      );
      return;
    }

    if (_isComplex) {
      final x = _popRpnComplex();
      if (x == null) {
        state = state.copyWith(
          errorMessage: 'Invalid stack value.',
          clearPreview: true,
        );
        return;
      }
      final out = _applyComplexFunction(fn, x, angleMode: state.angleMode);
      if (out == null) {
        state = state.copyWith(
          errorMessage: 'Unsupported function in CPLX.',
          clearPreview: true,
        );
        return;
      }
      _pushRpnValue(_formatComplex(out));
      _refreshPreview();
      return;
    }

    final x = double.tryParse(state.rpnStack.last);
    if (x == null) {
      state = state.copyWith(
        errorMessage: 'Invalid stack value.',
        clearPreview: true,
      );
      return;
    }
    final out = switch (fn) {
      'sqrt' => x < 0 ? double.nan : math.sqrt(x),
      'abs' => x.abs(),
      'ln' => x <= 0 ? double.nan : math.log(x),
      'log' => x <= 0 ? double.nan : math.log(x) / math.ln10,
      'sin' => math.sin(_angleToRadians(x, state.angleMode)),
      'cos' => math.cos(_angleToRadians(x, state.angleMode)),
      'tan' => math.tan(_angleToRadians(x, state.angleMode)),
      'asin' => _radiansToAngle(math.asin(x), state.angleMode),
      'acos' => _radiansToAngle(math.acos(x), state.angleMode),
      'atan' => _radiansToAngle(math.atan(x), state.angleMode),
      _ => null,
    };
    if (out == null || out.isNaN || out.isInfinite) {
      state = state.copyWith(
        errorMessage: 'Invalid function.',
        clearPreview: true,
      );
      return;
    }
    final next = state.rpnStack.sublist(0, state.rpnStack.length - 1);
    state = state.copyWith(rpnStack: [...next, _format(out)], clearError: true);
    _refreshPreview();
  }

  // -------------------------
  // Complex fallback evaluator
  // -------------------------

  String? _tryEvaluateComplex(
    String expression, {
    required AngleMode angleMode,
  }) {
    final normalized = _engine.normalizeExpression(
      expression,
      angleMode: angleMode,
    );
    if (!normalized.contains('i') &&
        !normalized.contains('sqrt(-') &&
        !normalized.contains('(-')) {
      // Avoid doing complex work unless it looks necessary.
      return null;
    }
    try {
      final c = _ComplexParser().evaluate(normalized, angleMode: angleMode);
      return _formatComplex(c);
    } catch (_) {
      return null;
    }
  }

  String _formatComplex(_Complex value) {
    final re = _cleanNoise(value.re);
    final im = _cleanNoise(value.im);
    final re0 = re.abs() < 1e-12;
    final im0 = im.abs() < 1e-12;
    if (im0) return _format(re);
    if (re0) return '${_format(im)}i';
    final sign = im >= 0 ? '+' : '-';
    return '${_format(re)}$sign${_format(im.abs())}i';
  }

  double _cleanNoise(double v) => v.abs() < 1e-12 ? 0 : v;

  _Complex? _parseComplexLiteral(String token) {
    final t = token.trim();
    if (t == 'i') return _Complex(0, 1);
    if (t.endsWith('i')) {
      final core = t.substring(0, t.length - 1);
      if (core.isEmpty) return _Complex(0, 1);
      if (core == '+') return _Complex(0, 1);
      if (core == '-') return _Complex(0, -1);
      final im = double.tryParse(core);
      if (im != null) return _Complex(0, im);
    }
    return null;
  }

  _Complex? _applyComplexFunction(
    String fn,
    _Complex x, {
    required AngleMode angleMode,
  }) {
    switch (fn) {
      case 'sqrt':
        return x.sqrt();
      case 'abs':
        return _Complex(x.abs(), 0);
      case 'ln':
        return x.ln();
      case 'log':
        // base-10
        return x.ln() / _Complex(math.ln10, 0);
      case 'sin':
        return x.sin(angleMode: angleMode);
      case 'cos':
        return x.cos(angleMode: angleMode);
      case 'tan':
        return x.tan(angleMode: angleMode);
      // Inverse trig for complex is intentionally not implemented yet.
      default:
        return null;
    }
  }

  double _angleToRadians(double value, AngleMode mode) {
    return mode == AngleMode.degrees ? (math.pi / 180.0) * value : value;
  }

  double _radiansToAngle(double value, AngleMode mode) {
    return mode == AngleMode.degrees ? (180.0 / math.pi) * value : value;
  }
}

class _Complex {
  const _Complex(this.re, this.im);
  final double re;
  final double im;

  _Complex operator +(_Complex other) => _Complex(re + other.re, im + other.im);
  _Complex operator -(_Complex other) => _Complex(re - other.re, im - other.im);
  _Complex operator *(_Complex other) =>
      _Complex(re * other.re - im * other.im, re * other.im + im * other.re);
  _Complex operator /(_Complex other) {
    final denom = other.re * other.re + other.im * other.im;
    if (denom == 0) {
      throw const FormatException('Division by zero');
    }
    return _Complex(
      (re * other.re + im * other.im) / denom,
      (im * other.re - re * other.im) / denom,
    );
  }

  _Complex operator -() => _Complex(-re, -im);

  double abs() => math.sqrt(re * re + im * im);

  _Complex pow(_Complex exponent) {
    // Minimal support: complex^complex via exp(exponent*ln(base))
    return (exponent * ln()).exp();
  }

  _Complex exp() {
    final expRe = math.exp(re);
    return _Complex(expRe * math.cos(im), expRe * math.sin(im));
  }

  _Complex ln() {
    final r = abs();
    final theta = math.atan2(im, re);
    if (r == 0) {
      throw const FormatException('ln(0)');
    }
    return _Complex(math.log(r), theta);
  }

  _Complex sqrt() {
    // Principal square root
    final r = abs();
    final a = math.sqrt((r + re) / 2);
    final b = (im >= 0 ? 1 : -1) * math.sqrt((r - re) / 2);
    return _Complex(a, b);
  }

  _Complex sin({required AngleMode angleMode}) {
    // Convert degrees/radians only for purely-real inputs.
    final z = (angleMode == AngleMode.degrees && im == 0)
        ? _Complex((math.pi / 180) * re, 0)
        : this;
    // sin(a+bi) = sin(a)cosh(b) + i cos(a)sinh(b)
    return _Complex(math.sin(z.re) * _cosh(z.im), math.cos(z.re) * _sinh(z.im));
  }

  _Complex cos({required AngleMode angleMode}) {
    final z = (angleMode == AngleMode.degrees && im == 0)
        ? _Complex((math.pi / 180) * re, 0)
        : this;
    // cos(a+bi) = cos(a)cosh(b) - i sin(a)sinh(b)
    return _Complex(
      math.cos(z.re) * _cosh(z.im),
      -math.sin(z.re) * _sinh(z.im),
    );
  }

  _Complex tan({required AngleMode angleMode}) {
    return sin(angleMode: angleMode) / cos(angleMode: angleMode);
  }

  static double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;
  static double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
}

class _ComplexParser {
  // Expression grammar: numbers, pi, e, i, + - * / ^, parentheses, functions.
  _Complex evaluate(String input, {required AngleMode angleMode}) {
    final tokens = _tokenize(input);
    final rpn = _toRpn(tokens);
    return _evalRpn(rpn, angleMode: angleMode);
  }

  List<_Tok> _tokenize(String s) {
    final out = <_Tok>[];
    var i = 0;
    while (i < s.length) {
      final ch = s[i];
      if (ch.trim().isEmpty) {
        i++;
        continue;
      }
      if ('()+-*/^,'.contains(ch)) {
        out.add(_Tok.symbol(ch));
        i++;
        continue;
      }
      if (RegExp(r'[0-9.]').hasMatch(ch)) {
        final start = i;
        i++;
        while (i < s.length && RegExp(r'[0-9.]').hasMatch(s[i])) {
          i++;
        }
        out.add(_Tok.number(s.substring(start, i)));
        continue;
      }
      if (RegExp(r'[A-Za-z_]').hasMatch(ch)) {
        final start = i;
        i++;
        while (i < s.length && RegExp(r'[A-Za-z_0-9]').hasMatch(s[i])) {
          i++;
        }
        out.add(_Tok.ident(s.substring(start, i)));
        continue;
      }
      throw FormatException('Unexpected character: $ch');
    }
    return _injectUnaryMinus(out);
  }

  List<_Tok> _injectUnaryMinus(List<_Tok> tokens) {
    final out = <_Tok>[];
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (t.kind == _TokKind.symbol && t.text == '-') {
        final prev = out.isEmpty ? null : out.last;
        final isUnary =
            prev == null ||
            (prev.kind == _TokKind.symbol &&
                prev.text != ')' &&
                prev.text != 'i' &&
                prev.text != 'pi' &&
                prev.text != 'e');
        if (isUnary) {
          out.add(_Tok.ident('neg'));
          continue;
        }
      }
      out.add(t);
    }
    return out;
  }

  List<_Tok> _toRpn(List<_Tok> tokens) {
    final output = <_Tok>[];
    final stack = <_Tok>[];

    int prec(String op) => switch (op) {
      '^' => 4,
      '*' || '/' => 3,
      '+' || '-' => 2,
      _ => 0,
    };
    bool rightAssoc(String op) => op == '^';

    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (t.kind == _TokKind.number ||
          (t.kind == _TokKind.ident && _isConst(t.text))) {
        output.add(t);
        continue;
      }
      if (t.kind == _TokKind.ident && !_isConst(t.text)) {
        stack.add(t); // function
        continue;
      }
      if (t.kind == _TokKind.symbol && t.text == ',') {
        while (stack.isNotEmpty && stack.last.text != '(') {
          output.add(stack.removeLast());
        }
        continue;
      }
      if (t.kind == _TokKind.symbol && _isOp(t.text)) {
        while (stack.isNotEmpty &&
            ((stack.last.kind == _TokKind.symbol && _isOp(stack.last.text)) ||
                stack.last.kind == _TokKind.ident) &&
            ((rightAssoc(t.text) && prec(t.text) < prec(stack.last.text)) ||
                (!rightAssoc(t.text) &&
                    prec(t.text) <= prec(stack.last.text)))) {
          output.add(stack.removeLast());
        }
        stack.add(t);
        continue;
      }
      if (t.kind == _TokKind.symbol && t.text == '(') {
        stack.add(t);
        continue;
      }
      if (t.kind == _TokKind.symbol && t.text == ')') {
        while (stack.isNotEmpty && stack.last.text != '(') {
          output.add(stack.removeLast());
        }
        if (stack.isEmpty) {
          throw const FormatException('Mismatched parentheses');
        }
        stack.removeLast(); // '('
        if (stack.isNotEmpty && stack.last.kind == _TokKind.ident) {
          output.add(stack.removeLast()); // function
        }
        continue;
      }
      throw const FormatException('Invalid expression');
    }

    while (stack.isNotEmpty) {
      final t = stack.removeLast();
      if (t.text == '(' || t.text == ')') {
        throw const FormatException('Mismatched parentheses');
      }
      output.add(t);
    }
    return output;
  }

  _Complex _evalRpn(List<_Tok> rpn, {required AngleMode angleMode}) {
    final st = <_Complex>[];
    for (final t in rpn) {
      if (t.kind == _TokKind.number) {
        final v = double.parse(t.text);
        st.add(_Complex(v, 0));
        continue;
      }
      if (t.kind == _TokKind.ident && _isConst(t.text)) {
        st.add(_constValue(t.text));
        continue;
      }
      if (t.kind == _TokKind.symbol && _isOp(t.text)) {
        if (st.length < 2) throw const FormatException('Too few operands');
        final b = st.removeLast();
        final a = st.removeLast();
        st.add(_applyOp(t.text, a, b));
        continue;
      }
      if (t.kind == _TokKind.ident) {
        final fn = t.text;
        if (fn == 'neg') {
          if (st.isEmpty) throw const FormatException('Too few operands');
          st.add(-st.removeLast());
          continue;
        }
        if (fn == 'log') {
          // log(x) or log(base, x) after normalization becomes log(10,(x)) via real engine,
          // but we support only one-arg base10 here.
          if (st.isEmpty) throw const FormatException('Too few operands');
          final x = st.removeLast();
          st.add(x.ln() / _Complex(math.ln10, 0));
          continue;
        }
        if (st.isEmpty) throw const FormatException('Too few operands');
        final x = st.removeLast();
        st.add(_applyFn(fn, x, angleMode: angleMode));
        continue;
      }
      throw const FormatException('Invalid expression');
    }
    if (st.length != 1) throw const FormatException('Invalid expression');
    return st.single;
  }

  bool _isOp(String s) =>
      s == '+' || s == '-' || s == '*' || s == '/' || s == '^';

  bool _isConst(String s) => s == 'pi' || s == 'e' || s == 'i';

  _Complex _constValue(String s) => switch (s) {
    'pi' => _Complex(math.pi, 0),
    'e' => _Complex(math.e, 0),
    'i' => const _Complex(0, 1),
    _ => const _Complex(0, 0),
  };

  _Complex _applyOp(String op, _Complex a, _Complex b) {
    return switch (op) {
      '+' => a + b,
      '-' => a - b,
      '*' => a * b,
      '/' => a / b,
      '^' => a.pow(b),
      _ => a,
    };
  }

  _Complex _applyFn(String fn, _Complex x, {required AngleMode angleMode}) {
    switch (fn) {
      case 'sqrt':
        return x.sqrt();
      case 'abs':
        return _Complex(x.abs(), 0);
      case 'ln':
        return x.ln();
      case 'sin':
        return x.sin(angleMode: angleMode);
      case 'cos':
        return x.cos(angleMode: angleMode);
      case 'tan':
        return x.tan(angleMode: angleMode);
      default:
        throw const FormatException('Unsupported function');
    }
  }
}

enum _TokKind { number, ident, symbol }

class _Tok {
  const _Tok._(this.kind, this.text);
  factory _Tok.number(String text) => _Tok._(_TokKind.number, text);
  factory _Tok.ident(String text) => _Tok._(_TokKind.ident, text);
  factory _Tok.symbol(String text) => _Tok._(_TokKind.symbol, text);

  final _TokKind kind;
  final String text;
}
