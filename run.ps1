# ==============================================================================
# ZENERGY.WORLD // WebAR Root Generator & Multi-Target Compiler (run.ps1)
# Genera index.html, styles.css, app.js en la raíz y compila ./assets/target.mind
# ==============================================================================

$ErrorActionPreference = "Stop"

$rootDir   = $PSScriptRoot
$assetsDir = Join-Path $rootDir "assets"

New-Item -ItemType Directory -Path $assetsDir -Force | Out-Null

function Write-Utf8NoBom {
    param(
        [string]$Path,
        [string]$Content
    )
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

# 1. .gitignore limpio para GitHub Pages
$gitignoreContent = @'
node_modules/
package.json
package-lock.json
compile.mjs
bashes/
.DS_Store
'@
Write-Utf8NoBom -Path (Join-Path $rootDir ".gitignore") -Content $gitignoreContent

# 2. Buscar imágenes target-* ordenadas por nombre
$targetImages = Get-ChildItem -Path $assetsDir -File |
    Where-Object { $_.Name -match '^target-.*\.(png|jpe?g)$' } |
    Sort-Object Name

$targetCount = [Math]::Max(1, $targetImages.Count)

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
    <div id="status-badge" class="status-badge">INICIANDO CÁMARA</div>
  </header>

  <div id="scan-reticle" class="scan-reticle">
    <div class="circle-guide">
      <div class="target-crosshair">+</div>
    </div>
    <p class="guide-title">ESCANEA LA ETIQUETA</p>
    <p class="guide-sub">Encuadra el círculo completo<br><strong>LION'S MANE 500MGRS</strong></p>
  </div>

  <section id="info-card" class="info-card hidden">
    <div class="card-header">
      <span id="card-tag" class="card-tag">01 // NEUROGÉNESIS</span>
      <button id="close-card" aria-label="Cerrar">✕</button>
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
  --bg-dark: rgba(5, 7, 10, 0.9);
  --border-color: rgba(255, 255, 255, 0.22);
  --accent: #00e5ff;
  --text-main: #ffffff;
  --text-muted: #a6adbb;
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
  pointer-events: none;
}

.brand-tag {
  background: var(--bg-dark);
  border: 1px solid var(--border-color);
  padding: 6px 10px;
  font-size: 10px;
  letter-spacing: 1.2px;
  font-weight: bold;
}

.status-badge {
  background: var(--bg-dark);
  border: 1px solid var(--accent);
  color: var(--accent);
  padding: 6px 10px;
  font-size: 10px;
  letter-spacing: 1px;
  text-transform: uppercase;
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
  border: 1.5px dashed rgba(0, 229, 255, 0.75);
  border-radius: 50%;
  margin-bottom: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  animation: pulse 2.4s infinite ease-in-out;
}

.target-crosshair {
  font-size: 28px;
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
  backdrop-filter: blur(8px);
  border: 1px solid var(--border-color);
  border-left: 3px solid var(--accent);
  padding: 16px;
  transition: transform 0.25s ease, opacity 0.25s ease;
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
}

.card-tag {
  font-size: 10px;
  color: var(--accent);
  letter-spacing: 1.5px;
  font-weight: bold;
}

#close-card {
  background: none;
  border: none;
  color: var(--text-muted);
  font-size: 16px;
  cursor: pointer;
}

.info-card h2 {
  font-size: 15px;
  margin-bottom: 6px;
}

