export interface OrganHotspot {
  x: number;
  y: number;
  model: string;
  position: string;
  normal: string;
}

export interface OrganModel {
  id: string;
  nome: string;
  nomeCompleto: string;
  sistema: string;
  sistemaLabel: string;
  icone: string;
  resumo: string;
  hotspot: OrganHotspot;
  totalDoencas: number;
  totalFarmacos: number;
  doencasIds: string[];
}

export interface MindMapBranch {
  titulo: string;
  descricao: string;
  cor: 'teal' | 'amber' | 'coral' | 'indigo' | string;
  icone: string;
}

export interface DiseaseSymptom {
  titulo: string;
  descricao: string;
  alarme: boolean;
}

export interface DiseaseDiagnosis {
  titulo: string;
  descricao: string;
}

export interface DiseaseTreatment {
  classe: string;
  farmaco: string;
  farmacoId?: string;
  nota: string;
}

export interface DiseaseModel {
  id: string;
  nome: string;
  nomeCompleto: string;
  noPrincipal: string;
  sistema: string;
  sistemaLabel: string;
  subtitulo: string;
  imagemAsset?: string;
  icone: string;
  urgencia: boolean;
  severidade: string;
  orgaosRelacionados: string[];
  resumo: string;
  ramos: MindMapBranch[];
  sintomas: DiseaseSymptom[];
  diagnostico: DiseaseDiagnosis[];
  tratamento: DiseaseTreatment[];
  sinaisAlarme: string[];
}

export interface DrugModel {
  id: string;
  nome: string;
  classe: string;
  categoria: string;
  mecanismoAcao: string;
  alerta?: string | null;
  alertaIcone?: string | null;
  posologia: string;
  indicacoes: string[];
  contraindicacoes: string[];
  interacoes: string[];
}

export interface FlashcardModel {
  id: string;
  categoria: string;
  doencaId: string;
  pergunta: string;
  resposta: string;
}

export type MainTab = 'atlas' | 'maps' | 'pharmacology' | 'revision';

export type AppRoute =
  | { type: 'tab'; tab: MainTab }
  | { type: 'search' }
  | { type: 'mind-map'; diseaseId: string };
