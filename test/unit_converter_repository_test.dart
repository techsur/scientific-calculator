import 'package:flutter_test/flutter_test.dart';
import 'package:hitech_scientific_calculator/features/converter/data/unit_converter_repository.dart';
import 'package:hitech_scientific_calculator/features/converter/domain/unit_category.dart';

void main() {
  late UnitConverterRepository repository;

  setUp(() {
    repository = UnitConverterRepository();
  });

  test('converts length units', () {
    final conversion = repository.convert(
      category: UnitCategory.length,
      fromId: 'kilometer',
      toId: 'meter',
      input: 2,
    );

    expect(conversion.output, 2000);
  });

  test('converts temperature units', () {
    final conversion = repository.convert(
      category: UnitCategory.temperature,
      fromId: 'celsius',
      toId: 'fahrenheit',
      input: 100,
    );

    expect(conversion.output, 212);
  });

  test('searches units by label and symbol', () {
    expect(repository.search('meter'), isNotEmpty);
    expect(repository.search('kg'), isNotEmpty);
  });
}
