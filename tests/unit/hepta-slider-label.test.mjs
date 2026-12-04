// The Heptahedron Slider's name on the stage (DICTO 2026-12-04: "when models show on slider there should be identification of the
// solid they pertain to"): in each of the five zones the solid's name, capitalised where the language has capitals, in that solid's
// colour; in each morph band both neighbours' names with an arrow, in the morph grey; in all seven languages, from the existing
// heptaSlider.solid.* words.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { stageLabel } from '../../src/app/world-hepta-slider.js';
import { HEPTA_SLIDER_KEYS, ZONES, BAND, sOfU, MORPH_GREY } from '../../src/app/hepta-slider-geometry.js';
import { HEPTA_COLOURS } from '../../src/krp-core/src/polyhedra/hepta.js';
import { t, LANG_ORDER } from '../../src/app/i18n.js';

const ELEMENT = { D: 0x8a5cc4, I: 0x3a70cd, C: 0x488e48, T: 0xcd3e28, O: 0xe8c852 };   // the agreed element colours
const EN = { D: 'Dodecahedron', I: 'Icosahedron', C: 'Cube', T: 'Tetrahedron', O: 'Octahedron' };

test('every zone, start to end: the solid\'s name in its own colour (English)', () => {
  for (const k of HEPTA_SLIDER_KEYS) {
    assert.equal(HEPTA_COLOURS[k], ELEMENT[k]);
    const [z0, z1] = ZONES[k];
    for (const u of [z0, (z0 + z1) / 2, z1]) assert.deepEqual(stageLabel(sOfU(u), 'en'), { text: EN[k], colour: ELEMENT[k] });
  }
});

test('every band: both neighbours\' names with an arrow, in the morph grey (English)', () => {
  for (let i = 0; i < 4; i++) {
    const a = HEPTA_SLIDER_KEYS[i], b = HEPTA_SLIDER_KEYS[i + 1], mid = ZONES[a][1] + BAND / 2;
    for (const u of [ZONES[a][1] + 1, mid, ZONES[b][0] - 1]) assert.deepEqual(stageLabel(sOfU(u), 'en'), { text: `${EN[a]} → ${EN[b]}`, colour: MORPH_GREY });
  }
});

test('all seven languages: the existing words, first letter capitalised, never a missing key', () => {
  const cap = { es: 'Dodecaedro', fr: 'Dodécaèdre', ru: 'Додекаэдр', ja: '正十二面体', ko: '정십이면체', zh: '正十二面体', en: 'Dodecahedron' };
  for (const L of LANG_ORDER) {
    assert.equal(stageLabel(0, L).text, cap[L], L);
    for (const k of HEPTA_SLIDER_KEYS) {
      const w = t(`heptaSlider.solid.${k}`, L), s = HEPTA_SLIDER_KEYS.indexOf(k);
      assert.ok(w && !w.includes('heptaSlider'), `${L} ${k}`);
      assert.equal(stageLabel(s, L).text.toLocaleLowerCase(L), w.toLocaleLowerCase(L), `${L} ${k}`);
    }
    const band = stageLabel(0.5, L).text;
    assert.equal(band, `${stageLabel(0, L).text} → ${stageLabel(1, L).text}`, L);
  }
});
