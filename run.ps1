# ==============================================================================
# ZENERGY.WORLD // WebAR Root Generator & Single Target Compiler (run.ps1)
# Target Invertido (Blanco/Negro) + Escala Amplificada 1.45x + HUD Minimalista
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

# 3. Generar index.html (HUD Minimalista de alto impacto)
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
    <div class="brand-tag">ZENERGY.WORLD</div>
    <div class="hud-actions">
      <div id="status-badge" class="status-badge">ESPERANDO</div>
      <button id="rescan-btn" class="rescan-btn hidden" aria-label="Re-escanear" title="Volver a escanear">↻</button>
    </div>
  </header>

  <div id="scan-reticle" class="scan-reticle">
    <div class="circle-guide">
      <div class="target-crosshair">+</div>
    </div>
    <p class="guide-title">ENCUADRA LA ETIQUETA</p>
  </div>

  <section id="info-pill" class="info-pill hidden">
    <div class="pill-top">
      <span id="card-tag" class="card-tag">01 // ENFOQUE</span>
      <span id="reading-pill" class="reading-pill hidden">FIJO</span>
    </div>
    <p id="card-headline" class="card-headline">Claridad mental y síntesis de NGF</p>
  </section>

  <nav id="benefit-controls" class="benefit-controls hidden">
    <button class="pill-btn active" data-benefit="ngf">01 ENFOQUE</button>
    <button class="pill-btn" data-benefit="memory">02 MEMORIA</button>
    <button class="pill-btn" data-benefit="dose">03 500MG</button>
  </nav>

  <script type="module" src="./app.js"></script>
</body>
</html>
'@

# 4. Generar styles.css
$stylesCss = @'
:root {
  --bg-dark: rgba(5, 7, 11, 0.85);
  --border-color: rgba(255, 255, 255, 0.22);
  --accent: #00e5ff;
  --text-main: #ffffff;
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
  letter-spacing: 1.5px;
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
  pointer-events: none;
  transition: opacity 0.25s ease;
}

.scan-reticle.hidden {
  opacity: 0;
}

.circle-guide {
  width: 245px;
  height: 245px;
  border: 1.5px dashed rgba(0, 229, 255, 0.85);
  border-radius: 50%;
  margin-bottom: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  animation: pulse 2.2s infinite ease-in-out;
}

.target-crosshair {
  font-size: 24px;
  color: var(--accent);
}

.guide-title {
  background: var(--bg-dark);
  border: 1px solid var(--accent);
  color: var(--accent);
  padding: 6px 14px;
  font-size: 11px;
  font-weight: bold;
  letter-spacing: 2px;
}

@keyframes pulse {
  0%, 100% { transform: scale(0.96); opacity: 0.65; }
  50% { transform: scale(1.03); opacity: 1; }
}

/* Barra compacta de lectura rápida (sin párrafos largos) */
.info-pill {
  position: fixed;
  bottom: 74px;
  left: 16px;
  right: 16px;
  z-index: 10;
  background: var(--bg-dark);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid var(--border-color);
  border-left: 3px solid var(--accent);
  padding: 11px 14px;
  transition: transform 0.25s ease, opacity 0.25s ease;
}

.info-pill.hidden {
  opacity: 0;
  transform: translateY(16px);
  pointer-events: none;
}

.pill-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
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
  color: #f5b041;
  border: 1px solid rgba(245, 176, 65, 0.5);
  padding: 1px 5px;
}

.reading-pill.hidden {
  display: none;
}

.card-headline {
  font-size: 13px;
  font-weight: bold;
  color: var(--text-main);
  letter-spacing: 0.3px;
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
}

.pill-btn.active {
  border-color: var(--accent);
  color: var(--accent);
  background: rgba(0, 229, 255, 0.16);
  font-weight: bold;
}
'@

# 5. Generar app.js (Escala 1.45x + Anillos 3D con grosor + Movimiento continuo)
$appJs = @'
import * as THREE from 'three';
import { MindARThree } from 'mindar-image-three';

const BENEFITS_DATA = {
  ngf: {
    tag: '01 // ENFOQUE',
    headline: 'Claridad mental y síntesis de NGF',
    accent: 0x00e5ff,
    cssAccent: '#00e5ff'
  },
  memory: {
    tag: '02 // MEMORIA',
    headline: 'Plasticidad y conexión neuronal',
    accent: 0x00ffaa,
    cssAccent: '#00ffaa'
  },
  dose: {
    tag: '03 // 500 MG PUROS',
    headline: '1–2 cápsulas al día en ayunas',
    accent: 0xffb703,
    cssAccent: '#ffb703'
  }
};

