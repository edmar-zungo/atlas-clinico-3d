import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/offline_badge.dart';
import '../../../core/widgets/search_bar_widget.dart';
import '../domain/organ_model.dart';
import 'widgets/body_viewer_3d.dart';
import 'widgets/organ_bottom_sheet.dart';
import 'widgets/system_filter_chips.dart';

/// Ecrã 1 (Stitch): Atlas 3D — Explorador de Anatomia Humana Offline.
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

          // 2. Top Floating Bar & System Filter Chips
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SearchBarWidget(
                          hintText: 'Pesquisar doença, órgão ou fármaco...',
                          readOnly: true,
                          onTap: () => context.push('/search'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const OfflineBadge(label: '100% Offline'),
                    ],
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
            bottom: 120,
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
                    tooltip: 'Camadas',
                    isActive: showAllLabels,
                    onTap: () => ref
                        .read(showAllLabelsProvider.notifier)
                        .state = !showAllLabels,
                  ),
                  const SizedBox(height: 8),
                  _FloatingControlButton(
                    icon: Icons.threed_rotation_rounded,
                    tooltip: 'Resetar 3D',
                    onTap: _reset3DView,
                  ),
                  const SizedBox(height: 8),
                  _FloatingControlButton(
                    icon: isOrganFavorite
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    tooltip: 'Favoritos',
                    isActive: isOrganFavorite,
                    onTap: () => ref
                        .read(studyStateProvider.notifier)
                        .toggleFavoriteOrgan(selectedOrgan.id),
                  ),
                ],
              ),
            ),
          ),

          // 4. Bottom Sheet Peek (acima da Bottom Navigation Bar do Shell)
          Positioned(
            left: 16,
            right: 16,
            bottom: 92,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -150) {
                  OrganBottomSheet.show(context, selectedOrgan);
                }
              },
              child: _OrganPeekCard(
                organ: selectedOrgan,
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
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9999),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primaryContainer.withValues(alpha: 0.92)
                  : AppColors.surfaceContainerLow.withValues(alpha: 0.85),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? AppColors.primary : AppColors.outline,
              ),
            ),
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
    required this.onOpenSheet,
  });

  final OrganModel organ;
  final VoidCallback onOpenSheet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      onTap: onOpenSheet,
      backgroundColor: AppColors.surfaceContainerLow.withValues(alpha: 0.94),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(28),
        bottom: Radius.circular(24),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outline,
              borderRadius: BorderRadius.circular(9999),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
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
                    Text(
                      organ.nome,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${organ.totalDoencas} mapas clínicos · ${organ.sistemaLabel}',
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
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 40),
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
    );
  }
}
