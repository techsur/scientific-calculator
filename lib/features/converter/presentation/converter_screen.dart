import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/unit_converter_repository.dart';
import '../domain/unit_category.dart';
import '../domain/unit_conversion.dart';
import '../../monetization/presentation/ad_gate.dart';
import '../../monetization/presentation/adaptive_banner_ad.dart';

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  static const routePath = '/converter';

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  final _inputController = TextEditingController(text: '1');
  final _searchController = TextEditingController();
  UnitCategory _category = UnitCategory.length;
  late String _fromId;
  late String _toId;

  @override
  void initState() {
    super.initState();
    final units = UnitConverterRepository().unitsFor(_category);
    _fromId = units.first.id;
    _toId = units[1].id;
  }

  @override
  void dispose() {
    _inputController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(unitConverterRepositoryProvider);
    final units = repository.unitsFor(_category);
    final input = double.tryParse(_inputController.text) ?? 0;
    final conversion = repository.convert(
      category: _category,
      fromId: _fromId,
      toId: _toId,
      input: input,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Converter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          DropdownButtonFormField<UnitCategory>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final category in UnitCategory.values)
                DropdownMenuItem(value: category, child: Text(category.label)),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }
              final nextUnits = repository.unitsFor(value);
              setState(() {
                _category = value;
                _fromId = nextUnits.first.id;
                _toId = nextUnits.length > 1
                    ? nextUnits[1].id
                    : nextUnits.first.id;
              });
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Value',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _UnitDropdown(
                  units: units,
                  value: _fromId,
                  onChanged: _setFrom,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward),
              ),
              Expanded(
                child: _UnitDropdown(
                  units: units,
                  value: _toId,
                  onChanged: _setTo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ConversionResultCard(conversion: conversion),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Search units',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ...repository
              .search(_searchController.text)
              .where((unit) => unit.category == _category)
              .map(
                (unit) => ListTile(
                  dense: true,
                  title: Text(unit.label),
                  subtitle: Text(unit.symbol),
                  trailing: IconButton(
                    tooltip: 'Favorite conversion',
                    icon: const Icon(Icons.star_border),
                    onPressed: () {
                      repository.toggleFavorite('${_category.name}:${unit.id}');
                    },
                  ),
                ),
              ),
          const AdGate(child: AdaptiveBannerAd()),
        ],
      ),
    );
  }

  void _setFrom(String? value) {
    if (value != null) {
      setState(() => _fromId = value);
    }
  }

  void _setTo(String? value) {
    if (value != null) {
      setState(() => _toId = value);
    }
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.units,
    required this.value,
    required this.onChanged,
  });

  final List<UnitDefinition> units;
  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      items: [
        for (final unit in units)
          DropdownMenuItem(value: unit.id, child: Text(unit.symbol)),
      ],
      onChanged: onChanged,
    );
  }
}

class _ConversionResultCard extends StatelessWidget {
  const _ConversionResultCard({required this.conversion});

  final UnitConversion conversion;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat('0.############');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${format.format(conversion.input)} ${conversion.from.symbol}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${format.format(conversion.output)} ${conversion.to.symbol}',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
