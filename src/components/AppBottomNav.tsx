import { Accessibility, GitFork, Layers, Pill } from 'lucide-react';
import type { MainTab } from '../types/clinical';

interface AppBottomNavProps {
  activeTab: MainTab;
  onSelectTab: (tab: MainTab) => void;
}

const NAV_ITEMS: {
  id: MainTab;
  label: string;
  activeClass: string;
  Icon: typeof Accessibility;
}[] = [
  { id: 'atlas', label: 'Atlas 3D', activeClass: 'text-[#14B8A6]', Icon: Accessibility },
  { id: 'maps', label: 'Mapas', activeClass: 'text-[#14B8A6]', Icon: GitFork },
  { id: 'pharmacology', label: 'Fármacos', activeClass: 'text-[#8083FF]', Icon: Pill },
  { id: 'revision', label: 'Revisão', activeClass: 'text-[#14B8A6]', Icon: Layers },
];

export function AppBottomNav({ activeTab, onSelectTab }: AppBottomNavProps) {
  return (
    <nav
      aria-label="Navegação principal"
      className="pointer-events-auto mx-auto w-full max-w-xl rounded-[24px] border border-[#334155] bg-[#111827]/95 px-2 py-2 shadow-2xl"
    >
      <div className="grid grid-cols-4">
        {NAV_ITEMS.map(({ id, label, activeClass, Icon }) => {
          const isSelected = activeTab === id;
          return (
            <button
              key={id}
              type="button"
              onClick={() => onSelectTab(id)}
              className={`flex flex-col items-center justify-center gap-1 rounded-2xl py-1 transition-colors ${
                isSelected ? activeClass : 'text-[#94A3B8] hover:text-[#F1F5F9]'
              }`}
            >
              <Icon size={22} strokeWidth={isSelected ? 2.2 : 1.8} />
              <span
                className={`text-[11px] leading-tight tracking-wide ${
                  isSelected ? 'font-bold' : 'font-semibold'
                }`}
              >
                {label}
              </span>
            </button>
          );
        })}
      </div>
    </nav>
  );
}