.info-card p {
  font-size: 12px;
  line-height: 1.45;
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
  border: 1px solid var(--border-color);
  color: var(--text-main);
  padding: 10px 6px;
  font-size: 10px;
  letter-spacing: 1px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.pill-btn.active {
  border-color: var(--accent);
  color: var(--accent);
  background: rgba(0, 229, 255, 0.14);
}
'@

# 5. Generar app.js con soporte multi-target y filtro anti-vibración
$appJs = @"
import * as THREE from 'three';
import { MindARThree } from 'mindar-image-three';

const TARGET_COUNT = $targetCount;

const BENEFITS_DATA = {
  ngf: {
    tag: '01 // NEUROGÉNESIS',
    title: 'Síntesis de NGF y Enfoque',
    desc: 'Hericenonas y erinacinas bioactivas que estimulan el Factor de Crecimiento Nervioso para claridad cognitiva profunda.'
  },
  memory: {
    tag: '02 // PLASTICIDAD SINÁPTICA',
    title: 'Memoria y Conexión Neuronal',
    desc: 'Favorece la mielinización y protege el sistema nervioso frente al estrés oxidativo diario.'
  },
  dose: {
    tag: '03 // FORMULACIÓN PURA',
    title: '500 mg Cuerpo Fructífero',
    desc: 'Extracto estandarizado sin rellenos. Dosis recomendada: 1 a 2 cápsulas al día en ayunas o antes de trabajo cognitivo.'
  }
};

const statusBadge = document.getElementById('status-badge');
const scanReticle = document.getElementById('scan-reticle');
const infoCard = document.getElementById('info-card');
const benefitControls = document.getElementById('benefit-controls');
const cardTag = document.getElementById('card-tag');
const cardTitle = document.getElementById('card-title');
const cardDesc = document.getElementById('card-desc');
const closeCardBtn = document.getElementById('close-card');
const pillBtns = document.querySelectorAll('.pill-btn');

function showBenefit(key) {
  const data = BENEFITS_DATA[key];
  if (!data) return;

  cardTag.textContent = data.tag;
  cardTitle.textContent = data.title;
  cardDesc.textContent = data.desc;
  infoCard.classList.remove('hidden');

  pillBtns.forEach(btn => {
    btn.classList.toggle('active', btn.dataset.benefit === key);
  });
}

closeCardBtn.addEventListener('click', () => infoCard.classList.add('hidden'));
pillBtns.forEach(btn => {
  btn.addEventListener('click', () => showBenefit(btn.dataset.benefit));
});

function createLionsManeScene() {
  const sceneGroup = new THREE.Group();

  const bodyMat = new THREE.MeshStandardMaterial({
    color: 0xfaf7f0,
    roughness: 0.55,
    metalness: 0.05
  });

  const mushroom = new THREE.Group();
  const coreGeo = new THREE.SphereGeometry(0.24, 24, 24);
  coreGeo.scale(1.15, 0.95, 0.85);
  mushroom.add(new THREE.Mesh(coreGeo, bodyMat));

  const spineGeo = new THREE.ConeGeometry(0.016, 0.16, 6);
  spineGeo.translate(0, -0.08, 0);

  const spineCount = 160;
  const dummy = new THREE.Object3D();
  const instancedSpines = new THREE.InstancedMesh(spineGeo, bodyMat, spineCount);

  for (let i = 0; i < spineCount; i++) {
    const phi = Math.acos(1 - (2 * (i + 0.5)) / spineCount);
    const theta = Math.PI * (1 + Math.sqrt(5)) * i;

    const r = 0.21;
    const x = r * Math.sin(phi) * Math.cos(theta) * 1.15;
    const y = r * Math.sin(phi) * Math.sin(theta) * 0.95;
    const z = r * Math.cos(phi) * 0.85;

    dummy.position.set(x, y, z);
    dummy.lookAt(x * 1.5, y - 0.6, z * 1.5);
    dummy.rotateX(Math.PI / 2);

    const scale = 0.75 + Math.random() * 0.55;
    dummy.scale.set(scale, scale, scale);
    dummy.updateMatrix();
    instancedSpines.setMatrixAt(i, dummy.matrix);
  }

  mushroom.add(instancedSpines);
  mushroom.position.set(0, 0.08, 0.28);
  sceneGroup.add(mushroom);

  const ringGeo = new THREE.RingGeometry(0.46, 0.485, 64);
  const ringMat = new THREE.MeshBasicMaterial({
    color: 0x00e5ff,
    side: THREE.DoubleSide
  });
  const baseRing = new THREE.Mesh(ringGeo, ringMat);
  baseRing.position.set(0, 0, 0.01);
  sceneGroup.add(baseRing);

  const particlesCount = 50;
  const posArray = new Float32Array(particlesCount * 3);
  for (let i = 0; i < particlesCount * 3; i += 3) {
    const angle = Math.random() * Math.PI * 2;
    const radius = 0.35 + Math.random() * 0.28;
    posArray[i] = Math.cos(angle) * radius;
    posArray[i + 1] = Math.sin(angle) * radius;
    posArray[i + 2] = 0.08 + Math.random() * 0.48;
  }
  const particlesGeo = new THREE.BufferGeometry();
  particlesGeo.setAttribute('position', new THREE.BufferAttribute(posArray, 3));
  const spores = new THREE.Points(
    particlesGeo,
    new THREE.PointsMaterial({ size: 0.022, color: 0x00e5ff })
  );
  sceneGroup.add(spores);

  return { sceneGroup, mushroom, spores };
}

async function initAR() {
  const mindarThree = new MindARThree({
    container: document.querySelector('#ar-container'),
    imageTargetSrc: './assets/target.mind?v=' + Date.now(),
    uiScanning: 'no',
    uiLoading: 'no',
    filterMinCF: 0.0001,
    filterBeta: 0.001
  });

  const { renderer, scene, camera } = mindarThree;

  scene.add(new THREE.AmbientLight(0xffffff, 0.85));

  const keyLight = new THREE.DirectionalLight(0xffffff, 1.5);
  keyLight.position.set(1.5, 2, 2.5);
  scene.add(keyLight);

  const rimLight = new THREE.DirectionalLight(0x00e5ff, 1.1);
  rimLight.position.set(-1.5, -1, 1.5);
  scene.add(rimLight);

  const animatedScenes = [];

  for (let i = 0; i < TARGET_COUNT; i++) {
    const anchor = mindarThree.addAnchor(i);
    const sceneObj = createLionsManeScene();
    anchor.group.add(sceneObj.sceneGroup);
    animatedScenes.push(sceneObj);

    anchor.onTargetFound = () => {
      statusBadge.textContent = 'ETIQUETA ACTIVA';
      statusBadge.style.borderColor = '#00ff88';
      statusBadge.style.color = '#00ff88';
      scanReticle.classList.add('hidden');
      benefitControls.classList.remove('hidden');
      showBenefit('ngf');
    };

    anchor.onTargetLost = () => {
      statusBadge.textContent = 'ESPERANDO ETIQUETA';
      statusBadge.style.borderColor = '#00e5ff';
      statusBadge.style.color = '#00e5ff';
      scanReticle.classList.remove('hidden');
      infoCard.classList.add('hidden');
      benefitControls.classList.add('hidden');
    };
  }

  await mindarThree.start();
  statusBadge.textContent = 'ESPERANDO ETIQUETA';

  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    const t = clock.getElapsedTime();
    for (const item of animatedScenes) {
      item.mushroom.rotation.z = t * 0.35;
      item.mushroom.position.z = 0.28 + Math.sin(t * 2.2) * 0.025;
      item.spores.rotation.z = -t * 0.2;
    }
    renderer.render(scene, camera);
  });
}

