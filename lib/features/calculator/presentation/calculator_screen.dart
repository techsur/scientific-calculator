import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../../monetization/domain/feature_gate.dart';
import '../../monetization/presentation/ad_gate.dart';
import '../../monetization/presentation/adaptive_banner_ad.dart';
import 'calculator_controller.dart';
import 'calculator_display.dart';
import 'calculator_keypad.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  static const routePath = '/calculator';

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showKeyStyleDialog());
  }

  Future<void> _showKeyStyleDialog() async {
    if (!mounted) {
      return;
    }
    final settings = ref.read(settingsControllerProvider);
    if (settings.keyTitleStyleChosen) {
      return;
    }

    final selected = await showDialog<KeyTitleStyle>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _KeyTitleStyleDialog(),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setKeyTitleStyle(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calculatorControllerProvider);
    final featureGate = ref.watch(featureGateProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF4C4C4E),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          final horizontalPadding = isWide ? 14.0 : 0.0;
          final compact = constraints.maxHeight < 720;
          final bannerHeight = featureGate.adsEnabled
              ? (compact ? 72.0 : 88.0)
              : 0.0;
          final keypadHeight = constraints.maxHeight * (compact ? 0.55 : 0.52);
          final displayHeight =
              (constraints.maxHeight - bannerHeight - keypadHeight).clamp(
                168.0,
                compact ? 230.0 : 280.0,
              );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  0,
                  horizontalPadding,
                  0,
                ),
                child: Column(
                  children: [
                    if (featureGate.adsEnabled)
                      SizedBox(
                        height: bannerHeight,
                        child: const Center(
                          child: AdGate(child: AdaptiveBannerAd()),
                        ),
                      ),
                    SizedBox(
                      height: displayHeight,
                      child: CalculatorDisplay(compact: compact, state: state),
                    ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(8, 4, 8, 6),
                        child: CalculatorKeypad(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _KeyTitleStyleDialog extends StatelessWidget {
  const _KeyTitleStyleDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Key Title Style',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Choose your preferred style of key titles:'),
          const SizedBox(height: 18),
          _StyleOption(
            label: 'Algebraic style (operand as variable)',
            preview: 'x²   √x   d/c',
            onTap: () => Navigator.of(context).pop(KeyTitleStyle.algebraic),
          ),
          const SizedBox(height: 18),
          _StyleOption(
            label: 'Box style (operand as placeholder)',
            preview: '□²   √□   ▭/▭',
            onTap: () => Navigator.of(context).pop(KeyTitleStyle.boxed),
          ),
          const SizedBox(height: 20),
          const Text('You can change this setting in Settings / Buttons.'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(KeyTitleStyle.algebraic),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _StyleOption extends StatelessWidget {
  const _StyleOption({
    required this.label,
    required this.preview,
    required this.onTap,
  });

  final String label;
  final String preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.radio_button_unchecked),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Container(
                  color: const Color(0xFF2B2D30),
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    preview,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
