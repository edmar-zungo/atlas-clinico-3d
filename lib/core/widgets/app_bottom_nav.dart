import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Barra de navegação inferior fixa e sóbria (sem cápsula flutuante sobre conteúdo).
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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final color =
                  isSelected ? item.activeColor : AppColors.onSurfaceVariant;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Icon(
                          isSelected
                              ? (item.activeIcon ?? item.icon)
                              : item.icon,
                          size: 21,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: color,
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                      ),
                    ],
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
