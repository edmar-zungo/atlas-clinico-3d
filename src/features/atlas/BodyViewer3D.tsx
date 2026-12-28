import { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import type { OrganModel } from '../../types/clinical';

interface BodyViewer3DProps {
  organs: OrganModel[];
  selectedOrganId: string;
  showLabels: boolean;
  useReal3D: boolean;
  resetVersion: number;
  onOrganTap: (organ: OrganModel) => void;
}

const DEFAULT_TARGET = new THREE.Vector3(0, 1.18, 0);
const DEFAULT_CAMERA_POS = new THREE.Vector3(0, 1.51, 2.33);
const _projVec = new THREE.Vector3();

function parseHotspotPosition(posStr: string): THREE.Vector3 {
  const parts = posStr
    .trim()
    .split(/\s+/)
    .map((p) => parseFloat(p.replace(/m$/i, '')));
  if (parts.length >= 3 && parts.every((n) => Number.isFinite(n))) {
    return new THREE.Vector3(parts[0], parts[1], parts[2]);
  }
  return new THREE.Vector3(0, 1.2, 0.1);
}

function detectSoftwareGl(): boolean {
  try {
    const canvas = document.createElement('canvas');
    const gl = canvas.getContext('webgl2');
    if (!gl) return true;
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
    const gpu = String(gl.getParameter(param));
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    return /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
  } catch {
    return true;
  }
}

function Real3DCanvas({
  organs,
  selectedOrganId,
  showLabels,
  resetVersion,
  onOrganTap,
  onLoadFailed,
}: {
  organs: OrganModel[];
  selectedOrganId: string;
  showLabels: boolean;
  resetVersion: number;
  onOrganTap: (organ: OrganModel) => void;
  onLoadFailed: () => void;
}) {
  const mountRef = useRef<HTMLDivElement | null>(null);
  const hotspotRefs = useRef<Record<string, HTMLButtonElement | null>>({});
  const organsRef = useRef<OrganModel[]>(organs);
  const onLoadFailedRef = useRef(onLoadFailed);
  const resetHandlerRef = useRef<(() => void) | null>(null);
  const updateHotspotsRef = useRef<(() => void) | null>(null);
  const [loading, setLoading] = useState(true);

  organsRef.current = organs;
  onLoadFailedRef.current = onLoadFailed;

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    const isSoftwareGl = detectSoftwareGl();
    const width = container.clientWidth || window.innerWidth;
    const height = container.clientHeight || window.innerHeight;

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x0b1120);
    scene.fog = new THREE.FogExp2(0x0b1120, 0.08);

    const camera = new THREE.PerspectiveCamera(42, width / height, 0.1, 50);
    camera.position.copy(DEFAULT_CAMERA_POS);

    const renderer = new THREE.WebGLRenderer({
      antialias: !isSoftwareGl,
      powerPreference: 'high-performance',
    });
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.15;
    renderer.setPixelRatio(isSoftwareGl ? 1 : Math.min(window.devicePixelRatio, 2));
    renderer.setSize(width, height);
    renderer.shadowMap.enabled = !isSoftwareGl;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    container.appendChild(renderer.domElement);

    // Studio environment reflections
    const pmremGenerator = new THREE.PMREMGenerator(renderer);
    const envTarget = pmremGenerator.fromScene(new RoomEnvironment(), 0.04);
    scene.environment = envTarget.texture;
    pmremGenerator.dispose();

    // 3-point warm/cool clinical lighting rig
    const hemiLight = new THREE.HemisphereLight(0xdbeafe, 0x0f172a, 0.85);
    scene.add(hemiLight);

    const keyLight = new THREE.DirectionalLight(0xfff4e6, 1.5);
    keyLight.position.set(2.2, 3.6, 2.8);
    if (!isSoftwareGl) {
      keyLight.castShadow = true;
      keyLight.shadow.mapSize.set(1024, 1024);
      keyLight.shadow.bias = -0.0005;
      keyLight.shadow.normalBias = 0.02;
      keyLight.shadow.camera.near = 0.5;
      keyLight.shadow.camera.far = 10;
      keyLight.shadow.camera.left = -2;
      keyLight.shadow.camera.right = 2;
      keyLight.shadow.camera.top = 2.5;
      keyLight.shadow.camera.bottom = -1.5;
    }
    scene.add(keyLight);

    const rimLight = new THREE.DirectionalLight(0x14b8a6, 0.9);
    rimLight.position.set(-2.5, 2.0, -2.2);
    scene.add(rimLight);

    const fillLight = new THREE.DirectionalLight(0x8083ff, 0.45);
    fillLight.position.set(-1.8, 1.2, 1.8);
    scene.add(fillLight);

    // Subtle radial contact shadow plane beneath model
    const shadowCanvas = document.createElement('canvas');
    shadowCanvas.width = 128;
    shadowCanvas.height = 128;
    const sCtx = shadowCanvas.getContext('2d');
    if (sCtx) {
      const grad = sCtx.createRadialGradient(64, 64, 4, 64, 64, 60);
      grad.addColorStop(0, 'rgba(20, 184, 166, 0.28)');
      grad.addColorStop(0.55, 'rgba(2, 6, 23, 0.45)');
      grad.addColorStop(1, 'rgba(2, 6, 23, 0)');
      sCtx.fillStyle = grad;
      sCtx.fillRect(0, 0, 128, 128);
    }
    const shadowTex = new THREE.CanvasTexture(shadowCanvas);
    shadowTex.colorSpace = THREE.SRGBColorSpace;
    const contactPlane = new THREE.Mesh(
      new THREE.PlaneGeometry(1.5, 1.5),
      new THREE.MeshBasicMaterial({
        map: shadowTex,
        transparent: true,
        depthWrite: false,
      })
    );
    contactPlane.rotation.x = -Math.PI / 2;
    contactPlane.position.y = 0.01;
    scene.add(contactPlane);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.target.copy(DEFAULT_TARGET);
    controls.enableDamping = !isSoftwareGl;
    controls.dampingFactor = 0.08;
    controls.enablePan = false;
    controls.minDistance = 1.1;
    controls.maxDistance = 3.8;
    controls.minPolarAngle = 0.25;
    controls.maxPolarAngle = Math.PI - 0.2;
    controls.update();

    let disposed = false;
    let frameId = 0;
    let renderBusy = false;
    let renderDirty = false;
    let isTransitioning = false;
    let lastTime = performance.now();

    const parsedPositions = new Map<string, THREE.Vector3>();
    const syncHotspotPositions = () => {
      const w = container.clientWidth;
      const h = container.clientHeight;
      if (w <= 0 || h <= 0) return;

      camera.updateMatrixWorld();
      for (const organ of organsRef.current) {
        const el = hotspotRefs.current[organ.id];
        if (!el) continue;
        let worldPos = parsedPositions.get(organ.id);
        if (!worldPos) {
          worldPos = parseHotspotPosition(organ.hotspot.position);
          parsedPositions.set(organ.id, worldPos);
        }
        _projVec.copy(worldPos).project(camera);
        const visible = _projVec.z >= -1 && _projVec.z <= 1;
        if (!visible) {
          el.style.opacity = '0';
          el.style.pointerEvents = 'none';
          continue;
        }
        const x = (_projVec.x * 0.5 + 0.5) * w;
        const y = (-_projVec.y * 0.5 + 0.5) * h;
        el.style.opacity = '1';
        el.style.pointerEvents = 'auto';
        el.style.transform = `translate3d(${x.toFixed(1)}px, ${y.toFixed(1)}px, 0) translate(-12px, -50%)`;
      }
    };

    updateHotspotsRef.current = syncHotspotPositions;

    const afterDraw = (cb: () => void) => {
      const gl = renderer.getContext() as WebGL2RenderingContext;
      const sync = gl.fenceSync ? gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0) : null;
      if (!sync) {
        frameId = window.setTimeout(cb, 80);
        return;
      }
      gl.flush();
      const poll = () => {
        if (disposed) {
          gl.deleteSync(sync);
          return;
        }
        const state = gl.getSyncParameter(sync, gl.SYNC_STATUS);
        if (state === gl.UNSIGNALED) {
          frameId = window.setTimeout(poll, 5);
        } else {
          gl.deleteSync(sync);
          frameId = window.setTimeout(cb, 80);
        }
      };
      frameId = window.setTimeout(poll, 5);
    };

    const requestRender = () => {
      if (disposed) return;
      if (renderBusy) {
        renderDirty = true;
        return;
      }
      renderBusy = true;
      frameId = requestAnimationFrame(() => {
        if (disposed) return;
        renderDirty = false;
        const now = performance.now();
        const delta = Math.min((now - lastTime) / 1000, 0.1);
        lastTime = now;

        if (isTransitioning) {
          const factor = isSoftwareGl ? 1 : 1 - Math.exp(-8 * delta);
          camera.position.lerp(DEFAULT_CAMERA_POS, factor);
          controls.target.lerp(DEFAULT_TARGET, factor);
          if (
            camera.position.distanceTo(DEFAULT_CAMERA_POS) < 0.01 &&
            controls.target.distanceTo(DEFAULT_TARGET) < 0.01
          ) {
            camera.position.copy(DEFAULT_CAMERA_POS);
            controls.target.copy(DEFAULT_TARGET);
            isTransitioning = false;
          } else {
            renderDirty = true;
          }
        }

        const didDamp = controls.update();
        if (didDamp && !isSoftwareGl) {
          renderDirty = true;
        }

        renderer.render(scene, camera);
        syncHotspotPositions();

        const done = () => {
          renderBusy = false;
          if (renderDirty && !disposed) {
            requestRender();
          }
        };
        if (isSoftwareGl) afterDraw(done);
        else done();
      });
    };

    const handleControlStart = () => {
      isTransitioning = false;
    };
    const handleControlChange = () => {
      requestRender();
    };
    controls.addEventListener('start', handleControlStart);
    controls.addEventListener('change', handleControlChange);

    resetHandlerRef.current = () => {
      isTransitioning = true;
      lastTime = performance.now();
      requestRender();
    };

    // Load bundled anatomical GLB model
    const loader = new GLTFLoader();
    let loadedModel: THREE.Object3D | null = null;

    loader.load(
      '/assets/models/body_base.glb',
      (gltf) => {
        if (disposed) return;
        const model = gltf.scene;
        loadedModel = model;

        model.traverse((child) => {
          if ((child as THREE.Mesh).isMesh) {
            const mesh = child as THREE.Mesh;
            mesh.castShadow = !isSoftwareGl;
            mesh.receiveShadow = !isSoftwareGl;
            const mat = mesh.material as THREE.MeshStandardMaterial | undefined;
            if (mat && 'envMapIntensity' in mat) {
              mat.envMapIntensity = 0.85;
            }
          }
        });

        scene.add(model);
        if (!isSoftwareGl) {
          renderer.compile(scene, camera);
        }
        setLoading(false);
        requestRender();
      },
      undefined,
      () => {
        if (!disposed) {
          setLoading(false);
          onLoadFailedRef.current();
        }
      }
    );

    const handleResize = () => {
      if (disposed || !container) return;
      const w = container.clientWidth || window.innerWidth;
      const h = container.clientHeight || window.innerHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
      requestRender();
    };

    const resizeObserver = new ResizeObserver(handleResize);
    resizeObserver.observe(container);
    requestRender();

    return () => {
      disposed = true;
      cancelAnimationFrame(frameId);
      clearTimeout(frameId);
      resizeObserver.disconnect();
      controls.removeEventListener('start', handleControlStart);
      controls.removeEventListener('change', handleControlChange);
      controls.dispose();

      if (loadedModel) {
        loadedModel.traverse((child) => {
          if ((child as THREE.Mesh).isMesh) {
            const mesh = child as THREE.Mesh;
            mesh.geometry?.dispose();
            const mats = Array.isArray(mesh.material) ? mesh.material : [mesh.material];
            mats.forEach((m) => m?.dispose());
          }
        });
        scene.remove(loadedModel);
      }

      contactPlane.geometry.dispose();
      (contactPlane.material as THREE.Material).dispose();
      shadowTex.dispose();
      envTarget.dispose();
      renderer.dispose();
      if (renderer.domElement.parentNode === container) {
        container.removeChild(renderer.domElement);
      }
    };
  }, []);

  useEffect(() => {
    if (resetVersion > 0) {
      resetHandlerRef.current?.();
    }
  }, [resetVersion]);

  useEffect(() => {
    updateHotspotsRef.current?.();
  }, [organs, selectedOrganId, showLabels]);

  return (
    <div className="relative h-full w-full overflow-hidden bg-[#0B1120]">
      <div ref={mountRef} className="h-full w-full cursor-grab active:cursor-grabbing" />

      {loading && (
        <div className="pointer-events-none absolute inset-0 flex items-center justify-center bg-[#0B1120]/80">
          <div className="flex flex-col items-center gap-3 rounded-2xl border border-[#334155] bg-[#111827] px-6 py-4">
            <div className="h-7 w-7 animate-spin rounded-full border-2 border-[#14B8A6] border-t-transparent" />
            <span className="text-xs font-semibold text-[#94A3B8]">
              A carregar modelo anatómico 3D...
            </span>
          </div>
        </div>
      )}

      {/* 3D Projected Organ Hotspots */}
      <div className="pointer-events-none absolute inset-0 overflow-hidden">
        {organs.map((organ) => {
          const isSelected = organ.id === selectedOrganId;
          const labelVisible = showLabels || isSelected;
          return (
            <button
              key={organ.id}
              ref={(el) => {
                hotspotRefs.current[organ.id] = el;
              }}
              type="button"
              onClick={() => onOrganTap(organ)}
              aria-label={`Selecionar ${organ.nome}`}
              style={{ opacity: 0 }}
              className="group absolute left-0 top-0 flex items-center gap-2 focus:outline-none"
            >
              <span className="relative flex h-6 w-6 items-center justify-center">
                <span
                  className={`rounded-full border-2 border-[#F1F5F9] bg-[#14B8A6] transition-all ${
                    isSelected
                      ? 'h-[18px] w-[18px] shadow-[0_0_16px_rgba(20,184,166,1)]'
                      : 'h-[14px] w-[14px] shadow-[0_0_10px_rgba(20,184,166,0.75)] group-hover:scale-110'
                  }`}
                />
              </span>
              {labelVisible && (
                <span
                  className={`whitespace-nowrap rounded-full border px-2.5 py-0.5 text-[11px] font-semibold transition-colors ${
                    isSelected
                      ? 'border-[#14B8A6] bg-[#111827]/95 text-[#71F8E4]'
                      : 'border-[#334155] bg-[#111827]/90 text-[#F1F5F9]'
                  }`}
                >
                  {organ.nome}
                </span>
              )}
            </button>
          );
        })}
      </div>

      {/* Subtle top/bottom vignette for HUD legibility */}
      <div
        className="pointer-events-none absolute inset-0"
        style={{
          background:
            'linear-gradient(180deg, rgba(11,17,32,0.72) 0%, rgba(11,17,32,0) 18%, rgba(11,17,32,0) 78%, rgba(11,17,32,0.85) 100%)',
        }}
      />
    </div>
  );
}

