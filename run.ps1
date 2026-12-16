# ==============================================================================
# ZENERGY.WORLD // WebAR Root Generator & Single Target Compiler (run.ps1)
# Arquitectura Híbrida: Red Sináptica 2.5D + Modo Lectura Persistente
# Genera index.html, styles.css, app.js en la raíz y compila ./assets/target.mind
# ==============================================================================

$ErrorActionPreference = "Stop"

$rootDir   = $PSScriptRoot
$assetsDir = Join-Path $rootDir "assets"

# 1. Asegurar carpeta assets
New-Item -ItemType Directory -Path $assetsDir -Force | Out-Null

function Write-Utf8NoBom {
    param(
        [string]$Path,
        [string]$Content
    )
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

# 2. .gitignore
$gitignoreContent = @'
node_modules/
package.json
package-lock.json
compile.mjs
bashes/
.DS_Store
'@
Write-Utf8NoBom -Path (Join-Path $rootDir ".gitignore") -Content $gitignoreContent

# 3. Generar index.html
$indexHtml = @'
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>Lion's Mane AR | zenergy.world</title>
  <link rel="stylesheet" href="./styles.css" />

  <script type="importmap">
  {
    "imports": {
      "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
      "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/",
      "mindar-image-three": "https://cdn.jsdelivr.net/npm/mind-ar@1.2.5/dist/mindar-image-three.prod.js"
    }
  }
  </script>
</head>
<body>
  <div id="ar-container"></div>

  <header class="hud-header">
    <div class="brand-tag">ZENERGY.WORLD // BIOPULSORES</div>
    <div class="hud-actions">
      <div id="status-badge" class="status-badge">ESPERANDO ETIQUETA</div>
      <button id="rescan-btn" class="rescan-btn hidden" aria-label="Volver a escanear" title="Volver a escanear etiqueta">↻</button>
    </div>
  </header>

  <div id="scan-reticle" class="scan-reticle">
    <div class="circle-guide">
      <div class="target-crosshair">+</div>
    </div>
    <p class="guide-title">ESCANEA LA ETIQUETA</p>
    <p class="guide-sub">Enfoca el círculo completo de<br><strong>LION'S MANE 500MGRS</strong></p>
  </div>

  <section id="info-card" class="info-card hidden">
    <div class="card-header">
      <span id="card-tag" class="card-tag">01 // NEUROGÉNESIS</span>
      <span id="reading-pill" class="reading-pill hidden">MODO LECTURA</span>
    </div>
    <h2 id="card-title">Síntesis de NGF y Enfoque</h2>
    <p id="card-desc">
      Hericenonas y erinacinas bioactivas que estimulan el Factor de Crecimiento Nervioso para claridad cognitiva profunda.
    </p>
  </section>

  <nav id="benefit-controls" class="benefit-controls hidden">
    <button class="pill-btn active" data-benefit="ngf">01. ENFOQUE</button>
    <button class="pill-btn" data-benefit="memory">02. MEMORIA</button>
    <button class="pill-btn" data-benefit="dose">03. DOSIS 500MG</button>
  </nav>

  <script type="module" src="./app.js"></script>
</body>
</html>
'@

# 4. Generar styles.css
$stylesCss = @'
:root {
  --bg-dark: rgba(6, 9, 14, 0.88);
  --border-color: rgba(255, 255, 255, 0.2);
  --accent: #00e5ff;
  --accent-soft: rgba(0, 229, 255, 0.14);
  --active-green: #00ff88;
  --amber: #f5b041;
  --text-main: #ffffff;
  --text-muted: #b0b8c5;
}

* {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
  font-family: 'Courier New', Courier, monospace;
}

body, html {
  width: 100%;
  height: 100%;
  overflow: hidden;
  touch-action: none;
  background: #000;
  color: var(--text-main);
}

#ar-container {
  position: fixed;
  inset: 0;
  width: 100vw;
  height: 100vh;
  z-index: 1;
}

.hud-header {
  position: fixed;
  top: 16px;
  left: 16px;
  right: 16px;
  z-index: 10;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
}

.hud-actions {
  display: flex;
  align-items: center;
  gap: 6px;
}

.brand-tag {
  background: var(--bg-dark);
  border: 1px solid var(--border-color);
  padding: 6px 10px;
  font-size: 10px;
  letter-spacing: 1.2px;
  font-weight: bold;
  pointer-events: none;
}

