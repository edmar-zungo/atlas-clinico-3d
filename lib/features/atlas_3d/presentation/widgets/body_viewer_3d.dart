import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/organ_model.dart';

/// Viewport interativo de Anatomia 3D Offline.
///
/// Suporta dois modos:
/// 1. **3D Real (.glb)**: Utiliza `model_viewer_plus` com `assets/models/body_base.glb`
///    (rotação 360°, zoom, PBR translúcido e hotspots 3D com canal JavaScript).
/// 2. **Vista HD (2.5D)**: Render anatómico de alta fidelidade com InteractiveViewer
///    e hotspots pulsantes nativos (usado também como fallback em plataformas desktop).
class BodyViewer3D extends StatefulWidget {
  const BodyViewer3D({
    super.key,
    required this.organs,
    required this.selectedOrganId,
    required this.selectedSystem,
    required this.transformationController,
    required this.showLabels,
    required this.useReal3D,
    required this.resetVersion,
    required this.onOrganTap,
  });

  final List<OrganModel> organs;
  final String selectedOrganId;
  final String selectedSystem;
  final TransformationController transformationController;
  final bool showLabels;
  final bool useReal3D;
  final int resetVersion;
  final ValueChanged<OrganModel> onOrganTap;

  @override
  State<BodyViewer3D> createState() => _BodyViewer3DState();
}

class _BodyViewer3DState extends State<BodyViewer3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  bool get _supportsModelViewer {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _buildHotspotsHtml() {
    final buffer = StringBuffer();
    for (final organ in widget.organs) {
      final isSelected = organ.id == widget.selectedOrganId;
      final activeClass = isSelected ? ' active' : '';
      final labelVisible =
          (widget.showLabels || isSelected) ? ' visible' : '';
      buffer.writeln('''
<button
  class="Hotspot$activeClass"
  slot="hotspot-${organ.id}"
  data-position="${organ.hotspot.position}"
  data-normal="${organ.hotspot.normal}"
  data-visibility-attribute="visible"
  onclick="if(window.OrganChannel){window.OrganChannel.postMessage('${organ.id}');}"
>
  <span class="HotspotDot"></span>
  <span class="HotspotAnnotation$labelVisible">${organ.nome}</span>
</button>
''');
    }
    return buffer.toString();
  }

  static const String _hotspotCss = '''
.Hotspot {
  background: transparent;
  border: 0;
  padding: 0;
  display: flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
  transform: translate(-50%, -50%);
}
.HotspotDot {
  width: 14px;
  height: 14px;
  border-radius: 9999px;
  background: #14B8A6;
  border: 2px solid #F1F5F9;
  box-shadow: 0 0 12px rgba(20, 184, 166, 0.8);
  display: inline-block;
  flex-shrink: 0;
}
.Hotspot.active .HotspotDot {
  width: 18px;
  height: 18px;
  box-shadow: 0 0 18px rgba(20, 184, 166, 1.0);
}
.HotspotAnnotation {
  display: none;
  background: rgba(17, 24, 39, 0.92);
  color: #F1F5F9;
  border: 1px solid #334155;
  border-radius: 9999px;
  padding: 3px 9px;
  font-family: sans-serif;
  font-size: 11px;
  font-weight: 600;
  white-space: nowrap;
}
.HotspotAnnotation.visible {
  display: inline-block;
}
.Hotspot.active .HotspotAnnotation {
  border-color: #14B8A6;
  color: #71F8E4;
}
''';

