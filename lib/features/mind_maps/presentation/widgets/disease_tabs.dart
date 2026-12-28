import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Barra de separadores segmentada (Mapa Mental, Sintomas, Diagnóstico, Tratamento)
/// conforme o ecrã 3 do Google Stitch.
class DiseaseTabs extends StatelessWidget {
  const DiseaseTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const labels = [
    'Mapa Mental',
    'Sintomas',
    'Diagnóstico',
    'Tratamento',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isActive = index == selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: isActive
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
