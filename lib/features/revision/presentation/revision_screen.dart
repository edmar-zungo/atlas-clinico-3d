import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';

/// Ecrã 6 (Stitch): A Minha Revisão — Progresso de Estudo, Flashcards e Favoritos Offline.
class RevisionScreen extends ConsumerStatefulWidget {
  const RevisionScreen({super.key});

  @override
  ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends ConsumerState<RevisionScreen> {
  int _cardIndex = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final diseases = ref.watch(diseasesProvider);
    final flashcards = ref.watch(flashcardsProvider);
    final studyState = ref.watch(studyStateProvider);
    final textTheme = Theme.of(context).textTheme;

    final totalMaps = diseases.isEmpty ? 1 : diseases.length;
    final studiedCount = studyState.studiedDiseaseIds
        .where((id) => diseases.any((d) => d.id == id))
        .length;
    final progress = (studiedCount / totalMaps).clamp(0.0, 1.0);
    final percentInt = (progress * 100).round();

    final favoritesCount = studyState.favoriteDiseaseIds.length +
        studyState.favoriteOrganIds.length;

    final currentCard = flashcards.isNotEmpty
        ? flashcards[_cardIndex % flashcards.length]
        : null;

    final recentMaps = diseases
        .where(
          (d) =>
              studyState.studiedDiseaseIds.contains(d.id) ||
              studyState.favoriteDiseaseIds.contains(d.id),
        )
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
          children: [
            // 1. Header with Circular Progress Ring
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('A Minha Revisão', style: textTheme.headlineLarge),
                        const SizedBox(height: 6),
                        Text(
                          '$percentInt% Concluído',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$studiedCount / $totalMaps Mapas Estudados',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 78,
                    height: 78,
                    child: CustomPaint(
                      painter: _ProgressRingPainter(progress: progress),
                      child: Center(
                        child: Text(
                          '$percentInt%',
                          style: textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Quick Stats Row (3 Minimal Tiles)
            Row(
              children: [
                Expanded(
                  child: _QuickStatTile(
                    icon: Icons.bookmark_rounded,
                    iconColor: AppColors.primary,
                    value: '$favoritesCount',
                    label: 'Favoritos',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickStatTile(
                    icon: Icons.style_rounded,
                    iconColor: AppColors.secondary,
                    value: '${flashcards.length}',
                    label: 'Flashcards',
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: _QuickStatTile(
                    icon: Icons.offline_pin_rounded,
                    iconColor: AppColors.success,
                    value: '100%',
                    label: 'Offline',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Interactive Flashcard Deck Preview
            if (currentCard != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Flashcard em Destaque', style: textTheme.titleMedium),
                  Text(
                    '${(_cardIndex % flashcards.length) + 1} de ${flashcards.length}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Background tilted deck card
                  Positioned.fill(
                    top: -4,
                    left: 10,
                    right: 10,
                    child: Transform.rotate(
                      angle: -0.032,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.outline),
                        ),
                      ),
                    ),
                  ),
                  // Active elevated flashcard
                  Transform.rotate(
                    angle: 0.014,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  currentCard.categoria,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.style_rounded,
                                size: 20,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            currentCard.pergunta,
                            style: textTheme.headlineMedium,
                          ),
                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 14),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer
                                    .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.pharmaIndigo
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                currentCard.resposta,
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            crossFadeState: _showAnswer
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 180),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => setState(() {
                                      _cardIndex = (_cardIndex - 1 +
                                              flashcards.length) %
                                          flashcards.length;
                                      _showAnswer = false;
                                    }),
                                    icon: const Icon(
                                      Icons.chevron_left_rounded,
                                    ),
                                    tooltip: 'Anterior',
                                  ),
                                  IconButton(
                                    onPressed: () => setState(() {
                                      _cardIndex =
                                          (_cardIndex + 1) % flashcards.length;
                                      _showAnswer = false;
                                    }),
                                    icon: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    tooltip: 'Próximo',
                                  ),
                                ],
                              ),
                              FilledButton(
                                onPressed: () => setState(
                                  () => _showAnswer = !_showAnswer,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                ),
                                child: Text(
                                  _showAnswer
                                      ? 'Ocultar Resposta'
                                      : 'Mostrar Resposta',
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
                ],
              ),
              const SizedBox(height: 28),
            ],

            // 4. Recently Studied Clinical Mind Maps (Horizontal List)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Estudados Recentemente', style: textTheme.titleMedium),
                GestureDetector(
                  onTap: () => context.go('/maps'),
                  child: Text(
                    'Ver todos',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 126,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recentMaps.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final disease = recentMaps[index];
                  final isFav =
                      studyState.favoriteDiseaseIds.contains(disease.id);

                  return Material(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => context.push('/mind-map/${disease.id}'),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 176,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: disease.urgencia
                                        ? AppColors.errorContainer
                                        : AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    clinicalIconFromName(disease.icone),
                                    size: 18,
                                    color: disease.urgencia
                                        ? AppColors.onErrorContainer
                                        : AppColors.onPrimaryContainer,
                                  ),
                                ),
                                Icon(
                                  isFav
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  size: 18,
                                  color: isFav
                                      ? AppColors.primary
                                      : AppColors.onSurfaceVariant,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  disease.nome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  disease.sistemaLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // 5. Créditos & Licenças Open Source (CC BY-SA 4.0)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modelos 3D · Licença CC BY-SA 4.0',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Anatomia 3D derivada de Z-Anatomy e BodyParts3D (DBCLS), otimizada para visualização offline.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 6),
          Text(value, style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = AppColors.surfaceContainerHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
