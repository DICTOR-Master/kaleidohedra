"""Area 3 Lean (29 Dec 2026): writes lean/Area3Layers14V.lean and lean/Area3Layers13II.lean: Goldberg's 14-V, 14-V-0, 13-II, 13-II-0 (1979; two layers of
hexagonal prisms) as tiling certificates in the hexagonal frame. Cells of fa2_1979.py, `cell(top, bot, delta)`, lattice
coordinates (u, v) and height w. Stacking: the cell A of the centre 0, its point reflection moved to (top, delta), and the
translations of the lattice (1, 0, 0), (0, 1, 0), (top - bot, 2 delta). The two placed motions (identity, point reflection)
commute with every linear map, so `Cert.tiles_conj` carries the tiling to every linear image; the true cell is the image by
(u, v, w) -> u a1 + v a2 + (w / d) e3, d^2 = delta. With Claude (Anthropic)."""
import os, sys, tempfile
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from area3_gen_14iv import cell_H
A1 = (Fr(1, 2), Fr(0)); A2 = (Fr(0), Fr(1, 2)); BP = (Fr(1, 3), Fr(1, 3))
CELLS = [  # prefix, Lean name, symbol, top, bot, delta, text
 ('c14v', 'cell14V', '14-V', A1, A2, Fr(1), 'Fejes Tóth caps with crossed ridges (top shift `a₁/2`, bottom shift `a₂/2`), layer distance 1'),
 ('c14v0', 'cell14V0', '14-V-0', A1, A2, Fr(1, 4), 'the same with `δ = d² = 1/4`: the six prism edges have length 0'),
 ('c13ii', 'cell13II', '13-II', BP, A1, Fr(1), 'a bee-cell end (top shift to a hexagon corner) and a Fejes Tóth end (bottom shift `a₁/2`), layer distance 1'),
 ('c13ii0', 'cell13II0', '13-II-0', BP, A1, Fr(7, 24), 'the same with `δ = d² = 7/24`: three prism edges have length 0'),
]
core = open(os.path.join(HERE, '..', '..', '2026-12-11-goldberg-part3-heptahedra', 'scripts', 'gencert_core.py')).read()
q = lambda x: str(x) if x.denominator == 1 else f'{x.numerator} / {x.denominator}'
body = {'14V': '', '13II': ''}
for pfx, name, sym, top, bot, delta, text in CELLS:
    out = os.path.join(tempfile.mkdtemp(), 'cert.txt')
    G = {'H': cell_H(top, bot, delta), 'mots': [(((1, 0, 0), (0, 1, 0), (0, 0, 1)), (0, 0, 0)), (((-1, 0, 0), (0, -1, 0), (0, 0, -1)), (top[0], top[1], delta))],
         'basis': [(1, 0, 0), (0, 1, 0), (top[0] - bot[0], top[1] - bot[1], 2 * delta)], 'PFX': pfx, 'OUT': out}
    print('==', sym); exec(compile(core, 'gencert_core.py', 'exec'), G)
    S = sym.replace('-', ''); key = '14V' if sym.startswith('14') else '13II'
    body[key] += f'''/-! ## {sym} -/

{open(out).read()}
set_option maxRecDepth 100000 in
theorem {pfx}Cert_check : {pfx}Cert.check = true := by decide +kernel

/-- **Goldberg's {sym} in the hexagonal frame**: {text} -/
def {name} : Set Space := {pfx}Cert.piece

theorem {pfx}_linR (k : Fin {pfx}Cert.m) : (∀ w : Space, ({pfx}Cert.mot k).linR w = w) ∨ (∀ w : Space, ({pfx}Cert.mot k).linR w = -w) := by
  fin_cases k
  · left; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, {pfx}Cert, {pfx}Mots]
  · right; intro w; ext i; fin_cases i <;> simp [Mot.linR_apply, {pfx}Cert, {pfx}Mots]

/-- **every linear image of the frame cell of {sym} fills space** -/
theorem area3_{S}_image (L : Space ≃L[ℝ] Space) : FillsSpace (L '' {name}) :=
  ⟨_, _, Cert.tiles_conj {pfx}Cert_check L (fun k z => by
    rcases {pfx}_linR k with h | h
    · rw [h, h]
    · rw [h, h, map_neg])⟩

'''
    if delta == 1:
        body[key] += f'''/-- **{sym} fills space** (the member with lattice step 1 and layer distance 1) -/
theorem area3_{S} : FillsSpace (hexF '' {name}) := area3_{S}_image hexF.toContinuousLinearEquiv

#print axioms area3_{S}
'''
    body[key] += f'#print axioms area3_{S}_image\n\n'
HEAD = '''import Area3Instances
import GoldbergRevisited.P4HexPrisms
/-!
# Area 3 (29 Dec 2026): Goldberg's TITLE in the hexagonal frame

Written by `scripts/area3_gen_layers.py` of the atlas study. Goldberg 1979, two layers of hexagonal prisms with a
corrugated interface. In lattice coordinates `(u, v)` of `u a₁ + v a₂` and the height `w` the cell of `fa2_1979.py` has
rational corners. The cells of one layer are translates; the cells of the next layer are the point reflections of the first
(moved to the shifted centre), and the layer after that is a translate of the first, so the stacking is: the cell, its point
reflection, and a lattice of translations. The certificate of Part I checks this tiling in the frame (`…Cert_check`); the
identity and the point reflection commute with every linear map, so every linear image fills space (`area3_…_image`). The
true cell at layer distance 1 is the image by `hexF`; the reduced form (`δ = d²` below) is the image by `hexF` after
`w ↦ w / d`. Rows: the exact check `area3_rows.py`, not Lean. With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

'''
for key, title in (('14V', '14-V and 14-V-0'), ('13II', '13-II and 13-II-0')):
    open(os.path.join(HERE, '..', 'lean', f'Area3Layers{key}.lean'), 'w').write(HEAD.replace('TITLE', title) + body[key] + 'end GoldbergRevisited\n')
    print(f'wrote lean/Area3Layers{key}.lean')
