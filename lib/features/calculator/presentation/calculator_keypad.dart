import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_config.dart';
import '../../history/presentation/history_screen.dart';
import '../../monetization/domain/feature_gate.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_screen.dart';
import 'calculator_button.dart';
import 'calculator_controller.dart';

class CalculatorKeypad extends ConsumerWidget {
  const CalculatorKeypad({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorControllerProvider);
    final controller = ref.read(calculatorControllerProvider.notifier);
    final config = ref.watch(appConfigProvider);
    final featureGate = ref.watch(featureGateProvider);
    VoidCallback action(VoidCallback primary, {VoidCallback? shifted}) {
      return () {
        final shiftActive = ref.read(calculatorControllerProvider).shiftActive;
        if (shiftActive && shifted != null) {
          shifted();
        } else {
          primary();
        }
        if (shiftActive) {
          controller.clearShift();
        }
      };
    }

    final keys = <_CalculatorKey>[
      _CalculatorKey(
        'SHIFT',
        controller.toggleShift,
        CalculatorButtonTone.function,
      ),
      _CalculatorKey(
        'MENU',
        () => _showAppMenu(context, ref: ref, config: config),
        CalculatorButtonTone.function,
      ),
      _CalculatorKey('◀', controller.delete, CalculatorButtonTone.function),
      _CalculatorKey('▶', () {}, CalculatorButtonTone.function),
      _CalculatorKey.icon(
        'DEL',
        Icons.backspace,
        controller.delete,
        CalculatorButtonTone.danger,
      ),
      _CalculatorKey('AC', controller.clear, CalculatorButtonTone.danger),
      _CalculatorKey(
        'DRG',
        controller.toggleAngleMode,
        CalculatorButtonTone.function,
        overline: 'DRG',
      ),
      _CalculatorKey(
        'x⇔E',
        () {},
        CalculatorButtonTone.function,
        overline: 'FSE',
      ),
      _CalculatorKey(
        '[▦]',
        () => _showMatrixToolsDialog(context, featureGate),
        CalculatorButtonTone.function,
        overline: 'MTRX',
      ),
      _CalculatorKey('Σ', () {}, CalculatorButtonTone.function, overline: 'Π'),
      _CalculatorKey(
        '∫dx',
        () {},
        CalculatorButtonTone.function,
        overline: 'd/dx',
      ),
      _CalculatorKey.icon(
        'camera',
        Icons.camera_alt,
        () {},
        CalculatorButtonTone.function,
        overline: 'logₓy',
      ),
      _CalculatorKey.constant('π', controller, overline: 'hyp'),
      _CalculatorKey(
        'sin',
        action(
          () => controller.inputFunction('sin'),
          shifted: () => controller.inputFunction('asin'),
        ),
        CalculatorButtonTone.function,
        overline: 'sin⁻¹',
      ),
      _CalculatorKey(
        'cos',
        action(
          () => controller.inputFunction('cos'),
          shifted: () => controller.inputFunction('acos'),
        ),
        CalculatorButtonTone.function,
        overline: 'cos⁻¹',
      ),
      _CalculatorKey(
        'tan',
        action(
          () => controller.inputFunction('tan'),
          shifted: () => controller.inputFunction('atan'),
        ),
        CalculatorButtonTone.function,
        overline: 'tan⁻¹',
      ),
      _CalculatorKey.constant('i', controller, overline: '∠'),
      _CalculatorKey.constant('e', controller),
      _CalculatorKey(
        'x⁻¹',
        () => controller.inputToken('^(-1)'),
        CalculatorButtonTone.function,
        overline: 'lim',
      ),
      _CalculatorKey(
        'x²',
        action(
          () => controller.inputToken('^2'),
          shifted: () => controller.inputToken('^3'),
        ),
        CalculatorButtonTone.function,
        overline: 'x³',
      ),
      _CalculatorKey(
        'sqrt',
        action(
          () => controller.inputFunction('sqrt'),
          shifted: () => controller.inputToken('^(1÷3)'),
        ),
        CalculatorButtonTone.function,
        overline: '³√x',
      ),
      _CalculatorKey(
        'xʸ',
        () => controller.inputOperator('^'),
        CalculatorButtonTone.function,
        overline: 'ʸ√x',
      ),
      _CalculatorKey(
        'log',
        action(
          () => controller.inputFunction('log'),
          shifted: () => controller.inputToken('10^('),
        ),
        CalculatorButtonTone.function,
        overline: '10ˣ',
      ),
      _CalculatorKey(
        'ln',
        action(
          () => controller.inputFunction('ln'),
          shifted: () => controller.inputToken('e^('),
        ),
        CalculatorButtonTone.function,
        overline: 'eˣ',
      ),
      _CalculatorKey(
        'D°M′S',
        controller.convertToDms,
        CalculatorButtonTone.function,
        overline: 'STAT',
      ),
      _CalculatorKey(
        'd/c',
        controller.convertToFraction,
        CalculatorButtonTone.function,
        overline: 'a b/c',
      ),
      _CalculatorKey(
        'X',
        () => controller.inputToken('x'),
        CalculatorButtonTone.function,
        overline: 'Y',
      ),
      _CalculatorKey(
        'XY,M',
        () => context.go(HistoryScreen.routePath),
        CalculatorButtonTone.function,
        overline: 'HISTORY',
      ),
      _CalculatorKey(
        'MR',
        action(controller.recallMemory, shifted: controller.addToMemory),
        CalculatorButtonTone.function,
        overline: 'M+',
      ),
      _CalculatorKey(
        'x→M',
        action(controller.storeMemory, shifted: controller.subtractFromMemory),
        CalculatorButtonTone.function,
        overline: 'M−',
      ),
      _CalculatorKey.digit('7', controller, overline: 'CPLX'),
      _CalculatorKey.digit('8', controller, overline: '∞'),
      _CalculatorKey.digit('9', controller, overline: '123'),
      _CalculatorKey(
        '(',
        action(
          () => controller.inputOperator('('),
          shifted: controller.inputPercent,
        ),
        CalculatorButtonTone.operator,
        overline: '%',
      ),
      _CalculatorKey.operator(')', controller, overline: 'mod'),
      _CalculatorKey.operator('÷', controller),
      _CalculatorKey(
        '4',
        action(
          () => controller.inputDigit('4'),
          shifted: controller.inputFactorial,
        ),
        CalculatorButtonTone.digit,
        overline: 'n!',
      ),
      _CalculatorKey.digit('5', controller, overline: 'nCr'),
      _CalculatorKey.digit('6', controller, overline: 'nPr'),
      _CalculatorKey.operator('×', controller, overline: '▸BIN'),
      _CalculatorKey.operator('÷', controller, overline: '▸OCT'),
      _CalculatorKey.operator('-', controller),
      _CalculatorKey.digit('1', controller, overline: 'CNST'),
      _CalculatorKey.digit('2', controller, overline: 'CONV'),
      _CalculatorKey(
        '3',
        action(
          () => controller.inputDigit('3'),
          shifted: () => controller.inputFunction('abs'),
        ),
        CalculatorButtonTone.digit,
        overline: 'abs',
      ),
      _CalculatorKey.operator('+', controller, overline: '▸DEC'),
      _CalculatorKey.operator('-', controller, overline: '▸HEX'),
      _CalculatorKey.operator('+', controller),
      _CalculatorKey.digit('0', controller, overline: 'OTHER'),
      _CalculatorKey(
        '.',
        action(
          () => controller.inputDigit('.'),
          shifted: controller.inputRandom,
        ),
        CalculatorButtonTone.digit,
        overline: 'ran#',
      ),
      _CalculatorKey(
        '±',
        action(controller.toggleSign, shifted: controller.inputAnswer),
        CalculatorButtonTone.digit,
        overline: 'Ans',
      ),
      _CalculatorKey(
        'EXP',
        () => controller.inputToken('*10^'),
        CalculatorButtonTone.digit,
        overline: 'EXP SI',
      ),
      _CalculatorKey(
        '✓',
        () => controller.evaluate(),
        CalculatorButtonTone.result,
        overline: '=,<,>',
      ),
      _CalculatorKey.operator('=', controller),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisCount = 6;
        final rowCount = (keys.length / crossAxisCount).ceil();
        final compact = constraints.maxHeight < 430;
        final spacing = constraints.maxWidth >= 520
            ? 7.0
            : (compact ? 3.0 : 5.0);
        final tileWidth =
            (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
            crossAxisCount;
        final tileHeight =
            (constraints.maxHeight - (spacing * (rowCount - 1))) / rowCount;
        final childAspectRatio = tileWidth / tileHeight.clamp(32.0, 80.0);

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: keys.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final key = keys[index];
            return CalculatorButton(
              label: key.label,
              overline: key.overline,
              icon: key.icon,
              tone: key.tone,
              compact: compact,
              active: key.label == 'SHIFT' && state.shiftActive,
              onPressed: key.onPressed,
            );
          },
        );
      },
    );
  }

  void _showAppMenu(
    BuildContext context, {
    required WidgetRef ref,
    required AppConfig config,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 8),
            children: [
              _MenuAction(
                icon: Icons.tune,
                label: 'Mode',
                onTap: () => _showCalculatorModeDialog(
                  sheetContext,
                  parentContext: context,
                  ref: ref,
                ),
              ),
              _MenuAction(
                icon: Icons.phone_android,
                label: 'Layout',
                onTap: () => _showInfoDialog(
                  sheetContext,
                  title: 'Layout',
                  message: 'Layout switching will be added soon.',
                ),
              ),
              _MenuDestination(
                icon: Icons.format_paint_outlined,
                label: 'Theme',
                routePath: SettingsScreen.routePath,
                parentContext: context,
              ),
              _MenuDestination(
                icon: Icons.settings,
                label: 'Settings',
                routePath: SettingsScreen.routePath,
                parentContext: context,
              ),
              const Divider(height: 12),
              _MenuDestination(
                icon: Icons.history,
                label: 'History',
                routePath: HistoryScreen.routePath,
                parentContext: context,
              ),
              const Divider(height: 12),
              _MenuAction(
                icon: Icons.assistant_outlined,
                label: 'Quick Tour',
                onTap: () => _showInfoDialog(
                  sheetContext,
                  title: 'Quick Tour',
                  message: 'A quick tour will be added soon.',
                ),
              ),
              _MenuAction(
                icon: Icons.help_outline,
                label: 'Help',
                onTap: () => _showInfoDialog(
                  sheetContext,
                  title: 'Help',
                  message: 'Help content will be added soon.',
                ),
              ),
              const Divider(height: 12),
              _MenuAction(
                icon: Icons.star_outline,
                label: 'About',
                onTap: () => _showInfoDialog(
                  sheetContext,
                  title: 'About',
                  message: 'HiTech Scientific Calculator\nVersion 1.0.0',
                ),
              ),
              if (config.packageType == PackageType.free)
                _MenuAction(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Go Premium',
                  onTap: () => _showInfoDialog(
                    sheetContext,
                    title: 'Go Premium',
                    message:
                        'Premium upgrade flow will be added soon.\n\nFor now, install the paid flavor build to remove ads.',
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showMatrixToolsDialog(BuildContext context, FeatureGate featureGate) {
    final lockedMessage = featureGate.lockedMessage(
      GatedFeature.advancedMatrixTools,
    );
    _showPlainInfoDialog(
      context,
      title: 'Matrix Tools',
      message: lockedMessage ?? 'Matrix tools will be added soon.',
    );
  }

  Future<void> _showCalculatorModeDialog(
    BuildContext bottomSheetContext, {
    required BuildContext parentContext,
    required WidgetRef ref,
  }) async {
    Navigator.of(bottomSheetContext).pop();

    final current = ref.read(settingsControllerProvider);
    var inputMethod = current.inputMethod;
    var dataRange = current.dataRange;

    final applied = await showDialog<bool>(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Calculator Mode',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _DialogSectionHeader('INPUT METHOD'),
                    RadioGroup<CalculatorInputMethod>(
                      groupValue: inputMethod,
                      onChanged: (v) => setState(() => inputMethod = v!),
                      child: Column(
                        children: const [
                          _InputMethodTile(
                            value: CalculatorInputMethod.classic,
                            title: 'Classic',
                            subtitle: 'Traditional one-line display',
                          ),
                          _InputMethodTile(
                            value: CalculatorInputMethod.expression,
                            title: 'Expression',
                            subtitle:
                                'Two-line display with expression and result',
                          ),
                          _InputMethodTile(
                            value: CalculatorInputMethod.rpn,
                            title: 'RPN',
                            subtitle: 'Reverse Polish notation',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _DialogSectionHeader('DATA RANGE'),
                    RadioGroup<CalculatorDataRange>(
                      groupValue: dataRange,
                      onChanged: (v) => setState(() => dataRange = v!),
                      child: const Column(
                        children: [
                          RadioListTile<CalculatorDataRange>(
                            value: CalculatorDataRange.real,
                            title: Text('Real'),
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          RadioListTile<CalculatorDataRange>(
                            value: CalculatorDataRange.complex,
                            title: Text('Complex'),
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('CANCEL'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );

    if (applied != true) {
      return;
    }

    final controller = ref.read(settingsControllerProvider.notifier);
    await controller.setInputMethod(inputMethod);
    await controller.setDataRange(dataRange);
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    Navigator.of(context).pop();
    _showPlainInfoDialog(context, title: title, message: message);
  }

  void _showPlainInfoDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _MenuDestination extends StatelessWidget {
  const _MenuDestination({
    required this.icon,
    required this.label,
    required this.routePath,
    required this.parentContext,
  });

  final IconData icon;
  final String label;
  final String routePath;
  final BuildContext parentContext;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.of(context).pop();
        parentContext.go(routePath);
      },
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(leading: Icon(icon), title: Text(label), onTap: onTap);
  }
}

class _DialogSectionHeader extends StatelessWidget {
  const _DialogSectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          const Divider(height: 1),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _InputMethodTile extends StatelessWidget {
  const _InputMethodTile({
    required this.value,
    required this.title,
    required this.subtitle,
  });

  final CalculatorInputMethod value;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<CalculatorInputMethod>(
      value: value,
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      secondary: Container(
        width: 44,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          border: Border.all(color: Colors.black12),
        ),
        child: const Icon(Icons.calculate_outlined, size: 18),
      ),
    );
  }
}

class _CalculatorKey {
  const _CalculatorKey(
    this.label,
    this.onPressed,
    this.tone, {
    this.icon,
    this.overline,
  });

  factory _CalculatorKey.icon(
    String label,
    IconData icon,
    VoidCallback onPressed,
    CalculatorButtonTone tone, {
    String? overline,
  }) {
    return _CalculatorKey(
      label,
      onPressed,
      tone,
      icon: icon,
      overline: overline,
    );
  }

  factory _CalculatorKey.digit(
    String value,
    CalculatorController controller, {
    String? overline,
  }) {
    return _CalculatorKey(
      value,
      () => controller.inputDigit(value),
      CalculatorButtonTone.digit,
      overline: overline,
    );
  }

  factory _CalculatorKey.operator(
    String value,
    CalculatorController controller, {
    String? overline,
  }) {
    return _CalculatorKey(
      value,
      () => controller.inputOperator(value),
      CalculatorButtonTone.operator,
      overline: overline,
    );
  }

  factory _CalculatorKey.constant(
    String value,
    CalculatorController controller, {
    String? overline,
  }) {
    return _CalculatorKey(
      value,
      () => controller.inputConstant(value),
      CalculatorButtonTone.function,
      overline: overline,
    );
  }

  final String label;
  final String? overline;
  final IconData? icon;
  final VoidCallback onPressed;
  final CalculatorButtonTone tone;
}
