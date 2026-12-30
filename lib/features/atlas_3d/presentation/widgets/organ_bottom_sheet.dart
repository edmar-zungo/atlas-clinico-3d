import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/clinical_providers.dart';
import '../../../../core/utils/clinical_icons.dart';
import '../../../mind_maps/domain/disease_model.dart';
import '../../domain/organ_model.dart';
import 'organ_3d_inspector_sheet.dart';

/// Ecrã 2: Bottom Sheet modal do órgão selecionado.
/// Aberto com `useRootNavigator: true` para ficar sempre acima da barra de navegação
/// e com `DraggableScrollableSheet` para leitura completa sem cortes.
class OrganBottomSheet extends ConsumerWidget {
  const OrganBottomSheet({
    super.key,
    required this.organ,
  });

  final OrganModel organ;

  static Future<void> show(BuildContext context, OrganModel organ) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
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

    final relatedDrugIds = <String>{};
    for (final d in relatedDiseases) {
      for (final tx in d.tratamento) {
        if (tx.farmacoId != null) {
          relatedDrugIds.add(tx.farmacoId!);
        }
      }
    }

    final textTheme = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.68,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (ctx, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppColors.outline, width: 1),
              left: BorderSide(color: AppColors.outline, width: 1),
              right: BorderSide(color: AppColors.outline, width: 1),
            ),
          ),
          child: Column(
            children: [
              // Drag Handle + Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outline,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            clinicalIconFromName(organ.icone),
                            color: AppColors.onPrimaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(organ.nome, style: textTheme.headlineLarge),
                              const SizedBox(height: 2),
                              Text(
                                organ.sistemaLabel,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(studyStateProvider.notifier)
                              .toggleFavoriteOrgan(organ.id),
                          tooltip: isFavorite
                              ? 'Remover dos favoritos'
                              : 'Guardar nos favoritos',
                          icon: Icon(
                            isFavorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isFavorite
                                ? AppColors.primary
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: 'Fechar',
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.outline),

              // Scrollable Body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(context).padding.bottom + 24,
                  ),
                  children: [
                    if (organ.resumo.isNotEmpty) ...[
                      Text(
                        organ.resumo,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Real Dynamic Stats Row + Botão Inspecionar 3D 360°
                    Row(
                      children: [
                        Expanded(
                          child: _StatPill(
                            icon: Icons.account_tree_rounded,
                            iconColor: AppColors.primary,
                            label: relatedDiseases.length == 1
                                ? '1 Doença'
                                : '${relatedDiseases.length} Doenças',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatPill(
                            icon: Icons.medication_rounded,
                            iconColor: AppColors.secondary,
                            label: relatedDrugIds.length == 1
                                ? '1 Fármaco'
                                : '${relatedDrugIds.length} Fármacos',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Organ3DInspectorSheet.show(
                          context,
                          organ: organ,
                          onOpenMaps: () =>
                              OrganBottomSheet.show(context, organ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onPrimaryContainer,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.threed_rotation_rounded, size: 18),
                      label: Text(
                        'Inspecionar ${organ.nome} em 3D (360°)',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Disease List Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mapas Clínicos',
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
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DiseasePreviewCard(
                          disease: disease,
                          isStudied: studyState.studiedDiseaseIds
                              .contains(disease.id),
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
            ],
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurface,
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
    required this.isStudied,
    required this.onTap,
  });

  final DiseaseModel disease;
  final bool isStudied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isUrgent = disease.urgencia;

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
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
                  borderRadius: BorderRadius.circular(10),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            disease.nome,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        if (isStudied) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                        if (isUrgent) ...[
                          const SizedBox(width: 6),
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
