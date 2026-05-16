import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/app_config.dart';
import 'features/history/data/history_repository.dart';
import 'features/graphing/presentation/graph_controller.dart';
import 'features/converter/data/unit_converter_repository.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/monetization/data/ads_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeLocalStorage();

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(AppConfig.free())],
      child: const HiTechCalculatorApp(),
    ),
  );

  unawaited(_initializeAds());
}

Future<void> _initializeLocalStorage() async {
  try {
    await Hive.initFlutter();
    await Hive.openBox<dynamic>(historyBoxName);
    await Hive.openBox<dynamic>(graphExpressionsBoxName);
    await Hive.openBox<dynamic>(converterFavoritesBoxName);
    await Hive.openBox<dynamic>(appSettingsBoxName);
  } catch (error, stackTrace) {
    debugPrint('Local storage startup skipped: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

Future<void> _initializeAds() async {
  try {
    await AdsService(AppConfig.free()).initialize();
  } catch (error, stackTrace) {
    debugPrint('Ads startup skipped: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