function Fallback25DViewer({
  organs,
  selectedOrganId,
  showLabels,
  resetVersion,
  onOrganTap,
}: {
  organs: OrganModel[];
  selectedOrganId: string;
  showLabels: boolean;
  resetVersion: number;
  onOrganTap: (organ: OrganModel) => void;
}) {
  const [scale, setScale] = useState(1);
  const [offset, setOffset] = useState({ x: 0, y: 0 });
  const dragRef = useRef<{ active: boolean; startX: number; startY: number; origX: number; origY: number }>({
    active: false,
    startX: 0,
    startY: 0,
    origX: 0,
    origY: 0,
  });

  useEffect(() => {
    setScale(1);
    setOffset({ x: 0, y: 0 });
  }, [resetVersion]);

  return (
    <div
      className="relative h-full w-full overflow-hidden bg-[#0B1120] select-none touch-none"
      onWheel={(e) => {
        e.preventDefault();
        setScale((prev) => Math.min(2.8, Math.max(1, prev - e.deltaY * 0.0015)));
      }}
      onPointerDown={(e) => {
        if ((e.target as HTMLElement).closest('button')) return;
        dragRef.current = {
          active: true,
          startX: e.clientX,
          startY: e.clientY,
          origX: offset.x,
          origY: offset.y,
        };
      }}
      onPointerMove={(e) => {
        if (!dragRef.current.active) return;
        const dx = e.clientX - dragRef.current.startX;
        const dy = e.clientY - dragRef.current.startY;
        const maxPan = 180 * scale;
        setOffset({
          x: Math.max(-maxPan, Math.min(maxPan, dragRef.current.origX + dx)),
          y: Math.max(-maxPan, Math.min(maxPan, dragRef.current.origY + dy)),
        });
      }}
      onPointerUp={() => {
        dragRef.current.active = false;
      }}
      onPointerLeave={() => {
        dragRef.current.active = false;
      }}
    >
      <div
        className="relative mx-auto h-full w-full max-w-2xl cursor-grab active:cursor-grabbing"
        style={{
          transform: `translate3d(${offset.x}px, ${offset.y}px, 0) scale(${scale})`,
          transformOrigin: 'center center',
        }}
      >
        <img
          src="/assets/images/anatomy_3d_body.jpg"
          alt="Vista HD Anatómica 2.5D"
          draggable={false}
          className="h-full w-full object-contain opacity-95"
        />

        {organs.map((organ) => {
          const isSelected = organ.id === selectedOrganId;
          const labelVisible = showLabels || isSelected;
          return (
            <button
              key={organ.id}
              type="button"
              onClick={() => onOrganTap(organ)}
              aria-label={`Selecionar ${organ.nome}`}
              style={{
                left: `${organ.hotspot.x * 100}%`,
                top: `${organ.hotspot.y * 100}%`,
              }}
              className="group absolute flex -translate-x-3 -translate-y-1/2 items-center gap-2 focus:outline-none"
            >
              <span className="relative flex h-6 w-6 items-center justify-center">
                <span
                  className={`absolute rounded-full border border-[#14B8A6]/60 ${
                    isSelected ? 'h-8 w-8' : 'h-6 w-6'
                  }`}
                />
                <span
                  className={`rounded-full border-2 border-[#F1F5F9] bg-[#14B8A6] ${
                    isSelected
                      ? 'h-4 w-4 shadow-[0_0_14px_rgba(20,184,166,0.9)]'
                      : 'h-3.5 w-3.5 shadow-[0_0_8px_rgba(20,184,166,0.5)]'
                  }`}
                />
              </span>
              {labelVisible && (
                <span
                  className={`whitespace-nowrap rounded-full border px-2.5 py-0.5 text-[11px] font-semibold ${
                    isSelected
                      ? 'border-[#14B8A6] bg-[#111827]/95 text-[#71F8E4]'
                      : 'border-[#334155] bg-[#111827]/90 text-[#F1F5F9]'
                  }`}
                >
                  {organ.nome}
                </span>
              )}
            </button>
          );
        })}
      </div>

      <div
        className="pointer-events-none absolute inset-0"
        style={{
          background:
            'linear-gradient(180deg, rgba(11,17,32,0.82) 0%, rgba(11,17,32,0) 25%, rgba(11,17,32,0) 68%, rgba(11,17,32,0.96) 100%)',
        }}
      />
    </div>
  );
}

export function BodyViewer3D({
  organs,
  selectedOrganId,
  showLabels,
  useReal3D,
  resetVersion,
  onOrganTap,
}: BodyViewer3DProps) {
  const [glbFailed, setGlbFailed] = useState(false);

  if (useReal3D && !glbFailed) {
    return (
      <Real3DCanvas
        organs={organs}
        selectedOrganId={selectedOrganId}
        showLabels={showLabels}
        resetVersion={resetVersion}
        onOrganTap={onOrganTap}
        onLoadFailed={() => setGlbFailed(true)}
      />
    );
  }

  return (
    <Fallback25DViewer
      organs={organs}
      selectedOrganId={selectedOrganId}
      showLabels={showLabels}
      resetVersion={resetVersion}
      onOrganTap={onOrganTap}
    />
  );
}
