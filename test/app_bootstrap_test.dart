import 'package:flutter_test/flutter_test.dart';
import 'package:hitech_scientific_calculator/app/app.dart';
import 'package:hitech_scientific_calculator/app/app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  test('free config enables ads and disables paid features', () {
    final config = AppConfig.free();

    expect(config.appName, 'HiTech Scientific Calculator');
    expect(config.packageType, PackageType.free);
    expect(config.adsEnabled, isTrue);
    expect(config.paidFeaturesEnabled, isFalse);
    expect(config.featureLimits.maxSavedGraphExpressions, 3);
    expect(config.featureLimits.maxHistoryItems, 100);
  });

  test('paid config disables ads and enables paid features', () {
    final config = AppConfig.paid();

    expect(config.appName, 'HiTech Scientific Calculator Pro');
    expect(config.packageType, PackageType.paid);
    expect(config.adsEnabled, isFalse);
    expect(config.paidFeaturesEnabled, isTrue);
    expect(config.featureLimits.maxSavedGraphExpressions, isNull);
    expect(config.featureLimits.maxHistoryItems, isNull);
  });

  testWidgets('app bootstraps with calculator surface', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appConfigProvider.overrideWithValue(AppConfig.free())],
        child: const HiTechCalculatorApp(),
      ),
    );

    expect(find.text('UPGRADE TO PRO VERSION'), findsNothing);
    expect(find.text('SHIFT'), findsOneWidget);
    expect(find.text('AC'), findsOneWidget);
  });
}