.status-badge {
  background: var(--bg-dark);
  border: 1px solid var(--accent);
  color: var(--accent);
  padding: 6px 10px;
  font-size: 10px;
  letter-spacing: 1px;
  text-transform: uppercase;
  transition: all 0.25s ease;
  pointer-events: none;
}

.rescan-btn {
  background: var(--bg-dark);
  border: 1px solid var(--border-color);
  color: var(--text-main);
  width: 26px;
  height: 26px;
  font-size: 13px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: border-color 0.2s ease, color 0.2s ease;
}

.rescan-btn:active {
  border-color: var(--accent);
  color: var(--accent);
}

.rescan-btn.hidden {
  display: none;
}

.scan-reticle {
  position: fixed;
  inset: 0;
  z-index: 5;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 20px;
  pointer-events: none;
  transition: opacity 0.3s ease;
}

.scan-reticle.hidden {
  opacity: 0;
}

.circle-guide {
  width: 240px;
  height: 240px;
  border: 1.5px dashed rgba(0, 229, 255, 0.85);
  border-radius: 50%;
  margin-bottom: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  animation: pulse 2.4s infinite ease-in-out;
}

.target-crosshair {
  font-size: 26px;
  color: var(--accent);
  opacity: 0.85;
}

.guide-title {
  background: var(--bg-dark);
  border: 1px solid var(--accent);
  color: var(--accent);
  padding: 6px 14px;
  font-size: 13px;
  font-weight: bold;
  letter-spacing: 2px;
  margin-bottom: 8px;
}

.guide-sub {
  background: var(--bg-dark);
  border: 1px solid var(--border-color);
  padding: 8px 14px;
  font-size: 12px;
  line-height: 1.4;
  color: var(--text-main);
}

@keyframes pulse {
  0%, 100% { transform: scale(0.96); opacity: 0.65; }
  50% { transform: scale(1.03); opacity: 1; }
}

.info-card {
  position: fixed;
  bottom: 78px;
  left: 16px;
  right: 16px;
  z-index: 10;
  background: var(--bg-dark);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid var(--border-color);
  border-left: 3px solid var(--accent);
  padding: 16px;
  transition: transform 0.25s ease, opacity 0.25s ease, border-left-color 0.25s ease;
}

.info-card.hidden {
  opacity: 0;
  transform: translateY(20px);
  pointer-events: none;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
  gap: 8px;
}

.card-tag {
  font-size: 10px;
  color: var(--accent);
  letter-spacing: 1.5px;
  font-weight: bold;
}

.reading-pill {
  font-size: 9px;
  letter-spacing: 1px;
  color: var(--amber);
  border: 1px solid rgba(245, 176, 65, 0.45);
  background: rgba(245, 176, 65, 0.1);
  padding: 2px 6px;
}

.reading-pill.hidden {
  display: none;
}

.info-card h2 {
  font-size: 15px;
  margin-bottom: 6px;
  letter-spacing: 0.3px;
}

.info-card p {
  font-size: 12px;
  line-height: 1.5;
  color: var(--text-muted);
}

.benefit-controls {
  position: fixed;
  bottom: 20px;
  left: 16px;
  right: 16px;
  z-index: 10;
  display: flex;
  gap: 8px;
}

.benefit-controls.hidden {
  display: none;
}

