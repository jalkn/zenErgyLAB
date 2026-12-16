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