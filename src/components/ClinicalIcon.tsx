import {
  Activity,
  AlertTriangle,
  Brain,
  Bug,
  FileHeart,
  Heart,
  HeartPulse,
  Microscope,
  Network,
  Pill,
  Siren,
  Thermometer,
  Utensils,
  Wind,
} from 'lucide-react';

interface ClinicalIconProps {
  name?: string | null;
  size?: number;
  className?: string;
}

export function ClinicalIcon({ name, size = 20, className }: ClinicalIconProps) {
  const props = { size, className };

  switch (name) {
    case 'cardiology':
      return <Heart {...props} />;
    case 'monitor_heart':
      return <HeartPulse {...props} />;
    case 'ecg_heart':
      return <Activity {...props} />;
    case 'pulmonology':
      return <Wind {...props} />;
    case 'gastroenterology':
      return <Microscope {...props} />;
    case 'neurology':
      return <Brain {...props} />;
    case 'emergency':
      return <Siren {...props} />;
    case 'hub':
      return <Network {...props} />;
    case 'pest_control':
      return <Bug {...props} />;
    case 'thermostat':
      return <Thermometer {...props} />;
    case 'warning':
      return <AlertTriangle {...props} />;
    case 'medication':
      return <Pill {...props} />;
    case 'restaurant':
      return <Utensils {...props} />;
    default:
      return <FileHeart {...props} />;
  }
}
