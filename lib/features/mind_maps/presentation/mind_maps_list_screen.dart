import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/clinical_providers.dart';
import '../../../core/utils/clinical_icons.dart';
import '../../../core/widgets/offline_badge.dart';
import '../../../core/widgets/search_bar_widget.dart';

/// Catálogo de Mapas Mentais Clínicos acessível a partir do separador "Mapas"
/// da barra de navegação inferior.
class MindMapsListScreen extends ConsumerStatefulWidget {
  const MindMapsListScreen({super.key});

  @override
  ConsumerState<MindMapsListScreen> createState() => _MindMapsListScreenState();
}

class _MindMapsListScreenState extends ConsumerState<MindMapsListScreen> {
  String _selectedSystem = 'todos';

  static const _filters = [
    ('todos', 'Todos'),
    ('infeccioso', 'Infecioso'),
    ('cardiovascular', 'Cardiovascular'),
    ('respiratorio', 'Respiratório'),
    ('nervoso', 'Nervoso'),
    ('digestivo', 'Digestivo'),
  ];

  @override
  Widget build(BuildContext context) {
    final diseases = ref.watch(diseasesProvider);
    final studyState = ref.watch(studyStateProvider);
    final textTheme = Theme.of(context).textTheme;

    final filtered = _selectedSystem == 'todos'
        ? diseases
        : diseases.where((d) => d.sistema == _selectedSystem).toList();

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mapas Clínicos', style: textTheme.displayMedium),
                        const OfflineBadge(label: 'Offline', usePinIcon: true),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SearchBarWidget(
                      hintText: 'Pesquisar mapa mental ou sintoma...',
                      readOnly: true,
                      onTap: () => context.push('/search'),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final (id, label) = _filters[index];
                          final active = id == _selectedSystem;
                          return InkWell(
                            onTap: () => setState(() => _selectedSystem = id),
                            borderRadius: BorderRadius.circular(9999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary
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
                                      ? AppColors.onPrimary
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final disease = filtered[index];
                  final isStudied =
                      studyState.studiedDiseaseIds.contains(disease.id);

                  return Material(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => context.push('/mind-map/${disease.id}'),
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
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: disease.urgencia
                                    ? AppColors.errorContainer
                                    : AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                clinicalIconFromName(disease.icone),
                                color: disease.urgencia
                                    ? AppColors.onErrorContainer
                                    : AppColors.onPrimaryContainer,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          disease.nomeCompleto,
                                          style: textTheme.titleMedium,
                                        ),
                                      ),
                                      if (isStudied)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 16,
                                          color: AppColors.primary,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${disease.sistemaLabel} · ${disease.ramos.length} ramos',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ],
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
    );
  }
}
