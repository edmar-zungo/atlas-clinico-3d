import { useEffect, useState } from 'react';
import { ArrowRight, X } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { OfflineBadge } from '../../components/OfflineBadge';
import { SearchBar } from '../../components/SearchBar';
import { useClinical } from '../../context/ClinicalContext';
import type { DrugModel } from '../../types/clinical';

const DRUG_CATEGORIES = [
  { id: 'todos', label: 'Todos' },
  { id: 'antibioticos', label: 'Antibióticos' },
  { id: 'anti-hipertensores', label: 'Anti-hipertensores' },
  { id: 'antimalaricos', label: 'Antimaláricos' },
  { id: 'analgesicos', label: 'Analgésicos' },
] as const;

export function PharmacologyScreen() {
  const { drugs, highlightedDrugId, clearHighlightedDrug } = useClinical();
  const [query, setQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<string>('todos');
  const [activeDrug, setActiveDrug] = useState<DrugModel | null>(null);

  useEffect(() => {
    if (!highlightedDrugId) return;
    const found = drugs.find((d) => d.id === highlightedDrugId);
    if (found) {
      setActiveDrug(found);
    }
    clearHighlightedDrug();
  }, [highlightedDrugId, drugs, clearHighlightedDrug]);

  const cleanQuery = query.trim().toLowerCase();
  const filteredDrugs = drugs.filter((drug) => {
    const matchesCategory =
      selectedCategory === 'todos' || drug.categoria === selectedCategory;
    const matchesQuery =
      cleanQuery.length === 0 ||
      drug.nome.toLowerCase().includes(cleanQuery) ||
      drug.classe.toLowerCase().includes(cleanQuery) ||
      drug.mecanismoAcao.toLowerCase().includes(cleanQuery);
    return matchesCategory && matchesQuery;
  });

  return (
    <div className="h-full w-full overflow-y-auto bg-[#0B1120] px-4 pb-28 pt-4">
      <div className="mx-auto max-w-xl">
        <div className="flex items-center justify-between gap-2">
          <h1 className="font-display text-[28px] font-bold tracking-tight text-[#F1F5F9]">
            Farmacologia
          </h1>
          <OfflineBadge label="Offline" variant="indigo" usePinIcon />
        </div>

        <div className="mt-3">
          <SearchBar
            hintText="Buscar fármaco ou classe..."
            value={query}
            onChange={setQuery}
            onClear={() => setQuery('')}
            accent="indigo"
            isHighlighted={cleanQuery.length > 0}
          />
        </div>

        <div className="no-scrollbar mt-3 flex items-center gap-2 overflow-x-auto pb-1">
          {DRUG_CATEGORIES.map((cat) => {
            const active = cat.id === selectedCategory;
            return (
              <button
                key={cat.id}
                type="button"
                onClick={() => setSelectedCategory(cat.id)}
                className={`h-9 shrink-0 rounded-full px-4 text-xs font-semibold transition-colors ${
                  active
                    ? 'bg-[#8083FF] text-[#07006C]'
                    : 'border border-[#334155] bg-[#111827]/90 text-[#94A3B8] hover:text-[#F1F5F9]'
                }`}
              >
                {cat.label}
              </button>
            );
          })}
        </div>

        <div className="mt-4 space-y-3">
          {filteredDrugs.length === 0 ? (
            <div className="py-12 text-center text-sm text-[#94A3B8]">
              Nenhum fármaco encontrado para &ldquo;{query}&rdquo;.
            </div>
          ) : (
            filteredDrugs.map((drug) => (
              <button
                key={drug.id}
                type="button"
                onClick={() => setActiveDrug(drug)}
                className="block w-full rounded-2xl border border-[#334155] bg-[#1E293B] p-4 text-left transition-colors hover:border-[#475569] hover:bg-[#273549]"
              >
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <div className="font-display text-base font-semibold text-[#F1F5F9]">
                      {drug.nome}
                    </div>
                    <span className="mt-1.5 inline-block rounded-full bg-[#2F2EBE] px-2.5 py-1 text-xs font-semibold text-[#E1E0FF]">
                      {drug.classe}
                    </span>
                  </div>
                  <ArrowRight size={18} className="mt-0.5 shrink-0 text-[#94A3B8]" />
                </div>

                <div className="mt-3 text-xs font-semibold text-[#8083FF]">
                  Mecanismo de Ação
                </div>
                <p className="mt-1 line-clamp-2 text-xs leading-relaxed text-[#94A3B8]">
                  {drug.mecanismoAcao}
                </p>

                {drug.alerta && (
                  <div className="mt-3 inline-flex items-center gap-1.5 rounded-full bg-[#472A00] px-3 py-1.5 text-xs font-semibold text-[#FFDDB8]">
                    <ClinicalIcon name={drug.alertaIcone} size={14} className="shrink-0" />
                    <span>{drug.alerta}</span>
                  </div>
                )}
              </button>
            ))
          )}
        </div>
      </div>

      {/* Drug Dosing Modal Bottom Sheet */}
      {activeDrug && (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-[#0B1120]/75"
          onClick={() => setActiveDrug(null)}
        >
          <div
            role="dialog"
            aria-modal="true"
            aria-label={activeDrug.nome}
            onClick={(e) => e.stopPropagation()}
            className="max-h-[88vh] w-full max-w-xl overflow-y-auto rounded-t-[28px] border border-b-0 border-[#334155] bg-[#111827] px-5 pb-8 pt-3 shadow-2xl"
          >
            <div className="mb-5 flex justify-center">
              <div className="h-1.5 w-12 rounded-full bg-[#334155]" />
            </div>

            <div className="flex items-start justify-between gap-3">
              <div>
                <h2 className="font-display text-[22px] font-bold text-[#F1F5F9]">
                  {activeDrug.nome}
                </h2>
                <span className="mt-2 inline-block rounded-full bg-[#2F2EBE] px-2.5 py-1 text-xs font-semibold text-[#E1E0FF]">
                  {activeDrug.classe}
                </span>
              </div>
              <button
                type="button"
                onClick={() => setActiveDrug(null)}
                aria-label="Fechar ficha farmacológica"
                className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full border border-[#334155] bg-[#111827] text-[#94A3B8] hover:text-[#F1F5F9]"
              >
                <X size={18} />
              </button>
            </div>

            <div className="mt-5 space-y-4">
              <DosingSection
                title="Mecanismo de Ação"
                accentClass="text-[#8083FF]"
                body={activeDrug.mecanismoAcao}
              />
              <DosingSection
                title="Posologia de Referência"
                accentClass="text-[#14B8A6]"
                body={activeDrug.posologia}
              />

              {activeDrug.indicacoes.length > 0 && (
                <BulletSection
                  title="Indicações Clínicas"
                  items={activeDrug.indicacoes}
                  dotClass="bg-[#14B8A6]"
                />
              )}
              {activeDrug.contraindicacoes.length > 0 && (
                <BulletSection
                  title="Contraindicações"
                  items={activeDrug.contraindicacoes}
                  dotClass="bg-[#EF4444]"
                />
              )}
              {activeDrug.interacoes.length > 0 && (
                <BulletSection
                  title="Interações Relevantes"
                  items={activeDrug.interacoes}
                  dotClass="bg-[#F59E0B]"
                />
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

function DosingSection({
  title,
  accentClass,
  body,
}: {
  title: string;
  accentClass: string;
  body: string;
}) {
  return (
    <div className="rounded-[14px] border border-[#334155] bg-[#1E293B] p-3.5">
      <div className={`text-xs font-semibold ${accentClass}`}>{title}</div>
      <p className="mt-1.5 text-sm leading-relaxed text-[#F1F5F9]">{body}</p>
    </div>
  );
}

function BulletSection({
  title,
  items,
  dotClass,
}: {
  title: string;
  items: string[];
  dotClass: string;
}) {
  return (
    <div>
      <h3 className="font-display text-base font-semibold text-[#F1F5F9]">{title}</h3>
      <ul className="mt-2 space-y-1.5">
        {items.map((item) => (
          <li key={item} className="flex items-start gap-2.5 text-sm text-[#94A3B8]">
            <span className={`mt-2 h-1.5 w-1.5 shrink-0 rounded-full ${dotClass}`} />
            <span>{item}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}
