import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/search_bar_widget.dart';
import '../domain/drug_model.dart';

/// Ecrã 4: Guia Farmacológico (Fármacos & Mecanismos) com ficha de posologia modal.
class PharmacologyScreen extends ConsumerStatefulWidget {
  const PharmacologyScreen({super.key});

  @override
  ConsumerState<PharmacologyScreen> createState() => _PharmacologyScreenState();
}

class _PharmacologyScreenState extends ConsumerState<PharmacologyScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'todos';

  static const _categories = [
    ('todos', 'Todos'),
    ('antibioticos', 'Antibióticos'),
    ('anti-hipertensores', 'Anti-hipertensores'),
    ('antimalaricos', 'Antimaláricos'),
    ('endocrino', 'Endócrino'),
    ('analgesicos', 'Analgésicos'),
    ('outros', 'Outros'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDrugDosingSheet(BuildContext context, DrugModel drug) {
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfaceContainerLow,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.outline,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              drug.nome,
                              style: textTheme.headlineLarge,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            tooltip: 'Fechar',
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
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
                          drug.classe,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.outline),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      MediaQuery.of(ctx).padding.bottom + 24,
                    ),
                    children: [
                      _DosingSection(
                        title: 'Mecanismo de Ação',
                        accent: AppColors.secondary,
                        body: drug.mecanismoAcao,
                      ),
                      const SizedBox(height: 14),
                      _DosingSection(
                        title: 'Posologia de Referência',
                        accent: AppColors.primary,
                        body: drug.posologia,
                      ),
                      if (drug.indicacoes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _BulletSection(
                          title: 'Indicações Clínicas',
                          items: drug.indicacoes,
                          dotColor: AppColors.primary,
                        ),
                      ],
                      if (drug.contraindicacoes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _BulletSection(
                          title: 'Contraindicações',
                          items: drug.contraindicacoes,
                          dotColor: AppColors.coralRed,
                        ),
                      ],
                      if (drug.interacoes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _BulletSection(
                          title: 'Interações Relevantes',
                          items: drug.interacoes,
                          dotColor: AppColors.clinicalAmber,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allDrugs = ref.watch(drugsProvider);
    final query = _searchController.text.trim().toLowerCase();
    final textTheme = Theme.of(context).textTheme;

    final filteredDrugs = allDrugs.where((drug) {
      final matchesCategory =
          _selectedCategory == 'todos' || drug.categoria == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          drug.nome.toLowerCase().contains(query) ||
          drug.classe.toLowerCase().contains(query) ||
          drug.mecanismoAcao.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Farmacologia', style: textTheme.displayMedium),
                    const SizedBox(height: 12),
                    SearchBarWidget(
                      controller: _searchController,
                      hintText: 'Buscar fármaco ou classe...',
                      accentColor: AppColors.secondary,
                      isHighlighted: query.isNotEmpty,
                      onChanged: (_) => setState(() {}),
                      onClear: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final (id, label) = _categories[index];
                          final active = id == _selectedCategory;

                          return InkWell(
                            onTap: () => setState(() => _selectedCategory = id),
                            borderRadius: BorderRadius.circular(9999),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.secondary
                                    : AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(9999),
                                border: active
                                    ? null
                                    : Border.all(color: AppColors.outline),
                              ),
                              child: Text(
                                label,
                                style: textTheme.labelMedium?.copyWith(
                                  color: active
                                      ? AppColors.onSecondary
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: filteredDrugs.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Text(
                            'Nenhum fármaco encontrado para "$query".',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SliverList.separated(
                      itemCount: filteredDrugs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final drug = filteredDrugs[index];
                        return _DrugCard(
                          drug: drug,
                          onTap: () => _openDrugDosingSheet(context, drug),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrugCard extends StatelessWidget {
  const _DrugCard({
    required this.drug,
    required this.onTap,
  });

  final DrugModel drug;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(drug.nome, style: textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            drug.classe,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Mecanismo de Ação',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                drug.mecanismoAcao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              if (drug.alerta != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        clinicalIconFromName(drug.alertaIcone),
                        size: 14,
                        color: AppColors.onWarningContainer,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          drug.alerta!,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.onWarningContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DosingSection extends StatelessWidget {
  const _DosingSection({
    required this.title,
    required this.accent,
    required this.body,
  });

  final String title;
  final Color accent;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.labelMedium?.copyWith(color: accent),
          ),
          const SizedBox(height: 6),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _BulletSection extends StatelessWidget {
  const _BulletSection({
    required this.title,
    required this.items,
    required this.dotColor,
  });

  final String title;
  final List<String> items;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
