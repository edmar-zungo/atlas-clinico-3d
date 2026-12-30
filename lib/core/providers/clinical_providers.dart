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

/// Gera dinamicamente flashcards clínicos para TODAS as doenças e TODOS os fármacos,
/// combinados com os cartões de destaque curados em `flashcards.json`.
final flashcardsProvider = Provider<List<FlashcardModel>>((ref) {
  final db = ref.watch(localDbServiceProvider);
  final cards = <FlashcardModel>[...db.flashcards];
  final seenIds = cards.map((c) => c.id).toSet();

  for (final disease in db.diseases) {
    // 1. Diagnóstico
    if (disease.diagnostico.isNotEmpty) {
      final id = 'dyn-diag-${disease.id}';
      if (seenIds.add(id)) {
        final summary = disease.diagnostico
            .map((d) => '• ${d.titulo}: ${d.descricao}')
            .join('\n');
        cards.add(
          FlashcardModel(
            id: id,
            categoria: '${disease.nome} · Diagnóstico',
            contexto: 'doenca',
            doencaId: disease.id,
            pergunta: 'Como se confirma o diagnóstico de ${disease.nomeCompleto}?',
            resposta: summary,
          ),
        );
      }
    }

    // 2. Sinais de alarme (Red Flags)
    if (disease.sinaisAlarme.isNotEmpty) {
      final id = 'dyn-alarm-${disease.id}';
      if (seenIds.add(id)) {
        cards.add(
          FlashcardModel(
            id: id,
            categoria: '${disease.nome} · Alarme',
            contexto: 'alarme',
            doencaId: disease.id,
            pergunta:
                'Quais são os principais sinais de alarme (red flags) em ${disease.nome}?',
            resposta: disease.sinaisAlarme.join(' · '),
          ),
        );
      }
    }

    // 3. Tratamento de 1ª linha
    if (disease.tratamento.isNotEmpty) {
      final id = 'dyn-tx-${disease.id}';
      if (seenIds.add(id)) {
        final tx = disease.tratamento.first;
        cards.add(
          FlashcardModel(
            id: id,
            categoria: '${disease.nome} · Terapêutica',
            contexto: 'doenca',
            doencaId: disease.id,
            farmacoId: tx.farmacoId,
            pergunta:
                'Qual é a abordagem terapêutica de referência para ${disease.nome}?',
            resposta: '${tx.farmaco} (${tx.classe}) — ${tx.nota}',
          ),
        );
      }
    }
  }

  for (final drug in db.drugs) {
    final mechId = 'dyn-drug-mech-${drug.id}';
    if (seenIds.add(mechId)) {
      cards.add(
        FlashcardModel(
          id: mechId,
          categoria: '${drug.nome} · Farmacologia',
          contexto: 'farmaco',
          farmacoId: drug.id,
          pergunta: 'Qual é o mecanismo de ação de ${drug.nome} (${drug.classe})?',
          resposta: drug.mecanismoAcao,
        ),
      );
    }

    if (drug.contraindicacoes.isNotEmpty) {
      final ciId = 'dyn-drug-ci-${drug.id}';
      if (seenIds.add(ciId)) {
        cards.add(
          FlashcardModel(
            id: ciId,
            categoria: '${drug.nome} · Segurança',
            contexto: 'farmaco',
            farmacoId: drug.id,
            pergunta: 'Quais são as principais contraindicações de ${drug.nome}?',
            resposta: drug.contraindicacoes.join(' · '),
          ),
        );
      }
    }
  }

  return cards;
});

/// Os 3 modos de apresentação 3D (todos com rotação 360° real):
/// - [AtlasViewMode.hibrido]: Opção A — Corpo fotorealista M/F + inspeção 3D 360° por órgão
/// - [AtlasViewMode.disseccao]: Opção B — Corpo 3D 360° com camadas (Esquelético/Muscular/Órgãos/Vascular/Nervoso) + opacidade
/// - [AtlasViewMode.galeria]: Opção C — Galeria 3D 360° de órgãos em destaque + mini-mapa corporal M/F
enum AtlasViewMode { hibrido, disseccao, galeria }

