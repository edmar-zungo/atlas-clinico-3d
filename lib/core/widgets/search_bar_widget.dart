import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Barra de pesquisa em pílula com estética Glassmorphism.
/// Pode atuar como botão de navegação (readOnly + onTap) ou campo editável instantâneo.
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onTap,
    this.onClear,
    this.readOnly = false,
    this.autofocus = false,
    this.accentColor = AppColors.primary,
    this.isHighlighted = false,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final bool readOnly;
  final bool autofocus;
  final Color accentColor;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasText = controller?.text.isNotEmpty ?? false;

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.surfaceContainer
            : AppColors.surfaceContainerLow.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: isHighlighted ? accentColor : AppColors.outline,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 18,
            color: isHighlighted ? accentColor : AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: readOnly
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        hintText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : TextField(
                    controller: controller,
                    autofocus: autofocus,
                    onChanged: onChanged,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                    cursorColor: accentColor,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
          ),
          if (!readOnly && hasText && onClear != null)
            IconButton(
              onPressed: onClear,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              tooltip: 'Limpar pesquisa',
            ),
        ],
      ),
    );
  }
}
