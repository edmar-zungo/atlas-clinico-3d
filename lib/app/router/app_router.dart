import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../features/atlas_3d/presentation/atlas_screen.dart';
import '../../features/mind_maps/presentation/mind_map_screen.dart';
import '../../features/mind_maps/presentation/mind_maps_list_screen.dart';
import '../../features/pharmacology/presentation/pharmacology_screen.dart';
import '../../features/revision/presentation/revision_screen.dart';
import '../../features/search/presentation/global_search_screen.dart';

/// Configuração declarativa de rotas com GoRouter.
/// Usa `bottomNavigationBar` nativa no Scaffold raiz para que qualquer modal
/// aberto com `useRootNavigator: true` apareça sempre acima da navegação.
final GoRouter appRouter = GoRouter(
  initialLocation: '/atlas',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _MainShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/atlas',
              builder: (context, state) => const AtlasScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/maps',
              builder: (context, state) => const MindMapsListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/pharmacology',
              builder: (context, state) => const PharmacologyScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/revision',
              builder: (context, state) => const RevisionScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const GlobalSearchScreen(),
    ),
    GoRoute(
      path: '/mind-map/:id',
      builder: (context, state) {
        final diseaseId = state.pathParameters['id'] ?? 'malaria-grave';
        return MindMapScreen(diseaseId: diseaseId);
      },
    ),
  ],
);

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