.pill-btn {
  flex: 1;
  background: var(--bg-dark);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  border: 1px solid var(--border-color);
  color: var(--text-main);
  padding: 11px 6px;
  font-size: 10px;
  letter-spacing: 1px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.pill-btn.active {
  border-color: var(--accent);
  color: var(--accent);
  background: var(--accent-soft);
  font-weight: bold;
}
'@

# 5. Generar app.js (Pulso Sináptico 2.5D + Modo Lectura Persistente + Lerp Smoothing)
$appJs = @'
import * as THREE from 'three';
import { MindARThree } from 'mindar-image-three';

const BENEFITS_DATA = {
  ngf: {
    tag: '01 // NEUROGÉNESIS',
    title: 'Síntesis de NGF y Enfoque',
    desc: 'Hericenonas y erinacinas bioactivas que estimulan el Factor de Crecimiento Nervioso para claridad cognitiva sostenida.',
    accent: '#00e5ff'
  },
  memory: {
    tag: '02 // PLASTICIDAD SINÁPTICA',
    title: 'Memoria y Conexión Neuronal',
    desc: 'Favorece la mielinización y protege la arquitectura neuronal frente al estrés oxidativo diario.',
    accent: '#5eead4'
  },
  dose: {
    tag: '03 // FORMULACIÓN PURA',
    title: '500 mg Cuerpo Fructífero',
    desc: 'Extracto estandarizado sin rellenos. Dosis diaria: 1 a 2 cápsulas en ayunas o antes de trabajo profundo.',
    accent: '#f5b041'
  }
};

const statusBadge = document.getElementById('status-badge');
const rescanBtn = document.getElementById('rescan-btn');
const scanReticle = document.getElementById('scan-reticle');
const infoCard = document.getElementById('info-card');
const readingPill = document.getElementById('reading-pill');
const benefitControls = document.getElementById('benefit-controls');
const cardTag = document.getElementById('card-tag');
const cardTitle = document.getElementById('card-title');
const cardDesc = document.getElementById('card-desc');
const pillBtns = document.querySelectorAll('.pill-btn');

let currentState = 'ngf';
let hasUnlockedReading = false;
let isTargetCurrentlyVisible = false;

function showBenefit(key) {
  const data = BENEFITS_DATA[key];
  if (!data) return;

  currentState = key;
  cardTag.textContent = data.tag;
  cardTag.style.color = data.accent;
  cardTitle.textContent = data.title;
  cardDesc.textContent = data.desc;
  infoCard.style.borderLeftColor = data.accent;
  infoCard.classList.remove('hidden');

  pillBtns.forEach(btn => {
    const isActive = btn.dataset.benefit === key;
    btn.classList.toggle('active', isActive);
    btn.style.borderColor = isActive ? data.accent : '';
    btn.style.color = isActive ? data.accent : '';
  });
}

pillBtns.forEach(btn => {
  btn.addEventListener('click', () => showBenefit(btn.dataset.benefit));
});

rescanBtn.addEventListener('click', () => {
  hasUnlockedReading = false;
  infoCard.classList.add('hidden');
  benefitControls.classList.add('hidden');
  readingPill.classList.add('hidden');
  rescanBtn.classList.add('hidden');
  scanReticle.classList.remove('hidden');

  statusBadge.textContent = 'ESPERANDO ETIQUETA';
  statusBadge.style.borderColor = '#00e5ff';
  statusBadge.style.color = '#00e5ff';
});

/**
 * Construye el sistema visual híbrido:
 * - Anillo técnico calibrado exactamente al perímetro de la etiqueta
 * - Constelación de nodos sinápticos en capas 2.5D
 * - Red de filamentos dinámicos (estado 02: Memoria)
 * - Arco medidor de ciclo 500mg (estado 03: Dosis)
 */
function createSynapticSystem() {
  const root = new THREE.Group();

  // 1. Anillo exterior calibrado (radio 0.48 para enmarcar el círculo sin tapar el logo SLP2)
  const outerRingGeo = new THREE.RingGeometry(0.47, 0.482, 96);
  const outerRingMat = new THREE.MeshBasicMaterial({
    color: 0x00e5ff,
    side: THREE.DoubleSide,
    transparent: true,
    opacity: 0.75
  });
  const outerRing = new THREE.Mesh(outerRingGeo, outerRingMat);
  outerRing.position.z = 0.01;
  root.add(outerRing);

  // 2. Anillo medidor de dosis (se ilumina en el estado 'dose')
  const doseArcGeo = new THREE.RingGeometry(0.505, 0.525, 96, 1, Math.PI * 0.5, Math.PI * 1.5);
  const doseArcMat = new THREE.MeshBasicMaterial({
    color: 0xf5b041,
    side: THREE.DoubleSide,
    transparent: true,
    opacity: 0.0
  });
  const doseArc = new THREE.Mesh(doseArcGeo, doseArcMat);
  doseArc.position.z = 0.015;
  root.add(doseArc);

  // 3. Nodos sinápticos (32 nodos en volumen 2.5D sutil frente a la etiqueta)
  const nodeCount = 32;
  const focusPositions = [];
  const memoryPositions = [];
  const dosePositions = [];

  for (let i = 0; i < nodeCount; i++) {
    const t = i / (nodeCount - 1);

    // Estado 01 (ENFOQUE): Columna vertical ascendente alineada con el eje central del reloj de arena
    const spreadX = (Math.sin(i * 2.4) * 0.09) * (1 - Math.abs(t - 0.5) * 1.4);
    const focusY = (t - 0.5) * 0.68;
    const focusZ = 0.04 + (i % 4) * 0.025;
    focusPositions.push(new THREE.Vector3(spreadX, focusY, focusZ));

    // Estado 02 (MEMORIA): Constelación sináptica expandida en red
    const angle = i * 2.39996; // Ángulo áureo
    const radius = 0.14 + Math.sqrt(t) * 0.28;
    memoryPositions.push(new THREE.Vector3(
      Math.cos(angle) * radius,
      Math.sin(angle) * radius,
      0.04 + ((i * 7) % 5) * 0.025
    ));

    // Estado 03 (DOSIS 500MG): Órbita circular ordenada alrededor del perímetro
    const orbitAngle = (i / nodeCount) * Math.PI * 2;
    dosePositions.push(new THREE.Vector3(
      Math.cos(orbitAngle) * 0.43,
      Math.sin(orbitAngle) * 0.43,
      0.035
    ));
  }

  const currentPositions = focusPositions.map(v => v.clone());

  // Geometría de puntos para los nodos
  const pointsGeo = new THREE.BufferGeometry();
  const posArray = new Float32Array(nodeCount * 3);
  currentPositions.forEach((v, idx) => {
    posArray[idx * 3] = v.x;
    posArray[idx * 3 + 1] = v.y;
    posArray[idx * 3 + 2] = v.z;
  });
  pointsGeo.setAttribute('position', new THREE.BufferAttribute(posArray, 3));

  const pointsMat = new THREE.PointsMaterial({
    size: 0.024,
    color: 0x00e5ff,
    transparent: true,
    opacity: 0.92
  });
  const nodesMesh = new THREE.Points(pointsGeo, pointsMat);
  root.add(nodesMesh);

  // 4. Filamentos sinápticos (líneas conectando nodos cercanos)
  const maxSegments = nodeCount * 4;
  const linePositions = new Float32Array(maxSegments * 2 * 3);
  const linesGeo = new THREE.BufferGeometry();
  linesGeo.setAttribute('position', new THREE.BufferAttribute(linePositions, 3));

  const linesMat = new THREE.LineBasicMaterial({
    color: 0x00e5ff,
    transparent: true,
    opacity: 0.28
  });
  const synapticLines = new THREE.LineSegments(linesGeo, linesMat);
  root.add(synapticLines);

  function update(elapsedTime, stateKey) {
    const targetMap = {
      ngf: focusPositions,
      memory: memoryPositions,
      dose: dosePositions
    };
    const targets = targetMap[stateKey] || focusPositions;

    // Color objetivo según estado
    const targetColor = new THREE.Color(
      stateKey === 'dose' ? 0xf5b041 : stateKey === 'memory' ? 0x5eead4 : 0x00e5ff
    );
    outerRingMat.color.lerp(targetColor, 0.08);
    pointsMat.color.lerp(targetColor, 0.08);
    linesMat.color.lerp(targetColor, 0.08);

    // Opacidad del arco de dosis
    const targetDoseOpacity = stateKey === 'dose' ? 0.85 : 0.0;
    doseArcMat.opacity += (targetDoseOpacity - doseArcMat.opacity) * 0.08;
    doseArc.rotation.z = -elapsedTime * 0.25;

    // Transición suave de nodos + micro-respiración orgánica
    const posAttr = pointsGeo.attributes.position;
    for (let i = 0; i < nodeCount; i++) {
      const target = targets[i];
      const pulseOffset = Math.sin(elapsedTime * 2.0 + i * 0.6) * 0.012;

      currentPositions[i].x += (target.x + pulseOffset - currentPositions[i].x) * 0.07;
      currentPositions[i].y += (target.y + Math.cos(elapsedTime * 1.7 + i) * 0.012 - currentPositions[i].y) * 0.07;
      currentPositions[i].z += (target.z - currentPositions[i].z) * 0.07;

      posAttr.setXYZ(i, currentPositions[i].x, currentPositions[i].y, currentPositions[i].z);
    }
    posAttr.needsUpdate = true;

    // Actualizar conexiones sinápticas dinámicas
    const connectionThreshold = stateKey === 'memory' ? 0.26 : stateKey === 'ngf' ? 0.16 : 0.14;
    linesMat.opacity = stateKey === 'memory' ? 0.48 : 0.24;

    let ptr = 0;
    const lineArr = linesGeo.attributes.position.array;
    for (let i = 0; i < nodeCount; i++) {
      for (let j = i + 1; j < nodeCount; j++) {
        if (ptr >= maxSegments * 6) break;
        const dist = currentPositions[i].distanceTo(currentPositions[j]);
        if (dist < connectionThreshold) {
          lineArr[ptr++] = currentPositions[i].x;
          lineArr[ptr++] = currentPositions[i].y;
          lineArr[ptr++] = currentPositions[i].z;

          lineArr[ptr++] = currentPositions[j].x;
          lineArr[ptr++] = currentPositions[j].y;
          lineArr[ptr++] = currentPositions[j].z;
        }
      }
    }
    // Limpiar segmentos sobrantes
    while (ptr < lineArr.length) {
      lineArr[ptr++] = 0;
    }
    linesGeo.attributes.position.needsUpdate = true;
  }

  return { root, update };
}

async function initAR() {
  const targetMindUrl = new URL('./assets/target.mind', window.location.href).href + '?v=' + Date.now();

  const mindarThree = new MindARThree({
    container: document.querySelector('#ar-container'),
    imageTargetSrc: targetMindUrl,
    uiScanning: 'no',
    uiLoading: 'no',
    filterMinCF: 0.0001,
    filterBeta: 0.001
  });

  const { renderer, scene, camera } = mindarThree;

  const anchor = mindarThree.addAnchor(0);

  // Grupo suavizado desacoplado ligeramente del anchor para eliminar temblor de mano
  const smoothedGroup = new THREE.Group();
  smoothedGroup.visible = false;
  scene.add(smoothedGroup);

  const synapticSystem = createSynapticSystem();
  smoothedGroup.add(synapticSystem.root);

  anchor.onTargetFound = () => {
    isTargetCurrentlyVisible = true;
    smoothedGroup.visible = true;

    statusBadge.textContent = 'ETIQUETA ACTIVA';
    statusBadge.style.borderColor = '#00ff88';
    statusBadge.style.color = '#00ff88';

    scanReticle.classList.add('hidden');
    readingPill.classList.add('hidden');
    benefitControls.classList.remove('hidden');
    rescanBtn.classList.remove('hidden');

    if (!hasUnlockedReading) {
      hasUnlockedReading = true;
      showBenefit('ngf');
    } else {
      showBenefit(currentState);
    }
  };

  anchor.onTargetLost = () => {
    isTargetCurrentlyVisible = false;
    smoothedGroup.visible = false;

    if (hasUnlockedReading) {
      // MODO LECTURA PERSISTENTE: No oculta la tarjeta ni los controles al bajar el brazo
      statusBadge.textContent = 'MODO LECTURA';
      statusBadge.style.borderColor = '#f5b041';
      statusBadge.style.color = '#f5b041';
      readingPill.classList.remove('hidden');
    } else {
      statusBadge.textContent = 'ESPERANDO ETIQUETA';
      statusBadge.style.borderColor = '#00e5ff';
      statusBadge.style.color = '#00e5ff';
      scanReticle.classList.remove('hidden');
    }
  };

  await mindarThree.start();

  const clock = new THREE.Clock();
  const targetPos = new THREE.Vector3();
  const targetQuat = new THREE.Quaternion();
  const targetScale = new THREE.Vector3();

  renderer.setAnimationLoop(() => {
    const t = clock.getElapsedTime();

    if (isTargetCurrentlyVisible) {
      anchor.group.updateMatrixWorld();
      anchor.group.matrixWorld.decompose(targetPos, targetQuat, targetScale);

      // Interpolación suave (Lerp / Slerp) para estabilizar en frascos cilíndricos
      smoothedGroup.position.lerp(targetPos, 0.25);
      smoothedGroup.quaternion.slerp(targetQuat, 0.25);
      smoothedGroup.scale.lerp(targetScale, 0.25);
    }

    synapticSystem.update(t, currentState);
    renderer.render(scene, camera);
  });
}

initAR().catch((err) => {
  console.error(err);
  statusBadge.textContent = 'ERROR CÁMARA';
  statusBadge.style.borderColor = '#ff4444';
  statusBadge.style.color = '#ff4444';
});
'@

Write-Utf8NoBom -Path (Join-Path $rootDir "index.html") -Content $indexHtml
Write-Utf8NoBom -Path (Join-Path $rootDir "styles.css") -Content $stylesCss
Write-Utf8NoBom -Path (Join-Path $rootDir "app.js")     -Content $appJs

Write-Host "`n[OK] Archivos WebAR actualizados en la raíz: $rootDir" -ForegroundColor Cyan

# 6. Compilación de ./assets/target-01.(png|jpg|jpeg)
$targetImgPath = $null
foreach ($ext in @("png", "jpg", "jpeg")) {
    $candidate = Join-Path $assetsDir "target-01.$ext"
    if (Test-Path $candidate) {
        $targetImgPath = $candidate
        break
    }
}

$targetMindPath = Join-Path $assetsDir "target.mind"

if (-not $targetImgPath) {
    Write-Host "`n[AVISO] No se encontró target-01.png ni target-01.jpg en $assetsDir." -ForegroundColor Yellow
    Write-Host "Guarda la imagen optimizada como 'target-01.png' dentro de assets/ y vuelve a ejecutar."
    exit 0
}

Write-Host "`n[COMPILANDO] $(Split-Path $targetImgPath -Leaf) -> target.mind" -ForegroundColor Yellow

if (-not (Get-Command "node" -ErrorAction SilentlyContinue)) {
    Write-Host "[AVISO] Node.js no está instalado." -ForegroundColor Red
    exit 0
}

if (-not (Test-Path (Join-Path $rootDir "node_modules\playwright"))) {
    Write-Host "Instalando Playwright (Chromium headless)..." -ForegroundColor DarkGray
    Push-Location $rootDir
    npm install --no-save playwright | Out-Null
    npx playwright install chromium | Out-Null
    Pop-Location
}

$compileScript = @'
import { chromium } from 'playwright';
import fs from 'fs';
import path from 'path';

const imgPath = process.argv[2];
const outPath = process.argv[3];

const ext = path.extname(imgPath).toLowerCase().replace('.', '');
const mime = ext === 'jpg' || ext === 'jpeg' ? 'image/jpeg' : 'image/png';

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage();

const htmlContent = [
  '<!DOCTYPE html><html><head>',
  '<script type="importmap">{"imports":{"mindar-image":"https://cdn.jsdelivr.net/npm/mind-ar@1.2.5/dist/mindar-image.prod.js"}}</script>',
  '</head><body><script type="module">',
  "import { Compiler } from 'mindar-image';",
  'window.compileTarget = async (dataUrl) => {',
  '  const img = new Image();',
  '  img.src = dataUrl;',
  '  await img.decode();',
  '  const compiler = new Compiler();',
  '  await compiler.compileImageTargets([img], (progress) => {',
  "    console.log('PROGRESS:' + progress.toFixed(1));",
  '  });',
  '  const buffer = await compiler.exportData();',
  '  return Array.from(new Uint8Array(buffer));',
  '};',
  '</script></body></html>'
].join('\n');

await page.setContent(htmlContent, { waitUntil: 'networkidle' });

page.on('console', msg => {
  const text = msg.text();
  if (text.startsWith('PROGRESS:')) {
    process.stdout.write('\rProgreso de compilación: ' + text.replace('PROGRESS:', '') + '%');
  }
});

const base64Img = fs.readFileSync(imgPath).toString('base64');
const dataUrl = `data:${mime};base64,${base64Img}`;

const byteArray = await page.evaluate(async (url) => {
  return await window.compileTarget(url);
}, dataUrl);

console.log('');
fs.writeFileSync(outPath, Buffer.from(byteArray));
await browser.close();
'@

$compileMjsPath = Join-Path $rootDir "compile.mjs"
Write-Utf8NoBom -Path $compileMjsPath -Content $compileScript

try {
    node $compileMjsPath $targetImgPath $targetMindPath
    if ((Test-Path $targetMindPath) -and ((Get-Item $targetMindPath).Length -gt 1024)) {
        $sizeKb = [math]::Round((Get-Item $targetMindPath).Length / 1KB, 1)
        Write-Host "[LISTO] ./assets/target.mind generado con éxito ($sizeKb KB)." -ForegroundColor Green
    } else {
        throw "Error al generar target.mind"
    }
} finally {
    if (Test-Path $compileMjsPath) {
        Remove-Item $compileMjsPath -Force
    }
}