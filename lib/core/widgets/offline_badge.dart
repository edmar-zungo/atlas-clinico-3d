import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

enum OfflineBadgeVariant { teal, indigo }

/// Indicador subtil "100% Offline" ou "Offline" usado no topo dos ecrãs.
class OfflineBadge extends StatelessWidget {
  const OfflineBadge({
    super.key,
    this.label = '100% Offline',
    this.variant = OfflineBadgeVariant.teal,
    this.usePinIcon = false,
  });

  final String label;
  final OfflineBadgeVariant variant;
  final bool usePinIcon;

  @override
  Widget build(BuildContext context) {
    final isIndigo = variant == OfflineBadgeVariant.indigo;
    final bgColor = isIndigo
        ? AppColors.secondaryContainer.withValues(alpha: 0.9)
        : AppColors.primaryContainer.withValues(alpha: 0.9);
    final borderColor = isIndigo
        ? AppColors.secondary.withValues(alpha: 0.4)
        : AppColors.primary.withValues(alpha: 0.4);
    final fgColor = isIndigo
        ? AppColors.onSecondaryContainer
        : AppColors.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            usePinIcon ? Icons.offline_pin_rounded : Icons.check_circle_rounded,
            size: 14,
            color: fgColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