const statusBadge = document.getElementById('status-badge');
const rescanBtn = document.getElementById('rescan-btn');
const scanReticle = document.getElementById('scan-reticle');
const infoPill = document.getElementById('info-pill');
const readingPill = document.getElementById('reading-pill');
const benefitControls = document.getElementById('benefit-controls');
const cardTag = document.getElementById('card-tag');
const cardHeadline = document.getElementById('card-headline');
const pillBtns = document.querySelectorAll('.pill-btn');

let currentState = 'ngf';
let hasUnlockedReading = false;
let isTargetVisible = false;

function showBenefit(key) {
  const data = BENEFITS_DATA[key];
  if (!data) return;

  currentState = key;
  cardTag.textContent = data.tag;
  cardTag.style.color = data.cssAccent;
  cardHeadline.textContent = data.headline;
  infoPill.style.borderLeftColor = data.cssAccent;
  infoPill.classList.remove('hidden');

  pillBtns.forEach(btn => {
    const active = btn.dataset.benefit === key;
    btn.classList.toggle('active', active);
    btn.style.borderColor = active ? data.cssAccent : '';
    btn.style.color = active ? data.cssAccent : '';
  });
}

pillBtns.forEach(btn => {
  btn.addEventListener('click', () => showBenefit(btn.dataset.benefit));
});

rescanBtn.addEventListener('click', () => {
  hasUnlockedReading = false;
  infoPill.classList.add('hidden');
  benefitControls.classList.add('hidden');
  readingPill.classList.add('hidden');
  rescanBtn.classList.add('hidden');
  scanReticle.classList.remove('hidden');

  statusBadge.textContent = 'ESPERANDO';
  statusBadge.style.borderColor = '#00e5ff';
  statusBadge.style.color = '#00e5ff';
});

