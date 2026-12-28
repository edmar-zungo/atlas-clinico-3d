import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/local_db_service.dart';
import '../../features/atlas_3d/domain/organ_model.dart';
import '../../features/mind_maps/domain/disease_model.dart';
import '../../features/pharmacology/domain/drug_model.dart';
import '../../features/revision/domain/flashcard_model.dart';

/// Instância singleton inicializada no arranque da app (main.dart).
final localDbServiceProvider = Provider<LocalDbService>((ref) {
  throw UnimplementedError('localDbServiceProvider must be overridden in main');
});

final organsProvider = Provider<List<OrganModel>>(
  (ref) => ref.watch(localDbServiceProvider).organs,
);

final diseasesProvider = Provider<List<DiseaseModel>>(
  (ref) => ref.watch(localDbServiceProvider).diseases,
);

final drugsProvider = Provider<List<DrugModel>>(
  (ref) => ref.watch(localDbServiceProvider).drugs,
);

final flashcardsProvider = Provider<List<FlashcardModel>>(
  (ref) => ref.watch(localDbServiceProvider).flashcards,
);

/// Órgão atualmente selecionado no Atlas 3D (padrão: Coração).
final selectedOrganIdProvider = StateProvider<String>((ref) => 'coracao');

/// Filtro de sistema anatómico ativo no Atlas 3D.
final selectedSystemFilterProvider = StateProvider<String>((ref) => 'todos');

/// Modo de camadas anatómicas (exibe ou oculta rótulos e hotspots secundários).
final showAllLabelsProvider = StateProvider<bool>((ref) => false);

/// Alterna entre motor 3D interativo (.glb via model_viewer_plus) e Vista HD 2.5D.
final interactive3DModeProvider = StateProvider<bool>((ref) => true);

class StudyState {
  const StudyState({
    required this.studiedDiseaseIds,
    required this.favoriteDiseaseIds,
    required this.favoriteOrganIds,
    required this.recentSearches,
  });

  final Set<String> studiedDiseaseIds;
  final Set<String> favoriteDiseaseIds;
  final Set<String> favoriteOrganIds;
  final List<String> recentSearches;

  StudyState copyWith({
    Set<String>? studiedDiseaseIds,
    Set<String>? favoriteDiseaseIds,
    Set<String>? favoriteOrganIds,
    List<String>? recentSearches,
  }) {
    return StudyState(
      studiedDiseaseIds: studiedDiseaseIds ?? this.studiedDiseaseIds,
      favoriteDiseaseIds: favoriteDiseaseIds ?? this.favoriteDiseaseIds,
      favoriteOrganIds: favoriteOrganIds ?? this.favoriteOrganIds,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

class StudyStateNotifier extends StateNotifier<StudyState> {
  StudyStateNotifier(this._db)
      : super(
          StudyState(
            studiedDiseaseIds: _db.loadStudiedDiseases(),
            favoriteDiseaseIds: _db.loadFavoriteDiseases(),
            favoriteOrganIds: _db.loadFavoriteOrgans(),
            recentSearches: _db.loadRecentSearches(),
          ),
        );

  final LocalDbService _db;

  Future<void> toggleStudied(String diseaseId) async {
    final next = Set<String>.from(state.studiedDiseaseIds);
    if (!next.remove(diseaseId)) {
      next.add(diseaseId);
    }
    state = state.copyWith(studiedDiseaseIds: next);
    await _db.saveStudiedDiseases(next);
  }

  Future<void> toggleFavoriteDisease(String diseaseId) async {
    final next = Set<String>.from(state.favoriteDiseaseIds);
    if (!next.remove(diseaseId)) {
      next.add(diseaseId);
    }
    state = state.copyWith(favoriteDiseaseIds: next);
    await _db.saveFavoriteDiseases(next);
  }

  Future<void> toggleFavoriteOrgan(String organId) async {
    final next = Set<String>.from(state.favoriteOrganIds);
    if (!next.remove(organId)) {
      next.add(organId);
    }
    state = state.copyWith(favoriteOrganIds: next);
    await _db.saveFavoriteOrgans(next);
  }

  Future<void> addRecentSearch(String term) async {
    final clean = term.trim();
    if (clean.isEmpty) return;
    final next = [
      clean,
      ...state.recentSearches.where(
        (t) => t.toLowerCase() != clean.toLowerCase(),
      ),
    ].take(8).toList();
    state = state.copyWith(recentSearches: next);
    await _db.saveRecentSearches(next);
  }

  Future<void> clearRecentSearches() async {
    state = state.copyWith(recentSearches: const []);
    await _db.saveRecentSearches(const []);
  }
}

final studyStateProvider =
    StateNotifierProvider<StudyStateNotifier, StudyState>((ref) {
  final db = ref.watch(localDbServiceProvider);
  return StudyStateNotifier(db);
});
