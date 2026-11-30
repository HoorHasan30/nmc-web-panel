import 'package:flutter/material.dart';

enum AppButtonType { filled, outlined }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final bool loading;
  final IconData? icon;
  final Color? color;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.filled,
    this.loading = false,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFilled = type == AppButtonType.filled;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    final mainColor = color ?? scheme.primary;

    final ButtonStyle style = isFilled
        ? ElevatedButton.styleFrom(
            backgroundColor: mainColor, // fill color
            foregroundColor: scheme.onPrimary, // text and icon color
            disabledBackgroundColor: mainColor.withValues(alpha: 0.4),
            disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.8),
            minimumSize: const Size.fromHeight(44),
            shape: shape,
            elevation: 0,
          )
        : OutlinedButton.styleFrom(
            foregroundColor: mainColor, // text and icon color
            disabledForegroundColor: mainColor.withValues(alpha: 0.4),
            side: BorderSide(color: mainColor, width: 1.5), // border
            minimumSize: const Size.fromHeight(44),
            shape: shape,
          );

    final child = loading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isFilled ? scheme.onPrimary : mainColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          );

    // disable the btn on loading
    final action = loading ? null : onPressed;

    return isFilled
        ? ElevatedButton(onPressed: action, style: style, child: child)
        : OutlinedButton(onPressed: action, style: style, child: child);
  }
}
