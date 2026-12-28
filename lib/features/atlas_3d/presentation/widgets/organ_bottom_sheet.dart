import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/clinical_providers.dart';
import '../../../../core/utils/clinical_icons.dart';
import '../../../mind_maps/domain/disease_model.dart';
import '../../domain/organ_model.dart';

/// Ecrã 2 (Stitch): Bottom Sheet expandido de pré-visualização do órgão selecionado
/// com estatísticas rápidas e lista de Mapas Clínicos Principais.
class OrganBottomSheet extends ConsumerWidget {
  const OrganBottomSheet({
    super.key,
    required this.organ,
  });

  final OrganModel organ;

  static Future<void> show(BuildContext context, OrganModel organ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.surface.withValues(alpha: 0.72),
      builder: (_) => OrganBottomSheet(organ: organ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allDiseases = ref.watch(diseasesProvider);
    final studyState = ref.watch(studyStateProvider);
    final isFavorite = studyState.favoriteOrganIds.contains(organ.id);

    final relatedDiseases = allDiseases
        .where(
          (d) =>
              organ.doencasIds.contains(d.id) ||
              d.orgaosRelacionados.contains(organ.id),
        )
        .toList();

    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.outline, width: 1),
          left: BorderSide(color: AppColors.outline, width: 1),
          right: BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Organ Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Icon(
                    clinicalIconFromName(organ.icone),
                    color: AppColors.onPrimaryContainer,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        organ.nome,
                        style: textTheme.displayMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        organ.sistemaLabel,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => ref
                      .read(studyStateProvider.notifier)
                      .toggleFavoriteOrgan(organ.id),
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Icon(
                      isFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isFavorite
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Quick Stats Row (3 compact glass pills)
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    icon: Icons.account_tree_rounded,
                    iconColor: AppColors.primary,
                    label: '${organ.totalDoencas} Doenças',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatPill(
                    icon: Icons.medication_rounded,
                    iconColor: AppColors.secondary,
                    label: '${organ.totalFarmacos} Fármacos',
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _StatPill(
                    icon: Icons.offline_pin_rounded,
                    iconColor: AppColors.onPrimaryContainer,
                    label: 'Offline',
                    highlighted: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Disease List Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mapas Clínicos Principais',
                  style: textTheme.titleMedium,
                ),
                Text(
                  'Tocar para abrir',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...relatedDiseases.map(
              (disease) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DiseasePreviewCard(
                  disease: disease,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push('/mind-map/${disease.id}');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primaryContainer.withValues(alpha: 0.65)
            : AppColors.surfaceContainer.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: highlighted
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.outline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: highlighted
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurface,
                    fontSize: 11.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiseasePreviewCard extends StatelessWidget {
  const _DiseasePreviewCard({
    required this.disease,
    required this.onTap,
  });

  final DiseaseModel disease;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isUrgent = disease.urgencia;
    final dotColor = isUrgent
        ? AppColors.coralRed
        : (disease.severidade == 'leve'
            ? AppColors.clinicalTeal
            : AppColors.clinicalAmber);

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUrgent
                      ? AppColors.errorContainer
                      : AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  clinicalIconFromName(disease.icone),
                  size: 20,
                  color: isUrgent
                      ? AppColors.onErrorContainer
                      : AppColors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                disease.nome,
                                style: textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        if (isUrgent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              'Urgência',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.onErrorContainer,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      disease.subtitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
