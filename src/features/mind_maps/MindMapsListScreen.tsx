import { useState } from 'react';
import { CheckCircle2, ChevronRight } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { OfflineBadge } from '../../components/OfflineBadge';
import { SearchBar } from '../../components/SearchBar';
import { useClinical } from '../../context/ClinicalContext';

const MAP_FILTERS = [
  { id: 'todos', label: 'Todos' },
  { id: 'infeccioso', label: 'Infecioso' },
  { id: 'cardiovascular', label: 'Cardiovascular' },
  { id: 'respiratorio', label: 'Respiratório' },
  { id: 'nervoso', label: 'Nervoso' },
  { id: 'digestivo', label: 'Digestivo' },
] as const;

export function MindMapsListScreen() {
  const { diseases, studiedDiseaseIds, pushSearch, pushMindMap } = useClinical();
  const [selectedSystem, setSelectedSystem] = useState<string>('todos');

  const filtered =
    selectedSystem === 'todos'
      ? diseases
      : diseases.filter((d) => d.sistema === selectedSystem);

  return (
    <div className="h-full w-full overflow-y-auto bg-[#0B1120] px-4 pb-28 pt-4">
      <div className="mx-auto max-w-xl">
        <div className="flex items-center justify-between gap-2">
          <h1 className="font-display text-[28px] font-bold tracking-tight text-[#F1F5F9]">
            Mapas Clínicos
          </h1>
          <OfflineBadge label="Offline" usePinIcon />
        </div>

        <div className="mt-3">
          <SearchBar
            hintText="Pesquisar mapa mental ou sintoma..."
            readOnly
            onTap={pushSearch}
          />
        </div>

        <div className="no-scrollbar mt-3 flex items-center gap-2 overflow-x-auto pb-1">
          {MAP_FILTERS.map((f) => {
            const active = f.id === selectedSystem;
            return (
              <button
                key={f.id}
                type="button"
                onClick={() => setSelectedSystem(f.id)}
                className={`h-9 shrink-0 rounded-full px-4 text-xs font-semibold transition-colors ${
                  active
                    ? 'bg-[#14B8A6] text-[#00201C]'
                    : 'border border-[#334155] bg-[#111827] text-[#94A3B8] hover:text-[#F1F5F9]'
                }`}
              >
                {f.label}
              </button>
            );
          })}
        </div>

        <div className="mt-4 space-y-3">
          {filtered.map((disease) => {
            const isStudied = studiedDiseaseIds.has(disease.id);
            return (
              <button
                key={disease.id}
                type="button"
                onClick={() => pushMindMap(disease.id)}
                className="flex w-full items-center gap-3 rounded-2xl border border-[#334155] bg-[#1E293B] p-4 text-left transition-colors hover:border-[#475569] hover:bg-[#273549]"
              >
                <div
                  className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-xl ${
                    disease.urgencia
                      ? 'bg-[#68000A] text-[#FFDAD7]'
                      : 'bg-[#003731] text-[#71F8E4]'
                  }`}
                >
                  <ClinicalIcon name={disease.icone} size={22} />
                </div>

                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-2">
                    <span className="truncate font-display text-base font-semibold text-[#F1F5F9]">
                      {disease.nomeCompleto}
                    </span>
                    {isStudied && (
                      <CheckCircle2 size={16} className="shrink-0 text-[#14B8A6]" />
                    )}
                  </div>
                  <p className="mt-1 text-xs text-[#94A3B8]">
                    {disease.sistemaLabel} · {disease.ramos.length} ramos
                  </p>
                </div>

                <ChevronRight size={20} className="shrink-0 text-[#94A3B8]" />
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
