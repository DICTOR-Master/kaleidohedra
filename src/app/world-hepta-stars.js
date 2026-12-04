// The Stars (DICTO 2026-12-04: "we need a page in app for stars too now"), in Polyhedraverse's DICTO Heptahedra family. The corners cut
// by the DICTO Heptahedra cut gather into one solid star at each vertex (hepta-stars-geometry.js): the c and h stars of the close-packed
// layers (side by side or alone), the cube star and the permutahedron star. Controls: Pull apart (each corner out along its own
// centre's direction), Lift the upper half (c and h: the h star is the c star with its upper half turned 60°), See-through (the
// corners as coloured glass), Down the axis (the star's 3-, 4- or 2-fold axis) and Sonar colours (each point of the surface painted by
// its distance from the star's centre, viridis, from the deepest dent to the farthest tip). Drawn to the render standard
// (docs/RENDER-STANDARD.md): solid faces with polygon offset, crisp screen-space edges. Reached from the DICTO Heptahedra family
// (dimension-wizard.js) and by ?open=heptastars[:<ch|c|h|cube|perm>].
import * as THREE from 'three';
import { LineSegments2 } from 'three/addons/lines/LineSegments2.js';
import { LineSegmentsGeometry } from 'three/addons/lines/LineSegmentsGeometry.js';
import { LineMaterial } from 'three/addons/lines/LineMaterial.js';
import { t } from './i18n.js';
import { getSettings, onSettingsChange } from './settings.js';
import { addPanelMinimiser } from './panel-minimiser.js';
import { storageKey } from './site.js';
import { STARS, STAR_VIEWS, STAR_VIEW_KEYS, STAR_COLOURS, cornerCentre, isUpper, toScene, starRadius } from './hepta-stars-geometry.js';

const EDGE = 0x0b1220, GLASS_EDGE = 0xe8eefc, GLASS = 0.32;
const SIZE = 3;   // scene units per edge
const lang = () => getSettings().language;
const FACES = [[1, 2, 3], [0, 2, 1], [0, 1, 3], [0, 3, 2]];
const EDGES = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]];
const VIEW_DIR = [0.15, 0.55, 1];
// Sonar colours: viridis (a polynomial fit, sRGB), turned to linear light for the lit material; t = (|home| − e0) / (e1 − e0), where
// home is the point's place in its star before any pull apart or lift, so the colours stay with the surface as it moves.
const SONAR_GLSL = `
uniform float sonarE0; uniform float sonarE1; varying vec3 vSonarHome;
vec3 sonarViridis(float t) {
  const vec3 c0 = vec3(0.2777, 0.0054, 0.3341); const vec3 c1 = vec3(0.1051, 1.4046, 1.3846); const vec3 c2 = vec3(-0.3309, 0.2148, 0.0951);
  const vec3 c3 = vec3(-4.6342, -5.7991, -19.3324); const vec3 c4 = vec3(6.2283, 14.1799, 56.6906); const vec3 c5 = vec3(4.7764, -13.7451, -65.3530);
  const vec3 c6 = vec3(-5.4355, 4.6459, 26.3124);
  return clamp(c0 + t * (c1 + t * (c2 + t * (c3 + t * (c4 + t * (c5 + t * c6))))), 0.0, 1.0);
}
vec3 sonarLinear(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }`;
function sonarMaterial() {
  const m = new THREE.MeshStandardMaterial({ flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 });
  m.userData.sonar = { sonarE0: { value: 0 }, sonarE1: { value: 1 } };
  m.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, m.userData.sonar);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nattribute vec3 sonarHome;\nvarying vec3 vSonarHome;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvSonarHome = sonarHome;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', `#include <common>\n${SONAR_GLSL}`)
      .replace('vec4 diffuseColor = vec4( diffuse, opacity );', 'vec4 diffuseColor = vec4( sonarLinear( sonarViridis( clamp( ( length( vSonarHome ) - sonarE0 ) / ( sonarE1 - sonarE0 ), 0.0, 1.0 ) ) ), opacity );');
  };
  m.customProgramCacheKey = () => 'hepta-stars-sonar';
  return m;
}

