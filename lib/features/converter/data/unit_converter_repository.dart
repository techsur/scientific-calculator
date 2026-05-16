import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/unit_category.dart';
import '../domain/unit_conversion.dart';

const converterFavoritesBoxName = 'converter_favorites';

class UnitConverterRepository {
  UnitConverterRepository();

  List<UnitDefinition> unitsFor(UnitCategory category) {
    return _units.where((unit) => unit.category == category).toList();
  }

  List<UnitDefinition> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _units;
    }
    return _units
        .where(
          (unit) =>
              unit.label.toLowerCase().contains(normalized) ||
              unit.symbol.toLowerCase().contains(normalized),
        )
        .toList();
  }

  UnitConversion convert({
    required UnitCategory category,
    required String fromId,
    required String toId,
    required double input,
  }) {
    final units = unitsFor(category);
    final from = units.singleWhere((unit) => unit.id == fromId);
    final to = units.singleWhere((unit) => unit.id == toId);
    final base = from.toBase(input);
    final output = to.convertFromBase(base);
    return UnitConversion(
      category: category,
      from: from,
      to: to,
      input: input,
      output: output,
    );
  }

  Future<List<String>> favorites() async {
    if (!Hive.isBoxOpen(converterFavoritesBoxName)) {
      return const [];
    }
    return Hive.box<dynamic>(
      converterFavoritesBoxName,
    ).values.cast<String>().toList();
  }

  Future<void> toggleFavorite(String key) async {
    if (!Hive.isBoxOpen(converterFavoritesBoxName)) {
      return;
    }
    final box = Hive.box<dynamic>(converterFavoritesBoxName);
    if (box.containsKey(key)) {
      await box.delete(key);
    } else {
      await box.put(key, key);
    }
  }
}

final unitConverterRepositoryProvider = Provider<UnitConverterRepository>((
  ref,
) {
  return UnitConverterRepository();
});

double _linear(double factor, double value) => value * factor;

double _identity(double value) => value;

final _units = <UnitDefinition>[
  UnitDefinition(
    id: 'meter',
    label: 'Meter',
    symbol: 'm',
    category: UnitCategory.length,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'kilometer',
    label: 'Kilometer',
    symbol: 'km',
    category: UnitCategory.length,
    toBase: (value) => _linear(1000, value),
  ),
  UnitDefinition(
    id: 'centimeter',
    label: 'Centimeter',
    symbol: 'cm',
    category: UnitCategory.length,
    toBase: (value) => _linear(0.01, value),
  ),
  UnitDefinition(
    id: 'inch',
    label: 'Inch',
    symbol: 'in',
    category: UnitCategory.length,
    toBase: (value) => _linear(0.0254, value),
  ),
  UnitDefinition(
    id: 'foot',
    label: 'Foot',
    symbol: 'ft',
    category: UnitCategory.length,
    toBase: (value) => _linear(0.3048, value),
  ),
  UnitDefinition(
    id: 'square_meter',
    label: 'Square meter',
    symbol: 'm2',
    category: UnitCategory.area,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'square_foot',
    label: 'Square foot',
    symbol: 'ft2',
    category: UnitCategory.area,
    toBase: (value) => _linear(0.09290304, value),
  ),
  UnitDefinition(
    id: 'liter',
    label: 'Liter',
    symbol: 'L',
    category: UnitCategory.volume,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'milliliter',
    label: 'Milliliter',
    symbol: 'mL',
    category: UnitCategory.volume,
    toBase: (value) => _linear(0.001, value),
  ),
  UnitDefinition(
    id: 'kilogram',
    label: 'Kilogram',
    symbol: 'kg',
    category: UnitCategory.mass,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'gram',
    label: 'Gram',
    symbol: 'g',
    category: UnitCategory.mass,
    toBase: (value) => _linear(0.001, value),
  ),
  UnitDefinition(
    id: 'pound',
    label: 'Pound',
    symbol: 'lb',
    category: UnitCategory.mass,
    toBase: (value) => _linear(0.45359237, value),
  ),
  UnitDefinition(
    id: 'celsius',
    label: 'Celsius',
    symbol: 'C',
    category: UnitCategory.temperature,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'fahrenheit',
    label: 'Fahrenheit',
    symbol: 'F',
    category: UnitCategory.temperature,
    toBase: (value) => (value - 32) * 5 / 9,
    fromBase: (value) => value * 9 / 5 + 32,
  ),
  UnitDefinition(
    id: 'kelvin',
    label: 'Kelvin',
    symbol: 'K',
    category: UnitCategory.temperature,
    toBase: (value) => value - 273.15,
    fromBase: (value) => value + 273.15,
  ),
  UnitDefinition(
    id: 'second',
    label: 'Second',
    symbol: 's',
    category: UnitCategory.time,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'minute',
    label: 'Minute',
    symbol: 'min',
    category: UnitCategory.time,
    toBase: (value) => _linear(60, value),
  ),
  UnitDefinition(
    id: 'hour',
    label: 'Hour',
    symbol: 'h',
    category: UnitCategory.time,
    toBase: (value) => _linear(3600, value),
  ),
  UnitDefinition(
    id: 'meter_per_second',
    label: 'Meter per second',
    symbol: 'm/s',
    category: UnitCategory.speed,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'kilometer_per_hour',
    label: 'Kilometer per hour',
    symbol: 'km/h',
    category: UnitCategory.speed,
    toBase: (value) => _linear(1 / 3.6, value),
  ),
  UnitDefinition(
    id: 'joule',
    label: 'Joule',
    symbol: 'J',
    category: UnitCategory.energy,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'kilowatt_hour',
    label: 'Kilowatt hour',
    symbol: 'kWh',
    category: UnitCategory.energy,
    toBase: (value) => _linear(3600000, value),
  ),
  UnitDefinition(
    id: 'pascal',
    label: 'Pascal',
    symbol: 'Pa',
    category: UnitCategory.pressure,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'bar',
    label: 'Bar',
    symbol: 'bar',
    category: UnitCategory.pressure,
    toBase: (value) => _linear(100000, value),
  ),
  UnitDefinition(
    id: 'byte',
    label: 'Byte',
    symbol: 'B',
    category: UnitCategory.data,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'kilobyte',
    label: 'Kilobyte',
    symbol: 'KB',
    category: UnitCategory.data,
    toBase: (value) => _linear(1024, value),
  ),
  UnitDefinition(
    id: 'radian',
    label: 'Radian',
    symbol: 'rad',
    category: UnitCategory.angle,
    toBase: _identity,
  ),
  UnitDefinition(
    id: 'degree',
    label: 'Degree',
    symbol: 'deg',
    category: UnitCategory.angle,
    toBase: (value) => value * 3.141592653589793 / 180,
  ),
];
