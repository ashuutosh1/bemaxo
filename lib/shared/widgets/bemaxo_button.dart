import 'package:flutter/material.dart';

class BemaxoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;

  const BemaxoButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme; // Variable is now used below!

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              // Use the theme's color instead of hardcoded Colors.white
              color: isOutlined ? colors.primary : colors.onPrimary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 6),
              ],
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: isOutlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onTap, // Disable while loading
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.primary), // Use theme primary
              ),
              child: child,
            )
          : FilledButton(
              onPressed: isLoading ? null : onTap, // Disable while loading
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary, // Use theme primary
                foregroundColor: colors.onPrimary,
              ),
              child: child,
            ),
    );
  }
}
