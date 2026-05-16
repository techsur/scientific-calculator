import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_config.dart';

enum GatedFeature { graphExpressions, calculationHistory, advancedMatrixTools }

class FeatureGate {
  const FeatureGate(this.config);

  final AppConfig config;

  bool get adsEnabled => config.adsEnabled;

  int? get maxSavedGraphExpressions {
    if (config.paidFeaturesEnabled) {
      return null;
    }
    return config.featureLimits.maxSavedGraphExpressions;
  }

  int? get maxHistoryItems {
    if (config.paidFeaturesEnabled) {
      return null;
    }
    return config.featureLimits.maxHistoryItems;
  }

  bool get advancedMatrixToolsEnabled {
    return config.paidFeaturesEnabled ||
        config.featureLimits.advancedMatrixToolsEnabled;
  }

  bool canSaveGraphExpression(int currentSavedCount) {
    final max = maxSavedGraphExpressions;
    return max == null || currentSavedCount < max;
  }

  String? graphExpressionLockMessage(int currentSavedCount) {
    if (canSaveGraphExpression(currentSavedCount)) {
      return null;
    }
    final max = maxSavedGraphExpressions!;
    return 'Free version saves up to $max graph expressions. Install Pro to save more.';
  }

  bool canUse(GatedFeature feature) {
    if (config.paidFeaturesEnabled) {
      return true;
    }

    return switch (feature) {
      GatedFeature.graphExpressions => true,
      GatedFeature.calculationHistory => true,
      GatedFeature.advancedMatrixTools => advancedMatrixToolsEnabled,
    };
  }

  String? lockedMessage(GatedFeature feature) {
    if (canUse(feature)) {
      return null;
    }

    return switch (feature) {
      GatedFeature.graphExpressions => null,
      GatedFeature.calculationHistory => null,
      GatedFeature.advancedMatrixTools =>
        'Matrix tools are reserved for Pro. Install Pro to unlock advanced matrix workflows when they ship.',
    };
  }
}

final featureGateProvider = Provider<FeatureGate>((ref) {
  return FeatureGate(ref.watch(appConfigProvider));
});