  String get _activeModelAsset {
    return switch (widget.selectedSystem) {
      'cardiovascular' => 'assets/models/cardiovascular.glb',
      'respiratorio' => 'assets/models/respiratorio.glb',
      'digestivo' => 'assets/models/digestivo.glb',
      'nervoso' => 'assets/models/nervoso.glb',
      _ => 'assets/models/body_base.glb',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.useReal3D && _supportsModelViewer) {
      final modelSrc = _activeModelAsset;
      final isFullBody = widget.selectedSystem == 'todos';
      return Stack(
        fit: StackFit.expand,
        children: [
          // Indicador subtil enquanto o WebView 3D inicializa (evita ecrã vazio)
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
                  SizedBox(height: 12),
                  Text(
                    'A carregar modelo 3D...',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Chave estável apenas por modelo/reset para NUNCA recriar o WebView ao tocar num órgão
          ModelViewer(
            key: ValueKey(
              'glb_${modelSrc}_${widget.resetVersion}_${widget.showLabels}',
            ),
            src: modelSrc,
            alt: 'Modelo anatómico humano 3D Z-Anatomy (CC BY-SA 4.0)',
            backgroundColor: AppColors.surface,
            cameraControls: true,
            autoRotate: false,
            disableZoom: false,
            shadowIntensity: 0.4,
            exposure: 1.1,
            cameraOrbit: isFullBody ? '0deg 82deg 135%' : '0deg 82deg 115%',
            cameraTarget: isFullBody ? '0m 0.88m 0m' : 'auto auto auto',
            fieldOfView: isFullBody ? '42deg' : '38deg',
            minCameraOrbit: 'auto auto 45%',
            maxCameraOrbit: 'auto auto 220%',
            innerModelViewerHtml: _buildHotspotsHtml(),
            relatedCss: _hotspotCss,
            javascriptChannels: {
              JavascriptChannel(
                'OrganChannel',
                onMessageReceived: (message) {
                  final organ = widget.organs
                      .where((o) => o.id == message.message)
                      .firstOrNull;
                  if (organ != null) {
                    widget.onOrganTap(organ);
                  }
                },
              ),
            },
          ),
          // Vinheta subtil apenas nos extremos para contraste da barra de pesquisa e bottom sheet
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surface.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.transparent,
                    AppColors.surface.withValues(alpha: 0.7),
                  ],
                  stops: const [0.0, 0.12, 0.85, 1.0],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _buildFallback25DViewer();
  }

  Widget _buildFallback25DViewer() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // Retângulo real ocupado pela imagem (BoxFit.contain) — os hotspots
        // são frações DA IMAGEM, não do ecrã, para caírem sobre o órgão certo.
        const imgW0 = 768.0;
        const imgH0 = 1376.0;
        final scale = math.min(width / imgW0, height / imgH0);
        final imgW = imgW0 * scale;
        final imgH = imgH0 * scale;
        final offX = (width - imgW) / 2;
        final offY = (height - imgH) / 2;

        return InteractiveViewer(
          transformationController: widget.transformationController,
          minScale: 1.0,
          maxScale: 2.8,
          boundaryMargin: const EdgeInsets.all(40),
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/anatomy_3d_body.jpg',
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  opacity: const AlwaysStoppedAnimation(0.95),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.surface.withValues(alpha: 0.5),
                          Colors.transparent,
                          Colors.transparent,
                          AppColors.surface.withValues(alpha: 0.75),
                        ],
                        stops: const [0.0, 0.1, 0.86, 1.0],
                      ),
                    ),
                  ),
                ),
                ...widget.organs.map((organ) {
                  final isSelected = organ.id == widget.selectedOrganId;
                  final left = offX + organ.hotspot.x * imgW;
                  final top = offY + organ.hotspot.y * imgH;

                  return Positioned(
                    left: left - 24,
                    top: top - 24,
                    child: _HotspotMarker(
                      organ: organ,
                      isSelected: isSelected,
                      showLabel: widget.showLabels || isSelected,
                      pulseAnimation: _pulseController,
                      onTap: () => widget.onOrganTap(organ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HotspotMarker extends StatelessWidget {
  const _HotspotMarker({
    required this.organ,
    required this.isSelected,
    required this.showLabel,
    required this.pulseAnimation,
    required this.onTap,
  });

  final OrganModel organ;
  final bool isSelected;
  final bool showLabel;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dotSize = isSelected ? 16.0 : 14.0;
    final ringSize = isSelected ? 36.0 : 28.0;

    return Semantics(
      button: true,
      label: 'Selecionar ${organ.nome}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: pulseAnimation,
                    builder: (context, child) {
                      final t = CurvedAnimation(
                        parent: pulseAnimation,
                        curve: const Cubic(0.2, 0, 0, 1),
                      ).value;
                      final scale = 1.0 + (0.65 * t);
                      final opacity = (1.0 - t) * (isSelected ? 0.85 : 0.65);

                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Container(
                            width: ringSize,
                            height: ringSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.clinicalTeal,
                                width: isSelected ? 2.0 : 1.2,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.clinicalTeal,
                      border: Border.all(
                        color: AppColors.onSurface,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.clinicalTeal.withValues(
                            alpha: isSelected ? 0.65 : 0.35,
                          ),
                          blurRadius: isSelected ? 12 : 6,
                          spreadRadius: isSelected ? 2 : 0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (showLabel)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.clinicalTeal
                        : AppColors.outline,
                  ),
                ),
                child: Text(
                  organ.nome,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isSelected
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurface,
                        fontSize: 11,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
