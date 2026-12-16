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