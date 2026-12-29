import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/atlas_3d/domain/organ_model.dart';
import '../../features/mind_maps/domain/disease_model.dart';
import '../../features/pharmacology/domain/drug_model.dart';
import '../../features/revision/domain/flashcard_model.dart';

/// Serviço de dados local.
/// Carrega os JSONs embutidos em `assets/data/` e persiste o progresso real
/// do utilizador (sem dados mockados iniciais) via SharedPreferences.
class LocalDbService {
  static const _kStudiedDiseasesKey = 'studied_diseases_v2';
  static const _kFavoriteDiseasesKey = 'favorite_diseases_v2';
  static const _kFavoriteOrgansKey = 'favorite_organs_v2';
  static const _kMasteredFlashcardsKey = 'mastered_flashcards_v2';
  static const _kRecentDiseasesKey = 'recent_diseases_v2';
  static const _kRecentSearchesKey = 'recent_searches_v2';

  List<OrganModel> _organs = const [];
  List<DiseaseModel> _diseases = const [];
  List<DrugModel> _drugs = const [];
  List<FlashcardModel> _seedFlashcards = const [];
  SharedPreferences? _prefs;
  bool _initialized = false;

  List<OrganModel> get organs => _organs;
  List<DiseaseModel> get diseases => _diseases;
  List<DrugModel> get drugs => _drugs;
  List<FlashcardModel> get flashcards => _seedFlashcards;

  Future<void> initialize() async {
    if (_initialized) return;

    final results = await Future.wait([
      rootBundle.loadString('assets/data/orgaos.json'),
      rootBundle.loadString('assets/data/doencas.json'),
      rootBundle.loadString('assets/data/farmacos.json'),
      rootBundle.loadString('assets/data/flashcards.json'),
      SharedPreferences.getInstance(),
    ]);

    _organs = (jsonDecode(results[0] as String) as List<dynamic>)
        .map((e) => OrganModel.fromJson(e as Map<String, dynamic>))
        .toList();

    _diseases = (jsonDecode(results[1] as String) as List<dynamic>)
        .map((e) => DiseaseModel.fromJson(e as Map<String, dynamic>))
        .toList();

    _drugs = (jsonDecode(results[2] as String) as List<dynamic>)
        .map((e) => DrugModel.fromJson(e as Map<String, dynamic>))
        .toList();

    _seedFlashcards = (jsonDecode(results[3] as String) as List<dynamic>)
        .map((e) => FlashcardModel.fromJson(e as Map<String, dynamic>))
        .toList();

    _prefs = results[4] as SharedPreferences;
    _initialized = true;
  }

  Set<String> loadStudiedDiseases() =>
      (_prefs?.getStringList(_kStudiedDiseasesKey) ?? const []).toSet();

  Future<void> saveStudiedDiseases(Set<String> ids) async {
    await _prefs?.setStringList(_kStudiedDiseasesKey, ids.toList());
  }

  Set<String> loadFavoriteDiseases() =>
      (_prefs?.getStringList(_kFavoriteDiseasesKey) ?? const []).toSet();

  Future<void> saveFavoriteDiseases(Set<String> ids) async {
    await _prefs?.setStringList(_kFavoriteDiseasesKey, ids.toList());
  }

  Set<String> loadFavoriteOrgans() =>
      (_prefs?.getStringList(_kFavoriteOrgansKey) ?? const []).toSet();

  Future<void> saveFavoriteOrgans(Set<String> ids) async {
    await _prefs?.setStringList(_kFavoriteOrgansKey, ids.toList());
  }

  Set<String> loadMasteredFlashcards() =>
      (_prefs?.getStringList(_kMasteredFlashcardsKey) ?? const []).toSet();

  Future<void> saveMasteredFlashcards(Set<String> ids) async {
    await _prefs?.setStringList(_kMasteredFlashcardsKey, ids.toList());
  }

  List<String> loadRecentDiseases() =>
      _prefs?.getStringList(_kRecentDiseasesKey) ?? const [];

  Future<void> saveRecentDiseases(List<String> ids) async {
    await _prefs?.setStringList(_kRecentDiseasesKey, ids);
  }

  List<String> loadRecentSearches() =>
      _prefs?.getStringList(_kRecentSearchesKey) ?? const [];

  Future<void> saveRecentSearches(List<String> terms) async {
    await _prefs?.setStringList(_kRecentSearchesKey, terms);
  }
}
