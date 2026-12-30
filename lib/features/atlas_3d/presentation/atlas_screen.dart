import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/search_bar_widget.dart';
import '../domain/organ_model.dart';
import 'widgets/body_viewer_3d.dart';
import 'widgets/organ_3d_inspector_sheet.dart';
import 'widgets/organ_bottom_sheet.dart';
import 'widgets/system_filter_chips.dart';

/// Ecrã 1: Atlas 3D com os 3 modos visuais selecionáveis pelo utilizador
/// (Híbrido, Dissecção 3D e Galeria Órgãos 3D — todos com rotação 360°),
/// seletor Masculino/Feminino e 9 sistemas completos do corpo humano.
class AtlasScreen extends ConsumerStatefulWidget {
  const AtlasScreen({super.key});

  @override
  ConsumerState<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends ConsumerState<AtlasScreen>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _resetAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  VoidCallback? _resetListener;
  int _resetVersion = 0;

  Timer? _toastTimer;
  bool _toastVisible = false;
  String _toastMessage = '';
  IconData _toastIcon = Icons.check_circle_rounded;

  static const _dissectionLayers = [
    ('completo', 'Completo'),
    ('esqueletico', 'Esquelético'),
    ('muscular', 'Muscular'),
    ('cardiovascular', 'Vascular'),
    ('respiratorio', 'Respiratório'),
    ('digestivo', 'Digestivo'),
    ('nervoso', 'Nervoso'),
  ];

