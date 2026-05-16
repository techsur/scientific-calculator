import 'unit_category.dart';

class UnitDefinition {
  const UnitDefinition({
    required this.id,
    required this.label,
    required this.symbol,
    required this.category,
    required this.toBase,
    this.fromBase,
  });

  final String id;
  final String label;
  final String symbol;
  final UnitCategory category;
  final double Function(double value) toBase;
  final double Function(double value)? fromBase;

  double convertFromBase(double value) =>
      (fromBase ?? ((base) => base / toBase(1)))(value);
}

class UnitConversion {
  const UnitConversion({
    required this.category,
    required this.from,
    required this.to,
    required this.input,
    required this.output,
  });

  final UnitCategory category;
  final UnitDefinition from;
  final UnitDefinition to;
  final double input;
  final double output;
}
