import { Search, X } from 'lucide-react';

interface SearchBarProps {
  hintText: string;
  value?: string;
  onChange?: (val: string) => void;
  onTap?: () => void;
  onClear?: () => void;
  readOnly?: boolean;
  autoFocus?: boolean;
  accent?: 'teal' | 'indigo';
  isHighlighted?: boolean;
}

export function SearchBar({
  hintText,
  value = '',
  onChange,
  onTap,
  onClear,
  readOnly = false,
  autoFocus = false,
  accent = 'teal',
  isHighlighted = false,
}: SearchBarProps) {
  const borderClass = isHighlighted
    ? accent === 'indigo'
      ? 'border-[#8083FF]'
      : 'border-[#14B8A6]'
    : 'border-[#334155]';

  const iconColorClass = isHighlighted
    ? accent === 'indigo'
      ? 'text-[#8083FF]'
      : 'text-[#14B8A6]'
    : 'text-[#94A3B8]';

  const bgClass = isHighlighted ? 'bg-[#1E293B]' : 'bg-[#111827]/90';

  if (readOnly) {
    return (
      <button
        type="button"
        onClick={onTap}
        className={`flex h-[46px] w-full items-center gap-2 rounded-full border px-3.5 text-left transition-colors hover:border-[#475569] ${bgClass} ${borderClass}`}
      >
        <Search size={18} className={`shrink-0 ${iconColorClass}`} />
        <span className="truncate text-[13px] text-[#94A3B8]">{hintText}</span>
      </button>
    );
  }

  return (
    <div
      className={`flex h-[46px] w-full items-center gap-2 rounded-full border px-3.5 transition-colors ${bgClass} ${borderClass}`}
    >
      <Search size={18} className={`shrink-0 ${iconColorClass}`} />
      <input
        type="text"
        value={value}
        autoFocus={autoFocus}
        onChange={(e) => onChange?.(e.target.value)}
        placeholder={hintText}
        className="w-full bg-transparent text-sm text-[#F1F5F9] placeholder-[#94A3B8] outline-none"
      />
      {value.length > 0 && onClear && (
        <button
          type="button"
          onClick={onClear}
          aria-label="Limpar pesquisa"
          className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-[#94A3B8] hover:bg-[#334155]/50 hover:text-[#F1F5F9]"
        >
          <X size={16} />
        </button>
      )}
    </div>
  );
}
