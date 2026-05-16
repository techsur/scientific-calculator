import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

enum CalculatorButtonTone { digit, operator, function, danger, result }

class CalculatorButton extends ConsumerWidget {
  const CalculatorButton({
    required this.label,
    required this.onPressed,
    this.tone = CalculatorButtonTone.digit,
    this.overline,
    this.icon,
    this.compact = false,
    this.active = false,
    super.key,
  });

  final String label;
  final String? overline;
  final IconData? icon;
  final bool compact;
  final bool active;
  final VoidCallback onPressed;
  final CalculatorButtonTone tone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = active
        ? (const Color(0xFF0F6B74), const Color(0xFFEFFBFF))
        : _colorsFor(theme.colorScheme);

    return Column(
      children: [
        SizedBox(
          height: compact ? 12 : 18,
          child: Center(
            child: Text(
              overline ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.46),
                fontSize: compact ? 10 : 13,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
        Expanded(
          child: Tooltip(
            message: label,
            child: SizedBox.expand(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.$1,
                  foregroundColor: colors.$2,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  if (ref.read(hapticFeedbackEnabledProvider)) {
                    HapticFeedback.selectionClick();
                  }
                  onPressed();
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 6),
                    child: icon == null
                        ? Text(
                            label,
                            style: TextStyle(
                              fontSize: tone == CalculatorButtonTone.digit
                                  ? (compact ? 22 : 28)
                                  : (compact ? 15 : 18),
                              fontWeight: tone == CalculatorButtonTone.digit
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          )
                        : Icon(icon, size: compact ? 18 : 22),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  (Color, Color) _colorsFor(ColorScheme scheme) {
    return switch (tone) {
      CalculatorButtonTone.digit => (
        const Color(0xFF121417),
        const Color(0xFFE8EDF4),
      ),
      CalculatorButtonTone.operator => (const Color(0xFF7C7F82), Colors.white),
      CalculatorButtonTone.function => (
        const Color(0xFFCED5DE),
        const Color(0xFF20242A),
      ),
      CalculatorButtonTone.danger => (
        const Color(0xFFF2A93B),
        const Color(0xFF1F1A12),
      ),
      CalculatorButtonTone.result => (const Color(0xFF6A6D70), Colors.white),
    };
  }
}
