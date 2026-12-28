# 🎨 Especificação de UI/UX para Google Stitch — Atlas Clínico 3D

Este documento contém o **prompt mestre** e os **prompts individuais por ecrã** prontos para colar no **Google Stitch** para gerar um design system moderno, coerente e de alta fidelidade para a aplicação mobile **Atlas Clínico & Farmacêutico 3D (Flutter · 100% Offline)**.

---

## 1. Prompt Mestre (Contexto & Design System)

Copia e cola este bloco no início do projeto no Google Stitch:

> Design a modern, premium, ultra-clean mobile app UI in **Portuguese** called **"Atlas Clínico 3D"** for medical, nursing, and pharmacy students and professionals. The app works **100% offline** and combines **realistic 3D human anatomy** with **visual clinical mind maps and pharmacology cards**.
>
> **Visual Style & Design System:**
>
> * **Aesthetic:** Modern Medical Glassmorphism + Material 3, high-end educational app (inspired by Complete Anatomy + Notion + Linear).
> * **Default Theme:** Deep Clinical Dark Mode (`#0B1120` background, `#111827` elevated surfaces, `#1E293B` cards with subtle `1px` borders in `#334155`).
> * **Accent Colors:** Clinical Teal `#14B8A6` (primary actions, active tabs, hotspots), Indigo `#6366F1` (pharmacology & drugs), Soft Coral Red `#EF4444` (red flag symptoms / alarm signs), Amber `#F59E0B` (dosage/warnings).
> * **Typography:** Clean geometric sans-serif (`Plus Jakarta Sans` for headings, `Inter` for body text), crisp hierarchy, generous padding (`16px–20px` margins), rounded corners (`16px–24px`).
> * **Bottom Navigation Bar:** Sleek floating/docked bar with 4 items: `Atlas 3D`, `Mapas`, `Fármacos`, `Revisão`.
> * **Device Frame:** Modern mobile viewport (390×844 / Android & iOS clean layout).

---

## 2. Prompts Ecrã por Ecrã (Para Gerar no Stitch)

### Ecrã 1 — Home / Explorador de Anatomia 3D (Ecrã Principal)

> **Prompt:** Design the main **Atlas 3D** screen in Portuguese. Full-screen dark background (`#0B1120`) showcasing a **realistic 3D human anatomy model** centered vertically, illuminated with soft cinematic rim lighting. On the 3D body, display glowing teal circular **interactive hotspots** pointing to the Heart, Lungs, Liver, and Brain with subtle pulsing rings.
>
> * **Top bar:** Minimal floating frosted glass search pill (`"Pesquisar doença, órgão ou fármaco..."`) + a small subtle pill badge `"100% Offline"` with a green check icon.
> * **Below top bar:** Horizontal scrollable system filter chips: `Todos` (active, teal), `Cardiovascular`, `Respiratório`, `Digestivo`, `Nervoso`.
> * **Right side floating controls:** Minimal icon buttons for `Camadas`, `Resetar 3D`, and `Favoritos`.
> * **Bottom:** A sleek draggable bottom sheet preview peeking up with the selected organ: `"Coração · 8 mapas clínicos"` and a teal pill button `"Ver Mapas"`.

---

### Ecrã 2 — Bottom Sheet / Pré-visualização do Órgão Selecionado

> **Prompt:** Design the expanded **Organ Bottom Sheet** overlay over the dimmed realistic 3D anatomy screen in Portuguese. Surface `#111827` with rounded top corners (`28px`) and a subtle drag handle.
>
> * **Header:** Organ title `"Coração"`, subtitle `"Sistema Cardiovascular"`, and a bookmark icon.
> * **Quick stats row:** 3 compact glass pills: `8 Doenças`, `12 Fármacos`, `Offline`.
> * **Disease list cards:** Clean cards with icons and severity dots: `"Hipertensão Arterial"`, `"Insuficiência Cardíaca"`, `"Infarto Agudo do Miocárdio"` (with a red badge `"Urgência"`). Each card has a chevron to open the visual mind map.

