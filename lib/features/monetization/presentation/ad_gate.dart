import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/feature_gate.dart';

class AdGate extends ConsumerWidget {
  const AdGate({required this.child, this.placeholder, super.key});

  final Widget child;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featureGate = ref.watch(featureGateProvider);
    if (!featureGate.adsEnabled) {
      return placeholder ?? const SizedBox.shrink();
    }
    return child;
  }
}
