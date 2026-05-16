import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitech_scientific_calculator/app/app_config.dart';
import 'package:hitech_scientific_calculator/features/calculator/domain/angle_mode.dart';
import 'package:hitech_scientific_calculator/features/calculator/presentation/calculator_controller.dart';
import 'package:hitech_scientific_calculator/features/history/data/history_repository.dart';
import 'package:hitech_scientific_calculator/features/settings/data/settings_repository.dart';

void main() {
  test('controller builds expressions and saves successful results', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(calculatorControllerProvider.notifier);

    controller.inputDigit('9');
    controller.inputOperator('+');
    controller.inputDigit('1');

    var state = container.read(calculatorControllerProvider);
    expect(state.expression, '9+1');
    expect(state.livePreview, '10');

    await controller.evaluate();

    state = container.read(calculatorControllerProvider);
    expect(state.evaluatedResult, '10');
    expect(state.errorMessage, isNull);

    final history = await container.read(historyRepositoryProvider).getAll();
    expect(history, hasLength(1));
    expect(history.first.expression, '9+1');
    expect(history.first.result, '10');
  });

  test('controller toggles angle mode and updates preview', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(calculatorControllerProvider.notifier);
    controller.inputFunction('sin');
    controller.inputDigit('9');
    controller.inputDigit('0');
    controller.inputOperator(')');

    expect(
      container.read(calculatorControllerProvider).angleMode,
      AngleMode.degrees,
    );
    expect(container.read(calculatorControllerProvider).livePreview, '1');

    controller.toggleAngleMode();

    final state = container.read(calculatorControllerProvider);
    expect(state.angleMode, AngleMode.radians);
    expect(state.livePreview, isNot('1'));
  });

  test('controller trims saved history to the configured free limit', () async {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig.free(
            featureLimits: const FeatureLimits(
              maxSavedGraphExpressions: 3,
              maxHistoryItems: 2,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(calculatorControllerProvider.notifier);

    for (final value in ['1', '2', '3']) {
      controller
        ..inputDigit(value)
        ..inputOperator('+')
        ..inputDigit('0');
      await controller.evaluate();
      controller.clear();
    }

    final history = await container.read(historyRepositoryProvider).getAll();
    expect(history, hasLength(2));
    expect(history.first.expression, '3+0');
    expect(history.last.expression, '2+0');
  });

  test(
    'controller supports answer, percent, factorial, and memory keys',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(calculatorControllerProvider.notifier);

      controller.inputDigit('5');
      controller.inputFactorial();

      var state = container.read(calculatorControllerProvider);
      expect(state.evaluatedResult, '120');
      expect(state.lastAnswer, '120');

      controller
        ..clear()
        ..inputAnswer()
        ..inputPercent();

      state = container.read(calculatorControllerProvider);
      expect(state.expression, '1.2');

      controller
        ..storeMemory()
        ..clear()
        ..inputDigit('8')
        ..addToMemory()
        ..clear()
        ..recallMemory();

      state = container.read(calculatorControllerProvider);
      expect(state.memoryValue, '9.2');
      expect(state.expression, '9.2');
    },
  );

  test('controller uses precision and scientific notation settings', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = container.read(settingsControllerProvider.notifier);
    await settings.setScientificNotation(true);
    await settings.setDecimalPrecision(3);

    final controller = container.read(calculatorControllerProvider.notifier);
    controller.inputDigit('1');
    controller.inputDigit('0');
    controller.inputDigit('0');
    controller.inputDigit('0');
    await controller.evaluate();

    final state = container.read(calculatorControllerProvider);
    expect(state.evaluatedResult, '1e+3');
  });

  test('controller supports fraction, DMS, and random utility keys', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(calculatorControllerProvider.notifier);

    controller
      ..inputDigit('0')
      ..inputDigit('.')
      ..inputDigit('7')
      ..inputDigit('5')
      ..convertToFraction();

    var state = container.read(calculatorControllerProvider);
    expect(state.evaluatedResult, '3/4');

    controller
      ..clear()
      ..inputDigit('1')
      ..inputDigit('2')
      ..inputDigit('.')
      ..inputDigit('5')
      ..convertToDms();

    state = container.read(calculatorControllerProvider);
    expect(state.evaluatedResult, '12°30′0″');

    controller
      ..clear()
      ..inputRandom();

    state = container.read(calculatorControllerProvider);
    final randomValue = double.tryParse(state.expression);
    expect(randomValue, isNotNull);
    expect(randomValue!, greaterThanOrEqualTo(0));
    expect(randomValue, lessThan(1));
  });
}
