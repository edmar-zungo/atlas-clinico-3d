import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/clinical_icons.dart';
import '../../domain/disease_model.dart';

/// Fluxograma/Mapa Mental vertical interativo com nó principal, linha conectora
/// luminosa e cartões de ramos codificados por cor clínica (Teal, Amber, Coral, Indigo).
class InteractiveNodeTree extends StatelessWidget {
  const InteractiveNodeTree({
    super.key,
    required this.disease,
  });

  final DiseaseModel disease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // Root Node
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hub_rounded,
                  color: AppColors.onPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nó Principal',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      disease.noPrincipal,
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              Text(
                '${disease.ramos.length} ramos',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        // Glowing vertical connector
        Container(
          width: 2,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.65),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.45),
                blurRadius: 8,
              ),
            ],
          ),
        ),

        // Branches
        ...List.generate(disease.ramos.length, (index) {
          final branch = disease.ramos[index];
          final isLast = index == disease.ramos.length - 1;
          return _BranchRow(branch: branch, isLast: isLast);
        }),
      ],
    );
  }
}

class _BranchRow extends StatelessWidget {
  const _BranchRow({
    required this.branch,
    required this.isLast,
  });

  final MindMapBranch branch;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = _branchColors(branch.cor);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Dot & Connector
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: style.dotColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: style.dotColor.withValues(alpha: 0.45),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.outline,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Branch Card
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: style.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: style.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        branch.titulo,
                        style: textTheme.labelMedium?.copyWith(
                          color: style.titleColor,
                        ),
                      ),
                      Icon(
                        clinicalIconFromName(branch.icone),
                        size: 18,
                        color: style.titleColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    branch.descricao,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _BranchStyle _branchColors(String colorKey) {
    return switch (colorKey) {
      'amber' => const _BranchStyle(
          dotColor: AppColors.clinicalAmber,
          titleColor: AppColors.warning,
          cardBg: AppColors.surfaceContainer,
          borderColor: AppColors.outline,
        ),
      'coral' => _BranchStyle(
          dotColor: AppColors.coralRed,
          titleColor: AppColors.onErrorContainer,
          cardBg: AppColors.errorContainer.withValues(alpha: 0.38),
          borderColor: AppColors.coralRed.withValues(alpha: 0.5),
        ),
      'indigo' => _BranchStyle(
          dotColor: AppColors.pharmaIndigo,
          titleColor: AppColors.onSecondaryContainer,
          cardBg: AppColors.secondaryContainer.withValues(alpha: 0.35),
          borderColor: AppColors.pharmaIndigo.withValues(alpha: 0.5),
        ),
      _ => const _BranchStyle(
          dotColor: AppColors.clinicalTeal,
          titleColor: AppColors.primary,
          cardBg: AppColors.surfaceContainer,
          borderColor: AppColors.outline,
        ),
    };
  }
}

class _BranchStyle {
  const _BranchStyle({
    required this.dotColor,
    required this.titleColor,
    required this.cardBg,
    required this.borderColor,
  });

  final Color dotColor;
  final Color titleColor;
  final Color cardBg;
  final Color borderColor;
}
