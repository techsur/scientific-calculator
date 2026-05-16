import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/app_settings.dart';

const appSettingsBoxName = 'app_settings';
const _settingsKey = 'settings';

class SettingsRepository {
  AppSettings load() {
    if (!Hive.isBoxOpen(appSettingsBoxName)) {
      return const AppSettings();
    }
    final value = Hive.box<dynamic>(appSettingsBoxName).get(_settingsKey);
    if (value is Map<dynamic, dynamic>) {
      return AppSettings.fromMap(value);
    }
    return const AppSettings();
  }

  Future<void> save(AppSettings settings) async {
    if (!Hive.isBoxOpen(appSettingsBoxName)) {
      return;
    }
    await Hive.box<dynamic>(
      appSettingsBoxName,
    ).put(_settingsKey, settings.toMap());
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final hapticFeedbackEnabledProvider = Provider<bool>((ref) {
  return ref.watch(settingsControllerProvider).hapticFeedback;
});

final saveHistoryEnabledProvider = Provider<bool>((ref) {
  return ref.watch(settingsControllerProvider).saveHistory;
});

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref.read(settingsRepositoryProvider).load();
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    await _update(state.copyWith(themePreference: preference));
  }

  Future<void> setKeyTitleStyle(KeyTitleStyle style) async {
    await _update(
      state.copyWith(keyTitleStyle: style, keyTitleStyleChosen: true),
    );
  }

  Future<void> setInputMethod(CalculatorInputMethod method) async {
    await _update(state.copyWith(inputMethod: method));
  }

  Future<void> setDataRange(CalculatorDataRange range) async {
    await _update(state.copyWith(dataRange: range));
  }

  Future<void> setDecimalPrecision(int precision) async {
    await _update(state.copyWith(decimalPrecision: precision.clamp(2, 15)));
  }

  Future<void> setScientificNotation(bool value) async {
    await _update(state.copyWith(scientificNotation: value));
  }

  Future<void> setHapticFeedback(bool value) async {
    await _update(state.copyWith(hapticFeedback: value));
  }

  Future<void> setSaveHistory(bool value) async {
    await _update(state.copyWith(saveHistory: value));
  }

  Future<void> setThousandsSeparators(bool value) async {
    await _update(state.copyWith(thousandsSeparators: value));
  }

  Future<void> reset() async {
    await _update(const AppSettings());
  }

  Future<void> _update(AppSettings settings) async {
    state = settings;
    await ref.read(settingsRepositoryProvider).save(settings);
  }
}
