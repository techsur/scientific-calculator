import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitech_scientific_calculator/app/app_config.dart';
import 'package:hitech_scientific_calculator/features/graphing/presentation/graph_controller.dart';
import 'package:hitech_scientific_calculator/features/monetization/domain/feature_gate.dart';

void main() {
  test('free feature gate enables ads and applies configurable limits', () {
    final gate = FeatureGate(AppConfig.free());

    expect(gate.adsEnabled, isTrue);
    expect(gate.maxSavedGraphExpressions, 3);
    expect(gate.maxHistoryItems, 100);
    expect(gate.canSaveGraphExpression(2), isTrue);
    expect(gate.canSaveGraphExpression(3), isFalse);
    expect(gate.canUse(GatedFeature.advancedMatrixTools), isFalse);
  });

  test('paid feature gate disables ads and removes limits', () {
    final gate = FeatureGate(
      AppConfig.paid(
        featureLimits: const FeatureLimits(
          maxSavedGraphExpressions: 1,
          maxHistoryItems: 1,
        ),
      ),
    );

    expect(gate.adsEnabled, isFalse);
    expect(gate.maxSavedGraphExpressions, isNull);
    expect(gate.maxHistoryItems, isNull);
    expect(gate.canSaveGraphExpression(25), isTrue);
    expect(gate.canUse(GatedFeature.advancedMatrixTools), isTrue);
  });

  test('graph controller shows upgrade lock only when free limit is reached', () {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig.free(
            featureLimits: const FeatureLimits(
              maxSavedGraphExpressions: 1,
              maxHistoryItems: 100,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(graphControllerProvider.notifier);
    controller
      ..setExpression('x')
      ..addExpression();

    final state = container.read(graphControllerProvider);
    expect(state.functions, hasLength(1));
    expect(
      state.errorMessage,
      'Free version saves up to 1 graph expressions. Install Pro to save more.',
    );
  });
}