---

### Ecrã 3 — Mapa Mental Clínico Visual (Detalhe da Doença)

> **Prompt:** Design the **Clinical Mind Map** screen in Portuguese for `"Malária (Paludismo)"`. Modern, scannable layout optimized for fast mobile study.
>
> * **Top App Bar:** Back arrow, title `"Malária"`, offline saved icon, and bookmark button.
> * **Hero Summary Card:** Subtle teal-tinted card showing a realistic mini 3D/medical icon, brief definition, and a tag `"Infecioso · Sistémico"`.
> * **Segmented Tab Bar:** `Mapa Mental`, `Sintomas`, `Diagnóstico`, `Tratamento`.
> * **Main Content (Mapa Mental tab active):** A clean, vertical **interactive visual flowchart/mind map** built with connected rounded cards and thin glowing connector lines:
>   * Root node: `Malária (Plasmodium)`
>   * Branch 1 (Teal): `Transmissão` → Mosquito Anopheles
>   * Branch 2 (Amber): `Sintomas` → Febre alta, calafrios, cefaleia
>   * Branch 3 (Red Coral): `Sinais de Alarme` → Convulsões, icterícia, alteração da consciência
>   * Branch 4 (Indigo): `Tratamento 1ª Linha` → Artemeter + Lumefantrina
> * **Floating Bottom Action:** Compact pill button `"Marcar como Estudado"` + `"Flashcards"`.

---

### Ecrã 4 — Guia Farmacológico (Fármacos & Mecanismos)

> **Prompt:** Design the **Fármacos (Pharmacology)** screen in Portuguese using Indigo (`#6366F1`) as the subtle secondary accent.
>
> * **Header:** `"Farmacologia"` title and instant search bar (`"Buscar fármaco ou classe..."`).
> * **Filter Chips:** `Todos`, `Antibióticos`, `Anti-hipertensores`, `Antimaláricos`, `Analgésicos`.
> * **Drug Cards:** Modern structured cards displaying:
>   * Drug name (`"Artemeter + Lumefantrina"`), Class pill (`"Antimalárico · ACT"`).
>   * Clean 2-line preview of **Mecanismo de Ação**.
>   * Quick warning pill (`"Atenção: Tomar com alimentos"` in amber) and right arrow to open full dosing sheet.

---

### Ecrã 5 — Pesquisa Global Instantânea (Offline Search)

> **Prompt:** Design the **Global Search** screen in Portuguese. Active focused search input at the top with text `"Hiper"`.
>
> * **Segmented Filter:** `Tudo`, `Doenças`, `Órgãos`, `Fármacos`.
> * **Results List:** Clean grouped results with distinctive colored icons (Teal for organs, Blue/Teal for diseases, Indigo for drugs):
>   * `Doença`: `"Hipertensão Arterial"` · Sistema Cardiovascular
>   * `Fármaco`: `"Hidroclorotiazida"` · Diurético Tiazídico
>   * `Órgão`: `"Coração & Vasos"` · Atlas 3D
> * Bottom area showing `"Pesquisas recentes"` chips for quick one-tap access.

---

### Ecrã 6 — Revisão & Flashcards (Progresso de Estudo)

> **Prompt:** Design the **Revisão (Study & Revision)** screen in Portuguese.
>
> * **Header:** `"A Minha Revisão"` with a clean circular progress ring showing `"42% Concluído"` and `"18 / 42 Mapas Estudados"`.
> * **Streak / Quick Stats Card:** 3 minimal tiles: `Favoritos (9)`, `Flashcards (24)`, `Offline (100%)`.
> * **Interactive Flashcard Preview:** A sleek elevated card tilted slightly like a deck with question `"Qual é o tratamento de 1ª linha para Malária não complicada?"` and a subtle button `"Mostrar Resposta"`.
> * **Bookmarks List:** Compact horizontal list of recently studied clinical mind maps.