initAR().catch((err) => {
  console.error(err);
  statusBadge.textContent = 'ERROR CÁMARA';
  statusBadge.style.borderColor = '#ff4444';
  statusBadge.style.color = '#ff4444';
});
"@

Write-Utf8NoBom -Path (Join-Path $rootDir "index.html") -Content $indexHtml
Write-Utf8NoBom -Path (Join-Path $rootDir "styles.css") -Content $stylesCss
Write-Utf8NoBom -Path (Join-Path $rootDir "app.js")     -Content $appJs

Write-Host "`n[OK] Archivos WebAR generados ($targetCount target(s) configurados)" -ForegroundColor Cyan

# 6. Compilación multi-target de ./assets/target.mind
$targetMindPath = Join-Path $assetsDir "target.mind"

if ($targetImages.Count -eq 0) {
    Write-Host "`n[PENDIENTE] No se encontraron imágenes target-* en ./assets/" -ForegroundColor Yellow
    exit 0
}

$newestImgTime = ($targetImages | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime
if ((Test-Path $targetMindPath) -and ((Get-Item $targetMindPath).LastWriteTime -ge $newestImgTime)) {
    $sizeKb = [math]::Round((Get-Item $targetMindPath).Length / 1KB, 1)
    Write-Host "`n[OK] ./assets/target.mind ya está actualizado ($sizeKb KB).`n" -ForegroundColor Green
    exit 0
}

Write-Host "`n[COMPILANDO] $($targetImages.Count) imagen(es): $($targetImages.Name -join ', ')" -ForegroundColor Yellow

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

const outPath = process.argv[2];
const imgArgs = process.argv.slice(3);

const browser = await chromium.launch({ headless: true });
const page = await browser.newPage();

const htmlContent = [
  '<!DOCTYPE html><html><head>',
  '<script type="importmap">{"imports":{"mindar-image":"https://cdn.jsdelivr.net/npm/mind-ar@1.2.5/dist/mindar-image.prod.js"}}</script>',
  '</head><body><script type="module">',
  "import { Compiler } from 'mindar-image';",
  'window.compileTargets = async (dataUrls) => {',
  '  const imgs = await Promise.all(dataUrls.map(async (url) => {',
  '    const img = new Image();',
  '    img.src = url;',
  '    await img.decode();',
  '    const maxDim = 800;',
  '    const scale = Math.min(1, maxDim / Math.max(img.width, img.height));',
  '    const canvas = document.createElement("canvas");',
  '    canvas.width = Math.round(img.width * scale);',
  '    canvas.height = Math.round(img.height * scale);',
  '    const ctx = canvas.getContext("2d");',
  '    ctx.drawImage(img, 0, 0, canvas.width, canvas.height);',
  '    const resized = new Image();',
  '    resized.src = canvas.toDataURL("image/png");',
  '    await resized.decode();',
  '    return resized;',
  '  }));',
  '  const compiler = new Compiler();',
  '  await compiler.compileImageTargets(imgs, (progress) => {',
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

const dataUrls = imgArgs.map(entry => {
  const [filePath, mime] = entry.split('|');
  const b64 = fs.readFileSync(filePath).toString('base64');
  return `data:${mime};base64,${b64}`;
});

const byteArray = await page.evaluate(async (urls) => {
  return await window.compileTargets(urls);
}, dataUrls);

console.log('');
fs.writeFileSync(outPath, Buffer.from(byteArray));
await browser.close();
'@

$compileMjsPath = Join-Path $rootDir "compile.mjs"
Write-Utf8NoBom -Path $compileMjsPath -Content $compileScript

$argList = @($compileMjsPath, $targetMindPath)
foreach ($img in $targetImages) {
    $mime = if ($img.Extension -match '^\.jpe?g$') { "image/jpeg" } else { "image/png" }
    $argList += "$($img.FullName)|$mime"
}

try {
    & node @argList
    if ((Test-Path $targetMindPath) -and ((Get-Item $targetMindPath).Length -gt 1024)) {
        $sizeKb = [math]::Round((Get-Item $targetMindPath).Length / 1KB, 1)
        Write-Host "[LISTO] ./assets/target.mind generado exitosamente ($sizeKb KB)." -ForegroundColor Green
    } else {
        throw "No se generó ./assets/target.mind o está vacío"
    }
} finally {
    if (Test-Path $compileMjsPath) {
        Remove-Item $compileMjsPath -Force
    }
}