  @override
  void dispose() {
    _toastTimer?.cancel();
    _resetAnim.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _showToast(String message, IconData icon) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = message;
      _toastIcon = icon;
      _toastVisible = true;
    });
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  void _animateTransformToIdentity() {
    if (_resetListener != null) {
      _resetAnim.removeListener(_resetListener!);
    }
    final tween = Matrix4Tween(
      begin: _transformController.value.clone(),
      end: Matrix4.identity(),
    );
    final curve = CurvedAnimation(
      parent: _resetAnim,
      curve: Curves.easeOutCubic,
    );
    _resetListener = () {
      _transformController.value = tween.evaluate(curve);
    };
    _resetAnim.addListener(_resetListener!);
    _resetAnim.forward(from: 0);
  }

  void _resetView() {
    _animateTransformToIdentity();
    ref.read(selectedSystemFilterProvider.notifier).state = 'todos';
    ref.read(selectedOrganIdProvider.notifier).state = 'coracao';
    ref.read(showAllLabelsProvider.notifier).state = false;
    ref.read(dissectionLayerProvider.notifier).state = 'completo';
    ref.read(skinOpacityProvider.notifier).state = 0.24;
    setState(() => _resetVersion++);
    _showToast('Vista reposta', Icons.restart_alt_rounded);
  }

  void _open3DInspector(OrganModel organ) {
    Organ3DInspectorSheet.show(
      context,
      organ: organ,
      onOpenMaps: () => OrganBottomSheet.show(context, organ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allOrgans = ref.watch(organsProvider);
    final allDiseases = ref.watch(diseasesProvider);
    final viewMode = ref.watch(atlasViewModeProvider);
    final sex = ref.watch(biologicalSexProvider);
    final selectedSystem = ref.watch(selectedSystemFilterProvider);
    final selectedOrganId = ref.watch(selectedOrganIdProvider);
    final showAllLabels = ref.watch(showAllLabelsProvider);
    final hibrido3D = ref.watch(interactive3DModeProvider);
    final dissectionLayer = ref.watch(dissectionLayerProvider);
    final skinOpacity = ref.watch(skinOpacityProvider);
    final studyState = ref.watch(studyStateProvider);

    final sexKey = sex == BiologicalSex.feminino ? 'feminino' : 'masculino';
    final sexOrgans = allOrgans.where((o) => o.matchesSex(sexKey)).toList();

    final visibleOrgans = selectedSystem == 'todos'
        ? sexOrgans
        : sexOrgans.where((o) => o.sistema == selectedSystem).toList();

    final effectiveOrgans = visibleOrgans.isEmpty ? sexOrgans : visibleOrgans;
    final selectedOrgan = effectiveOrgans.firstWhere(
      (o) => o.id == selectedOrganId,
      orElse: () => effectiveOrgans.first,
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
          // 1. Viewport Principal (Híbrido / Dissecção 360° / Galeria Órgãos 360°)
          BodyViewer3D(
            viewMode: viewMode,
            sex: sex,
            organs: effectiveOrgans,
            selectedOrgan: selectedOrgan,
            selectedSystem: selectedSystem,
            dissectionLayer: dissectionLayer,
            skinOpacity: skinOpacity,
            transformationController: _transformController,
            showLabels: showAllLabels,
            hibridoShow3DBody: hibrido3D,
            resetVersion: _resetVersion,
            onOrganTap: (organ) {
              if (organ.id == selectedOrgan.id) {
                OrganBottomSheet.show(context, organ);
              } else {
                ref.read(selectedOrganIdProvider.notifier).state = organ.id;
              }
            },
          ),

          // 2. Top Controls: Pesquisa + Seletor M/F + Seletor de 3 Modos + Chips de 9 Sistemas
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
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
                      _SexToggle(
                        sex: sex,
                        onChanged: (nextSex) {
                          ref.read(biologicalSexProvider.notifier).state =
                              nextSex;
                          _showToast(
                            nextSex == BiologicalSex.feminino
                                ? 'Anatomia Feminina'
                                : 'Anatomia Masculina',
                            nextSex == BiologicalSex.feminino
                                ? Icons.female_rounded
                                : Icons.male_rounded,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ViewModeSwitcher(
                    mode: viewMode,
                    onChanged: (next) {
                      ref.read(atlasViewModeProvider.notifier).state = next;
                      final msg = switch (next) {
                        AtlasViewMode.hibrido => 'Modo Híbrido + 3D 360°',
                        AtlasViewMode.disseccao =>
                          'Modo Dissecção 3D 360° (Camadas)',
                        AtlasViewMode.galeria => 'Galeria 3D 360° de Órgãos',
                      };
                      _showToast(msg, Icons.view_in_ar_rounded);
                    },
                  ),
                  const SizedBox(height: 8),
                  SystemFilterChips(
                    selectedSystem: selectedSystem,
                    onSelected: (systemId) {
                      ref.read(selectedSystemFilterProvider.notifier).state =
                          systemId;
                      if (systemId != 'todos') {
                        final match = sexOrgans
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

          // 3. Controlos Flutuantes à Direita (exceto no Modo Galeria onde fica o Mini-Mapa)
          if (viewMode != AtlasViewMode.galeria)
            Positioned(
              right: 14,
              top: 0,
              bottom: viewMode == AtlasViewMode.disseccao ? 130 : 88,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (viewMode == AtlasViewMode.hibrido) ...[
                      _FloatingControlButton(
                        icon: hibrido3D
                            ? Icons.image_rounded
                            : Icons.threed_rotation_rounded,
                        tooltip: hibrido3D
                            ? 'Ver corpo fotorealista'
                            : 'Rodar corpo 3D 360°',
                        isActive: hibrido3D,
                        onTap: () {
                          ref.read(interactive3DModeProvider.notifier).state =
                              !hibrido3D;
                          _showToast(
                            hibrido3D
                                ? 'Corpo fotorealista'
                                : 'Corpo 3D interativo 360°',
                            hibrido3D
                                ? Icons.image_rounded
                                : Icons.threed_rotation_rounded,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    _FloatingControlButton(
                      icon: Icons.layers_rounded,
                      tooltip: 'Rótulos anatómicos',
                      isActive: showAllLabels,
                      onTap: () {
                        ref.read(showAllLabelsProvider.notifier).state =
                            !showAllLabels;
                        _showToast(
                          showAllLabels
                              ? 'Rótulos ocultos'
                              : 'Rótulos de todos os órgãos visíveis',
                          Icons.layers_rounded,
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    _FloatingControlButton(
                      icon: Icons.restart_alt_rounded,
                      tooltip: 'Repor vista',
                      onTap: _resetView,
                    ),
                    const SizedBox(height: 8),
                    _FloatingControlButton(
                      icon: isOrganFavorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: 'Guardar órgão',
                      isActive: isOrganFavorite,
                      onTap: () {
                        ref
                            .read(studyStateProvider.notifier)
                            .toggleFavoriteOrgan(selectedOrgan.id);
                        _showToast(
                          isOrganFavorite
                              ? '${selectedOrgan.nome} removido dos guardados'
                              : '${selectedOrgan.nome} guardado (ver em Revisão)',
                          isOrganFavorite
                              ? Icons.bookmark_remove_rounded
                              : Icons.bookmark_added_rounded,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

          // Toast de feedback dos botões
          Positioned(
            left: 16,
            right: 16,
            bottom: viewMode == AtlasViewMode.hibrido ? 116 : 168,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _toastVisible ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_toastIcon, size: 15, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _toastMessage,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. Painel Inferior adaptado ao Modo (A: Híbrido, B: Dissecção, C: Galeria)
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: switch (viewMode) {
              AtlasViewMode.hibrido => GestureDetector(
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) < -150) {
                      OrganBottomSheet.show(context, selectedOrgan);
                    }
                  },
                  child: _OrganPeekCard(
                    organ: selectedOrgan,
                    diseaseCount: realDiseaseCount,
                    onInspect3D: () => _open3DInspector(selectedOrgan),
                    onOpenSheet: () =>
                        OrganBottomSheet.show(context, selectedOrgan),
                  ),
                ),
              AtlasViewMode.disseccao => _DissectionPanel(
                  layers: _dissectionLayers,
                  activeLayer: dissectionLayer,
                  skinOpacity: skinOpacity,
                  organ: selectedOrgan,
                  onSelectLayer: (layer) => ref
                      .read(dissectionLayerProvider.notifier)
                      .state = layer,
                  onOpacityChanged: (val) =>
                      ref.read(skinOpacityProvider.notifier).state = val,
                  onOpenMaps: () =>
                      OrganBottomSheet.show(context, selectedOrgan),
                ),
              AtlasViewMode.galeria => _OrganGalleryPanel(
                  organs: effectiveOrgans,
                  selectedOrgan: selectedOrgan,
                  onSelectOrgan: (o) =>
                      ref.read(selectedOrganIdProvider.notifier).state = o.id,
                  onOpenMaps: () =>
                      OrganBottomSheet.show(context, selectedOrgan),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _SexToggle extends StatelessWidget {
  const _SexToggle({
    required this.sex,
    required this.onChanged,
  });

  final BiologicalSex sex;
  final ValueChanged<BiologicalSex> onChanged;

  @override
  Widget build(BuildContext context) {
    final isMale = sex == BiologicalSex.masculino;

    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SexPill(
            icon: Icons.male_rounded,
            tooltip: 'Masculino',
            active: isMale,
            onTap: () => onChanged(BiologicalSex.masculino),
          ),
          _SexPill(
            icon: Icons.female_rounded,
            tooltip: 'Feminino',
            active: !isMale,
            onTap: () => onChanged(BiologicalSex.feminino),
          ),
        ],
      ),
    );
  }
}

class _SexPill extends StatelessWidget {
  const _SexPill({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 19,
            color: active ? AppColors.onPrimary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ViewModeSwitcher extends StatelessWidget {
  const _ViewModeSwitcher({
    required this.mode,
    required this.onChanged,
  });

  final AtlasViewMode mode;
  final ValueChanged<AtlasViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          _ModeTab(
            label: 'Híbrido',
            icon: Icons.accessibility_new_rounded,
            active: mode == AtlasViewMode.hibrido,
            onTap: () => onChanged(AtlasViewMode.hibrido),
          ),
          _ModeTab(
            label: 'Dissecção 3D',
            icon: Icons.layers_rounded,
            active: mode == AtlasViewMode.disseccao,
            onTap: () => onChanged(AtlasViewMode.disseccao),
          ),
          _ModeTab(
            label: 'Órgãos 3D',
            icon: Icons.view_in_ar_rounded,
            active: mode == AtlasViewMode.galeria,
            onTap: () => onChanged(AtlasViewMode.galeria),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? AppColors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: active
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.5))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: active
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: active
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                ),
              ),
            ],
          ),
        ),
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
    required this.onInspect3D,
    required this.onOpenSheet,
  });

  final OrganModel organ;
  final int diseaseCount;
  final VoidCallback onInspect3D;
  final VoidCallback onOpenSheet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final mapsLabel =
        diseaseCount == 1 ? '1 mapa clínico' : '$diseaseCount mapas clínicos';

    return Material(
      color: AppColors.surfaceContainerLow.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onOpenSheet,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          organ.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          '$mapsLabel · ${organ.sistemaLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton(
                    onPressed: onInspect3D,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.onPrimaryContainer,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 36),
                    ),
                    child: Text(
                      '3D 360°',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: onOpenSheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 36),
                    ),
                    child: Text(
                      'Mapas',
                      style: textTheme.labelSmall?.copyWith(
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

class _DissectionPanel extends StatelessWidget {
  const _DissectionPanel({
    required this.layers,
    required this.activeLayer,
    required this.skinOpacity,
    required this.organ,
    required this.onSelectLayer,
    required this.onOpacityChanged,
    required this.onOpenMaps,
  });

  final List<(String, String)> layers;
  final String activeLayer;
  final double skinOpacity;
  final OrganModel organ;
  final ValueChanged<String> onSelectLayer;
  final ValueChanged<double> onOpacityChanged;
  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Camadas 3D
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: layers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, index) {
                final (id, label) = layers[index];
                final active = id == activeLayer;
                return InkWell(
                  onTap: () => onSelectLayer(id),
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                      border: active
                          ? null
                          : Border.all(color: AppColors.outline),
                    ),
                    child: Text(
                      label,
                      style: textTheme.labelSmall?.copyWith(
                        color: active
                            ? AppColors.onPrimary
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (activeLayer == 'completo') ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  'Pele',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 7,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                    ),
                    child: Slider(
                      value: skinOpacity,
                      min: 0.0,
                      max: 0.85,
                      activeColor: AppColors.primary,
                      inactiveColor: AppColors.outline,
                      onChanged: onOpacityChanged,
                    ),
                  ),
                ),
                Text(
                  '${(skinOpacity * 100).round()}%',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
          ] else
            const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${organ.nome} · Arrasta para rodar 360°',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ),
              FilledButton(
                onPressed: onOpenMaps,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 34),
                ),
                child: Text(
                  'Ver Mapas',
                  style: textTheme.labelSmall?.copyWith(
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

class _OrganGalleryPanel extends StatelessWidget {
  const _OrganGalleryPanel({
    required this.organs,
    required this.selectedOrgan,
    required this.onSelectOrgan,
    required this.onOpenMaps,
  });

  final List<OrganModel> organs;
  final OrganModel selectedOrgan;
  final ValueChanged<OrganModel> onSelectOrgan;
  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 62,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: organs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final organ = organs[index];
                final active = organ.id == selectedOrgan.id;

                return InkWell(
                  onTap: () => onSelectOrgan(organ),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primaryContainer
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active ? AppColors.primary : AppColors.outline,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          clinicalIconFromName(organ.icone),
                          size: 18,
                          color: active
                              ? AppColors.onPrimaryContainer
                              : AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              organ.nome,
                              style: textTheme.labelMedium?.copyWith(
                                color: active
                                    ? AppColors.onPrimaryContainer
                                    : AppColors.onSurface,
                              ),
                            ),
                            Text(
                              organ.sistemaLabel,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onOpenMaps,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.account_tree_rounded, size: 17),
              label: Text(
                'Abrir Mapas Clínicos · ${selectedOrgan.nome}',
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
