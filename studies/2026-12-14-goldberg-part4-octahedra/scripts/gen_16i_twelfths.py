"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Cell16Twelfths.lean: 8-XXXII and 7-XXXVI (twelfths of 16-I) fill space.
Stage 1: the nine-faced quarter cell16 ∩ qcone (points nearest the corner direction (1,1,1): three planes normal to edges); the
half-turns (x,-y,-z), (-x,y,-z), (-x,-y,z) carry the cone onto the other three, covering space with disjoint interiors ->
fillsSpace_inter_of_cover from cell16_fillsSpace. Stage 2: the quarter ∩ a 120-degree wedge about (1,1,1) (exact_16i.py's
wedge(t)); the cyclic permutations carry the wedge onto the other two -> fillsSpace_inter_of_cover from stage 1. The wedge
parameter t is found here exactly: the third has Goldberg's formula (143-36 = 8-XXXII; 52-26 = 7-XXXVI at the breakpoint through
edges; Goldberg prints 52-36). Cover by sign cells of the boundary forms (each cell inside one image, checked by vertices of the
cell cut by a box), separation of images by boundary planes; all exact (Fractions) before any Lean. With Claude (Anthropic)."""
import itertools, math, sys
from fractions import Fraction as R
from exact_parts import polytope, faces, signature, volume
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
TC = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
pts = []
for i, a in enumerate(TC):
    for j, b in enumerate(TC):
        if i != j: pts.append(tuple(R(a[q]) + R(b[q] - a[q], 3) for q in range(3)))
    pts.append(tuple(R(2 * a[q], 3) for q in range(3)))
H16 = []
for a, b, cc in itertools.combinations(pts, 3):
    n = cross([b[i] - a[i] for i in range(3)], [cc[i] - a[i] for i in range(3)])
    if not any(n): continue
    d = dot(n, a); sd = [dot(n, p) - d for p in pts]
    if all(x <= 0 for x in sd): pass
    elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
    else: continue
    gm = max(abs(x) for x in n); key = (tuple(R(x) / gm for x in n), R(d) / gm)
    if key not in H16: H16.append(key)
V16 = sorted(polytope(H16)); VOL = volume(V16, faces(V16, H16))
def prim(n):
    Lc = math.lcm(*[R(x).denominator for x in n]); n = [R(x) * Lc for x in n]; g = math.gcd(*[int(x) for x in n]); return tuple(int(x / g) for x in n)
cone_H = lambda forms: [(tuple(-x for x in f), 0) for f in forms]
BOX = [((s * (i == 0), s * (i == 1), s * (i == 2)), 1) for i in range(3) for s in (1, -1)]
def inside(forms, g): return all(dot(g, v) >= 0 for v in polytope(BOX + cone_H(forms)))
def apply_m(M, v): return tuple(sum(M[i][j] * v[j] for j in range(3)) for i in range(3))
def inv(M): return [[M[j][i] for j in range(3)] for i in range(3)]
QF = [(0, 1, 1), (1, 0, 1), (1, 1, 0)]               # (c - o).p >= 0
HT = [[[1, 0, 0], [0, 1, 0], [0, 0, 1]], [[1, 0, 0], [0, -1, 0], [0, 0, -1]], [[-1, 0, 0], [0, 1, 0], [0, 0, -1]], [[-1, 0, 0], [0, -1, 0], [0, 0, 1]]]
CY = [[[1, 0, 0], [0, 1, 0], [0, 0, 1]], [[0, 1, 0], [0, 0, 1], [1, 0, 0]], [[0, 0, 1], [1, 0, 0], [0, 1, 0]]]
c = (R(1), R(1), R(1)); u, w = (R(1), R(-1), R(0)), (R(1), R(1), R(-2))
rot3 = lambda v: (v[1], v[2], v[0])
def wedge(t):
    d = tuple(u[k] + t * w[k] for k in range(3)); d2 = rot3(d)
    n1 = cross(c, d); n2 = cross(d2, c)
    if dot(n1, d2) < 0: n1, n2 = tuple(-x for x in n1), tuple(-x for x in n2)
    return [prim(n1), prim(n2)]
Hq = H16 + cone_H(QF); Vq = polytope(Hq); volq = volume(Vq, faces(Vq, Hq)); assert 4 * volq == VOL
print('quarter', signature(Vq, faces(Vq, Hq)), 'volume', volq)
def tval(p):
    q = tuple(p[k] - dot(p, c) / 3 for k in range(3)); a, b = dot(q, u) / dot(u, u), dot(q, w) / dot(w, w)
    return None if a == 0 else b / a
bk = sorted({t for t in (tval(p) for p in Vq) if t is not None})
ts = []
for i, b in enumerate(bk): ts += [(bk[i - 1] + b) / 2 if i else b - 1, b]
ts.append(bk[-1] + 1)
pick = {}
for t in ts:
    Hw = Hq + cone_H(wedge(t)); Vw = polytope(Hw)
    if len(Vw) < 4: continue
    Fw = faces(Vw, Hw)
    if volume(Vw, Fw) * 3 != volq: continue
    s = signature(Vw, Fw)
    for gold, nm in (('143-36', 'XXXII'), ('52-26', 'XXXVI')):
        if s.endswith(gold) and nm not in pick: pick[nm] = (t, s)
print('wedges', {k: (str(v[0]), v[1]) for k, v in pick.items()}); assert set(pick) == {'XXXII', 'XXXVI'}
def stage(C, mats, Qcorners_ok):
    imgs = [[apply_m(M, f) for f in C] for M in mats]
    cuts = []
    for A in imgs:
        for h in A:
            if h not in cuts and tuple(-x for x in h) not in cuts: cuts.append(h)
    cells = []
    for sg in itertools.product((1, -1), repeat=len(cuts)):
        cf = [tuple(s * x for x in h) for s, h in zip(sg, cuts)]
        k = next((k for k, A in enumerate(imgs) if all(inside(cf, f) for f in A)), None)
        assert k is not None, sg
        cells.append(k)
    seps = {}
    for a, b in itertools.permutations(range(len(mats)), 2):
        N = next((tuple(sg * x for x in h) for h in cuts for sg in (1, -1)
                  if all(inside(imgs[a], tuple(-sg * x for x in h)) for _ in [0]) and inside(imgs[b], tuple(sg * x for x in h))), None)
        assert N is not None, (a, b); seps[(a, b)] = N
    return cuts, cells, seps
for M in HT + CY: assert {apply_m(M, v) for v in V16} == set(V16)
for M in CY: assert sorted(apply_m(M, f) for f in QF) == sorted(QF)
st1 = stage(QF, HT, True)
st2 = {nm: stage(wedge(t), CY, True) for nm, (t, s) in pick.items()}
print('stage 1 cuts', len(st1[0]), '| stage 2 cuts', {k: len(v[0]) for k, v in st2.items()})
# ---------------- Lean
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
vec = lambda v: '!₂[' + ', '.join(fr(x) for x in v) + ']'
num = lambda x: str(x) if x >= 0 else f'({x})'
NV = len(V16); RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
L = []; W = L.append
W('''module

public import GoldbergRevisited.P4Cell16
public import GoldbergRevisited.Hepta7XXII

@[expose] public section

/-!
# Goldberg's 8-XXXII and 7-XXXVI (twelfths of 16-I) fill space

M. Goldberg, "On the space-filling octahedra" (1981), Section 5: 16-I is divided "by planes from the center of the solid and normal
to the edges of the original tetrahedron" into four nine-faced parts, each divided by planes through its axis at 120 degrees into
three parts: 8-XXXII (143-36) in general, 7-XXXVI when the planes contain edges (Goldberg prints 52-36; with 13 edges the vertex
formula is 52-26, checked exactly in `exact_16i.py`).

* `cell16Quarter_fillsSpace`: the nine-faced part `cell16 ∩ q16cone`; the half-turns `(x,-y,-z)`, `(-x,y,-z)`, `(-x,-y,z)` carry
  the cone onto the other three, which cover space with disjoint interiors (`fillsSpace_inter_of_cover`).
* `goldberg8XXXII_fillsSpace`, `goldberg7XXXVI_fillsSpace`: the nine-faced part cut by a 120-degree wedge about its axis `(1,1,1)`;
  the cyclic permutations of the coordinates keep the part and carry the wedge onto the other two.
Generated by `scripts/gen_16i_twelfths.py` of the Part IV study (exact: the wedges, the cover cells, the separating planes).
-/

namespace GoldbergRevisited

open Set MeasureTheory

section Cell16Twelfths
''')
def key(M): return tuple(tuple(r) for r in M)
mats = {}
for M in HT + CY + [inv(M) for M in HT + CY]: mats.setdefault(key(M), f'q16m{len(mats)}')
for K, mn in mats.items():
    M = [list(r) for r in K]
    coord = lambda i: ' + '.join(f'{"" if M[i][j] == 1 else "-"}z {j}' for j in range(3) if M[i][j]).replace('+ -', '- ')
    W(f'''def {mn} : Fin 3 → Fin 3 → ℝ := ![{', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in M)}]

theorem {mn}_ortho : OrthoR {mn} := by simp only [OrthoR, {mn}]; norm_num

theorem {mn}_apply (z : Space) : isoR {mn} {mn}_ortho 0 z = !₂[{coord(0)}, {coord(1)}, {coord(2)}] := by
  ext i; fin_cases i <;> simp [isoR_coord, {mn}]

set_option maxHeartbeats 4000000 in
theorem {mn}_sub : isoR {mn} {mn}_ortho 0 '' cell16 ⊆ cell16 := by
  rw [cell16, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [cell16Pts, mem_insert_iff, mem_singleton_iff] at hv
  {RC} <;> simp [{mn}_apply, cell16Pts] <;> norm_num
''')
def cone_def(name, forms, doc):
    W(f'/-- {doc} -/\ndef {name} : Set Space :=\n  ' + ' ∩ '.join(f'{{z | 0 ≤ inner ℝ ({vec(f)} : Space) z}}' for f in forms) + '\n')
    cl = 'isClosed_le continuous_const (by fun_prop)'; cv = 'convex_halfSpace_ge (isLinearMap_inner _) 0'
    ec, ev = f'({cl})', f'({cv})'
    for _ in range(len(forms) - 1): ec = f'({ec}.inter ({cl}))'; ev = f'({ev}.inter ({cv}))'
    W(f'theorem isClosed_{name} : IsClosed {name} := {ec}\n')
    W(f'theorem convex_{name} : Convex ℝ {name} := {ev}\n')
def pat(nf):   # membership pattern for an n-fold left-nested intersection
    p = 'h1'
    for i in range(2, nf + 1): p = f'⟨{p}, h{i}⟩'
    return p
hs = lambda nf: ' '.join(f'h{i}' for i in range(1, nf + 1))
def emit_stage(P, C, Ms, cuts, cells, seps, Qname, Qmem, qsub_of):
    tn = [mats[key(M)] for M in Ms]; n = len(Ms); nf = len(C)
    W(f'noncomputable def {P}tau : Fin {n} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'isoR {m} {m}_ortho 0' for m in tn) + ']\n')
    W(f'theorem {P}tau_sub : ∀ j, {P}tau j \'\' {Qname} ⊆ {Qname} := by\n  intro j; fin_cases j\n  exacts [' + ', '.join(qsub_of(m) for m in tn) + ']\n')
    W(f'theorem {P}tau_disj : Pairwise fun j k => Disjoint (interior ({P}tau j \'\' {P}cone)) (interior ({P}tau k \'\' {P}cone)) := by\n  intro j k hjk\n  fin_cases j <;> fin_cases k')
    for a in range(n):
        for b in range(n):
            if a == b: W('  · exact absurd rfl hjk'); continue
            N = seps[(a, b)]; i0 = next(i for i in range(3) if N[i] != 0)
            W(f'  · refine disjoint_interior_of_sides (N := {vec(N)}) (ne_zero_of_coord {i0} (by simp)) (c := 0) ?_ ?_')
            for side, m in (('le', tn[a]), ('ge', tn[b])):
                W(f'    · rintro _ ⟨c, {pat(nf)}, rfl⟩\n      simp only [mem_ofPred_eq, inner3] at {hs(nf)}')
                W(f'      change {"inner ℝ _ (isoR " + m + " " + m + "_ortho 0 c) ≤ 0" if side == "le" else "0 ≤ inner ℝ _ (isoR " + m + " " + m + "_ortho 0 c)"}')
                W(f'      rw [{m}_apply]\n      simp [inner3] at {hs(nf)} ⊢; nlinarith')
    W('')
    W(f'set_option maxHeartbeats 8000000 in\ntheorem {P}tau_cover : ∀ z ∈ {Qname}, ∃ j, ∃ c ∈ {Qname} ∩ {P}cone, {P}tau j c = z := by\n  intro z hz')
    W('  ' + ' <;> '.join(f'rcases le_total 0 ({num(h[0])} * z 0 + {num(h[1])} * z 1 + {num(h[2])} * z 2) with h{i} | h{i}' for i, h in enumerate(cuts)))
    refl = '⟨' * (nf - 1) + '?_' + ', ?_⟩' * (nf - 1)
    for k in cells:
        mk = tn[k]; mi = mats[key(inv(Ms[k]))]
        W(f'  · refine ⟨{k}, isoR {mi} {mi}_ortho 0 z, ⟨{qsub_of(mi)} ⟨z, hz, rfl⟩, ?_⟩, ?_⟩')
        W(f'    · simp only [{P}cone, mem_inter_iff, mem_ofPred_eq, {mi}_apply]\n      simp [inner3]; refine {refl} <;> nlinarith')
        W(f'    · show isoR {mk} {mk}_ortho 0 (isoR {mi} {mi}_ortho 0 z) = z\n      rw [{mi}_apply, {mk}_apply]; ext i; fin_cases i <;> simp')
    W('')
cone_def('q16cone', QF, 'the cone of points nearest the corner direction `(1,1,1)` (three planes normal to edges)')
emit_stage('q16', QF, HT, *st1, 'cell16', None, lambda m: f'{m}_sub')
W('''/-- the nine-faced part of 16-I (a quarter) -/
def cell16Quarter : Set Space := cell16 ∩ q16cone

/-- **the nine-faced quarter of 16-I fills space** -/
theorem cell16Quarter_fillsSpace : FillsSpace cell16Quarter :=
  fillsSpace_inter_of_cover cell16_fillsSpace isCompact_cell16 convex_cell16 isClosed_q16cone convex_q16cone q16tau q16tau_sub
    q16tau_cover q16tau_disj

theorem isCompact_cell16Quarter : IsCompact cell16Quarter := isCompact_cell16.inter_right isClosed_q16cone
theorem convex_cell16Quarter : Convex ℝ cell16Quarter := convex_cell16.inter convex_q16cone
''')
for m in [mats[key(M)] for M in CY + [inv(M) for M in CY]]:
    if f'theorem {m}_qsub' in '\n'.join(L): continue
    W(f'''theorem {m}_qsub : isoR {m} {m}_ortho 0 '' cell16Quarter ⊆ cell16Quarter := by
  rintro _ ⟨z, ⟨hz, ⟨⟨h1, h2⟩, h3⟩⟩, rfl⟩
  refine ⟨{m}_sub ⟨z, hz, rfl⟩, ?_⟩
  simp only [q16cone, mem_inter_iff, mem_ofPred_eq, {m}_apply] at h1 h2 h3 ⊢
  simp [inner3] at h1 h2 h3 ⊢; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> linarith
''')
for nm, (t, s) in pick.items():
    P = f'w{nm}'; C = wedge(t)
    cone_def(f'{P}cone', C, f'the 120-degree wedge about `(1,1,1)` for {"8-" if nm == "XXXII" else "7-"}{nm}')
    emit_stage(P, C, CY, *st2[nm], 'cell16Quarter', None, lambda m: f'{m}_qsub')
    g = f'goldberg8{nm}' if nm == 'XXXII' else f'goldberg7{nm}'
    W(f'''/-- **Goldberg's {"8-" if nm == "XXXII" else "7-"}{nm}**: a third of the nine-faced quarter of 16-I ({s.split()[-1]}) -/
def {g} : Set Space := cell16Quarter ∩ {P}cone

/-- **{"8-" if nm == "XXXII" else "7-"}{nm} fills space** -/
theorem {g}_fillsSpace : FillsSpace {g} :=
  fillsSpace_inter_of_cover cell16Quarter_fillsSpace isCompact_cell16Quarter convex_cell16Quarter isClosed_{P}cone convex_{P}cone
    {P}tau {P}tau_sub {P}tau_cover {P}tau_disj
''')
W('end Cell16Twelfths\n\nend GoldbergRevisited\n')
# control: a wedge parameter that gives neither formula
def third_sig(t):
    Hc = Hq + cone_H(wedge(t)); Vc = polytope(Hc)
    if len(Vc) < 4: return None
    Fc = faces(Vc, Hc); return signature(Vc, Fc) if volume(Vc, Fc) * 3 == volq else None
ctrl = next((t for t in ts if third_sig(t) and not third_sig(t).endswith('143-36') and not third_sig(t).endswith('52-26')), None)
sc = third_sig(ctrl) if ctrl is not None else 'none found'
print('control t =', ctrl, sc)
ok = not sc.endswith('143-36') and not sc.endswith('52-26')
open('P4Cell16Twelfths.lean', 'w').write('\n'.join(L))
print('written P4Cell16Twelfths.lean,', sum(x.count('\n') + 1 for x in L), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (control)')
