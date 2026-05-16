import 'dart:math' as math;

import 'package:math_expressions/math_expressions.dart';

import 'angle_mode.dart';
import 'calculation_result.dart';

abstract interface class CalculatorEngine {
  CalculationResult evaluate(String input, {AngleMode angleMode});
  String normalizeExpression(String input, {AngleMode angleMode});
}

class MathExpressionsCalculatorEngine implements CalculatorEngine {
  MathExpressionsCalculatorEngine({ExpressionParser? parser})
    : _parser = parser ?? GrammarParser();

  final ExpressionParser _parser;

  static const _supportedFunctions = {
    'sin',
    'cos',
    'tan',
    'arcsin',
    'arccos',
    'arctan',
    'sqrt',
    'log',
    'ln',
    'abs',
  };

  @override
  CalculationResult evaluate(
    String input, {
    AngleMode angleMode = AngleMode.radians,
  }) {
    final original = input.trim();
    if (original.isEmpty) {
      return CalculationResult.failure(
        expression: input,
        errorType: CalculationErrorType.emptyInput,
        message: 'Enter an expression.',
      );
    }

    try {
      final normalized = normalizeExpression(original, angleMode: angleMode);
      final unsupported = _findUnsupportedFunction(normalized);
      if (unsupported != null) {
        return CalculationResult.failure(
          expression: input,
          errorType: CalculationErrorType.unsupportedFunction,
          message: 'Unsupported function: $unsupported',
        );
      }

      final expression = _parser.parse(normalized);
      final value = RealEvaluator(
        ContextModel(),
      ).evaluate(expression).toDouble();

      if (value.isNaN) {
        return CalculationResult.failure(
          expression: input,
          errorType: CalculationErrorType.invalidDomain,
          message: 'Expression is outside the real-number domain.',
        );
      }

      if (value.isInfinite) {
        return CalculationResult.failure(
          expression: input,
          errorType: CalculationErrorType.divideByZero,
          message: 'Division by zero is not allowed.',
        );
      }

      return CalculationResult.success(
        expression: original,
        value: _cleanFloatingPointNoise(value),
      );
    } on FormatException catch (error) {
      return CalculationResult.failure(
        expression: input,
        errorType: CalculationErrorType.invalidExpression,
        message: error.message,
      );
    } on ArgumentError catch (error) {
      final unsupported = _extractUnsupportedName(error.message);
      if (unsupported != null) {
        return CalculationResult.failure(
          expression: input,
          errorType: CalculationErrorType.unsupportedFunction,
          message: 'Unsupported function: $unsupported',
        );
      }

      return CalculationResult.failure(
        expression: input,
        errorType: CalculationErrorType.invalidExpression,
        message: 'Invalid expression.',
      );
    } catch (_) {
      return CalculationResult.failure(
        expression: input,
        errorType: CalculationErrorType.invalidExpression,
        message: 'Invalid expression.',
      );
    }
  }

  @override
  String normalizeExpression(
    String input, {
    AngleMode angleMode = AngleMode.radians,
  }) {
    var expression = input
        .trim()
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', 'pi')
        .replaceAll(RegExp(r'\s+'), '');

    expression = expression
        .replaceAllMapped(RegExp(r'\basin\s*\('), (_) => 'arcsin(')
        .replaceAllMapped(RegExp(r'\bacos\s*\('), (_) => 'arccos(')
        .replaceAllMapped(RegExp(r'\batan\s*\('), (_) => 'arctan(');

    expression = _rewriteLogBaseTen(expression);

    if (angleMode == AngleMode.degrees) {
      expression = _wrapFunctionArguments(expression, {
        'sin',
        'cos',
        'tan',
      }, (argument) => '((pi/180)*($argument))');
      expression = _wrapFunctionCalls(expression, {
        'arcsin',
        'arccos',
        'arctan',
      }, (call) => '((180/pi)*($call))');
    }

    return expression;
  }

  String? _findUnsupportedFunction(String expression) {
    final matches = RegExp(r'([A-Za-z_]\w*)\s*\(').allMatches(expression);
    for (final match in matches) {
      final name = match.group(1);
      if (name != null && !_supportedFunctions.contains(name)) {
        return name;
      }
    }
    return null;
  }

  String? _extractUnsupportedName(String message) {
    final match = RegExp(r'"([^"]+)"').firstMatch(message);
    return match?.group(1);
  }

  String _rewriteLogBaseTen(String expression) {
    return _wrapFunctionArguments(expression, {'log'}, (argument) {
      if (_hasTopLevelComma(argument)) {
        return argument;
      }
      return '10,($argument)';
    });
  }

  String _wrapFunctionArguments(
    String expression,
    Set<String> names,
    String Function(String argument) wrap,
  ) {
    return _rewriteFunctionCalls(expression, names, argumentOnly: wrap);
  }

  String _wrapFunctionCalls(
    String expression,
    Set<String> names,
    String Function(String call) wrap,
  ) {
    return _rewriteFunctionCalls(expression, names, wholeCall: wrap);
  }

  String _rewriteFunctionCalls(
    String expression,
    Set<String> names, {
    String Function(String argument)? argumentOnly,
    String Function(String call)? wholeCall,
  }) {
    final buffer = StringBuffer();
    var index = 0;

    while (index < expression.length) {
      final match = RegExp(
        r'[A-Za-z_]\w*',
      ).matchAsPrefix(expression.substring(index));

      if (match == null) {
        buffer.write(expression[index]);
        index++;
        continue;
      }

      final name = match.group(0)!;
      final nameStart = index;
      final nameEnd = index + name.length;
      if (!names.contains(name) ||
          nameEnd >= expression.length ||
          expression[nameEnd] != '(') {
        buffer.write(name);
        index = nameEnd;
        continue;
      }

      final closeIndex = _findClosingParenthesis(expression, nameEnd);
      if (closeIndex == null) {
        buffer.write(expression.substring(nameStart));
        break;
      }

      final argument = expression.substring(nameEnd + 1, closeIndex);
      final call = expression.substring(nameStart, closeIndex + 1);
      if (argumentOnly != null) {
        buffer.write('$name(${argumentOnly(argument)})');
      } else if (wholeCall != null) {
        buffer.write(wholeCall(call));
      }
      index = closeIndex + 1;
    }

    return buffer.toString();
  }

  int? _findClosingParenthesis(String expression, int openIndex) {
    var depth = 0;
    for (var i = openIndex; i < expression.length; i++) {
      if (expression[i] == '(') {
        depth++;
      } else if (expression[i] == ')') {
        depth--;
        if (depth == 0) {
          return i;
        }
      }
    }
    return null;
  }

  bool _hasTopLevelComma(String expression) {
    var depth = 0;
    for (final unit in expression.runes) {
      final char = String.fromCharCode(unit);
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
      } else if (char == ',' && depth == 0) {
        return true;
      }
    }
    return false;
  }

  double _cleanFloatingPointNoise(double value) {
    if (value.abs() < 1e-12) {
      return 0;
    }

    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 1e-12) {
      return rounded;
    }

    final fixed = double.parse(value.toStringAsPrecision(14));
    if (fixed.abs() < math.pow(10, -12)) {
      return 0;
    }
    return fixed;
  }
}
