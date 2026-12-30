import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class SystemFilterOption {
  const SystemFilterOption({required this.id, required this.label});
  final String id;
  final String label;
}

/// Chips deslizáveis de filtro para os 9 sistemas completos do corpo humano.
class SystemFilterChips extends StatelessWidget {
  const SystemFilterChips({
    super.key,
    required this.selectedSystem,
    required this.onSelected,
  });

  final String selectedSystem;
  final ValueChanged<String> onSelected;

  static const options = [
    SystemFilterOption(id: 'todos', label: 'Todos'),
    SystemFilterOption(id: 'cardiovascular', label: 'Cardiovascular'),
    SystemFilterOption(id: 'respiratorio', label: 'Respiratório'),
    SystemFilterOption(id: 'digestivo', label: 'Digestivo'),
    SystemFilterOption(id: 'nervoso', label: 'Nervoso'),
    SystemFilterOption(id: 'urinario', label: 'Urinário'),
    SystemFilterOption(id: 'endocrino', label: 'Endócrino'),
    SystemFilterOption(id: 'esqueletico', label: 'Musculoesquelético'),
    SystemFilterOption(id: 'reprodutor', label: 'Reprodutor'),
    SystemFilterOption(id: 'imunitario', label: 'Imunitário'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isActive = option.id == selectedSystem;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(option.id),
              borderRadius: BorderRadius.circular(9999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.surfaceContainerLow.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(9999),
                  border: isActive
                      ? null
                      : Border.all(color: AppColors.outline, width: 1),
                ),
                child: Text(
                  option.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isActive
                            ? AppColors.onPrimary
                            : AppColors.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
