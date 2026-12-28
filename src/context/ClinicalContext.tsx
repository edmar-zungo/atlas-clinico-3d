import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import orgaosData from '../data/orgaos.json';
import doencasData from '../data/doencas.json';
import farmacosData from '../data/farmacos.json';
import flashcardsData from '../data/flashcards.json';
import type {
  AppRoute,
  DiseaseModel,
  DrugModel,
  FlashcardModel,
  MainTab,
  OrganModel,
} from '../types/clinical';

const K_STUDIED_DISEASES = 'studied_diseases_v1';
const K_FAVORITE_DISEASES = 'favorite_diseases_v1';
const K_FAVORITE_ORGANS = 'favorite_organs_v1';
const K_RECENT_SEARCHES = 'recent_searches_v1';

const DEFAULT_STUDIED = ['malaria-grave', 'hipertensao-arterial', 'infarto-agudo-miocardio'];
const DEFAULT_FAV_DISEASES = ['malaria-grave', 'hipertensao-arterial', 'infarto-agudo-miocardio'];
const DEFAULT_FAV_ORGANS = ['coracao'];
const DEFAULT_RECENT_SEARCHES = ['Malária', 'Artemeter', 'Pulmões', 'Amoxicilina'];

function readStorageList(key: string, fallback: string[]): string[] {
  try {
    const raw = window.localStorage.getItem(key);
    if (!raw) return fallback;
    const parsed = JSON.parse(raw);
    if (Array.isArray(parsed)) {
      return parsed.map(String);
    }
  } catch {
    // Ignore storage parse errors
  }
  return fallback;
}

function writeStorageList(key: string, list: string[]): void {
  try {
    window.localStorage.setItem(key, JSON.stringify(list));
  } catch {
    // Ignore storage quota errors
  }
}

function parseRouteFromPath(pathname: string): AppRoute {
  const clean = pathname.replace(/\/+$/, '') || '/atlas';
  if (clean === '/maps') return { type: 'tab', tab: 'maps' };
  if (clean === '/pharmacology') return { type: 'tab', tab: 'pharmacology' };
  if (clean === '/revision') return { type: 'tab', tab: 'revision' };
  if (clean === '/search') return { type: 'search' };
  if (clean.startsWith('/mind-map/')) {
    const id = decodeURIComponent(clean.slice('/mind-map/'.length)) || 'malaria-grave';
    return { type: 'mind-map', diseaseId: id };
  }
  return { type: 'tab', tab: 'atlas' };
}

function routeToPath(route: AppRoute): string {
  switch (route.type) {
    case 'tab':
      return `/${route.tab}`;
    case 'search':
      return '/search';
    case 'mind-map':
      return `/mind-map/${encodeURIComponent(route.diseaseId)}`;
  }
}

interface ClinicalContextValue {
  organs: OrganModel[];
  diseases: DiseaseModel[];
  drugs: DrugModel[];
  flashcards: FlashcardModel[];

  selectedOrganId: string;
  setSelectedOrganId: (id: string) => void;
  selectedSystemFilter: string;
  setSelectedSystemFilter: (system: string) => void;
  showAllLabels: boolean;
  toggleShowAllLabels: () => void;
  interactive3DMode: boolean;
  toggleInteractive3DMode: () => void;

  studiedDiseaseIds: Set<string>;
  favoriteDiseaseIds: Set<string>;
  favoriteOrganIds: Set<string>;
  recentSearches: string[];
  toggleStudied: (diseaseId: string) => void;
  toggleFavoriteDisease: (diseaseId: string) => void;
  toggleFavoriteOrgan: (organId: string) => void;
  addRecentSearch: (term: string) => void;
  clearRecentSearches: () => void;

  route: AppRoute;
  activeTab: MainTab;
  goToTab: (tab: MainTab) => void;
  pushSearch: () => void;
  pushMindMap: (diseaseId: string) => void;
  goBack: () => void;
  highlightedDrugId: string | null;
  openDrugInPharmacology: (drugId: string) => void;
  clearHighlightedDrug: () => void;
}

