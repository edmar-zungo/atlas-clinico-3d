const SYSTEM_OPTIONS = [
  { id: 'todos', label: 'Todos' },
  { id: 'cardiovascular', label: 'Cardiovascular' },
  { id: 'respiratorio', label: 'Respiratório' },
  { id: 'digestivo', label: 'Digestivo' },
  { id: 'nervoso', label: 'Nervoso' },
] as const;

interface SystemFilterChipsProps {
  selectedSystem: string;
  onSelected: (systemId: string) => void;
}

export function SystemFilterChips({ selectedSystem, onSelected }: SystemFilterChipsProps) {
  return (
    <div className="no-scrollbar flex items-center gap-2 overflow-x-auto pb-1">
      {SYSTEM_OPTIONS.map((option) => {
        const isActive = option.id === selectedSystem;
        return (
          <button
            key={option.id}
            type="button"
            onClick={() => onSelected(option.id)}
            className={`h-9 shrink-0 rounded-full px-4 text-xs font-semibold transition-colors ${
              isActive
                ? 'bg-[#14B8A6] text-[#00201C]'
                : 'border border-[#334155] bg-[#111827]/90 text-[#94A3B8] hover:text-[#F1F5F9]'
            }`}
          >
            {option.label}
          </button>
        );
      })}
    </div>
  );
}
