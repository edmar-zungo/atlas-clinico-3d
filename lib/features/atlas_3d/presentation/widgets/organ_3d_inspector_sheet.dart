import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/clinical_icons.dart';
import '../../domain/organ_model.dart';

/// Ecrã modal dedicado de inspeção 3D 360° para qualquer órgão selecionado.
/// Aberto com `useRootNavigator: true` para ficar sempre acima da navegação.
class Organ3DInspectorSheet extends StatefulWidget {
  const Organ3DInspectorSheet({
    super.key,
    required this.organ,
    required this.onOpenMaps,
  });

  final OrganModel organ;
  final VoidCallback onOpenMaps;

  static Future<void> show(
    BuildContext context, {
    required OrganModel organ,
    required VoidCallback onOpenMaps,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (_) => Organ3DInspectorSheet(
        organ: organ,
        onOpenMaps: onOpenMaps,
      ),
    );
  }

  @override
  State<Organ3DInspectorSheet> createState() => _Organ3DInspectorSheetState();
}

class _Organ3DInspectorSheetState extends State<Organ3DInspectorSheet> {
  int _resetCount = 0;

  bool get _supportsModelViewer {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final modelSrc = 'assets/models/${widget.organ.hotspot.model}';

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.92,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    clinicalIconFromName(widget.organ.icone),
                    size: 20,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.organ.nome, style: textTheme.headlineMedium),
                      Text(
                        '${widget.organ.sistemaLabel} · Rotação 360°',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _resetCount++),
                  tooltip: 'Repor câmara 360°',
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.outline),

          // Full 360° 3D Viewport
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(
                  color: AppColors.surface,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'A carregar modelo 3D 360°...',
                          style: TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_supportsModelViewer)
                  ModelViewer(
                    key: ValueKey('inspector_${modelSrc}_$_resetCount'),
                    src: modelSrc,
                    alt: '${widget.organ.nome} em 3D interativo 360°',
                    backgroundColor: AppColors.surface,
                    cameraControls: true,
                    autoRotate: false,
                    disableZoom: false,
                    shadowIntensity: 0.45,
                    exposure: 1.2,
                    cameraOrbit: '0deg 80deg 105%',
                    minCameraOrbit: 'auto auto 40%',
                    maxCameraOrbit: 'auto auto 240%',
                  ),
                // Badge subtil 360°
                Positioned(
                  top: 12,
                  left: 16,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow.withValues(
                          alpha: 0.9,
                        ),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.threed_rotation_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Arrasta para rodar 360° · Pinça para zoom',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurface,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer Summary & CTA
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              MediaQuery.of(context).padding.bottom + 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.organ.resumo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenMaps();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.account_tree_rounded, size: 18),
                  label: Text(
                    'Abrir Mapas Clínicos de ${widget.organ.nome}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
