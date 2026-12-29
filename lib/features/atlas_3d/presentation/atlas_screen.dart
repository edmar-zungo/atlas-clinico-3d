import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/search_bar_widget.dart';
import '../domain/organ_model.dart';
import 'widgets/body_viewer_3d.dart';
import 'widgets/organ_bottom_sheet.dart';
import 'widgets/system_filter_chips.dart';

/// Ecrã 1: Atlas 3D — Explorador de Anatomia Humana.
class AtlasScreen extends ConsumerStatefulWidget {
  const AtlasScreen({super.key});

  @override
  ConsumerState<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends ConsumerState<AtlasScreen> {
  final TransformationController _transformController =
      TransformationController();
  int _resetVersion = 0;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _reset3DView() {
    _transformController.value = Matrix4.identity();
    setState(() => _resetVersion++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vista anatómica 3D reposta'),
        duration: Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allOrgans = ref.watch(organsProvider);
    final allDiseases = ref.watch(diseasesProvider);
    final selectedSystem = ref.watch(selectedSystemFilterProvider);
    final selectedOrganId = ref.watch(selectedOrganIdProvider);
    final showAllLabels = ref.watch(showAllLabelsProvider);
    final useReal3D = ref.watch(interactive3DModeProvider);
    final studyState = ref.watch(studyStateProvider);

    final visibleOrgans = selectedSystem == 'todos'
        ? allOrgans
        : allOrgans.where((o) => o.sistema == selectedSystem).toList();

    final selectedOrgan = allOrgans.firstWhere(
      (o) => o.id == selectedOrganId,
      orElse: () => allOrgans.first,
    );
    final isOrganFavorite =
        studyState.favoriteOrganIds.contains(selectedOrgan.id);

    final realDiseaseCount = allDiseases
        .where(
          (d) =>
              selectedOrgan.doencasIds.contains(d.id) ||
              d.orgaosRelacionados.contains(selectedOrgan.id),
        )
        .length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Viewport 3D Full-Bleed
          BodyViewer3D(
            organs: visibleOrgans,
            selectedOrganId: selectedOrgan.id,
            selectedSystem: selectedSystem,
            transformationController: _transformController,
            showLabels: showAllLabels,
            useReal3D: useReal3D,
            resetVersion: _resetVersion,
            onOrganTap: (organ) {
              if (organ.id == selectedOrgan.id) {
                OrganBottomSheet.show(context, organ);
              } else {
                ref.read(selectedOrganIdProvider.notifier).state = organ.id;
              }
            },
          ),

          // 2. Top Floating Search & System Filter Chips (sem badge Offline)
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SearchBarWidget(
                    hintText: 'Pesquisar doença, órgão ou fármaco...',
                    readOnly: true,
                    onTap: () => context.push('/search'),
                  ),
                  const SizedBox(height: 12),
                  SystemFilterChips(
                    selectedSystem: selectedSystem,
                    onSelected: (systemId) {
                      ref.read(selectedSystemFilterProvider.notifier).state =
                          systemId;
                      if (systemId != 'todos') {
                        final match = allOrgans
                            .where((o) => o.sistema == systemId)
                            .firstOrNull;
                        if (match != null) {
                          ref.read(selectedOrganIdProvider.notifier).state =
                              match.id;
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          // 3. Right-side Floating 3D Controls
          Positioned(
            right: 16,
            top: 0,
            bottom: 84,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FloatingControlButton(
                    icon: useReal3D
                        ? Icons.view_in_ar_rounded
                        : Icons.image_rounded,
                    tooltip: useReal3D ? 'Modo 3D (.glb)' : 'Vista HD (2.5D)',
                    isActive: useReal3D,
                    onTap: () => ref
                        .read(interactive3DModeProvider.notifier)
                        .state = !useReal3D,
                  ),
                  const SizedBox(height: 8),
                  _FloatingControlButton(
                    icon: Icons.layers_rounded,
                    tooltip: 'Rótulos anatómicos',
                    isActive: showAllLabels,
                    onTap: () => ref
                        .read(showAllLabelsProvider.notifier)
                        .state = !showAllLabels,
                  ),
                  const SizedBox(height: 8),
                  _FloatingControlButton(
                    icon: Icons.threed_rotation_rounded,
                    tooltip: 'Resetar câmara 3D',
                    onTap: _reset3DView,
                  ),
                  const SizedBox(height: 8),
                  _FloatingControlButton(
                    icon: isOrganFavorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    tooltip: 'Guardar órgão',
                    isActive: isOrganFavorite,
                    onTap: () => ref
                        .read(studyStateProvider.notifier)
                        .toggleFavoriteOrgan(selectedOrgan.id),
                  ),
                ],
              ),
            ),
          ),

          // 4. Organ Preview Sheet Peek (encaixado acima da barra de navegação fixa)
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -150) {
                  OrganBottomSheet.show(context, selectedOrgan);
                }
              },
              child: _OrganPeekCard(
                organ: selectedOrgan,
                diseaseCount: realDiseaseCount,
                onOpenSheet: () => OrganBottomSheet.show(context, selectedOrgan),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingControlButton extends StatelessWidget {
  const _FloatingControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive
            ? AppColors.primaryContainer
            : AppColors.surfaceContainerLow.withValues(alpha: 0.92),
        shape: CircleBorder(
          side: BorderSide(
            color: isActive ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: isActive
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganPeekCard extends StatelessWidget {
  const _OrganPeekCard({
    required this.organ,
    required this.diseaseCount,
    required this.onOpenSheet,
  });

  final OrganModel organ;
  final int diseaseCount;
  final VoidCallback onOpenSheet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final mapsLabel =
        diseaseCount == 1 ? '1 mapa clínico' : '$diseaseCount mapas clínicos';

    return Material(
      color: AppColors.surfaceContainerLow.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onOpenSheet,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      clinicalIconFromName(organ.icone),
                      color: AppColors.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(organ.nome, style: textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '$mapsLabel · ${organ.sistemaLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onOpenSheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 38),
                    ),
                    child: Text(
                      'Ver Mapas',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
