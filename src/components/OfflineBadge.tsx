import { CheckCircle2, ShieldCheck } from 'lucide-react';

interface OfflineBadgeProps {
  label?: string;
  variant?: 'teal' | 'indigo';
  usePinIcon?: boolean;
}

export function OfflineBadge({
  label = '100% Offline',
  variant = 'teal',
  usePinIcon = false,
}: OfflineBadgeProps) {
  const isIndigo = variant === 'indigo';

  return (
    <div
      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-1.5 text-xs font-semibold tracking-wide shrink-0 ${
        isIndigo
          ? 'bg-[#2F2EBE]/90 border-[#8083FF]/40 text-[#E1E0FF]'
          : 'bg-[#003731]/90 border-[#14B8A6]/40 text-[#71F8E4]'
      }`}
    >
      {usePinIcon ? <ShieldCheck size={14} /> : <CheckCircle2 size={14} />}
      <span>{label}</span>
    </div>
  );
}
