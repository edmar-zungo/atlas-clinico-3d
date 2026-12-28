import { useState } from 'react';
import { Bookmark, ChevronLeft, ChevronRight, Layers, ShieldCheck } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { useClinical } from '../../context/ClinicalContext';

export function RevisionScreen() {
  const {
    diseases,
    flashcards,
    studiedDiseaseIds,
    favoriteDiseaseIds,
    favoriteOrganIds,
    goToTab,
    pushMindMap,
  } = useClinical();

  const [cardIndex, setCardIndex] = useState(0);
  const [showAnswer, setShowAnswer] = useState(false);

  const totalMaps = diseases.length || 1;
  const studiedCount = diseases.filter((d) => studiedDiseaseIds.has(d.id)).length;
  const progress = Math.min(1, Math.max(0, studiedCount / totalMaps));
  const percentInt = Math.round(progress * 100);

  const favoritesCount = favoriteDiseaseIds.size + favoriteOrganIds.size;
  const currentCard =
    flashcards.length > 0 ? flashcards[cardIndex % flashcards.length] : null;

  const recentMaps = diseases.filter(
    (d) => studiedDiseaseIds.has(d.id) || favoriteDiseaseIds.has(d.id)
  );

  // SVG Ring dimensions
  const ringRadius = 35;
  const circumference = 2 * Math.PI * ringRadius;
  const strokeDashoffset = circumference * (1 - progress);

  return (
    <div className="h-full w-full overflow-y-auto bg-[#0B1120] px-4 pb-28 pt-4">
      <div className="mx-auto max-w-xl space-y-6">
        {/* 1. Header with Circular Progress Ring */}
        <section className="flex items-center justify-between gap-4 rounded-[20px] border border-[#334155] bg-[#1E293B] p-4.5">
          <div>
            <h1 className="font-display text-[22px] font-bold tracking-tight text-[#F1F5F9]">
              A Minha Revisão
            </h1>
            <p className="mt-1.5 text-sm font-semibold text-[#14B8A6]">
              {percentInt}% Concluído
            </p>
            <p className="mt-0.5 text-xs text-[#94A3B8]">
              {studiedCount} / {totalMaps} Mapas Estudados
            </p>
          </div>

          <div className="relative flex h-[78px] w-[78px] shrink-0 items-center justify-center">
            <svg width="78" height="78" viewBox="0 0 84 84" className="-rotate-90">
              <circle
                cx="42"
                cy="42"
                r={ringRadius}
                fill="none"
                stroke="#273549"
                strokeWidth="7"
              />
              <circle
                cx="42"
                cy="42"
                r={ringRadius}
                fill="none"
                stroke="#14B8A6"
                strokeWidth="7"
                strokeLinecap="round"
                strokeDasharray={circumference}
                strokeDashoffset={strokeDashoffset}
                className="transition-all duration-300"
              />
            </svg>
            <span className="absolute text-sm font-semibold text-[#F1F5F9]">
              {percentInt}%
            </span>
          </div>
        </section>

        {/* 2. Quick Stats Row */}
        <section className="grid grid-cols-3 gap-2">
          <QuickStatTile
            icon={<Bookmark size={20} className="fill-[#14B8A6] text-[#14B8A6]" />}
            value={String(favoritesCount)}
            label="Favoritos"
          />
          <QuickStatTile
            icon={<Layers size={20} className="text-[#8083FF]" />}
            value={String(flashcards.length)}
            label="Flashcards"
          />
          <QuickStatTile
            icon={<ShieldCheck size={20} className="text-[#25BFAD]" />}
            value="100%"
            label="Offline"
          />
        </section>

        {/* 3. Interactive Flashcard Deck */}
        {currentCard && (
          <section>
            <div className="flex items-center justify-between">
              <h2 className="font-display text-base font-semibold text-[#F1F5F9]">
                Flashcard em Destaque
              </h2>
              <span className="text-xs font-semibold text-[#8083FF]">
                {(cardIndex % flashcards.length) + 1} de {flashcards.length}
              </span>
            </div>

            <div className="relative mt-4">
              {/* Background Tilted Card */}
              <div className="pointer-events-none absolute inset-x-2.5 -top-1 bottom-1 -rotate-[1.8deg] rounded-[20px] border border-[#334155] bg-[#111827]" />

              {/* Active Elevated Flashcard */}
              <div className="relative rotate-[0.8deg] rounded-[20px] border border-[#334155] bg-[#1E293B] p-5 shadow-xl">
                <div className="flex items-center justify-between gap-2">
                  <span className="rounded-full bg-[#003731] px-2.5 py-1 text-xs font-semibold text-[#71F8E4]">
                    {currentCard.categoria}
                  </span>
                  <Layers size={20} className="text-[#94A3B8]" />
                </div>

                <h3 className="mt-4 font-display text-lg font-semibold leading-snug text-[#F1F5F9]">
                  {currentCard.pergunta}
                </h3>

                {showAnswer && (
                  <div className="mt-3.5 rounded-xl border border-[#6366F1]/45 bg-[#2F2EBE]/40 p-3.5 text-sm leading-relaxed text-[#F1F5F9]">
                    {currentCard.resposta}
                  </div>
                )}

                <div className="mt-5 flex items-center justify-between gap-2">
                  <div className="flex items-center gap-1">
                    <button
                      type="button"
                      aria-label="Anterior"
                      onClick={() => {
                        setCardIndex(
                          (idx) => (idx - 1 + flashcards.length) % flashcards.length
                        );
                        setShowAnswer(false);
                      }}
                      className="flex h-9 w-9 items-center justify-center rounded-full text-[#F1F5F9] transition-colors hover:bg-[#334155]/60"
                    >
                      <ChevronLeft size={20} />
                    </button>
                    <button
                      type="button"
                      aria-label="Próximo"
                      onClick={() => {
                        setCardIndex((idx) => (idx + 1) % flashcards.length);
                        setShowAnswer(false);
                      }}
                      className="flex h-9 w-9 items-center justify-center rounded-full text-[#F1F5F9] transition-colors hover:bg-[#334155]/60"
                    >
                      <ChevronRight size={20} />
                    </button>
                  </div>

                  <button
                    type="button"
                    onClick={() => setShowAnswer((v) => !v)}
                    className="rounded-full bg-[#14B8A6] px-4.5 py-2.5 text-xs font-semibold text-[#00201C] transition-colors hover:bg-[#2DD4BF]"
                  >
                    {showAnswer ? 'Ocultar Resposta' : 'Mostrar Resposta'}
                  </button>
                </div>
              </div>
            </div>
          </section>
        )}

        {/* 4. Recently Studied Clinical Mind Maps */}
        <section className="pt-1">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-base font-semibold text-[#F1F5F9]">
              Estudados Recentemente
            </h2>
            <button
              type="button"
              onClick={() => goToTab('maps')}
              className="text-xs font-semibold text-[#14B8A6] hover:text-[#2DD4BF]"
            >
              Ver todos
            </button>
          </div>

          <div className="no-scrollbar mt-3 flex gap-3 overflow-x-auto pb-1">
            {recentMaps.map((disease) => {
              const isFav = favoriteDiseaseIds.has(disease.id);
              return (
                <button
                  key={disease.id}
                  type="button"
                  onClick={() => pushMindMap(disease.id)}
                  className="flex h-[126px] w-[176px] shrink-0 flex-col justify-between rounded-2xl border border-[#334155] bg-[#1E293B] p-3.5 text-left transition-colors hover:border-[#475569] hover:bg-[#273549]"
                >
                  <div className="flex items-center justify-between">
                    <div
                      className={`flex h-[34px] w-[34px] items-center justify-center rounded-[10px] ${
                        disease.urgencia
                          ? 'bg-[#68000A] text-[#FFDAD7]'
                          : 'bg-[#003731] text-[#71F8E4]'
                      }`}
                    >
                      <ClinicalIcon name={disease.icone} size={18} />
                    </div>
                    <Bookmark
                      size={18}
                      className={
                        isFav ? 'fill-[#14B8A6] text-[#14B8A6]' : 'text-[#94A3B8]'
                      }
                    />
                  </div>

                  <div>
                    <div className="truncate text-sm font-semibold text-[#F1F5F9]">
                      {disease.nome}
                    </div>
                    <div className="mt-0.5 truncate text-xs text-[#94A3B8]">
                      {disease.sistemaLabel}
                    </div>
                  </div>
                </button>
              );
            })}
          </div>
        </section>
      </div>
    </div>
  );
}

function QuickStatTile({
  icon,
  value,
  label,
}: {
  icon: React.ReactNode;
  value: string;
  label: string;
}) {
  return (
    <div className="flex flex-col items-center rounded-2xl border border-[#334155] bg-[#1E293B] px-2.5 py-3.5">
      {icon}
      <span className="mt-1.5 font-display text-base font-semibold text-[#F1F5F9]">
        {value}
      </span>
      <span className="mt-0.5 text-xs font-semibold text-[#94A3B8]">{label}</span>
    </div>
  );
}
