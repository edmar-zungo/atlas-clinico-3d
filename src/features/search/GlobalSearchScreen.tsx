import { useMemo, useState } from 'react';
import { ArrowLeft, ChevronRight, GitFork, History, Pill } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { SearchBar } from '../../components/SearchBar';
import { useClinical } from '../../context/ClinicalContext';

type SearchFilter = 'tudo' | 'doencas' | 'orgaos' | 'farmacos';

const FILTER_TABS: { id: SearchFilter; label: string }[] = [
  { id: 'tudo', label: 'Tudo' },
  { id: 'doencas', label: 'Doenças' },
  { id: 'orgaos', label: 'Órgãos' },
  { id: 'farmacos', label: 'Fármacos' },
];

export function GlobalSearchScreen() {
  const {
    diseases,
    drugs,
    organs,
    recentSearches,
    addRecentSearch,
    clearRecentSearches,
    setSelectedOrganId,
    goBack,
    goToTab,
    pushMindMap,
    openDrugInPharmacology,
  } = useClinical();

  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<SearchFilter>('tudo');

  const { matchedDiseases, matchedDrugs, matchedOrgans, elapsedText } = useMemo(() => {
    const start = performance.now();
    const q = query.trim().toLowerCase();

    const mDiseases =
      filter === 'tudo' || filter === 'doencas'
        ? diseases.filter((d) => {
            if (!q) return true;
            return (
              d.nome.toLowerCase().includes(q) ||
              d.nomeCompleto.toLowerCase().includes(q) ||
              d.sistemaLabel.toLowerCase().includes(q) ||
              d.resumo.toLowerCase().includes(q)
            );
          })
        : [];

    const mDrugs =
      filter === 'tudo' || filter === 'farmacos'
        ? drugs.filter((f) => {
            if (!q) return true;
            return (
              f.nome.toLowerCase().includes(q) ||
              f.classe.toLowerCase().includes(q) ||
              f.mecanismoAcao.toLowerCase().includes(q)
            );
          })
        : [];

    const mOrgans =
      filter === 'tudo' || filter === 'orgaos'
        ? organs.filter((o) => {
            if (!q) return true;
            return (
              o.nome.toLowerCase().includes(q) ||
              o.nomeCompleto.toLowerCase().includes(q) ||
              o.sistemaLabel.toLowerCase().includes(q)
            );
          })
        : [];

    const elapsedSec = Math.max(0.01, (performance.now() - start) / 1000);
    return {
      matchedDiseases: mDiseases,
      matchedDrugs: mDrugs,
      matchedOrgans: mOrgans,
      elapsedText: `${elapsedSec.toFixed(2)}s`,
    };
  }, [diseases, drugs, organs, query, filter]);

  const totalResults =
    matchedDiseases.length + matchedDrugs.length + matchedOrgans.length;

  return (
    <div className="flex h-full w-full flex-col bg-[#0B1120]">
      {/* Focused Search Header */}
      <header className="px-4 pt-3">
        <div className="mx-auto max-w-xl space-y-4">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={goBack}
              aria-label="Voltar"
              className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full border border-[#334155] bg-[#111827] text-[#F1F5F9] transition-colors hover:border-[#475569]"
            >
              <ArrowLeft size={20} />
            </button>
            <div className="min-w-0 flex-1">
              <SearchBar
                hintText="Pesquisar doença, órgão ou fármaco..."
                value={query}
                onChange={setQuery}
                onClear={() => setQuery('')}
                autoFocus
                isHighlighted
              />
            </div>
          </div>

          {/* Segmented Filter */}
          <div className="grid grid-cols-4 rounded-full border border-[#334155] bg-[#111827] p-1">
            {FILTER_TABS.map((tab) => {
              const active = tab.id === filter;
              return (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => setFilter(tab.id)}
                  className={`rounded-full py-2 text-xs font-semibold transition-colors ${
                    active
                      ? 'bg-[#14B8A6] text-[#00201C]'
                      : 'text-[#94A3B8] hover:text-[#F1F5F9]'
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>
        </div>
      </header>

      {/* Results & Recent Searches */}
      <main className="flex-1 overflow-y-auto px-4 pb-8 pt-5">
        <div className="mx-auto max-w-xl">
          <div className="mb-3 flex items-center justify-between">
            <span className="text-xs font-semibold text-[#94A3B8]">
              {totalResults} resultados instantâneos (Offline)
            </span>
            <span className="text-xs font-semibold text-[#14B8A6]">{elapsedText}</span>
          </div>

          {totalResults === 0 && (
            <div className="py-10 text-center text-sm text-[#94A3B8]">
              Sem resultados offline para &ldquo;{query}&rdquo;.
            </div>
          )}

          <div className="space-y-2.5">
            {matchedDiseases.map((d) => (
              <SearchResultCard
                key={`disease-${d.id}`}
                icon={<GitFork size={20} />}
                iconBg="bg-[#003731] text-[#71F8E4]"
                typeLabel="Doença"
                typeColor="text-[#14B8A6]"
                metaLabel={d.sistemaLabel}
                title={d.nome}
                onClick={() => {
                  addRecentSearch(d.nome);
                  pushMindMap(d.id);
                }}
              />
            ))}

            {matchedDrugs.map((f) => (
              <SearchResultCard
                key={`drug-${f.id}`}
                icon={<Pill size={20} />}
                iconBg="bg-[#2F2EBE] text-[#E1E0FF]"
                typeLabel="Fármaco"
                typeColor="text-[#8083FF]"
                metaLabel={f.classe}
                title={f.nome}
                onClick={() => {
                  addRecentSearch(f.nome);
                  openDrugInPharmacology(f.id);
                }}
              />
            ))}

            {matchedOrgans.map((o) => (
              <SearchResultCard
                key={`organ-${o.id}`}
                icon={<ClinicalIcon name={o.icone} size={20} />}
                iconBg="bg-[#003731] text-[#71F8E4]"
                typeLabel="Órgão"
                typeColor="text-[#14B8A6]"
                metaLabel="Atlas 3D"
                title={o.nomeCompleto}
                onClick={() => {
                  addRecentSearch(o.nome);
                  setSelectedOrganId(o.id);
                  goToTab('atlas');
                }}
              />
            ))}
          </div>

          {/* Recent Searches */}
          {recentSearches.length > 0 && (
            <section className="mt-6 border-t border-[#334155] pt-4">
              <div className="flex items-center justify-between">
                <h2 className="font-display text-base font-semibold text-[#F1F5F9]">
                  Pesquisas recentes
                </h2>
                <button
                  type="button"
                  onClick={clearRecentSearches}
                  className="text-xs font-semibold text-[#94A3B8] hover:text-[#F1F5F9]"
                >
                  Limpar
                </button>
              </div>

              <div className="mt-3 flex flex-wrap gap-2">
                {recentSearches.map((term) => (
                  <button
                    key={term}
                    type="button"
                    onClick={() => setQuery(term)}
                    className="inline-flex items-center gap-1.5 rounded-full border border-[#334155] bg-[#111827] px-3 py-1.5 text-xs font-semibold text-[#94A3B8] transition-colors hover:border-[#475569] hover:text-[#F1F5F9]"
                  >
                    <History size={14} />
                    <span>{term}</span>
                  </button>
                ))}
              </div>
            </section>
          )}
        </div>
      </main>
    </div>
  );
}

function SearchResultCard({
  icon,
  iconBg,
  typeLabel,
  typeColor,
  metaLabel,
  title,
  onClick,
}: {
  icon: React.ReactNode;
  iconBg: string;
  typeLabel: string;
  typeColor: string;
  metaLabel: string;
  title: string;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="flex w-full items-center gap-3 rounded-2xl border border-[#334155] bg-[#1E293B] p-4 text-left transition-colors hover:border-[#475569] hover:bg-[#273549]"
    >
      <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${iconBg}`}>
        {icon}
      </div>
      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-1.5 text-xs font-semibold">
          <span className={typeColor}>{typeLabel}</span>
          <span className="text-[#94A3B8]">·</span>
          <span className="truncate text-[#94A3B8]">{metaLabel}</span>
        </div>
        <div className="mt-0.5 truncate font-display text-base font-semibold text-[#F1F5F9]">
          {title}
        </div>
      </div>
      <ChevronRight size={20} className="shrink-0 text-[#94A3B8]" />
    </button>
  );
}
