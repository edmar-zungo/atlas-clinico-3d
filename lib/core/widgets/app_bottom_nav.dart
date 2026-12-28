import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Barra de navegação inferior flutuante com 4 destinos principais:
/// Atlas 3D, Mapas, Fármacos (destaque Índigo) e Revisão.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(
      label: 'Atlas 3D',
      icon: Icons.accessibility_new_rounded,
      activeColor: AppColors.primary,
    ),
    _NavItem(
      label: 'Mapas',
      icon: Icons.account_tree_outlined,
      activeIcon: Icons.account_tree_rounded,
      activeColor: AppColors.primary,
    ),
    _NavItem(
      label: 'Fármacos',
      icon: Icons.medication_outlined,
      activeIcon: Icons.medication_rounded,
      activeColor: AppColors.secondary,
    ),
    _NavItem(
      label: 'Revisão',
      icon: Icons.style_outlined,
      activeIcon: Icons.style_rounded,
      activeColor: AppColors.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final color =
                  isSelected ? item.activeColor : AppColors.onSurfaceVariant;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? (item.activeIcon ?? item.icon) : item.icon,
                          size: 22,
                          color: color,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: color,
                                fontSize: 11,
                                fontWeight:
                                    isSelected ? FontWeight.w700 : FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.activeColor,
  });

  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final Color activeColor;
}
