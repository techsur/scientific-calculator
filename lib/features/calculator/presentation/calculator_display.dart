import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import 'calculator_state.dart';

class CalculatorDisplay extends ConsumerWidget {
  const CalculatorDisplay({
    required this.state,
    this.compact = false,
    super.key,
  });

  final CalculatorState state;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final isComplex = settings.dataRange == CalculatorDataRange.complex;

    final expression = switch (settings.inputMethod) {
      CalculatorInputMethod.rpn =>
        state.rpnEntry.isEmpty ? '0' : state.rpnEntry,
      _ => state.expression.isEmpty ? '0' : state.expression,
    };

    final secondary = switch (settings.inputMethod) {
      CalculatorInputMethod.classic =>
        state.errorMessage ?? state.evaluatedResult ?? ' ',
      CalculatorInputMethod.rpn =>
        state.errorMessage ??
            (state.rpnStack.isEmpty ? ' ' : state.rpnStack.join('  ')),
      CalculatorInputMethod.expression =>
        state.errorMessage ?? state.livePreview ?? state.evaluatedResult ?? ' ',
    };
    final secondaryColor = state.hasError
        ? Colors.red.shade700
        : Colors.black54;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, compact ? 10 : 14, 22, compact ? 6 : 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0F5),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HeaderRow(
            angleMode: state.angleMode.name.toUpperCase(),
            isComplex: isComplex,
            hasMemory: state.hasMemory,
            shiftActive: state.shiftActive,
          ),
          SingleChildScrollView(
            reverse: true,
            scrollDirection: Axis.horizontal,
            child: Text(
              expression,
              maxLines: 1,
              style: theme.textTheme.displayMedium?.copyWith(
                color: Colors.black,
                fontSize: compact ? 48 : null,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 140),
            child: Text(
              secondary,
              key: ValueKey(secondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                color: secondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.angleMode,
    required this.isComplex,
    required this.hasMemory,
    required this.shiftActive,
  });

  final String angleMode;
  final bool isComplex;
  final bool hasMemory;
  final bool shiftActive;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              [
                if (isComplex) 'CPLX',
                if (hasMemory) 'M',
                if (shiftActive) 'SHIFT',
              ].join('  '),
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Text(
              angleMode,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