export function createHeptaStarsWorld({ scene, fitView = () => {} }) {
  const STORAGE_KEY = storageKey('hepta-stars-world');
  const group = new THREE.Group();
  group.visible = false;
  scene.add(group);
  const view = { kind: 'ch', apart: 0, lift: 0, see: false, axis: false, sonar: false };
  try {
    const d = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null');
    if (STAR_VIEW_KEYS.includes(d?.kind)) view.kind = d.kind;
    if (Number.isFinite(d?.apart)) view.apart = Math.max(0, Math.min(1, d.apart));
    if (Number.isFinite(d?.lift)) view.lift = Math.max(0, Math.min(1, d.lift));
    for (const k of ['see', 'axis', 'sonar']) view[k] = d?.[k] === true;
  } catch { /* corrupt or blocked storage: defaults */ }
  const save = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(view)); } catch { /* best-effort */ } };
  let active = false, skeleton = false, opacity = 1, radius = 1, centre = [0, 0, 0], drawn = {};

  const solidMats = Object.fromEntries(Object.entries(STAR_COLOURS).map(([k, c]) => [k, new THREE.MeshStandardMaterial({ color: c, flatShading: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1, roughness: 0.6, metalness: 0.05 })]));
  const sonarMat = sonarMaterial();
  const lineMats = [];
  function clear() {
    for (const c of [...group.children]) { group.remove(c); c.geometry.dispose(); }
    lineMats.splice(0).forEach((m) => m.dispose());
  }
  function setLook(m) {
    const o = view.see ? Math.min(GLASS, opacity) : opacity, see = o < 1;
    m.transparent = see; m.opacity = o; m.depthWrite = !see;
    m.userData.hollow = see;   // glass stays hollow in an X-ray cut (xray-caps.js)
    m.needsUpdate = true;
  }
  const stars = () => STAR_VIEWS[view.kind];
  const lifts = () => stars().some((k) => STARS[k].halves);
  // where each star sits: one star at the middle; the c and h stars side by side, 2.5 radii apart and further as they are pulled apart
  const placeOf = (i, n, R) => (n === 1 ? [0, 0, 0] : [(i - (n - 1) / 2) * (2.5 + view.apart) * R, 0, 0]);

  function draw() {
    clear();
    drawn = {};
    if (!active) return;
    const keys = stars(), R = Math.max(...keys.map(starRadius)) * SIZE;
    const tris = {}, homes = [], sonarPos = [], segs = [];
    const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity], all = [];
    keys.forEach((key, i) => {
      const base = placeOf(i, keys.length, R), r = starRadius(key) * SIZE;
      for (const c of STARS[key].corners) {
        const cen = toScene(cornerCentre(c)), l = Math.hypot(...cen) || 1;
        const off = cen.map((x) => (x / l) * view.apart * 0.5 * r);
        if (STARS[key].halves && isUpper(c)) off[1] += view.lift * 0.9 * r;
        const V = c.v.map((p) => toScene(p).map((x, k) => x * SIZE + off[k] + base[k]));
        for (const f of FACES) for (const k of f) {
          (tris[c.kind] ??= []).push(...V[k]);
          sonarPos.push(...V[k]); homes.push(...toScene(c.v[k]));
        }
        for (const [a, b] of EDGES) segs.push(...V[a], ...V[b]);
        for (const p of V) { all.push(p); p.forEach((x, k) => { lo[k] = Math.min(lo[k], x); hi[k] = Math.max(hi[k], x); }); }
        drawn[c.kind] = (drawn[c.kind] ?? 0) + 1;
      }
    });
    // framed on what is drawn (a lifted half moves the middle up)
    centre = lo.map((x, k) => (x + hi[k]) / 2);
    radius = Math.max(...all.map((p) => Math.hypot(...p.map((x, k) => x - centre[k]))));
    if (!skeleton) {
      const mesh = (pos) => {
        const g = new THREE.BufferGeometry();
        g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
        g.computeVertexNormals();
        return g;
      };
      if (view.sonar) {
        const g = mesh(sonarPos);
        g.setAttribute('sonarHome', new THREE.Float32BufferAttribute(homes, 3));
        const s = STARS[keys[0]];
        sonarMat.userData.sonar.sonarE0.value = s.e0; sonarMat.userData.sonar.sonarE1.value = s.e1;
        setLook(sonarMat);
        group.add(new THREE.Mesh(g, sonarMat));
      } else {
        for (const [kind, pos] of Object.entries(tris)) { setLook(solidMats[kind]); group.add(new THREE.Mesh(mesh(pos), solidMats[kind])); }
      }
    }
    const glass = view.see && !skeleton;
    const lg = new LineSegmentsGeometry();
    lg.setPositions(segs);
    const lm = new LineMaterial({ color: skeleton ? 0xffffff : glass ? GLASS_EDGE : EDGE, linewidth: glass ? 1.5 : 2, transparent: glass, opacity: glass ? 0.4 : 1, depthWrite: !glass });
    lineMats.push(lm);
    const line = new LineSegments2(lg, lm);
    line.frustumCulled = false;
    group.add(line);
    renderPanel();
  }
  // Down the axis: the star's own axis (data z → scene y; the permutahedron's 2-fold axis data y → scene −z), tipped a hair so the
  // camera's up stays defined.
  const axisDir = () => { const a = toScene(STARS[stars()[0]].axis); return [a[0] + 0.001, a[1] + 0.001, a[2] + 0.02]; };
  // a margin of 1.2 keeps the star clear of the side buttons on a phone
  const fit = (dir = null) => fitView(centre, radius * 1.2, dir, true);
  const fitStart = () => fit(view.axis ? axisDir() : VIEW_DIR);

  // ---- panel ----
  const panel = document.createElement('div');
  panel.id = 'worldheptaStars-panel';
  panel.className = 'qc-panel';
  panel.innerHTML = `
    <div class="w4d-row w4d-options hs-kinds">${STAR_VIEW_KEYS.map((k) => `<button type="button" data-hs-kind="${k}"></button>`).join('')}</div>
    <div class="w4d-row ch-param-caption hs-caption" aria-live="polite"></div>
    <div class="w4d-row"><label class="hull-pick"><span class="hs-apart-label"></span> <input type="range" class="st-slider" data-hs-apart min="0" max="1000" step="1"></label></div>
    <div class="w4d-row hs-lift-row"><label class="hull-pick"><span class="hs-lift-label"></span> <input type="range" class="st-slider" data-hs-lift min="0" max="1000" step="1"></label></div>
    <div class="w4d-row w4d-options"><button type="button" data-hs-see></button><button type="button" data-hs-axis></button><button type="button" data-hs-sonar></button></div>
    <div class="w4d-row hs-legend" style="color:#cfd6e4;font:var(--text-s)/1.4 var(--font-ui)" hidden><span class="hs-lo"></span> <i style="display:inline-block;width:110px;height:10px;border-radius:5px;margin:0 6px;vertical-align:middle;background:linear-gradient(90deg,#440154,#414487,#2a788e,#22a884,#7ad151,#fde725)"></i> <span class="hs-hi"></span></div>
    <div class="w4d-row st-note hs-note fold"></div>`;
  document.body.appendChild(panel);
  addPanelMinimiser(panel, 'heptaStars');
  const apartInput = panel.querySelector('[data-hs-apart]'), liftInput = panel.querySelector('[data-hs-lift]');
  const seeBtn = panel.querySelector('[data-hs-see]'), axisBtn = panel.querySelector('[data-hs-axis]'), sonarBtn = panel.querySelector('[data-hs-sonar]');
  panel.querySelector('.hs-note').addEventListener('click', (e) => e.currentTarget.classList.toggle('open'));
  const press = (b, on) => { b.classList.toggle('active', on); b.setAttribute('aria-pressed', String(on)); };
  // the sonar range of what is shown (the c and h stars share theirs), in words
  const RANGE = { c: ['√6/12 ≈ 0.204', '1/3'], h: ['√6/12 ≈ 0.204', '1/3'], cube: ['√2/6 ≈ 0.236', '1/3'], perm: ['√2/6 ≈ 0.236', '√10/6 ≈ 0.527'] };
  function renderPanel() {
    panel.classList.toggle('visible', active);
    if (!active) return;
    const L = lang(), first = stars()[0];
    panel.querySelectorAll('[data-hs-kind]').forEach((b) => { b.textContent = t(`heptaStars.kind.${b.dataset.hsKind}`, L); press(b, b.dataset.hsKind === view.kind); });
    panel.querySelector('.hs-caption').textContent = t(`heptaStars.caption.${view.kind}`, L);
    panel.querySelector('.hs-apart-label').textContent = t('heptaStars.apart', L);
    panel.querySelector('.hs-lift-label').textContent = t('heptaStars.lift', L);
    panel.querySelector('.hs-lift-row').hidden = !lifts();
    apartInput.value = String(Math.round(view.apart * 1000));
    liftInput.value = String(Math.round(view.lift * 1000));
    seeBtn.textContent = t('heptaStars.see', L); press(seeBtn, view.see);
    axisBtn.textContent = t(`heptaStars.axis.${STARS[first].fold}`, L); press(axisBtn, view.axis);
    sonarBtn.textContent = t('heptaStars.sonar', L); press(sonarBtn, view.sonar);
    panel.querySelector('.hs-legend').hidden = !view.sonar;
    const [lo, hi] = RANGE[first];
    panel.querySelector('.hs-lo').textContent = t('heptaStars.legend.lo', L, { d: lo });
    panel.querySelector('.hs-hi').textContent = t('heptaStars.legend.hi', L, { d: hi });
    panel.querySelector('.hs-note').textContent = t(`heptaStars.note.${['c', 'h'].includes(first) ? 'ch' : first}`, L);
  }
  panel.querySelector('.hs-kinds').addEventListener('click', (e) => {
    const k = e.target.closest('[data-hs-kind]')?.dataset.hsKind;
    if (!k || k === view.kind) return;
    view.kind = k; save(); draw(); fitStart();
  });
  apartInput.addEventListener('input', () => { view.apart = Number(apartInput.value) / 1000; save(); draw(); });
  apartInput.addEventListener('change', () => fit());
  liftInput.addEventListener('input', () => { view.lift = Number(liftInput.value) / 1000; save(); draw(); });
  liftInput.addEventListener('change', () => fit());
  seeBtn.addEventListener('click', () => { view.see = !view.see; save(); draw(); });
  sonarBtn.addEventListener('click', () => { view.sonar = !view.sonar; save(); draw(); });
  axisBtn.addEventListener('click', () => { view.axis = !view.axis; save(); renderPanel(); fitStart(); });
  let shownLang = lang();
  onSettingsChange((st) => { if (st.language !== shownLang) { shownLang = st.language; if (active) renderPanel(); } });

  return {
    group,
    meshes: () => [],
    handleTap: () => false,
    /** ?open=heptastars:<ch|c|h|cube|perm> and tool:heptaStarsWorld:<the same>: that view. */
    setChain(kind) {
      if (!STAR_VIEW_KEYS.includes(kind) || kind === view.kind) return;
      view.kind = kind; save();
      if (active) { draw(); fitStart(); }
    },
    setActive(on) {
      if (on === active) return;
      active = on;
      group.visible = on;
      if (!on) { panel.classList.remove('visible'); clear(); return; }
      draw();
      fitStart();
    },
    resetView() { Object.assign(view, { kind: 'ch', apart: 0, lift: 0, see: false, axis: false, sonar: false }); save(); if (active) { draw(); fitStart(); } },
    setSkeleton(on) { if (on !== skeleton) { skeleton = on; if (active) draw(); } },
    setTranslucent(o) { if (o !== opacity) { opacity = o; if (active) draw(); } },
    setLatticeView() {},
    shearChanged() {},
    get isEmpty() { return true; },
    clear() {},
    /** For the browser tests (?probe): what is shown. */
    probe: () => ({ ...view, stars: stars(), drawn: { ...drawn }, radius, meshes: group.children.filter((c) => c.isMesh).length,
      sonarMesh: group.children.some((c) => c.isMesh && c.material === sonarMat), glass: group.children.filter((c) => c.isMesh && c.material.transparent).length,
      lineWidths: lineMats.map((m) => m.linewidth) }),
  };
}
