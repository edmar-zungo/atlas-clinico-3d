import { Network } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import type { DiseaseModel, MindMapBranch } from '../../types/clinical';

function getBranchStyle(colorKey: string) {
  switch (colorKey) {
    case 'amber':
      return {
        dot: 'bg-[#F59E0B] shadow-[0_0_8px_rgba(245,158,11,0.5)]',
        title: 'text-[#FFB95F]',
        card: 'bg-[#1E293B] border-[#334155]',
      };
    case 'coral':
      return {
        dot: 'bg-[#EF4444] shadow-[0_0_8px_rgba(239,68,68,0.5)]',
        title: 'text-[#FFDAD7]',
        card: 'bg-[#68000A]/40 border-[#EF4444]/50',
      };
    case 'indigo':
      return {
        dot: 'bg-[#6366F1] shadow-[0_0_8px_rgba(99,102,241,0.5)]',
        title: 'text-[#E1E0FF]',
        card: 'bg-[#2F2EBE]/35 border-[#6366F1]/50',
      };
    default:
      return {
        dot: 'bg-[#14B8A6] shadow-[0_0_8px_rgba(20,184,166,0.5)]',
        title: 'text-[#14B8A6]',
        card: 'bg-[#1E293B] border-[#334155]',
      };
  }
}

export function InteractiveNodeTree({ disease }: { disease: DiseaseModel }) {
  return (
    <div className="flex flex-col">
      {/* Root Node */}
      <div className="flex items-center gap-3 rounded-2xl border border-[#14B8A6] bg-[#1E293B] p-4 shadow-[0_4px_16px_rgba(20,184,166,0.14)]">
        <div className="flex h-[38px] w-[38px] shrink-0 items-center justify-center rounded-full bg-[#14B8A6] text-[#00201C]">
          <Network size={20} />
        </div>
        <div className="min-w-0 flex-1">
          <div className="text-xs font-semibold text-[#14B8A6]">Nó Principal</div>
          <div className="mt-0.5 font-display text-lg font-semibold leading-snug text-[#F1F5F9]">
            {disease.noPrincipal}
          </div>
        </div>
        <span className="shrink-0 text-xs font-semibold text-[#94A3B8]">
          {disease.ramos.length} ramos
        </span>
      </div>

      {/* Glowing Vertical Connector */}
      <div className="flex justify-center">
        <div className="h-6 w-0.5 bg-[#14B8A6]/70 shadow-[0_0_8px_rgba(20,184,166,0.5)]" />
      </div>

      {/* Branch Rows */}
      <div className="flex flex-col">
        {disease.ramos.map((branch: MindMapBranch, index: number) => {
          const isLast = index === disease.ramos.length - 1;
          const style = getBranchStyle(branch.cor);
          return (
            <div key={`${branch.titulo}-${index}`} className="flex items-stretch gap-2.5">
              {/* Timeline Dot & Line */}
              <div className="flex w-5 shrink-0 flex-col items-center">
                <div className="h-[18px]" />
                <div className={`h-3 w-3 shrink-0 rounded-full ${style.dot}`} />
                {!isLast && <div className="mt-1 w-0.5 flex-1 bg-[#334155]" />}
              </div>

              {/* Branch Card */}
              <div
                className={`flex-1 rounded-2xl border p-4 ${style.card} ${
                  isLast ? '' : 'mb-3'
                }`}
              >
                <div className="flex items-center justify-between gap-2">
                  <span className={`text-xs font-semibold ${style.title}`}>
                    {branch.titulo}
                  </span>
                  <ClinicalIcon name={branch.icone} size={18} className={style.title} />
                </div>
                <p className="mt-1.5 text-sm leading-relaxed text-[#F1F5F9]">
                  {branch.descricao}
                </p>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}
