import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../domain/disease_model.dart';
import 'widgets/disease_tabs.dart';
import 'widgets/interactive_node_tree.dart';

/// Ecrã 3: Mapa Mental Clínico Visual (Detalhe da Doença).
class MindMapScreen extends ConsumerStatefulWidget {
  const MindMapScreen({
    super.key,
    required this.diseaseId,
  });

  final String diseaseId;

  @override
  ConsumerState<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends ConsumerState<MindMapScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(studyStateProvider.notifier)
            .recordDiseaseOpened(widget.diseaseId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final diseases = ref.watch(diseasesProvider);
    final studyState = ref.watch(studyStateProvider);

    final disease = diseases.firstWhere(
      (d) => d.id == widget.diseaseId,
      orElse: () => diseases.first,
    );

    final isFavorite = studyState.favoriteDiseaseIds.contains(disease.id);
    final isStudied = studyState.studiedDiseaseIds.contains(disease.id);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.outline),
        ),
        leading: IconButton(
          onPressed: () => context.pop(),
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          disease.nome,
          style: textTheme.headlineLarge,
        ),
        actions: [
          IconButton(
            onPressed: () => ref
                .read(studyStateProvider.notifier)
                .toggleFavoriteDisease(disease.id),
            tooltip: isFavorite ? 'Remover dos favoritos' : 'Guardar',
            icon: Icon(
              isFavorite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isFavorite ? AppColors.primary : AppColors.onSurface,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroSummaryCard(disease: disease),
                  const SizedBox(height: 18),
                  DiseaseTabs(
                    selectedIndex: _selectedTab,
                    onChanged: (i) => setState(() => _selectedTab = i),
                  ),
                  const SizedBox(height: 18),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    child: switch (_selectedTab) {
                      0 => InteractiveNodeTree(
                          key: const ValueKey('mapa'),
                          disease: disease,
                        ),
                      1 => _SymptomsPanel(
                          key: const ValueKey('sintomas'),
                          disease: disease,
                        ),
                      2 => _DiagnosisPanel(
                          key: const ValueKey('diagnostico'),
                          disease: disease,
                        ),
                      _ => _TreatmentPanel(
                          key: const ValueKey('tratamento'),
                          disease: disease,
                        ),
                    },
                  ),
                ],
              ),
            ),
          ),

          // Grounded Bottom Action Bar
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(
                top: BorderSide(color: AppColors.outline, width: 1),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => ref
                        .read(studyStateProvider.notifier)
                        .toggleStudied(disease.id),
                    style: FilledButton.styleFrom(
                      backgroundColor: isStudied
                          ? AppColors.primaryContainer
                          : AppColors.primary,
                      foregroundColor: isStudied
                          ? AppColors.onPrimaryContainer
                          : AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      isStudied
                          ? Icons.verified_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 19,
                    ),
                    label: Text(
                      isStudied ? 'Estudado' : 'Marcar como Estudado',
                      style: textTheme.labelLarge?.copyWith(
                        color: isStudied
                            ? AppColors.onPrimaryContainer
                            : AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(revisionDiseaseFilterProvider.notifier).state =
                        disease.id;
                    context.go('/revision');
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainer,
                    foregroundColor: AppColors.onSurface,
                    side: const BorderSide(color: AppColors.outline),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.style_rounded, size: 18),
                  label: Text('Flashcards', style: textTheme.labelLarge),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({required this.disease});

  final DiseaseModel disease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (disease.imagemAsset != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                disease.imagemAsset!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: disease.urgencia
                    ? AppColors.errorContainer
                    : AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                clinicalIconFromName(disease.icone),
                size: 26,
                color: disease.urgencia
                    ? AppColors.onErrorContainer
                    : AppColors.onPrimaryContainer,
              ),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: disease.urgencia
                        ? AppColors.errorContainer
                        : AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    disease.sistemaLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: disease.urgencia
                          ? AppColors.onErrorContainer
                          : AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  disease.resumo,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurface,
                    height: 1.45,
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

class _SymptomsPanel extends StatelessWidget {
  const _SymptomsPanel({super.key, required this.disease});

  final DiseaseModel disease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...disease.sintomas.map(
          (s) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: s.alarme
                  ? AppColors.errorContainer.withValues(alpha: 0.4)
                  : AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: s.alarme
                    ? AppColors.coralRed.withValues(alpha: 0.5)
                    : AppColors.outline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      s.alarme
                          ? Icons.warning_amber_rounded
                          : Icons.thermostat_rounded,
                      size: 18,
                      color: s.alarme
                          ? AppColors.onErrorContainer
                          : AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s.titulo, style: textTheme.titleMedium),
                    ),
                    if (s.alarme)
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
                          'Alarme',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.onErrorContainer,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  s.descricao,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (disease.sinaisAlarme.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Sinais de Alarme (Red Flags)',
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.onErrorContainer,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: disease.sinaisAlarme
                .map(
                  (flag) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: AppColors.coralRed.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      flag,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onErrorContainer,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _DiagnosisPanel extends StatelessWidget {
  const _DiagnosisPanel({super.key, required this.disease});

  final DiseaseModel disease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: disease.diagnostico
          .map(
            (item) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.biotech_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(item.titulo, style: textTheme.titleMedium),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.descricao,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _TreatmentPanel extends StatelessWidget {
  const _TreatmentPanel({super.key, required this.disease});

  final DiseaseModel disease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: disease.tratamento
          .map(
            (tx) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.pharmaIndigo.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(tx.farmaco, style: textTheme.titleMedium),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          tx.classe,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tx.nota,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
