import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../app/app_config.dart';

class AdsService {
  const AdsService(this.config);

  final AppConfig config;

  Future<InitializationStatus?> initialize() async {
    if (!config.adsEnabled) {
      return null;
    }
    try {
      return await MobileAds.instance.initialize();
    } catch (_) {
      return null;
    }
  }

  static const testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
}
