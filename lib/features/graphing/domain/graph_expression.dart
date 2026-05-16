import 'package:math_expressions/math_expressions.dart';

import '../../calculator/domain/angle_mode.dart';
import '../../calculator/domain/calculator_engine.dart';
import 'graph_sample.dart';
import 'graph_viewport.dart';

class GraphFunctionSpec {
  const GraphFunctionSpec({
    required this.id,
    required this.expression,
    required this.colorValue,
    this.enabled = true,
  });

  final String id;
  final String expression;
  final int colorValue;
  final bool enabled;

  GraphFunctionSpec copyWith({
    String? id,
    String? expression,
    int? colorValue,
    bool? enabled,
  }) {
    return GraphFunctionSpec(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      colorValue: colorValue ?? this.colorValue,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'expression': expression,
      'colorValue': colorValue,
      'enabled': enabled,
    };
  }

  factory GraphFunctionSpec.fromMap(Map<dynamic, dynamic> map) {
    return GraphFunctionSpec(
      id: map['id'] as String,
      expression: map['expression'] as String,
      colorValue: map['colorValue'] as int,
      enabled: map['enabled'] as bool? ?? true,
    );
  }
}

class GraphExpression {
  GraphExpression({
    required this.rawExpression,
    CalculatorEngine? calculatorEngine,
    ExpressionParser? parser,
  }) : _calculatorEngine =
           calculatorEngine ?? MathExpressionsCalculatorEngine(),
       _parser = parser ?? GrammarParser();

  final String rawExpression;
  final CalculatorEngine _calculatorEngine;
  final ExpressionParser _parser;

  String get normalizedExpression {
    final stripped = rawExpression.trim().replaceFirst(
      RegExp(r'^\s*y\s*=\s*', caseSensitive: false),
      '',
    );
    return _calculatorEngine.normalizeExpression(
      stripped,
      angleMode: AngleMode.radians,
    );
  }

  double evaluateAt(double x) {
    final expression = _parser.parse(normalizedExpression);
    final context = ContextModel()..bindVariableName('x', Number(x));
    return RealEvaluator(context).evaluate(expression).toDouble();
  }

  List<GraphSample> sample(GraphViewport viewport, int sampleCount) {
    final samples = <GraphSample>[];
    final count = sampleCount.clamp(80, 1200);
    final step = viewport.width / (count - 1);
    double? previousY;

    for (var i = 0; i < count; i++) {
      final x = viewport.xMin + step * i;
      final y = evaluateAt(x);
      final valid = y.isFinite && !y.isNaN;
      final jumpLimit = viewport.height * 2.5;
      final connects =
          valid && previousY != null && (y - previousY).abs() < jumpLimit;

      if (valid) {
        samples.add(GraphSample(x: x, y: y, connectToPrevious: connects));
        previousY = y;
      } else {
        previousY = null;
      }
    }

    return samples;
  }
}