/// Sexo anatómico selecionado no Atlas (filtra anatomia e patologias reprodutivas).
enum BiologicalSex { masculino, feminino }

/// Modo visual ativo no Atlas 3D (utilizador escolhe entre A, B ou C).
final atlasViewModeProvider =
    StateProvider<AtlasViewMode>((ref) => AtlasViewMode.hibrido);

/// Sexo biológico ativo no Atlas.
final biologicalSexProvider =
    StateProvider<BiologicalSex>((ref) => BiologicalSex.masculino);

/// Camada ativa no modo Dissecção 3D (Opção B).
final dissectionLayerProvider = StateProvider<String>((ref) => 'completo');

/// Opacidade da pele translúcida no modo Dissecção 3D (0.0 a 0.85).
final skinOpacityProvider = StateProvider<double>((ref) => 0.24);

/// Órgão atualmente selecionado no Atlas 3D (padrão: Coração).
final selectedOrganIdProvider = StateProvider<String>((ref) => 'coracao');

/// Filtro de sistema anatómico ativo no Atlas 3D.
final selectedSystemFilterProvider = StateProvider<String>((ref) => 'todos');

/// Modo de camadas anatómicas (exibe ou oculta rótulos e hotspots secundários).
final showAllLabelsProvider = StateProvider<bool>((ref) => false);

/// Alterna entre motor 3D interativo (.glb via model_viewer_plus) e Vista HD 2.5D.
final interactive3DModeProvider = StateProvider<bool>((ref) => true);

/// Filtro contextual opcional para abrir a aba Revisão focada numa doença específica.
final revisionDiseaseFilterProvider = StateProvider<String?>((ref) => null);

class StudyState {
  const StudyState({
    required this.studiedDiseaseIds,
    required this.favoriteDiseaseIds,
    required this.favoriteOrganIds,
    required this.masteredFlashcardIds,
    required this.recentDiseaseIds,
    required this.recentSearches,
  });

  final Set<String> studiedDiseaseIds;
  final Set<String> favoriteDiseaseIds;
  final Set<String> favoriteOrganIds;
  final Set<String> masteredFlashcardIds;
  final List<String> recentDiseaseIds;
  final List<String> recentSearches;

  StudyState copyWith({
    Set<String>? studiedDiseaseIds,
    Set<String>? favoriteDiseaseIds,
    Set<String>? favoriteOrganIds,
    Set<String>? masteredFlashcardIds,
    List<String>? recentDiseaseIds,
    List<String>? recentSearches,
  }) {
    return StudyState(
      studiedDiseaseIds: studiedDiseaseIds ?? this.studiedDiseaseIds,
      favoriteDiseaseIds: favoriteDiseaseIds ?? this.favoriteDiseaseIds,
      favoriteOrganIds: favoriteOrganIds ?? this.favoriteOrganIds,
      masteredFlashcardIds: masteredFlashcardIds ?? this.masteredFlashcardIds,
      recentDiseaseIds: recentDiseaseIds ?? this.recentDiseaseIds,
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
            masteredFlashcardIds: _db.loadMasteredFlashcards(),
            recentDiseaseIds: _db.loadRecentDiseases(),
            recentSearches: _db.loadRecentSearches(),
          ),
        );

  final LocalDbService _db;

  Future<void> recordDiseaseOpened(String diseaseId) async {
    final next = [
      diseaseId,
      ...state.recentDiseaseIds.where((id) => id != diseaseId),
    ].take(10).toList();
    state = state.copyWith(recentDiseaseIds: next);
    await _db.saveRecentDiseases(next);
  }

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

  Future<void> toggleMasteredFlashcard(String flashcardId) async {
    final next = Set<String>.from(state.masteredFlashcardIds);
    if (!next.remove(flashcardId)) {
      next.add(flashcardId);
    }
    state = state.copyWith(masteredFlashcardIds: next);
    await _db.saveMasteredFlashcards(next);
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
