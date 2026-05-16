enum CalculationErrorType {
  emptyInput,
  invalidExpression,
  divideByZero,
  unsupportedFunction,
  invalidDomain,
}

class CalculationResult {
  const CalculationResult._({
    required this.expression,
    this.value,
    this.errorType,
    this.message,
  });

  factory CalculationResult.success({
    required String expression,
    required double value,
  }) {
    return CalculationResult._(expression: expression, value: value);
  }

  factory CalculationResult.failure({
    required String expression,
    required CalculationErrorType errorType,
    required String message,
  }) {
    return CalculationResult._(
      expression: expression,
      errorType: errorType,
      message: message,
    );
  }

  final String expression;
  final double? value;
  final CalculationErrorType? errorType;
  final String? message;

  bool get isSuccess => value != null && errorType == null;
  bool get isFailure => !isSuccess;
}
