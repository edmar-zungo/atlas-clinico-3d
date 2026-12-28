# 🩺 Atlas Clínico & Farmacêutico 3D (Flutter Mobile · 100% Offline)

Guia orientador completo de arquitetura, tecnologias, visualização 3D realista, base de dados local e regras de UI/UX para desenvolver uma aplicação mobile profissional de **Mapas Mentais Clínicos e Farmacêuticos** em **Flutter**, totalmente funcional **sem internet**.

---

## 1. Visão Geral do Produto

Uma aplicação mobile educativa e de consulta rápida para **estudantes e profissionais de saúde** (Medicina, Enfermagem e Farmácia). Em vez de PDFs estáticos, a app oferece:

* **Corpo Humano e Órgãos em 3D Realista** (rotação 360º, zoom, seleção de sistemas e *hotspots* clicáveis).
* **Mapas Mentais Clínicos Visuais** (Definição, Fisiopatologia, Sintomas, Diagnóstico, Tratamento e Sinais de Alarme).
* **Guia Farmacológico Integrado** (Mecanismo de ação, posologia de referência, contraindicações e interações).
* **Operação 100% Offline-First** (assets 3D, imagens e base de dados empacotados no APK/IPA ou descarregados uma única vez).

---

## 2. Stack Tecnológica Recomendada

| Camada | Tecnologia / Pacote Flutter | Motivo da Escolha |
| :--- | :--- | :--- |
| **Framework** | **Flutter (Stable)** + **Dart** | Desempenho nativo 60/120fps em Android e iOS com código único. |
| **Motor 3D Realista** | **`model_viewer_plus`** (ou **`flutter_cube`** / **Filament via FFI**) | Suporta modelos `.glb` (glTF 2.0) com **PBR (Physically Based Rendering)**, iluminação realista, texturas normais/rugosidade e *hotspots* HTML/JS nativos em WebView local offline. |
| **Gestão de Estado** | **`flutter_riverpod`** | Arquitetura limpa, reativa, segura em tempo de compilação e excelente para cache em memória. |
| **Base de Dados Local** | **`isar`** (ou **`drift` + SQLite**) | Ultra-rápida para pesquisa instantânea (Full-Text Search) em milhares de doenças e fármacos 100% offline. |
| **Navegação** | **`go_router`** | Rotas declarativas, *deep linking* interno (ex.: tocar num órgão → abrir mapa da doença). |
| **Mapas Mentais / Fluxogramas** | **`graphview`** ou **CustomPainter + InteractiveViewer** | Renderização fluida de nós, setas e cartões expansíveis com *pinch-to-zoom*. |
| **UI / Design System** | **Material 3** + **`google_fonts`** (bundled offline) | Estética moderna, cantos arredondados, superfícies em camadas e suporte completo a Dark/Light Mode. |

> **Nota sobre Visualização 3D Realista Offline:** Para garantir **realismo fotográfico** sem internet:
>
> 1. Utilize modelos `.glb` otimizados com **texturas PBR comprimidas (Draco + KTX2/WebP)**.
> 2. Inclua um mapa de ambiente HDR leve (`.hdr`) nos `assets/` para reflexos húmidos realistas nos órgãos (coração, fígado, pulmões).
> 3. Configure o `model_viewer_plus` para carregar os ficheiros diretamente de `assets/models/` usando o servidor local embutido do pacote (funciona em modo avião).

---

## 3. Arquitetura de Pastas (Feature-First + Clean Architecture)

```text
lib/
├── main.dart
├── app/
│   ├── theme/
│   │   ├── app_theme.dart          # Material 3 Light & Dark themes
│   │   ├── app_colors.dart         # Paleta médica moderna (Teal/Slate/Coral)
│   │   └── app_typography.dart     # Tipografia (Inter / Plus Jakarta Sans offline)
│   └── router/
│       └── app_router.dart         # GoRouter
├── core/
│   ├── database/
│   │   └── local_db_service.dart   # Inicialização Isar/SQLite + seed inicial JSON
│   ├── widgets/
│   │   ├── glass_card.dart         # Cartões translúcidos sobre o modelo 3D
│   │   ├── search_bar_widget.dart  # Barra de pesquisa global
│   │   └── offline_badge.dart      # Indicador subtil "100% Offline"
│   └── utils/
├── features/
│   ├── atlas_3d/                   # Ecrã principal do corpo humano 3D
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── atlas_screen.dart
│   │       ├── widgets/
│   │       │   ├── body_viewer_3d.dart
│   │       │   ├── system_filter_chips.dart
│   │       │   └── organ_bottom_sheet.dart
│   ├── mind_maps/                  # Mapas mentais clínicos visuais
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── mind_map_screen.dart
│   │       └── widgets/
│   │           ├── disease_tabs.dart
│   │           └── interactive_node_tree.dart
│   ├── pharmacology/               # Guia de fármacos e mecanismos de ação
│   │   └── presentation/
│   ├── search/                     # Pesquisa instantânea por doença/sintoma/fármaco
│   └── revision/                   # Favoritos, progresso e Flashcards offline
assets/
├── models/                         # Ficheiros .glb otimizados (ex: body_base.glb, heart.glb)
├── env/                            # Iluminação HDR leve para realismo PBR
├── data/                           # JSONs iniciais (doencas.json, farmacos.json, orgaos.json)
└── fonts/                          # Ficheiros .ttf locais (zero dependência de rede)
```

