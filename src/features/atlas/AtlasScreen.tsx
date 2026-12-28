import { useEffect, useState } from 'react';
import { Bookmark, Box, Image as ImageIcon, Layers, RotateCcw } from 'lucide-react';
import { ClinicalIcon } from '../../components/ClinicalIcon';
import { OfflineBadge } from '../../components/OfflineBadge';
import { SearchBar } from '../../components/SearchBar';
import { useClinical } from '../../context/ClinicalContext';
import type { OrganModel } from '../../types/clinical';
import { BodyViewer3D } from './BodyViewer3D';
import { OrganBottomSheet } from './OrganBottomSheet';
import { SystemFilterChips } from './SystemFilterChips';

export function AtlasScreen() {
  const {
    organs,
    selectedOrganId,
    setSelectedOrganId,
    selectedSystemFilter,
    setSelectedSystemFilter,
    showAllLabels,
    toggleShowAllLabels,
    interactive3DMode,
    toggleInteractive3DMode,
    favoriteOrganIds,
    toggleFavoriteOrgan,
    pushSearch,
  } = useClinical();

  const [resetVersion, setResetVersion] = useState(0);
  const [sheetOrgan, setSheetOrgan] = useState<OrganModel | null>(null);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  useEffect(() => {
    if (!toastMessage) return;
    const t = window.setTimeout(() => setToastMessage(null), 1500);
    return () => window.clearTimeout(t);
  }, [toastMessage]);

  const visibleOrgans =
    selectedSystemFilter === 'todos'
      ? organs
      : organs.filter((o) => o.sistema === selectedSystemFilter);

  const selectedOrgan = organs.find((o) => o.id === selectedOrganId) ?? organs[0];
  const isOrganFavorite = favoriteOrganIds.has(selectedOrgan.id);

  const handleReset3DView = () => {
    setResetVersion((v) => v + 1);
    setToastMessage('Vista anatómica 3D reposta');
  };

  return (
    <div className="relative h-full w-full overflow-hidden bg-[#0B1120]">
      {/* 1. Full-Bleed 3D Anatomy Viewport */}
      <BodyViewer3D
        organs={visibleOrgans}
        selectedOrganId={selectedOrgan.id}
        showLabels={showAllLabels}
        useReal3D={interactive3DMode}
        resetVersion={resetVersion}
        onOrganTap={(organ) => {
          if (organ.id === selectedOrgan.id) {
            setSheetOrgan(organ);
          } else {
            setSelectedOrganId(organ.id);
          }
        }}
      />

      {/* 2. Top Floating Bar & System Filter Chips */}
      <div className="pointer-events-none absolute inset-x-0 top-0 z-20 px-4 pt-3">
        <div className="pointer-events-auto mx-auto max-w-xl space-y-3">
          <div className="flex items-center gap-2">
            <div className="min-w-0 flex-1">
              <SearchBar
                hintText="Pesquisar doença, órgão ou fármaco..."
                readOnly
                onTap={pushSearch}
              />
            </div>
            <OfflineBadge label="100% Offline" />
          </div>

          <SystemFilterChips
            selectedSystem={selectedSystemFilter}
            onSelected={(systemId) => {
              setSelectedSystemFilter(systemId);
              if (systemId !== 'todos') {
                const match = organs.find((o) => o.sistema === systemId);
                if (match) setSelectedOrganId(match.id);
              }
            }}
          />
        </div>
      </div>

      {/* 3. Right-Side Floating 3D Controls */}
      <div className="pointer-events-auto absolute right-4 top-1/2 z-20 flex -translate-y-[65%] flex-col gap-2">
        <FloatingControlButton
          title={interactive3DMode ? 'Modo 3D (.glb)' : 'Vista HD (2.5D)'}
          isActive={interactive3DMode}
          onClick={toggleInteractive3DMode}
        >
          {interactive3DMode ? <Box size={20} /> : <ImageIcon size={20} />}
        </FloatingControlButton>

        <FloatingControlButton
          title="Camadas"
          isActive={showAllLabels}
          onClick={toggleShowAllLabels}
        >
          <Layers size={20} />
        </FloatingControlButton>

        <FloatingControlButton title="Resetar 3D" onClick={handleReset3DView}>
          <RotateCcw size={20} />
        </FloatingControlButton>

        <FloatingControlButton
          title="Favoritos"
          isActive={isOrganFavorite}
          onClick={() => toggleFavoriteOrgan(selectedOrgan.id)}
        >
          <Bookmark size={20} className={isOrganFavorite ? 'fill-current' : ''} />
        </FloatingControlButton>
      </div>

      {/* Reset Toast */}
      {toastMessage && (
        <div className="pointer-events-none absolute inset-x-0 top-32 z-30 flex justify-center px-4">
          <div className="rounded-full border border-[#14B8A6]/40 bg-[#111827] px-4 py-2 text-xs font-semibold text-[#71F8E4] shadow-xl">
            {toastMessage}
          </div>
        </div>
      )}

      {/* 4. Bottom Organ Peek Card (above Bottom Nav) */}
      <div className="pointer-events-none absolute inset-x-0 bottom-[86px] z-20 px-4">
        <div className="pointer-events-auto mx-auto max-w-xl">
          <div
            role="button"
            tabIndex={0}
            onClick={() => setSheetOrgan(selectedOrgan)}
            onKeyDown={(e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                setSheetOrgan(selectedOrgan);
              }
            }}
            className="cursor-pointer rounded-t-[28px] rounded-b-[24px] border border-[#334155] bg-[#111827]/95 px-4 pb-4 pt-2.5 shadow-2xl transition-colors hover:border-[#475569]"
          >
            <div className="mb-3 flex justify-center">
              <div className="h-1 w-10 rounded-full bg-[#334155]" />
            </div>

            <div className="flex items-center gap-3">
              <div className="flex h-[42px] w-[42px] shrink-0 items-center justify-center rounded-full bg-[#003731] text-[#71F8E4]">
                <ClinicalIcon name={selectedOrgan.icone} size={20} />
              </div>

              <div className="min-w-0 flex-1">
                <div className="font-display text-base font-semibold text-[#F1F5F9]">
                  {selectedOrgan.nome}
                </div>
                <div className="truncate text-xs text-[#94A3B8]">
                  {selectedOrgan.totalDoencas} mapas clínicos · {selectedOrgan.sistemaLabel}
                </div>
              </div>

              <button
                type="button"
                onClick={(e) => {
                  e.stopPropagation();
                  setSheetOrgan(selectedOrgan);
                }}
                className="shrink-0 rounded-full bg-[#14B8A6] px-4 py-2.5 text-xs font-semibold text-[#00201C] transition-colors hover:bg-[#2DD4BF]"
              >
                Ver Mapas
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* 5. Expanded Organ Bottom Sheet */}
      <OrganBottomSheet organ={sheetOrgan} onClose={() => setSheetOrgan(null)} />
    </div>
  );
}

function FloatingControlButton({
  title,
  isActive = false,
  onClick,
  children,
}: {
  title: string;
  isActive?: boolean;
  onClick: () => void;
  children: React.ReactNode;
}) {
  return (
    <button
      type="button"
      title={title}
      aria-label={title}
      onClick={onClick}
      className={`flex h-12 w-12 items-center justify-center rounded-full border shadow-lg transition-colors ${
        isActive
          ? 'border-[#14B8A6] bg-[#003731]/95 text-[#71F8E4]'
          : 'border-[#334155] bg-[#111827]/90 text-[#F1F5F9] hover:border-[#475569]'
      }`}
    >
      {children}
    </button>
  );
}
