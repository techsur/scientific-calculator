import '../domain/angle_mode.dart';
import '../domain/calculation_result.dart';

class CalculatorState {
  const CalculatorState({
    this.expression = '',
    this.evaluatedResult,
    this.angleMode = AngleMode.degrees,
    this.errorMessage,
    this.livePreview,
    this.rpnStack = const <String>[],
    this.rpnEntry = '',
    this.lastAnswer,
    this.memoryValue,
    this.shiftActive = false,
  });

  final String expression;
  final String? evaluatedResult;
  final AngleMode angleMode;
  final String? errorMessage;
  final String? livePreview;
  final List<String> rpnStack;
  final String rpnEntry;
  final String? lastAnswer;
  final String? memoryValue;
  final bool shiftActive;

  bool get hasError => errorMessage != null;
  bool get hasMemory => memoryValue != null;

  CalculatorState copyWith({
    String? expression,
    String? evaluatedResult,
    AngleMode? angleMode,
    String? errorMessage,
    String? livePreview,
    List<String>? rpnStack,
    String? rpnEntry,
    String? lastAnswer,
    String? memoryValue,
    bool? shiftActive,
    bool clearError = false,
    bool clearPreview = false,
    bool clearEvaluatedResult = false,
    bool clearMemory = false,
  }) {
    return CalculatorState(
      expression: expression ?? this.expression,
      evaluatedResult: clearEvaluatedResult
          ? null
          : evaluatedResult ?? this.evaluatedResult,
      angleMode: angleMode ?? this.angleMode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      livePreview: clearPreview ? null : livePreview ?? this.livePreview,
      rpnStack: rpnStack ?? this.rpnStack,
      rpnEntry: rpnEntry ?? this.rpnEntry,
      lastAnswer: lastAnswer ?? this.lastAnswer,
      memoryValue: clearMemory ? null : memoryValue ?? this.memoryValue,
      shiftActive: shiftActive ?? this.shiftActive,
    );
  }

  CalculatorState withResult(CalculationResult result, String formatted) {
    if (result.isSuccess) {
      return copyWith(
        evaluatedResult: formatted,
        errorMessage: null,
        clearError: true,
      );
    }

    return copyWith(
      errorMessage: result.message ?? 'Invalid expression.',
      clearEvaluatedResult: true,
      clearPreview: true,
    );
  }
}
