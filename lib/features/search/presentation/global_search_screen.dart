import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/search_bar_widget.dart';
import '../../atlas_3d/domain/organ_model.dart';
import '../../mind_maps/domain/disease_model.dart';
import '../../pharmacology/domain/drug_model.dart';

enum _SearchFilter { tudo, doencas, orgaos, farmacos }

/// Ecrã 5 (Stitch): Pesquisa Global Instantânea 100% Offline.
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  _SearchFilter _filter = _SearchFilter.tudo;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyRecentTerm(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stopwatch = Stopwatch()..start();
    final diseases = ref.watch(diseasesProvider);
    final drugs = ref.watch(drugsProvider);
    final organs = ref.watch(organsProvider);
    final studyState = ref.watch(studyStateProvider);
    final textTheme = Theme.of(context).textTheme;

    final query = _controller.text.trim().toLowerCase();

    final matchedDiseases = (_filter == _SearchFilter.tudo ||
            _filter == _SearchFilter.doencas)
        ? diseases.where((d) {
            if (query.isEmpty) return true;
            return d.nome.toLowerCase().contains(query) ||
                d.nomeCompleto.toLowerCase().contains(query) ||
                d.sistemaLabel.toLowerCase().contains(query) ||
                d.resumo.toLowerCase().contains(query);
          }).toList()
        : const <DiseaseModel>[];

    final matchedDrugs = (_filter == _SearchFilter.tudo ||
            _filter == _SearchFilter.farmacos)
        ? drugs.where((f) {
            if (query.isEmpty) return true;
            return f.nome.toLowerCase().contains(query) ||
                f.classe.toLowerCase().contains(query) ||
                f.mecanismoAcao.toLowerCase().contains(query);
          }).toList()
        : const <DrugModel>[];

    final matchedOrgans = (_filter == _SearchFilter.tudo ||
            _filter == _SearchFilter.orgaos)
        ? organs.where((o) {
            if (query.isEmpty) return true;
            return o.nome.toLowerCase().contains(query) ||
                o.nomeCompleto.toLowerCase().contains(query) ||
                o.sistemaLabel.toLowerCase().contains(query);
          }).toList()
        : const <OrganModel>[];

    final totalResults =
        matchedDiseases.length + matchedDrugs.length + matchedOrgans.length;
    stopwatch.stop();
    final elapsedSeconds =
        (stopwatch.elapsedMicroseconds / 1000000).clamp(0.01, 9.99);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top Focused Search Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => context.pop(),
                        borderRadius: BorderRadius.circular(9999),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SearchBarWidget(
                          controller: _controller,
                          hintText: 'Pesquisar doença, órgão ou fármaco...',
                          autofocus: true,
                          isHighlighted: true,
                          onChanged: (_) => setState(() {}),
                          onClear: () {
                            _controller.clear();
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Segmented Filter (Tudo, Doenças, Órgãos, Fármacos)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      children: [
                        _FilterTab(
                          label: 'Tudo',
                          selected: _filter == _SearchFilter.tudo,
                          onTap: () =>
                              setState(() => _filter = _SearchFilter.tudo),
                        ),
                        _FilterTab(
                          label: 'Doenças',
                          selected: _filter == _SearchFilter.doencas,
                          onTap: () =>
                              setState(() => _filter = _SearchFilter.doencas),
                        ),
                        _FilterTab(
                          label: 'Órgãos',
                          selected: _filter == _SearchFilter.orgaos,
                          onTap: () =>
                              setState(() => _filter = _SearchFilter.orgaos),
                        ),
                        _FilterTab(
                          label: 'Fármacos',
                          selected: _filter == _SearchFilter.farmacos,
                          onTap: () =>
                              setState(() => _filter = _SearchFilter.farmacos),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Results & Recent Searches
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$totalResults resultados instantâneos (Offline)',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${elapsedSeconds.toStringAsFixed(2)}s',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (totalResults == 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Text(
                          'Sem resultados offline para "${_controller.text}".',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),

                  // Doenças
                  ...matchedDiseases.map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SearchResultCard(
                        icon: Icons.account_tree_rounded,
                        iconBg: AppColors.primaryContainer,
                        iconFg: AppColors.onPrimaryContainer,
                        typeLabel: 'Doença',
                        typeColor: AppColors.primary,
                        metaLabel: d.sistemaLabel,
                        title: d.nome,
                        onTap: () {
                          ref
                              .read(studyStateProvider.notifier)
                              .addRecentSearch(d.nome);
                          context.push('/mind-map/${d.id}');
                        },
                      ),
                    ),
                  ),

                  // Fármacos
                  ...matchedDrugs.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SearchResultCard(
                        icon: Icons.medication_rounded,
                        iconBg: AppColors.secondaryContainer,
                        iconFg: AppColors.onSecondaryContainer,
                        typeLabel: 'Fármaco',
                        typeColor: AppColors.secondary,
                        metaLabel: f.classe,
                        title: f.nome,
                        onTap: () {
                          ref
                              .read(studyStateProvider.notifier)
                              .addRecentSearch(f.nome);
                          context.go('/pharmacology');
                        },
                      ),
                    ),
                  ),

                  // Órgãos
                  ...matchedOrgans.map(
                    (o) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SearchResultCard(
                        icon: clinicalIconFromName(o.icone),
                        iconBg: AppColors.primaryContainer,
                        iconFg: AppColors.onPrimaryContainer,
                        typeLabel: 'Órgão',
                        typeColor: AppColors.primary,
                        metaLabel: 'Atlas 3D',
                        title: o.nomeCompleto,
                        onTap: () {
                          ref
                              .read(studyStateProvider.notifier)
                              .addRecentSearch(o.nome);
                          ref.read(selectedOrganIdProvider.notifier).state =
                              o.id;
                          context.go('/atlas');
                        },
                      ),
                    ),
                  ),

                  // Recent Searches
                  if (studyState.recentSearches.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(color: AppColors.outline),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pesquisas recentes', style: textTheme.titleMedium),
                        TextButton(
                          onPressed: () => ref
                              .read(studyStateProvider.notifier)
                              .clearRecentSearches(),
                          child: Text(
                            'Limpar',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: studyState.recentSearches
                          .map(
                            (term) => InkWell(
                              onTap: () => _applyRecentTerm(term),
                              borderRadius: BorderRadius.circular(9999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(color: AppColors.outline),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.history_rounded,
                                      size: 14,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      term,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9999),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.typeLabel,
    required this.typeColor,
    required this.metaLabel,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String typeLabel;
  final Color typeColor;
  final String metaLabel;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          typeLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: typeColor,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '·',
                            style: TextStyle(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            metaLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(title, style: textTheme.titleMedium),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
