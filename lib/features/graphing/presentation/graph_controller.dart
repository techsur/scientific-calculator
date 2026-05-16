import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../monetization/domain/feature_gate.dart';
import '../domain/graph_expression.dart';
import '../domain/graph_sample.dart';
import '../domain/graph_viewport.dart';

const graphExpressionsBoxName = 'graph_expressions';

final graphControllerProvider = NotifierProvider<GraphController, GraphState>(
  GraphController.new,
);

class GraphState {
  const GraphState({
    this.expressionText = 'sin(x)',
    this.functions = const [],
    this.viewport = const GraphViewport(
      xMin: -10,
      xMax: 10,
      yMin: -10,
      yMax: 10,
    ),
    this.samplesById = const {},
    this.errorMessage,
  });

  final String expressionText;
  final List<GraphFunctionSpec> functions;
  final GraphViewport viewport;
  final Map<String, List<GraphSample>> samplesById;
  final String? errorMessage;

  GraphState copyWith({
    String? expressionText,
    List<GraphFunctionSpec>? functions,
    GraphViewport? viewport,
    Map<String, List<GraphSample>>? samplesById,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GraphState(
      expressionText: expressionText ?? this.expressionText,
      functions: functions ?? this.functions,
      viewport: viewport ?? this.viewport,
      samplesById: samplesById ?? this.samplesById,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class GraphController extends Notifier<GraphState> {
  static const _palette = [
    0xFF21D4FD,
    0xFFB967FF,
    0xFFFFD166,
    0xFF5EE6A8,
    0xFFFF6B8A,
  ];

  @override
  GraphState build() {
    final stored = _loadStoredFunctions();
    final maxSaved = ref.read(featureGateProvider).maxSavedGraphExpressions;
    final limitedStored = maxSaved == null || stored.length <= maxSaved
        ? stored
        : stored.take(maxSaved).toList();
    if (limitedStored.length != stored.length) {
      _persist(limitedStored);
    }
    final initial = GraphState(
      functions: limitedStored.isEmpty
          ? [
              const GraphFunctionSpec(
                id: 'default-sine',
                expression: 'sin(x)',
                colorValue: 0xFF21D4FD,
              ),
            ]
          : stored,
    );
    return _resample(initial);
  }

  void setExpression(String value) {
    state = state.copyWith(expressionText: value, clearError: true);
  }

  void addExpression() {
    final expression = state.expressionText.trim();
    if (expression.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Enter a function before adding it.',
      );
      return;
    }

    final lockMessage = ref
        .read(featureGateProvider)
        .graphExpressionLockMessage(state.functions.length);
    if (lockMessage != null) {
      state = state.copyWith(errorMessage: lockMessage);
      return;
    }

    final next = [
      ...state.functions,
      GraphFunctionSpec(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        expression: expression,
        colorValue: _palette[state.functions.length % _palette.length],
      ),
    ];
    state = _resample(
      state.copyWith(functions: next, expressionText: '', clearError: true),
    );
    _persist(next);
  }

  void toggleFunction(String id) {
    final next = [
      for (final function in state.functions)
        if (function.id == id)
          function.copyWith(enabled: !function.enabled)
        else
          function,
    ];
    state = _resample(state.copyWith(functions: next, clearError: true));
    _persist(next);
  }

  void deleteFunction(String id) {
    final next = state.functions
        .where((function) => function.id != id)
        .toList();
    state = _resample(state.copyWith(functions: next, clearError: true));
    _persist(next);
  }

  void resetViewport() {
    state = _resample(
      state.copyWith(viewport: GraphViewport.standard(), clearError: true),
    );
  }

  void pan({
    required double dxPixels,
    required double dyPixels,
    required double canvasWidth,
    required double canvasHeight,
  }) {
    state = _resample(
      state.copyWith(
        viewport: state.viewport.pan(
          dxPixels: dxPixels,
          dyPixels: dyPixels,
          canvasWidth: canvasWidth,
          canvasHeight: canvasHeight,
        ),
        clearError: true,
      ),
    );
  }

  void zoom(double factor) {
    state = _resample(
      state.copyWith(viewport: state.viewport.zoom(factor), clearError: true),
    );
  }

  GraphState _resample(GraphState next) {
    if (next.functions.isEmpty) {
      return next.copyWith(
        samplesById: const {},
        errorMessage: 'Add a function to start graphing.',
      );
    }

    try {
      final samplesById = <String, List<GraphSample>>{};
      for (final function in next.functions.where((item) => item.enabled)) {
        final expression = GraphExpression(rawExpression: function.expression);
        samplesById[function.id] = expression.sample(next.viewport, 420);
      }
      return next.copyWith(samplesById: samplesById, clearError: true);
    } catch (_) {
      return next.copyWith(
        samplesById: const {},
        errorMessage: 'Enter a valid function of x.',
      );
    }
  }

  List<GraphFunctionSpec> _loadStoredFunctions() {
    if (!Hive.isBoxOpen(graphExpressionsBoxName)) {
      return const [];
    }
    return Hive.box<dynamic>(graphExpressionsBoxName).values
        .whereType<Map<dynamic, dynamic>>()
        .map(GraphFunctionSpec.fromMap)
        .toList();
  }

  void _persist(List<GraphFunctionSpec> functions) {
    if (!Hive.isBoxOpen(graphExpressionsBoxName)) {
      return;
    }
    final box = Hive.box<dynamic>(graphExpressionsBoxName);
    box.clear();
    for (final function in functions) {
      box.put(function.id, function.toMap());
    }
  }
}
