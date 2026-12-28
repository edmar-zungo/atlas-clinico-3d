import { useState } from 'react';
import {
  AlertTriangle,
  ArrowLeft,
  BadgeCheck,
  Bookmark,
  CheckCircle2,
  Layers,
  Microscope,
  Thermometer,
} from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { OfflineBadge } from '../../components/OfflineBadge';
import { useClinical } from '../../context/ClinicalContext';
import { InteractiveNodeTree } from './InteractiveNodeTree';

const TAB_LABELS = ['Mapa Mental', 'Sintomas', 'Diagnóstico', 'Tratamento'] as const;

export function MindMapScreen({ diseaseId }: { diseaseId: string }) {
  const {
    diseases,
    favoriteDiseaseIds,
    studiedDiseaseIds,
    toggleFavoriteDisease,
    toggleStudied,
    goBack,
    goToTab,
    openDrugInPharmacology,
  } = useClinical();

  const [selectedTab, setSelectedTab] = useState(0);

  const disease = diseases.find((d) => d.id === diseaseId) ?? diseases[0];
  const isFavorite = favoriteDiseaseIds.has(disease.id);
  const isStudied = studiedDiseaseIds.has(disease.id);

  const imageSrc = disease.imagemAsset
    ? disease.imagemAsset.startsWith('/')
      ? disease.imagemAsset
      : `/${disease.imagemAsset}`
    : null;

  return (
    <div className="relative flex h-full w-full flex-col bg-[#0B1120]">
      {/* Sticky Top AppBar */}
      <header className="sticky top-0 z-20 border-b border-[#334155] bg-[#0B1120]/95 px-4 py-3">
        <div className="mx-auto flex max-w-xl items-center gap-3">
          <button
            type="button"
            onClick={goBack}
            aria-label="Voltar"
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full border border-[#334155] bg-[#111827] text-[#F1F5F9] transition-colors hover:border-[#475569]"
          >
            <ArrowLeft size={20} />
          </button>

          <h1 className="min-w-0 flex-1 truncate font-display text-[22px] font-bold tracking-tight text-[#F1F5F9]">
            {disease.nome}
          </h1>

          <OfflineBadge label="Offline" usePinIcon />

          <button
            type="button"
            onClick={() => toggleFavoriteDisease(disease.id)}
            aria-label="Favoritar doença"
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full border border-[#334155] bg-[#111827] transition-colors hover:border-[#475569]"
          >
            <Bookmark
              size={20}
              className={isFavorite ? 'fill-[#14B8A6] text-[#14B8A6]' : 'text-[#F1F5F9]'}
            />
          </button>
        </div>
      </header>

      {/* Scrollable Body */}
      <main className="flex-1 overflow-y-auto px-4 pb-28 pt-4">
        <div className="mx-auto max-w-xl space-y-5">
          {/* Hero Summary Card */}
          <section className="flex items-center gap-3.5 rounded-[20px] border border-[#14B8A6]/35 bg-[#003731]/35 p-4">
            {imageSrc ? (
              <img
                src={imageSrc}
                alt={disease.nome}
                className="h-16 w-16 shrink-0 rounded-[14px] object-cover"
              />
            ) : (
              <div
                className={`flex h-16 w-16 shrink-0 items-center justify-center rounded-[14px] border border-[#334155] ${
                  disease.urgencia
                    ? 'bg-[#68000A] text-[#FFDAD7]'
                    : 'bg-[#003731] text-[#71F8E4]'
                }`}
              >
                <ClinicalIcon name={disease.icone} size={30} />
              </div>
            )}

            <div className="min-w-0 flex-1">
              <span
                className={`inline-block rounded-full px-2.5 py-1 text-xs font-semibold ${
                  disease.urgencia
                    ? 'bg-[#68000A] text-[#FFDAD7]'
                    : 'bg-[#003731] text-[#71F8E4]'
                }`}
              >
                {disease.sistemaLabel}
              </span>
              <p className="mt-2 text-xs leading-relaxed text-[#F1F5F9]">
                {disease.resumo}
              </p>
            </div>
          </section>

          {/* Segmented Tab Bar */}
          <div className="grid grid-cols-4 rounded-full border border-[#334155] bg-[#111827] p-1">
            {TAB_LABELS.map((label, idx) => {
              const isActive = idx === selectedTab;
              return (
                <button
                  key={label}
                  type="button"
                  onClick={() => setSelectedTab(idx)}
                  className={`truncate rounded-full px-1 py-2 text-[11.5px] font-semibold transition-colors ${
                    isActive
                      ? 'bg-[#14B8A6] text-[#00201C]'
                      : 'text-[#94A3B8] hover:text-[#F1F5F9]'
                  }`}
                >
                  {label}
                </button>
              );
            })}
          </div>

          {/* Tab Panel Content */}
          {selectedTab === 0 && <InteractiveNodeTree disease={disease} />}

          {selectedTab === 1 && (
            <div className="space-y-3">
              {disease.sintomas.map((s, idx) => (
                <div
                  key={`${s.titulo}-${idx}`}
                  className={`rounded-2xl border p-4 ${
                    s.alarme
                      ? 'border-[#EF4444]/50 bg-[#68000A]/35'
                      : 'border-[#334155] bg-[#1E293B]'
                  }`}
                >
                  <div className="flex items-center gap-2">
                    {s.alarme ? (
                      <AlertTriangle size={18} className="shrink-0 text-[#FFDAD7]" />
                    ) : (
                      <Thermometer size={18} className="shrink-0 text-[#FFB95F]" />
                    )}
                    <h3 className="flex-1 font-display text-base font-semibold text-[#F1F5F9]">
                      {s.titulo}
                    </h3>
                    {s.alarme && (
                      <span className="rounded-full bg-[#68000A] px-2 py-0.5 text-xs font-semibold text-[#FFDAD7]">
                        Alarme
                      </span>
                    )}
                  </div>
                  <p className="mt-1.5 text-sm leading-relaxed text-[#94A3B8]">
                    {s.descricao}
                  </p>
                </div>
              ))}

              {disease.sinaisAlarme.length > 0 && (
                <div className="pt-2">
                  <h3 className="font-display text-base font-semibold text-[#FFDAD7]">
                    Red Flags (Sinais de Alarme)
                  </h3>
                  <div className="mt-2 flex flex-wrap gap-2">
                    {disease.sinaisAlarme.map((flag) => (
                      <span
                        key={flag}
                        className="rounded-full border border-[#EF4444]/45 bg-[#68000A]/55 px-3 py-1.5 text-xs font-semibold text-[#FFDAD7]"
                      >
                        {flag}
                      </span>
                    ))}
                  </div>
                </div>
              )}
            </div>
          )}

          {selectedTab === 2 && (
            <div className="space-y-3">
              {disease.diagnostico.map((item, idx) => (
                <div
                  key={`${item.titulo}-${idx}`}
                  className="rounded-2xl border border-[#334155] bg-[#1E293B] p-4"
                >
                  <div className="flex items-center gap-2">
                    <Microscope size={18} className="shrink-0 text-[#14B8A6]" />
                    <h3 className="font-display text-base font-semibold text-[#F1F5F9]">
                      {item.titulo}
                    </h3>
                  </div>
                  <p className="mt-1.5 text-sm leading-relaxed text-[#94A3B8]">
                    {item.descricao}
                  </p>
                </div>
              ))}
            </div>
          )}

          {selectedTab === 3 && (
            <div className="space-y-3">
              {disease.tratamento.map((tx, idx) => (
                <div
                  key={`${tx.farmaco}-${idx}`}
                  onClick={() => tx.farmacoId && openDrugInPharmacology(tx.farmacoId)}
                  className={`rounded-2xl border border-[#6366F1]/45 bg-[#2F2EBE]/25 p-4 ${
                    tx.farmacoId ? 'cursor-pointer transition-colors hover:bg-[#2F2EBE]/40' : ''
                  }`}
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <h3 className="font-display text-base font-semibold text-[#F1F5F9]">
                      {tx.farmaco}
                    </h3>
                    <span className="rounded-full bg-[#2F2EBE] px-2.5 py-1 text-xs font-semibold text-[#E1E0FF]">
                      {tx.classe}
                    </span>
                  </div>
                  <p className="mt-2 text-sm leading-relaxed text-[#94A3B8]">{tx.nota}</p>
                </div>
              ))}
            </div>
          )}
        </div>
      </main>

      {/* Floating Bottom Action Bar */}
      <div
        className="pointer-events-none fixed inset-x-0 bottom-0 z-20 px-4 pb-4 pt-6"
        style={{
          background:
            'linear-gradient(180deg, rgba(11,17,32,0) 0%, rgba(11,17,32,0.95) 45%, #0B1120 100%)',
        }}
      >
        <div className="pointer-events-auto mx-auto flex max-w-xl items-center gap-3">
          <button
            type="button"
            onClick={() => toggleStudied(disease.id)}
            className={`flex flex-1 items-center justify-center gap-2 rounded-full py-3.5 text-sm font-semibold transition-colors ${
              isStudied
                ? 'bg-[#003731] text-[#71F8E4] hover:bg-[#004b43]'
                : 'bg-[#14B8A6] text-[#00201C] hover:bg-[#2DD4BF]'
            }`}
          >
            {isStudied ? <BadgeCheck size={20} /> : <CheckCircle2 size={20} />}
            <span>{isStudied ? 'Estudado' : 'Marcar como Estudado'}</span>
          </button>

          <button
            type="button"
            onClick={() => goToTab('revision')}
            className="flex shrink-0 items-center justify-center gap-2 rounded-full border border-[#334155] bg-[#1E293B] px-4 py-3.5 text-sm font-semibold text-[#F1F5F9] transition-colors hover:border-[#475569] hover:bg-[#273549]"
          >
            <Layers size={18} />
            <span>Flashcards</span>
          </button>
        </div>
      </div>
    </div>
  );
}
