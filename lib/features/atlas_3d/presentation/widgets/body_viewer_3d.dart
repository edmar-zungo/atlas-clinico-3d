import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/clinical_providers.dart';
import '../../domain/organ_model.dart';

/// Viewport interativo de Anatomia com os 3 modos (todos com rotação 360°):
/// - [AtlasViewMode.hibrido]: Corpo fotorealista M/F (ou 3D 360° ao alternar) + hotspots calibrados
/// - [AtlasViewMode.disseccao]: Corpo 3D 360° com troca de camadas (Completo/Esquelético/Muscular/etc.) + opacidade da pele em tempo real
/// - [AtlasViewMode.galeria]: Órgão 3D 360° em destaque + Mini-Mapa corporal M/F no canto superior direito
class BodyViewer3D extends StatefulWidget {
  const BodyViewer3D({
    super.key,
    required this.viewMode,
    required this.sex,
    required this.organs,
    required this.selectedOrgan,
    required this.selectedSystem,
    required this.dissectionLayer,
    required this.skinOpacity,
    required this.transformationController,
    required this.showLabels,
    required this.hibridoShow3DBody,
    required this.resetVersion,
    required this.onOrganTap,
  });

  final AtlasViewMode viewMode;
  final BiologicalSex sex;
  final List<OrganModel> organs;
  final OrganModel selectedOrgan;
  final String selectedSystem;
  final String dissectionLayer;
  final double skinOpacity;
  final TransformationController transformationController;
  final bool showLabels;
  final bool hibridoShow3DBody;
  final int resetVersion;
  final ValueChanged<OrganModel> onOrganTap;

  @override
  State<BodyViewer3D> createState() => _BodyViewer3DState();
}

