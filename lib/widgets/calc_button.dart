import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/calc_key.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';

/// One rounded calculator key with a press-scale animation and
/// optional haptic feedback (Settings toggle).
class CalcButton extends StatefulWidget {
  const CalcButton({
    super.key,
    required this.calcKey,
    required this.onPressed,
    this.compact = false,
  });

  final CalcKey calcKey;
  final VoidCallback onPressed;

  /// Smaller text/padding for the scientific pad.
  final bool compact;

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _pressed = false;

  void _handleTap() {
    if (context.read<SettingsProvider>().hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final kind = widget.calcKey.kind;

    final (background, foreground) = switch (kind) {
      CalcKeyKind.number => (scheme.surfaceContainerHigh, scheme.onSurface),
      CalcKeyKind.operator => (
        scheme.primaryContainer,
        isDark ? AppColors.operatorDark : AppColors.operatorLight,
      ),
      CalcKeyKind.action => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      CalcKeyKind.scientific => (
        scheme.surfaceContainer,
        scheme.onSurfaceVariant,
      ),
      CalcKeyKind.equals => (scheme.primary, scheme.onPrimary),
    };

    final isAc = widget.calcKey.label == 'AC';

    return Semantics(
      button: true,
      label: widget.calcKey.semanticsLabel ?? widget.calcKey.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isAc ? scheme.errorContainer : background,
              borderRadius: BorderRadius.circular(widget.compact ? 16 : 22),
              boxShadow: kind == CalcKeyKind.equals
                  ? [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  widget.calcKey.label,
                  style: TextStyle(
                    fontSize: widget.compact ? 17 : 24,
                    fontWeight: kind == CalcKeyKind.number
                        ? FontWeight.w500
                        : FontWeight.w700,
                    color: isAc ? scheme.onErrorContainer : foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
