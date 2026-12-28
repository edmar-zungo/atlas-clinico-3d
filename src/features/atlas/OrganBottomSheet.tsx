import { Bookmark, ChevronRight, GitFork, Pill, ShieldCheck, X } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { useClinical } from '../../context/ClinicalContext';
import type { OrganModel } from '../../types/clinical';

interface OrganBottomSheetProps {
  organ: OrganModel | null;
  onClose: () => void;
}

export function OrganBottomSheet({ organ, onClose }: OrganBottomSheetProps) {
  const { diseases, favoriteOrganIds, toggleFavoriteOrgan, pushMindMap } = useClinical();

  if (!organ) return null;

  const isFavorite = favoriteOrganIds.has(organ.id);
  const relatedDiseases = diseases.filter(
    (d) => organ.doencasIds.includes(d.id) || d.orgaosRelacionados.includes(organ.id)
  );

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-[#0B1120]/75"
      onClick={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-label={organ.nome}
        onClick={(e) => e.stopPropagation()}
        className="max-h-[85vh] w-full max-w-xl overflow-y-auto rounded-t-[28px] border border-b-0 border-[#334155] bg-[#111827] px-5 pb-8 pt-3 shadow-2xl"
      >
        {/* Drag Handle */}
        <div className="mb-5 flex justify-center">
          <div className="h-1.5 w-12 rounded-full bg-[#334155]" />
        </div>

        {/* Organ Header */}
        <div className="flex items-start gap-3">
          <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border border-[#14B8A6]/35 bg-[#003731] text-[#71F8E4]">
            <ClinicalIcon name={organ.icone} size={24} />
          </div>
          <div className="min-w-0 flex-1">
            <h2 className="font-display text-[26px] font-bold leading-tight tracking-tight text-[#F1F5F9]">
              {organ.nome}
            </h2>
            <p className="mt-0.5 text-sm text-[#94A3B8]">{organ.sistemaLabel}</p>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => toggleFavoriteOrgan(organ.id)}
              aria-label="Favoritar órgão"
              className="flex h-11 w-11 items-center justify-center rounded-full border border-[#334155] bg-[#111827] transition-colors hover:border-[#475569]"
            >
              <Bookmark
                size={20}
                className={isFavorite ? 'fill-[#14B8A6] text-[#14B8A6]' : 'text-[#94A3B8]'}
              />
            </button>
            <button
              type="button"
              onClick={onClose}
              aria-label="Fechar"
              className="flex h-11 w-11 items-center justify-center rounded-full border border-[#334155] bg-[#111827] text-[#94A3B8] transition-colors hover:border-[#475569] hover:text-[#F1F5F9]"
            >
              <X size={20} />
            </button>
          </div>
        </div>

        {organ.resumo && (
          <p className="mt-3 text-sm leading-relaxed text-[#94A3B8]">{organ.resumo}</p>
        )}

        {/* Quick Stats Row */}
        <div className="mt-5 grid grid-cols-3 gap-2">
          <div className="flex items-center justify-center gap-1.5 rounded-full border border-[#334155] bg-[#1E293B]/90 px-2.5 py-2 text-xs font-semibold text-[#F1F5F9]">
            <GitFork size={14} className="shrink-0 text-[#14B8A6]" />
            <span className="truncate">{organ.totalDoencas} Doenças</span>
          </div>
          <div className="flex items-center justify-center gap-1.5 rounded-full border border-[#334155] bg-[#1E293B]/90 px-2.5 py-2 text-xs font-semibold text-[#F1F5F9]">
            <Pill size={14} className="shrink-0 text-[#8083FF]" />
            <span className="truncate">{organ.totalFarmacos} Fármacos</span>
          </div>
          <div className="flex items-center justify-center gap-1.5 rounded-full border border-[#14B8A6]/35 bg-[#003731]/70 px-2.5 py-2 text-xs font-semibold text-[#71F8E4]">
            <ShieldCheck size={14} className="shrink-0 text-[#71F8E4]" />
            <span className="truncate">Offline</span>
          </div>
        </div>

        {/* Disease List Section */}
        <div className="mt-6 flex items-center justify-between">
          <h3 className="font-display text-base font-semibold text-[#F1F5F9]">
            Mapas Clínicos Principais
          </h3>
          <span className="text-xs font-semibold text-[#94A3B8]">Tocar para abrir</span>
        </div>

        <div className="mt-3 space-y-3">
          {relatedDiseases.map((disease) => {
            const dotColor = disease.urgencia
              ? 'bg-[#EF4444]'
              : disease.severidade === 'leve'
                ? 'bg-[#14B8A6]'
                : 'bg-[#F59E0B]';

            return (
              <button
                key={disease.id}
                type="button"
                onClick={() => {
                  onClose();
                  pushMindMap(disease.id);
                }}
                className="flex w-full items-center gap-3 rounded-2xl border border-[#334155] bg-[#1E293B] p-4 text-left transition-colors hover:border-[#475569] hover:bg-[#273549]"
              >
                <div
                  className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${
                    disease.urgencia
                      ? 'bg-[#68000A] text-[#FFDAD7]'
                      : 'bg-[#003731] text-[#71F8E4]'
                  }`}
                >
                  <ClinicalIcon name={disease.icone} size={20} />
                </div>

                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <span className={`h-2 w-2 shrink-0 rounded-full ${dotColor}`} />
                    <span className="font-display text-base font-semibold text-[#F1F5F9]">
                      {disease.nome}
                    </span>
                    {disease.urgencia && (
                      <span className="rounded-full bg-[#68000A] px-2 py-0.5 text-[11px] font-semibold text-[#FFDAD7]">
                        Urgência
                      </span>
                    )}
                  </div>
                  <p className="mt-1 truncate text-xs text-[#94A3B8]">{disease.subtitulo}</p>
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
