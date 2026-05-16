import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hitech_scientific_calculator/features/calculator/domain/angle_mode.dart';
import 'package:hitech_scientific_calculator/features/calculator/domain/calculation_result.dart';
import 'package:hitech_scientific_calculator/features/calculator/domain/calculator_engine.dart';

void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = MathExpressionsCalculatorEngine();
  });

  double valueOf(String expression, {AngleMode mode = AngleMode.radians}) {
    final result = engine.evaluate(expression, angleMode: mode);
    expect(result.isSuccess, isTrue, reason: result.message);
    return result.value!;
  }

  void expectClose(
    String expression,
    double expected, {
    AngleMode mode = AngleMode.radians,
  }) {
    expect(valueOf(expression, mode: mode), closeTo(expected, 1e-10));
  }

  test('evaluates arithmetic and scientific expressions', () {
    expectClose('1 + 2', 3);
    expectClose('7 - 5', 2);
    expectClose('6 × 7', 42);
    expectClose('8 ÷ 4', 2);
    expectClose('10 % 3', 1);
    expectClose('2 ^ 5', 32);
    expectClose('(2 + 3) * 4', 20);
    expectClose('sqrt(81)', 9);
    expectClose('abs(-12)', 12);
    expectClose('log(1000)', 3);
    expectClose('log(2, 8)', 3);
    expectClose('ln(e)', 1);
    expectClose('pi', math.pi);
    expectClose('π', math.pi);
    expectClose('e', math.e);
    expectClose('sin(pi / 2)', 1);
    expectClose('cos(0)', 1);
    expectClose('tan(pi / 4)', 1);
    expectClose('asin(1)', math.pi / 2);
    expectClose('acos(1)', 0);
    expectClose('atan(1)', math.pi / 4);
    expectClose('2 + 3 * 4 ^ 2', 50);
    expectClose('sqrt(abs(-16))', 4);
    expectClose('ln(e ^ 2)', 2);
    expectClose('((3 + 5) / 2) ^ 2', 16);
  });

  test('supports degree mode for trigonometry', () {
    expectClose('sin(90)', 1, mode: AngleMode.degrees);
    expectClose('cos(180)', -1, mode: AngleMode.degrees);
    expectClose('tan(45)', 1, mode: AngleMode.degrees);
    expectClose('asin(1)', 90, mode: AngleMode.degrees);
    expectClose('acos(0)', 90, mode: AngleMode.degrees);
    expectClose('atan(1)', 45, mode: AngleMode.degrees);
    expectClose('sin(30 + 60)', 1, mode: AngleMode.degrees);
  });

  test('normalizes symbols and aliases', () {
    expect(
      engine.normalizeExpression('asin(1) + π × 2 ÷ e'),
      'arcsin(1)+pi*2/e',
    );
    expect(engine.normalizeExpression('log(100)'), 'log(10,(100))');
  });

  test('returns clean errors', () {
    expect(engine.evaluate('').errorType, CalculationErrorType.emptyInput);
    expect(
      engine.evaluate('1 + ').errorType,
      CalculationErrorType.invalidExpression,
    );
    expect(
      engine.evaluate('1 / 0').errorType,
      CalculationErrorType.divideByZero,
    );
    expect(
      engine.evaluate('sqrt(-1)').errorType,
      CalculationErrorType.invalidDomain,
    );
    expect(
      engine.evaluate('sec(0)').errorType,
      CalculationErrorType.unsupportedFunction,
    );
  });
}
