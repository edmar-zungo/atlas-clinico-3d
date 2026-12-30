import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../mind_maps/domain/disease_model.dart';
import '../domain/flashcard_model.dart';

enum _DeckFilter { todos, aRever, doencas, farmacos, alarme }

/// Ecrã 6: A Minha Revisão — Progresso real (sem mocks) e Flashcards dinâmicos
/// gerados para todas as doenças e fármacos, com filtro contextual.
class RevisionScreen extends ConsumerStatefulWidget {
  const RevisionScreen({super.key});

  @override
  ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends ConsumerState<RevisionScreen> {
  int _cardIndex = 0;
  bool _showAnswer = false;
  _DeckFilter _deckFilter = _DeckFilter.todos;

  List<FlashcardModel> _filteredDeck({
    required List<FlashcardModel> allCards,
    required Set<String> masteredIds,
    required String? diseaseFilterId,
  }) {
    var list = allCards;
    if (diseaseFilterId != null) {
      list = list.where((c) => c.doencaId == diseaseFilterId).toList();
    }
    return switch (_deckFilter) {
      _DeckFilter.todos => list,
      _DeckFilter.aRever =>
        list.where((c) => !masteredIds.contains(c.id)).toList(),
      _DeckFilter.doencas =>
        list.where((c) => c.contexto == 'doenca').toList(),
      _DeckFilter.farmacos =>
        list.where((c) => c.contexto == 'farmaco').toList(),
      _DeckFilter.alarme => list.where((c) => c.contexto == 'alarme').toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final diseases = ref.watch(diseasesProvider);
    final allFlashcards = ref.watch(flashcardsProvider);
    final studyState = ref.watch(studyStateProvider);
    final diseaseFilterId = ref.watch(revisionDiseaseFilterProvider);
    final textTheme = Theme.of(context).textTheme;

    // Estatísticas 100% reais (sem valores mockados)
    final totalMaps = diseases.length;
    final studiedCount = studyState.studiedDiseaseIds
        .where((id) => diseases.any((d) => d.id == id))
        .length;
    final progress = totalMaps == 0 ? 0.0 : (studiedCount / totalMaps);
    final percentInt = (progress * 100).round();

    final favoritesCount = studyState.favoriteDiseaseIds.length +
        studyState.favoriteOrganIds.length;
    final savedOrgans = ref
        .watch(organsProvider)
        .where((o) => studyState.favoriteOrganIds.contains(o.id))
        .toList();
    final savedDiseases = diseases
        .where((d) => studyState.favoriteDiseaseIds.contains(d.id))
        .toList();
    final masteredCount = studyState.masteredFlashcardIds
        .where((id) => allFlashcards.any((c) => c.id == id))
        .length;

    final filteredCards = _filteredDeck(
      allCards: allFlashcards,
      masteredIds: studyState.masteredFlashcardIds,
      diseaseFilterId: diseaseFilterId,
    );

    final safeIndex =
        filteredCards.isEmpty ? 0 : _cardIndex % filteredCards.length;
    final currentCard =
        filteredCards.isNotEmpty ? filteredCards[safeIndex] : null;
    final isCurrentMastered = currentCard != null &&
        studyState.masteredFlashcardIds.contains(currentCard.id);

    final activeDiseaseName = diseaseFilterId == null
        ? null
        : diseases
            .where((d) => d.id == diseaseFilterId)
            .map((d) => d.nome)
            .firstOrNull;

    // Consultados recentemente (100% baseado no histórico real do utilizador)
    final recentMaps = studyState.recentDiseaseIds
        .map((id) => diseases.where((d) => d.id == id).firstOrNull)
        .whereType<DiseaseModel>()
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // 1. Header com Progresso Real
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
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
                          '$percentInt% dos mapas concluídos',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$studiedCount de $totalMaps mapas marcados como estudados',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    label: '$percentInt por cento concluído',
                    child: SizedBox(
                      width: 72,
                      height: 72,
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Estatísticas Reais (3 blocos: Favoritos, Flashcards, Dominados)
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
                    value: '${allFlashcards.length}',
                    label: 'Flashcards',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickStatTile(
                    icon: Icons.verified_rounded,
                    iconColor: AppColors.success,
                    value: '$masteredCount',
                    label: 'Dominados',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Baralho de Flashcards Dinâmico & Contextual
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Flashcards de Estudo', style: textTheme.titleMedium),
                if (filteredCards.isNotEmpty)
                  Text(
                    '${safeIndex + 1} de ${filteredCards.length}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Chip de filtro de doença ativa (quando aberto a partir de um Mapa Mental)
            if (activeDiseaseName != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text('Contexto: $activeDiseaseName'),
                  labelStyle: textTheme.labelSmall?.copyWith(
                    color: AppColors.onPrimaryContainer,
                  ),
                  backgroundColor: AppColors.primaryContainer,
                  deleteIconColor: AppColors.onPrimaryContainer,
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                  onDeleted: () {
                    ref.read(revisionDiseaseFilterProvider.notifier).state =
                        null;
                    setState(() {
                      _cardIndex = 0;
                      _showAnswer = false;
                    });
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Filtros de contexto
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _ContextChip(
                    label: 'Todos',
                    active: _deckFilter == _DeckFilter.todos,
                    onTap: () => setState(() {
                      _deckFilter = _DeckFilter.todos;
                      _cardIndex = 0;
                      _showAnswer = false;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _ContextChip(
                    label: 'A Rever',
                    active: _deckFilter == _DeckFilter.aRever,
                    onTap: () => setState(() {
                      _deckFilter = _DeckFilter.aRever;
                      _cardIndex = 0;
                      _showAnswer = false;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _ContextChip(
                    label: 'Doenças',
                    active: _deckFilter == _DeckFilter.doencas,
                    onTap: () => setState(() {
                      _deckFilter = _DeckFilter.doencas;
                      _cardIndex = 0;
                      _showAnswer = false;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _ContextChip(
                    label: 'Farmacologia',
                    active: _deckFilter == _DeckFilter.farmacos,
                    onTap: () => setState(() {
                      _deckFilter = _DeckFilter.farmacos;
                      _cardIndex = 0;
                      _showAnswer = false;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _ContextChip(
                    label: 'Sinais de Alarme',
                    active: _deckFilter == _DeckFilter.alarme,
                    onTap: () => setState(() {
                      _deckFilter = _DeckFilter.alarme;
                      _cardIndex = 0;
                      _showAnswer = false;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Cartão de Flashcard limpo (sem rotação artificial)
            if (currentCard == null)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 32,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Todos os cartões deste filtro foram dominados.',
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() {
                        _deckFilter = _DeckFilter.todos;
                        _cardIndex = 0;
                      }),
                      child: const Text('Ver todos os cartões'),
                    ),
                  ],
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isCurrentMastered
                        ? AppColors.primary.withValues(alpha: 0.6)
                        : AppColors.outline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: currentCard.contexto == 'alarme'
                                  ? AppColors.errorContainer
                                  : (currentCard.contexto == 'farmaco'
                                      ? AppColors.secondaryContainer
                                      : AppColors.primaryContainer),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              currentCard.categoria,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: currentCard.contexto == 'alarme'
                                    ? AppColors.onErrorContainer
                                    : (currentCard.contexto == 'farmaco'
                                        ? AppColors.onSecondaryContainer
                                        : AppColors.onPrimaryContainer),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (currentCard.doencaId != null)
                          TextButton.icon(
                            onPressed: () => context
                                .push('/mind-map/${currentCard.doencaId}'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(
                              Icons.open_in_new_rounded,
                              size: 14,
                            ),
                            label: Text(
                              'Ver Mapa',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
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
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Text(
                          currentCard.resposta,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      crossFadeState: _showAnswer
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 160),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() {
                            _cardIndex =
                                (safeIndex - 1 + filteredCards.length) %
                                    filteredCards.length;
                            _showAnswer = false;
                          }),
                          icon: const Icon(Icons.chevron_left_rounded),
                          tooltip: 'Cartão anterior',
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _cardIndex = (safeIndex + 1) % filteredCards.length;
                            _showAnswer = false;
                          }),
                          icon: const Icon(Icons.chevron_right_rounded),
                          tooltip: 'Próximo cartão',
                        ),
                        const Spacer(),
                        if (_showAnswer) ...[
                          OutlinedButton.icon(
                            onPressed: () {
                              ref
                                  .read(studyStateProvider.notifier)
                                  .toggleMasteredFlashcard(currentCard.id);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isCurrentMastered
                                  ? AppColors.primary
                                  : AppColors.onSurface,
                              side: BorderSide(
                                color: isCurrentMastered
                                    ? AppColors.primary
                                    : AppColors.outline,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(
                              isCurrentMastered
                                  ? Icons.verified_rounded
                                  : Icons.check_rounded,
                              size: 16,
                            ),
                            label: Text(
                              isCurrentMastered ? 'Dominado' : 'Dominei',
                              style: textTheme.labelMedium?.copyWith(
                                color: isCurrentMastered
                                    ? AppColors.primary
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        FilledButton(
                          onPressed: () =>
                              setState(() => _showAnswer = !_showAnswer),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            _showAnswer ? 'Ocultar' : 'Mostrar Resposta',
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
            const SizedBox(height: 24),

            // 3b. Guardados (órgãos e mapas marcados com o marcador)
            if (savedOrgans.isNotEmpty || savedDiseases.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Guardados', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...savedOrgans.map(
                    (o) => ActionChip(
                      avatar: Icon(
                        clinicalIconFromName(o.icone),
                        size: 16,
                        color: AppColors.onPrimaryContainer,
                      ),
                      label: Text(o.nome),
                      labelStyle: textTheme.labelMedium,
                      backgroundColor: AppColors.primaryContainer,
                      side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.4),
                      ),
                      onPressed: () {
                        ref.read(selectedSystemFilterProvider.notifier).state =
                            'todos';
                        ref.read(selectedOrganIdProvider.notifier).state = o.id;
                        context.go('/atlas');
                      },
                    ),
                  ),
                  ...savedDiseases.map(
                    (d) => ActionChip(
                      avatar: Icon(
                        clinicalIconFromName(d.icone),
                        size: 16,
                        color: AppColors.onSurface,
                      ),
                      label: Text(d.nome),
                      labelStyle: textTheme.labelMedium,
                      backgroundColor: AppColors.surfaceContainer,
                      side: const BorderSide(color: AppColors.outline),
                      onPressed: () => context.push('/mind-map/${d.id}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],

            // 4. Consultados Recentemente (100% histórico real)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Consultados Recentemente', style: textTheme.titleMedium),
                GestureDetector(
                  onTap: () => context.go('/maps'),
                  child: Text(
                    'Ver catálogo',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (recentMaps.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.onSurfaceVariant,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ainda não abriste nenhum mapa clínico. Explora um órgão no Atlas 3D ou abre um mapa no catálogo.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recentMaps.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final disease = recentMaps[index];
                    final isFav =
                        studyState.favoriteDiseaseIds.contains(disease.id);

                    return Material(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => context.push('/mind-map/${disease.id}'),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 172,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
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
                          'Anatomia 3D derivada de Z-Anatomy e BodyParts3D (DBCLS).',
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

class _ContextChip extends StatelessWidget {
  const _ContextChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(9999),
          border: active ? null : Border.all(color: AppColors.outline),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color:
                    active ? AppColors.onPrimary : AppColors.onSurfaceVariant,
              ),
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: iconColor),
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
    const strokeWidth = 6.5;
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
