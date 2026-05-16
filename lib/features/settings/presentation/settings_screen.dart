import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_config.dart';
import '../../history/data/history_repository.dart';
import '../../monetization/presentation/ad_gate.dart';
import '../../monetization/presentation/adaptive_banner_ad.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text(
            config.appName,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AppThemePreference>(
            initialValue: settings.themePreference,
            decoration: const InputDecoration(
              labelText: 'Theme',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final preference in AppThemePreference.values)
                DropdownMenuItem(
                  value: preference,
                  child: Text(preference.name),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                controller.setThemePreference(value);
              }
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<KeyTitleStyle>(
            initialValue: settings.keyTitleStyle,
            decoration: const InputDecoration(
              labelText: 'Key title style',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final style in KeyTitleStyle.values)
                DropdownMenuItem(
                  value: style,
                  child: Text(
                    style == KeyTitleStyle.algebraic
                        ? 'Algebraic style'
                        : 'Box style',
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                controller.setKeyTitleStyle(value);
              }
            },
          ),
          const SizedBox(height: 16),
          Text('Decimal precision: ${settings.decimalPrecision}'),
          Slider(
            min: 2,
            max: 15,
            divisions: 13,
            value: settings.decimalPrecision.toDouble(),
            onChanged: (value) => controller.setDecimalPrecision(value.round()),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Scientific notation'),
            value: settings.scientificNotation,
            onChanged: controller.setScientificNotation,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Haptic feedback'),
            value: settings.hapticFeedback,
            onChanged: controller.setHapticFeedback,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Save history'),
            value: settings.saveHistory,
            onChanged: controller.setSaveHistory,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Thousands separators'),
            value: settings.thousandsSeparators,
            onChanged: controller.setThousandsSeparators,
          ),
          const Divider(height: 28),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_sweep_outlined),
            title: const Text('Clear history'),
            onTap: () async {
              await ref.read(historyRepositoryProvider).clear();
              ref.invalidate(historyItemsProvider);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restart_alt),
            title: const Text('Reset settings'),
            onTap: controller.reset,
          ),
          const Divider(height: 28),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const Text('App version'),
            subtitle: const Text('1.0.0'),
          ),
          if (config.adsEnabled)
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.campaign_outlined),
              title: Text('Ads'),
              subtitle: Text('Ads are enabled in the free version.'),
            ),
          const AdGate(child: AdaptiveBannerAd()),
        ],
      ),
    );
  }
}