---

## 4. Modelo de Dados Local (JSON Seed → Isar/SQLite)

No primeiro arranque da app, um *seeder* carrega os JSONs de `assets/data/` para a base de dados local. Exemplo de estrutura para uma doença:

```json
{
  "id": "malaria-grave",
  "nome": "Malária (Paludismo)",
  "sistema": "infeccioso_sistemico",
  "orgaosRelacionados": ["figado", "baco", "cerebro", "sangue"],
  "hotspot3d": {
    "model": "body_base.glb",
    "position": "0.02m 1.15m 0.08m",
    "normal": "0m 0m 1m"
  },
  "resumo": "Doença infeciosa aguda causada por protozoários do género Plasmodium, transmitida pela picada do mosquito Anopheles fêmea.",
  "sintomas": [
    { "texto": "Febre alta intermitente com calafrios", "alarme": false },
    { "texto": "Cefaleia intensa e sudorese profusa", "alarme": false },
    { "texto": "Alteração do estado de consciência", "alarme": true }
  ],
  "diagnostico": [
    "Gota espessa e esfregaço sanguíneo (padrão-ouro)",
    "Teste Rápido de Diagnóstico (TDR / RDT)"
  ],
  "tratamento": [
    {
      "classe": "Antimalárico (ACT)",
      "farmaco": "Artemeter + Lumefantrina",
      "nota": "Primeira linha na malária não complicada (seguir protocolo nacional)."
    }
  ],
  "sinaisAlarme": ["Convulsões", "Icterícia", "Hipoglicemia", "Insuficiência renal aguda"]
}
```

---

## 5. Diretrizes de UI/UX (Design Médico Moderno)

1. **Estética "Clinical Clarity" (Dark & Light Mode):**
   * **Modo Escuro (Default no Atlas 3D):** Fundo `#0B1120` (Slate Deep) para fazer o modelo 3D anatómico **brilhar e destacar-se com alto contraste**, ideal para longas sessões de estudo à noite.
   * **Cor Primária:** `#14B8A6` (Teal Clínico) para ações, nós ativos e navegação.
   * **Cor de Alerta / Sinais de Alarme:** `#EF4444` (Coral/Vermelho suave) exclusivamente para *red flags* clínicas.
   * **Cor de Farmacologia:** `#6366F1` (Índigo) para diferenciar fármacos e mecanismos de ação.
2. **Hierarquia Visual Clara:**
   * **Zero poluição visual no ecrã 3D:** O modelo ocupa 75–85% do ecrã. Controlos de filtro (Esquelético, Cardiovascular, Respiratório, Digestivo, Nervoso) ficam em *chips* flutuantes deslizáveis.
   * **Progressive Disclosure:** Tocar num *hotspot* não troca logo de ecrã — abre um **Bottom Sheet deslizante** com resumo rápido e botão *"Abrir Mapa Mental Completo"*.
3. **Ergonomia Mobile (Uso com uma mão):**
   * Navegação principal na barra inferior (*Atlas 3D*, *Mapas*, *Fármacos*, *Revisão*).
   * Área de toque mínima de `48x48dp` em todos os botões e *hotspots*.
4. **Legibilidade:**
   * Tipografia **Plus Jakarta Sans** (títulos) e **Inter** (leitura clínica).
   * Contraste WCAG AA garantido em todas as etiquetas e cartões.

---

## 6. Roadmap de Desenvolvimento (MVP → v1.0)

* **Fase 1 (Base Offline + UI):** Configurar Flutter, Material 3 (Dark/Light), GoRouter, fontes locais e base de dados Isar/SQLite.
* **Fase 2 (Motor 3D Realista):** Integrar `model_viewer_plus` com 1 modelo `.glb` realista do corpo humano, iluminação HDR local e sistema de *hotspots* que disparam *Bottom Sheets* nativos via canal JavaScript.
* **Fase 3 (Mapas Mentais & Farmacologia):** Construir o visualizador de mapas mentais com abas (*Fisiopatologia, Sintomas, Diagnóstico, Tratamento*) e pesquisa instantânea offline.
* **Fase 4 (Revisão & Performance):** Adicionar favoritos, progresso de estudo, flashcards de revisão rápida e otimizar o tamanho final do APK (compressão de texturas para manter o instalador leve, idealmente < 80–120 MB).