const ClinicalContext = createContext<ClinicalContextValue | null>(null);

export function ClinicalProvider({ children }: { children: React.ReactNode }) {
  const organs = orgaosData as OrganModel[];
  const diseases = doencasData as DiseaseModel[];
  const drugs = farmacosData as DrugModel[];
  const flashcards = flashcardsData as FlashcardModel[];

  const [selectedOrganId, setSelectedOrganId] = useState<string>('coracao');
  const [selectedSystemFilter, setSelectedSystemFilter] = useState<string>('todos');
  const [showAllLabels, setShowAllLabels] = useState<boolean>(false);
  const [interactive3DMode, setInteractive3DMode] = useState<boolean>(true);
  const [highlightedDrugId, setHighlightedDrugId] = useState<string | null>(null);

  const [studiedDiseaseIds, setStudiedDiseaseIds] = useState<Set<string>>(
    () => new Set(readStorageList(K_STUDIED_DISEASES, DEFAULT_STUDIED))
  );
  const [favoriteDiseaseIds, setFavoriteDiseaseIds] = useState<Set<string>>(
    () => new Set(readStorageList(K_FAVORITE_DISEASES, DEFAULT_FAV_DISEASES))
  );
  const [favoriteOrganIds, setFavoriteOrganIds] = useState<Set<string>>(
    () => new Set(readStorageList(K_FAVORITE_ORGANS, DEFAULT_FAV_ORGANS))
  );
  const [recentSearches, setRecentSearches] = useState<string[]>(() =>
    readStorageList(K_RECENT_SEARCHES, DEFAULT_RECENT_SEARCHES)
  );

  const [routeStack, setRouteStack] = useState<AppRoute[]>(() => [
    parseRouteFromPath(window.location.pathname),
  ]);
  const [activeTab, setActiveTab] = useState<MainTab>(() => {
    const initial = parseRouteFromPath(window.location.pathname);
    return initial.type === 'tab' ? initial.tab : 'atlas';
  });

  const route = routeStack[routeStack.length - 1];

  useEffect(() => {
    const handlePopState = () => {
      const next = parseRouteFromPath(window.location.pathname);
      if (next.type === 'tab') {
        setActiveTab(next.tab);
      }
      setRouteStack((prev) => {
        if (prev.length > 1) {
          return prev.slice(0, -1);
        }
        return [next];
      });
    };
    window.addEventListener('popstate', handlePopState);
    return () => window.removeEventListener('popstate', handlePopState);
  }, []);

  const syncUrl = useCallback((nextRoute: AppRoute, replace = false) => {
    const path = routeToPath(nextRoute);
    if (window.location.pathname !== path) {
      if (replace) {
        window.history.replaceState(null, '', path);
      } else {
        window.history.pushState(null, '', path);
      }
    }
  }, []);

  const goToTab = useCallback(
    (tab: MainTab) => {
      const next: AppRoute = { type: 'tab', tab };
      setActiveTab(tab);
      setRouteStack([next]);
      syncUrl(next, true);
    },
    [syncUrl]
  );

  const pushSearch = useCallback(() => {
    const next: AppRoute = { type: 'search' };
    setRouteStack((prev) => [...prev, next]);
    syncUrl(next);
  }, [syncUrl]);

  const pushMindMap = useCallback(
    (diseaseId: string) => {
      const next: AppRoute = { type: 'mind-map', diseaseId };
      setRouteStack((prev) => [...prev, next]);
      syncUrl(next);
    },
    [syncUrl]
  );

  const goBack = useCallback(() => {
    setRouteStack((prev) => {
      if (prev.length > 1) {
        const nextStack = prev.slice(0, -1);
        const top = nextStack[nextStack.length - 1];
        if (top.type === 'tab') {
          setActiveTab(top.tab);
        }
        syncUrl(top, true);
        return nextStack;
      }
      const fallback: AppRoute = { type: 'tab', tab: activeTab };
      syncUrl(fallback, true);
      return [fallback];
    });
  }, [activeTab, syncUrl]);

  const openDrugInPharmacology = useCallback(
    (drugId: string) => {
      setHighlightedDrugId(drugId);
      goToTab('pharmacology');
    },
    [goToTab]
  );

  const clearHighlightedDrug = useCallback(() => {
    setHighlightedDrugId(null);
  }, []);

  const toggleShowAllLabels = useCallback(() => {
    setShowAllLabels((v) => !v);
  }, []);

  const toggleInteractive3DMode = useCallback(() => {
    setInteractive3DMode((v) => !v);
  }, []);

  const toggleStudied = useCallback((diseaseId: string) => {
    setStudiedDiseaseIds((prev) => {
      const next = new Set(prev);
      if (next.has(diseaseId)) next.delete(diseaseId);
      else next.add(diseaseId);
      writeStorageList(K_STUDIED_DISEASES, Array.from(next));
      return next;
    });
  }, []);

  const toggleFavoriteDisease = useCallback((diseaseId: string) => {
    setFavoriteDiseaseIds((prev) => {
      const next = new Set(prev);
      if (next.has(diseaseId)) next.delete(diseaseId);
      else next.add(diseaseId);
      writeStorageList(K_FAVORITE_DISEASES, Array.from(next));
      return next;
    });
  }, []);

  const toggleFavoriteOrgan = useCallback((organId: string) => {
    setFavoriteOrganIds((prev) => {
      const next = new Set(prev);
      if (next.has(organId)) next.delete(organId);
      else next.add(organId);
      writeStorageList(K_FAVORITE_ORGANS, Array.from(next));
      return next;
    });
  }, []);

  const addRecentSearch = useCallback((term: string) => {
    const clean = term.trim();
    if (!clean) return;
    setRecentSearches((prev) => {
      const next = [
        clean,
        ...prev.filter((t) => t.toLowerCase() !== clean.toLowerCase()),
      ].slice(0, 8);
      writeStorageList(K_RECENT_SEARCHES, next);
      return next;
    });
  }, []);

  const clearRecentSearches = useCallback(() => {
    setRecentSearches([]);
    writeStorageList(K_RECENT_SEARCHES, []);
  }, []);

  const value = useMemo<ClinicalContextValue>(
    () => ({
      organs,
      diseases,
      drugs,
      flashcards,
      selectedOrganId,
      setSelectedOrganId,
      selectedSystemFilter,
      setSelectedSystemFilter,
      showAllLabels,
      toggleShowAllLabels,
      interactive3DMode,
      toggleInteractive3DMode,
      studiedDiseaseIds,
      favoriteDiseaseIds,
      favoriteOrganIds,
      recentSearches,
      toggleStudied,
      toggleFavoriteDisease,
      toggleFavoriteOrgan,
      addRecentSearch,
      clearRecentSearches,
      route,
      activeTab,
      goToTab,
      pushSearch,
      pushMindMap,
      goBack,
      highlightedDrugId,
      openDrugInPharmacology,
      clearHighlightedDrug,
    }),
    [
      organs,
      diseases,
      drugs,
      flashcards,
      selectedOrganId,
      selectedSystemFilter,
      showAllLabels,
      toggleShowAllLabels,
      interactive3DMode,
      toggleInteractive3DMode,
      studiedDiseaseIds,
      favoriteDiseaseIds,
      favoriteOrganIds,
      recentSearches,
      toggleStudied,
      toggleFavoriteDisease,
      toggleFavoriteOrgan,
      addRecentSearch,
      clearRecentSearches,
      route,
      activeTab,
      goToTab,
      pushSearch,
      pushMindMap,
      goBack,
      highlightedDrugId,
      openDrugInPharmacology,
      clearHighlightedDrug,
    ]
  );

  return <ClinicalContext.Provider value={value}>{children}</ClinicalContext.Provider>;
}

export function useClinical(): ClinicalContextValue {
  const ctx = useContext(ClinicalContext);
  if (!ctx) {
    throw new Error('useClinical must be used within ClinicalProvider');
  }
  return ctx;
}
