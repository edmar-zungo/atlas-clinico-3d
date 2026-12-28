import { AppBottomNav } from './components/AppBottomNav';
import { ClinicalProvider, useClinical } from './context/ClinicalContext';
import { AtlasScreen } from './features/atlas/AtlasScreen';
import { MindMapScreen } from './features/mind_maps/MindMapScreen';
import { MindMapsListScreen } from './features/mind_maps/MindMapsListScreen';
import { PharmacologyScreen } from './features/pharmacology/PharmacologyScreen';
import { RevisionScreen } from './features/revision/RevisionScreen';
import { GlobalSearchScreen } from './features/search/GlobalSearchScreen';

function AppShell() {
  const { route, activeTab, goToTab } = useClinical();

  if (route.type === 'search') {
    return <GlobalSearchScreen />;
  }

  if (route.type === 'mind-map') {
    return <MindMapScreen diseaseId={route.diseaseId} />;
  }

  return (
    <div className="relative h-full w-full overflow-hidden bg-[#0B1120]">
      <div className="h-full w-full">
        {activeTab === 'atlas' && <AtlasScreen />}
        {activeTab === 'maps' && <MindMapsListScreen />}
        {activeTab === 'pharmacology' && <PharmacologyScreen />}
        {activeTab === 'revision' && <RevisionScreen />}
      </div>

      {/* Floating Bottom Navigation Bar */}
      <div className="pointer-events-none fixed inset-x-0 bottom-3 z-30 px-4">
        <AppBottomNav activeTab={activeTab} onSelectTab={goToTab} />
      </div>
    </div>
  );
}

export function App() {
  return (
    <ClinicalProvider>
      <AppShell />
    </ClinicalProvider>
  );
}
export default App;