function createBoldSynapticSystem() {
  const root = new THREE.Group();
  // Escala amplificada (1.45x) para que sobresalga con presencia sobre la etiqueta
  root.scale.set(1.45, 1.45, 1.45);

  const sharedMat = new THREE.MeshBasicMaterial({
    color: 0x00e5ff,
    transparent: true,
    opacity: 0.92,
    side: THREE.DoubleSide
  });

  // 1. Halo exterior con grosor real (Torus) que rota continuamente
  const outerTorus = new THREE.Mesh(
    new THREE.TorusGeometry(0.48, 0.012, 12, 96),
    sharedMat
  );
  outerTorus.position.z = 0.03;
  root.add(outerTorus);

  // 2. Segundo anillo segmentado con movimiento contra-rotatorio
  const innerArcGroup = new THREE.Group();
  innerArcGroup.position.z = 0.06;
  for (let i = 0; i < 3; i++) {
    const arc = new THREE.Mesh(
      new THREE.RingGeometry(0.36, 0.382, 48, 1, (i * Math.PI * 2) / 3, Math.PI * 0.42),
      sharedMat
    );
    innerArcGroup.add(arc);
  }
  root.add(innerArcGroup);

  // 3. Onda expansiva pulsante (Radar)
  const pulseRingMat = new THREE.MeshBasicMaterial({
    color: 0x00e5ff,
    transparent: true,
    opacity: 0.6,
    side: THREE.DoubleSide
  });
  const pulseRing = new THREE.Mesh(
    new THREE.RingGeometry(0.24, 0.258, 64),
    pulseRingMat
  );
  pulseRing.position.z = 0.04;
  root.add(pulseRing);

  // 4. Nodos esféricos 3D con volumen real (visibles en cualquier pantalla)
  const nodeCount = 24;
  const nodeGeo = new THREE.SphereGeometry(0.022, 12, 12);
  const nodeMeshes = [];
  const focusPos = [];
  const memoryPos = [];
  const dosePos = [];

  for (let i = 0; i < nodeCount; i++) {
    const t = i / (nodeCount - 1);
    const mesh = new THREE.Mesh(nodeGeo, sharedMat);
    root.add(mesh);
    nodeMeshes.push(mesh);

    // 01 ENFOQUE: Columna energética ascendente
    const spreadX = Math.sin(i * 1.9) * 0.08 * (1 - Math.abs(t - 0.5));
    focusPos.push(new THREE.Vector3(spreadX, (t - 0.5) * 0.64, 0.08 + (i % 3) * 0.04));

    // 02 MEMORIA: Red orbital expandida
    const angle = i * 2.39996;
    const radius = 0.14 + Math.sqrt(t) * 0.27;
    memoryPos.push(new THREE.Vector3(Math.cos(angle) * radius, Math.sin(angle) * radius, 0.09 + (i % 4) * 0.03));

    // 03 DOSIS 500MG: Corona perimetral sincronizada
    const orbitAngle = (i / nodeCount) * Math.PI * 2;
    dosePos.push(new THREE.Vector3(Math.cos(orbitAngle) * 0.43, Math.sin(orbitAngle) * 0.43, 0.08));
  }

  // 5. Conectores gruesos (Cilindros 3D dinámicos entre nodos cercanos)
  const maxLinks = 36;
  const linkGeo = new THREE.CylinderGeometry(0.0045, 0.0045, 1, 6);
  linkGeo.translate(0, 0.5, 0);
  linkGeo.rotateX(Math.PI / 2);

  const linkMat = new THREE.MeshBasicMaterial({
    color: 0x00e5ff,
    transparent: true,
    opacity: 0.45
  });
  const linkMeshes = [];
  for (let i = 0; i < maxLinks; i++) {
    const link = new THREE.Mesh(linkGeo, linkMat);
    link.visible = false;
    root.add(link);
    linkMeshes.push(link);
  }

  function update(elapsedTime, stateKey) {
    const targetData = BENEFITS_DATA[stateKey] || BENEFITS_DATA.ngf;
    const targetColor = new THREE.Color(targetData.accent);

    sharedMat.color.lerp(targetColor, 0.1);
    pulseRingMat.color.lerp(targetColor, 0.1);
    linkMat.color.lerp(targetColor, 0.1);

    // Movimiento continuo y dinámico
    const speed = stateKey === 'ngf' ? 1.1 : stateKey === 'memory' ? 0.65 : 0.4;
    outerTorus.rotation.z = elapsedTime * 0.35 * speed;
    innerArcGroup.rotation.z = -elapsedTime * 0.75 * speed;

    // Pulso expansivo cíclico
    const cycle = (elapsedTime * 0.65) % 1;
    const pulseScale = 0.6 + cycle * 1.45;
    pulseRing.scale.set(pulseScale, pulseScale, 1);
    pulseRingMat.opacity = (1 - cycle) * 0.7;

    const targetMap = { ngf: focusPos, memory: memoryPos, dose: dosePos };
    const targets = targetMap[stateKey] || focusPos;

    for (let i = 0; i < nodeCount; i++) {
      const target = targets[i];
      const waveX = Math.cos(elapsedTime * 2.4 + i * 0.7) * 0.018;
      const waveY = Math.sin(elapsedTime * 2.1 + i * 0.5) * 0.018;
      const waveZ = Math.sin(elapsedTime * 3.0 + i) * 0.02;

      nodeMeshes[i].position.x += (target.x + waveX - nodeMeshes[i].position.x) * 0.09;
      nodeMeshes[i].position.y += (target.y + waveY - nodeMeshes[i].position.y) * 0.09;
      nodeMeshes[i].position.z += (target.z + waveZ - nodeMeshes[i].position.z) * 0.09;

      const s = 0.85 + Math.sin(elapsedTime * 4 + i) * 0.25;
      nodeMeshes[i].scale.set(s, s, s);
    }

    // Actualizar cilindros conectores visibles
    const threshold = stateKey === 'memory' ? 0.28 : 0.19;
    let linkIdx = 0;
    for (let i = 0; i < nodeCount; i++) {
      for (let j = i + 1; j < nodeCount; j++) {
        if (linkIdx >= maxLinks) break;
        const pA = nodeMeshes[i].position;
        const pB = nodeMeshes[j].position;
        const dist = pA.distanceTo(pB);

        if (dist < threshold) {
          const link = linkMeshes[linkIdx++];
          link.visible = true;
          link.position.copy(pA);
          link.lookAt(pB);
          link.scale.set(1, 1, dist);
        }
      }
    }
    for (let k = linkIdx; k < maxLinks; k++) {
      linkMeshes[k].visible = false;
    }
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
  const smoothedGroup = new THREE.Group();
  smoothedGroup.visible = false;
  scene.add(smoothedGroup);

  const synapticSystem = createBoldSynapticSystem();
  smoothedGroup.add(synapticSystem.root);

  anchor.onTargetFound = () => {
    isTargetVisible = true;
    smoothedGroup.visible = true;

    statusBadge.textContent = 'ACTIVO';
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
    isTargetVisible = false;
    smoothedGroup.visible = false;

    if (hasUnlockedReading) {
      statusBadge.textContent = 'LECTURA';
      statusBadge.style.borderColor = '#ffb703';
      statusBadge.style.color = '#ffb703';
      readingPill.classList.remove('hidden');
    } else {
      statusBadge.textContent = 'ESPERANDO';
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

    if (isTargetVisible) {
      anchor.group.updateMatrixWorld();
      anchor.group.matrixWorld.decompose(targetPos, targetQuat, targetScale);

      smoothedGroup.position.lerp(targetPos, 0.28);
      smoothedGroup.quaternion.slerp(targetQuat, 0.28);
      smoothedGroup.scale.lerp(targetScale, 0.28);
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
    Write-Host "Guarda la imagen invertida como 'target-01.png' dentro de assets/ y vuelve a ejecutar."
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