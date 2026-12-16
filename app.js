import * as THREE from 'three';
import { MindARThree } from 'mindar-image-three';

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

function createLionsManeMesh() {
  const group = new THREE.Group();

  const bodyMat = new THREE.MeshStandardMaterial({
    color: 0xfaf7f0,
    roughness: 0.55,
    metalness: 0.05
  });

  const coreGeo = new THREE.SphereGeometry(0.24, 24, 24);
  coreGeo.scale(1.15, 0.95, 0.85);
  const coreMesh = new THREE.Mesh(coreGeo, bodyMat);
  group.add(coreMesh);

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

  group.add(instancedSpines);
  return group;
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

  const ambientLight = new THREE.AmbientLight(0xffffff, 0.85);
  scene.add(ambientLight);

  const keyLight = new THREE.DirectionalLight(0xffffff, 1.5);
  keyLight.position.set(1.5, 2, 2.5);
  scene.add(keyLight);

  const rimLight = new THREE.DirectionalLight(0x00e5ff, 1.1);
  rimLight.position.set(-1.5, -1, 1.5);
  scene.add(rimLight);

  const anchor = mindarThree.addAnchor(0);
  const sceneGroup = new THREE.Group();
  anchor.group.add(sceneGroup);

  const lionsMane = createLionsManeMesh();
  lionsMane.position.set(0, 0.08, 0.28);
  sceneGroup.add(lionsMane);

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
  const particlesMat = new THREE.PointsMaterial({
    size: 0.022,
    color: 0x00e5ff
  });
  const spores = new THREE.Points(particlesGeo, particlesMat);
  sceneGroup.add(spores);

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

  await mindarThree.start();

  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    const t = clock.getElapsedTime();
    lionsMane.rotation.z = t * 0.35;
    lionsMane.position.z = 0.28 + Math.sin(t * 2.2) * 0.025;
    spores.rotation.z = -t * 0.2;
    renderer.render(scene, camera);
  });
}

initAR().catch((err) => {
  console.error(err);
  statusBadge.textContent = 'ERROR CÁMARA';
  statusBadge.style.borderColor = '#ff4444';
  statusBadge.style.color = '#ff4444';
});