import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PackageType { free, paid }

class AppConfig {
  const AppConfig({
    required this.appName,
    required this.packageType,
    required this.adsEnabled,
    required this.paidFeaturesEnabled,
    required this.featureLimits,
  });

  factory AppConfig.free({FeatureLimits featureLimits = FeatureLimits.free}) {
    return AppConfig(
      appName: 'HiTech Scientific Calculator',
      packageType: PackageType.free,
      adsEnabled: true,
      paidFeaturesEnabled: false,
      featureLimits: featureLimits,
    );
  }

  factory AppConfig.paid({FeatureLimits featureLimits = FeatureLimits.paid}) {
    return AppConfig(
      appName: 'HiTech Scientific Calculator Pro',
      packageType: PackageType.paid,
      adsEnabled: false,
      paidFeaturesEnabled: true,
      featureLimits: featureLimits,
    );
  }

  final String appName;
  final PackageType packageType;
  final bool adsEnabled;
  final bool paidFeaturesEnabled;
  final FeatureLimits featureLimits;
}

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.free());

class FeatureLimits {
  const FeatureLimits({
    this.maxSavedGraphExpressions,
    this.maxHistoryItems,
    this.advancedMatrixToolsEnabled = false,
  }) : assert(
         maxSavedGraphExpressions == null || maxSavedGraphExpressions > 0,
         'maxSavedGraphExpressions must be positive when set.',
       ),
       assert(
         maxHistoryItems == null || maxHistoryItems > 0,
         'maxHistoryItems must be positive when set.',
       );

  static const free = FeatureLimits(
    maxSavedGraphExpressions: 3,
    maxHistoryItems: 100,
  );

  static const paid = FeatureLimits(advancedMatrixToolsEnabled: true);

  final int? maxSavedGraphExpressions;
  final int? maxHistoryItems;
  final bool advancedMatrixToolsEnabled;
}