class _BodyViewer3DState extends State<BodyViewer3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  WebViewController? _activeWebView;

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
  void didUpdateWidget(covariant BodyViewer3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.skinOpacity != widget.skinOpacity &&
        widget.viewMode == AtlasViewMode.disseccao &&
        widget.dissectionLayer == 'completo') {
      _applySkinOpacityJs(widget.skinOpacity);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _applySkinOpacityJs(double opacity) {
    final controller = _activeWebView;
    if (controller == null) return;
    final clamped = opacity.clamp(0.0, 0.9).toStringAsFixed(2);
    controller.runJavaScript('''
      (function() {
        const mv = document.querySelector('model-viewer');
        if (!mv || !mv.model || !mv.model.materials) return;
        for (const mat of mv.model.materials) {
          if ((mat.name || '').toLowerCase().includes('glass') || mat.alphaMode === 'BLEND') {
            const pbr = mat.pbrMetallicRoughness;
            if (pbr && pbr.baseColorFactor) {
              const c = pbr.baseColorFactor;
              pbr.setBaseColorFactor([c[0], c[1], c[2], $clamped]);
            }
          }
        }
      })();
    ''');
  }

  String _buildHotspotsHtml() {
    final buffer = StringBuffer();
    for (final organ in widget.organs) {
      final isSelected = organ.id == widget.selectedOrgan.id;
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
  width: 13px;
  height: 13px;
  border-radius: 9999px;
  background: #14B8A6;
  border: 2px solid #F3F6FA;
  display: inline-block;
  flex-shrink: 0;
}
.Hotspot.active .HotspotDot {
  width: 17px;
  height: 17px;
}
.HotspotAnnotation {
  display: none;
  background: rgba(20, 26, 34, 0.94);
  color: #F3F6FA;
  border: 1px solid #2B3646;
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
  color: #5EEAD4;
}
''';

  String get _bodyAssetForSex => widget.sex == BiologicalSex.feminino
      ? 'assets/images/body_female.jpg'
      : 'assets/images/body_male.jpg';

  String _resolveModelSrc() {
    if (widget.viewMode == AtlasViewMode.galeria) {
      return 'assets/models/${widget.selectedOrgan.hotspot.model}';
    }
    if (widget.viewMode == AtlasViewMode.disseccao) {
      return switch (widget.dissectionLayer) {
        'esqueletico' => 'assets/models/esqueletico.glb',
        'muscular' => 'assets/models/muscular.glb',
        'cardiovascular' => 'assets/models/cardiovascular.glb',
        'respiratorio' => 'assets/models/respiratorio.glb',
        'digestivo' => 'assets/models/digestivo.glb',
        'nervoso' => 'assets/models/nervoso.glb',
        _ => 'assets/models/body_base.glb',
      };
    }
    // Modo Híbrido quando em vista 3D 360°
    return switch (widget.selectedSystem) {
      'cardiovascular' => 'assets/models/cardiovascular.glb',
      'respiratorio' => 'assets/models/respiratorio.glb',
      'digestivo' || 'urinario' => 'assets/models/digestivo.glb',
      'nervoso' => 'assets/models/nervoso.glb',
      'esqueletico' => 'assets/models/esqueletico.glb',
      _ => 'assets/models/body_base.glb',
    };
  }

  @override
  Widget build(BuildContext context) {
    // Modo A (Híbrido): fotorealista M/F por defeito, ou 3D 360° quando alternado
    if (widget.viewMode == AtlasViewMode.hibrido && !widget.hibridoShow3DBody) {
      return _buildPhotorealisticBodyViewer();
    }

    // Modo B (Dissecção 3D 360°), Modo C (Galeria 3D 360°) ou Modo A (3D 360°)
    if (_supportsModelViewer) {
      final modelSrc = _resolveModelSrc();
      final isFullBody = modelSrc.endsWith('body_base.glb') ||
          modelSrc.endsWith('esqueletico.glb') ||
          modelSrc.endsWith('muscular.glb');
      final showHotspots = widget.viewMode != AtlasViewMode.galeria;

      return Stack(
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
          ModelViewer(
            key: ValueKey(
              'glb_${widget.viewMode.name}_${modelSrc}_${widget.resetVersion}_${showHotspots ? widget.showLabels : false}',
            ),
            src: modelSrc,
            alt: 'Modelo anatómico humano 3D 360° (Z-Anatomy · CC BY-SA 4.0)',
            backgroundColor: AppColors.surface,
            cameraControls: true,
            autoRotate: false,
            disableZoom: false,
            shadowIntensity: 0.45,
            exposure: 1.15,
            cameraOrbit: isFullBody ? '0deg 82deg 135%' : '0deg 80deg 108%',
            cameraTarget: isFullBody ? '0m 0.88m 0m' : 'auto auto auto',
            fieldOfView: isFullBody ? '42deg' : '38deg',
            minCameraOrbit: 'auto auto 40%',
            maxCameraOrbit: 'auto auto 240%',
            innerModelViewerHtml: showHotspots ? _buildHotspotsHtml() : null,
            relatedCss: showHotspots ? _hotspotCss : null,
            onWebViewCreated: (controller) {
              _activeWebView = controller;
              if (widget.viewMode == AtlasViewMode.disseccao &&
                  widget.dissectionLayer == 'completo') {
                Future<void>.delayed(
                  const Duration(milliseconds: 900),
                  () => _applySkinOpacityJs(widget.skinOpacity),
                );
              }
            },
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

          // Mini-Mapa Corporal M/F no canto superior direito no Modo C (Galeria)
          if (widget.viewMode == AtlasViewMode.galeria)
            Positioned(
              top: 174,
              right: 14,
              child: _BodyMiniMap(
                imageAsset: _bodyAssetForSex,
                organ: widget.selectedOrgan,
              ),
            ),

          // Vinheta subtil nos extremos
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
                    AppColors.surface.withValues(alpha: 0.72),
                  ],
                  stops: const [0.0, 0.14, 0.84, 1.0],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _buildPhotorealisticBodyViewer();
  }

  Widget _buildPhotorealisticBodyViewer() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // Retângulo real ocupado pela imagem 9:16 (BoxFit.contain)
        const imgAspect = 9.0 / 16.0;
        final containerAspect = width / height;
        final double imgW;
        final double imgH;
        if (containerAspect > imgAspect) {
          imgH = height;
          imgW = height * imgAspect;
        } else {
          imgW = width;
          imgH = width / imgAspect;
        }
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
                  _bodyAssetForSex,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                ),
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
                          AppColors.surface.withValues(alpha: 0.78),
                        ],
                        stops: const [0.0, 0.12, 0.85, 1.0],
                      ),
                    ),
                  ),
                ),
                ...widget.organs.map((organ) {
                  final isSelected = organ.id == widget.selectedOrgan.id;
                  final left = offX + organ.hotspot.x * imgW;
                  final top = offY + organ.hotspot.y * imgH;

                  return Positioned(
                    left: math.max(4, left - 24),
                    top: math.max(4, top - 24),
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

class _BodyMiniMap extends StatelessWidget {
  const _BodyMiniMap({
    required this.imageAsset,
    required this.organ,
  });

  final String imageAsset;
  final OrganModel organ;

  @override
  Widget build(BuildContext context) {
    const mapW = 74.0;
    const mapH = 128.0;

    return Container(
      width: mapW,
      height: mapH,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            imageAsset,
            fit: BoxFit.contain,
            opacity: const AlwaysStoppedAnimation(0.75),
          ),
          Positioned(
            left: (organ.hotspot.x * mapW - 6).clamp(4.0, mapW - 14),
            top: (organ.hotspot.y * mapH - 6).clamp(4.0, mapH - 14),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(color: AppColors.onSurface, width: 1.5),
              ),
            ),
          ),
        ],
      ),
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
    final dotSize = isSelected ? 16.0 : 13.0;
    final ringSize = isSelected ? 34.0 : 26.0;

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
                      final scale = 1.0 + (0.6 * t);
                      final opacity = (1.0 - t) * (isSelected ? 0.85 : 0.6);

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
                    ),
                  ),
                ],
              ),
            ),
            if (showLabel)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow.withValues(alpha: 0.94),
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
