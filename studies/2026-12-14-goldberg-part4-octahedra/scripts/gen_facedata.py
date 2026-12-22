"""Part IV (23 Dec 2026): generate GoldbergRevisited/P4FaceData.lean: the face data (corners, face planes, incidences, numbers of
faces, edges, corners, Goldberg's face-vertex formula) of every Part IV piece that is the convex hull of its corners (in space or in
the triangular frame), as kernel-checked facts about the solid itself, for the predicate Octahedra.FaceData of Statement4.lean.
The corners are read from the definitions in GoldbergRevisited/Statement4.lean (in their order there); the face planes are computed
exactly (Fractions) as the planes through three corners with every corner on one side; the incidences, the counts and the formula are
asserted against Goldberg's printed edges and formula before any Lean is written. Lemma faceData_image: the data move to the image
under any invertible linear map (normals by the adjoint of the inverse), which gives the pieces in the frame (hexF) and every
stretched 8-V. Usage (in the entry directory): python3 gen_facedata.py. With Claude (Anthropic)."""
import re, itertools
from fractions import Fraction as R
from collections import Counter
S4 = open('GoldbergRevisited/Statement4.lean').read()
def lit(name):
    m = re.search(r'^def ' + name + r' : Set Space := convexHull ℝ (\{.*?\})\s*$', S4, re.M | re.S)
    if not m: m = re.search(r'^def ' + name + r' : Set Space :=\s*convexHull ℝ (\{.*?\})\s*$', S4, re.M | re.S)
    assert m, name
    pts = re.findall(r'!₂\[([^\]]*)\]', m.group(1))
    ev = lambda e: R(e.strip().strip('()').replace(' ', ''))
    return [tuple(ev(c.strip()) for c in p.split(',')) for p in pts]
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
vec = lambda v: '!₂[' + ', '.join(fr(x) for x in v) + ']'
def data(P):
    planes = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cr(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); sd = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(x / g for x in n), d / g)
        planes[key] = frozenset(i for i, p in enumerate(P) if dot(key[0], p) == key[1])
    N = sorted(planes); I = [[i in planes[k] for k in N] for i in range(len(P))]
    return N, I
def fmt(Cn): return ''.join(str(Cn[k]) if Cn[k] < 10 else f'({Cn[k]})' for k in range(max(Cn), 2, -1))
# (Lean definition of the hull, Goldberg's symbol, his edges and formula)
HULLS = [('p8IPrism', '8-I', 18, '2060-(12)'), ('p8IIPrism', '8-II', 18, '2060-(12)'), ('p8IIIPrism', '8-III', 18, '2060-(12)'),
         ('p8I1Prism', '8-I-1', 18, '2060-(12)'), ('p8I2Prism', '8-I-2', 18, '2060-(12)'), ('bipyramid', '8-V', 12, '8-60'),
         ('gable', '8-VI', 18, '440-(12)'), ('fused', '8-VI-0', 14, '44-44'), ('join21', '8-XXI', 14, '125-44'),
         ('join21i', '8-XXI-1', 16, '1052-28'), ('p8XXIIPrism', '8-XXII', 14, '125-44'), ('p8XXIIIPrism', '8-XXIII', 14, '125-44'),
         ('p8XXIIiPrism', '8-XXII-1', 16, '1052-28'), ('p8XXIIIiPrism', '8-XXIII-1', 16, '1052-28')]
out = []; W = out.append; summary = {}
for nm, sym, E0, F0 in HULLS:
    P = lit(nm); N, I = data(P); nv, nf = len(P), len(N)
    assert all(sum(I[i]) >= 3 for i in range(nv)), (sym, 'a point is not a vertex')
    E = sum(1 for j, k in itertools.combinations(range(nf), 2) if sum(1 for i in range(nv) if I[i][j] and I[i][k]) >= 2)
    fs = Counter(sum(I[i][j] for i in range(nv)) for j in range(nf)); vs = Counter(sum(I[i]) for i in range(nv))
    form = f'{fmt(fs)}-{fmt(vs)}'
    assert nf == 8 and E == E0 and form == F0 and nv - E + nf == 2, (sym, nf, E, form)
    fsl = [(k, fs[k]) for k in range(max(fs), 2, -1)]; vsl = [(k, vs[k]) for k in range(max(vs), 2, -1)]
    summary[nm] = (sym, nv, nf, E, fsl, vsl)
    tri = []
    for j in range(nf):
        on = [i for i in range(nv) if I[i][j]]
        t = next((a, b, c) for a, b, c in itertools.combinations(on, 3) if any(cr(sub(P[b], P[a]), sub(P[c], P[a]))))
        tri.append(t)
    Vs = '![' + ', '.join(vec(p) for p in P) + ']'
    Ns = '![' + ', '.join(f'({vec(n)}, {fr(d)})' for n, d in N) + ']'
    Is = '![' + ', '.join('![' + ', '.join('true' if x else 'false' for x in r) + ']' for r in I) + ']'
    nz = [next(k for k in range(3) if n[k] != 0) for n, d in N]
    facet = []
    for j, (a, b, c) in enumerate(tri):
        facet.append(f'''    · refine ⟨{a}, {b}, {c}, rfl, rfl, rfl, ?_⟩
      rw [LinearIndependent.pair_iff]; intro s t h
      have h0 := congrArg (fun z : Space => z 0) h; have h1 := congrArg (fun z : Space => z 1) h
      have h2 := congrArg (fun z : Space => z 2) h
      norm_num at h0 h1 h2
      constructor <;> linarith''')
    W(f'''set_option maxHeartbeats 8000000 in
/-- face data of `{nm}` ({sym}): {nv} corners, {nf} faces, {E} edges, formula {F0} -/
theorem fd_{nm} : Octahedra.FaceData Octahedra.{nm} {nv} {nf} {E} {fsl} {vsl} := by
  refine ⟨{Vs}, {Ns}, {Is}, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp only [Octahedra.{nm}, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  · intro i j h
    fin_cases i <;> fin_cases j <;> first | rfl | (exfalso; have := congrArg (fun z : Space => (z 0, z 1, z 2)) h; norm_num at this)
  · intro i j
    fin_cases i <;> fin_cases j <;> rw [inner3] <;> norm_num
  · intro i j
    fin_cases i <;> fin_cases j <;> rw [inner3] <;> norm_num
  · intro j
    fin_cases j
''' + '\n'.join(f'    · exact ne_zero_of_coord {k} (by simp)' for k in nz) + '''
  · intro j
    fin_cases j
''' + '\n'.join(facet) + '''
  all_goals decide
''')
hdr = '''module

public import GoldbergRevisited.Statement4
public import GoldbergRevisited.P4Frame

@[expose] public section

/-!
# Part IV: face data of the pieces that are convex hulls of their corners

For each piece: its corners, its eight face planes, which corners lie on which plane (all checked in exact arithmetic by the
kernel), hence its numbers of faces, edges and corners and Goldberg's face-vertex formula (`Octahedra.FaceData`, Statement4.lean).
`faceData_image` carries the data to the image under an invertible linear map. Generated by `scripts/gen_facedata.py`.
-/

namespace GoldbergRevisited

open Set

/-- face data move to the image under an invertible linear map: corners `A v`, normals `(A⁻¹)ᵀ n`, the same incidences -/
theorem faceData_image {P : Set Space} {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)} (h : Octahedra.FaceData P nv nf ne fs vs)
    (A : Space ≃L[ℝ] Space) : Octahedra.FaceData (A '' P) nv nf ne fs vs := by
  obtain ⟨V, N, I, hP, hinj, hle, hiff, hn0, hfac, rest⟩ := h
  have key : ∀ (n z : Space), inner ℝ ((A.symm : Space →L[ℝ] Space).adjoint n) (A z) = inner ℝ n z := by
    intro n z
    rw [ContinuousLinearMap.adjoint_inner_left]; simp
  refine ⟨fun i => A (V i), fun j => ((A.symm : Space →L[ℝ] Space).adjoint (N j).1, (N j).2), I, ?_, ?_, ?_, ?_, ?_, ?_, rest⟩
  · rw [hP, show (⇑A : Space → Space) = ⇑(A.toLinearEquiv.toLinearMap) from rfl, LinearMap.image_convexHull, ← Set.range_comp]
    rfl
  · exact A.injective.comp hinj
  · intro i j; show inner ℝ _ (A (V i)) ≤ _; rw [key]; exact hle i j
  · intro i j; show inner ℝ _ (A (V i)) = _ ↔ _; rw [key]; exact hiff i j
  · intro j hj
    apply hn0 j
    have h1 := key (N j).1 (N j).1
    have hj' : (A.symm : Space →L[ℝ] Space).adjoint (N j).1 = 0 := hj
    rw [hj', inner_zero_left] at h1
    exact inner_self_eq_zero.mp h1.symm
  · intro j
    obtain ⟨a, b, c, ha, hb, hc, hli⟩ := hfac j
    refine ⟨a, b, c, ha, hb, hc, ?_⟩
    rw [LinearIndependent.pair_iff] at hli ⊢
    intro s t hst
    apply hli s t
    apply A.injective
    simpa [map_sub, map_add, map_smul] using hst

'''
txt = hdr + '\n'.join(out) + '\nend GoldbergRevisited\n'
open('GoldbergRevisited/P4FaceData.lean', 'w').write(txt)
import json
json.dump({k: list(v) for k, v in summary.items()}, open('scripts/facedata_summary.json', 'w'))
for k, v in summary.items(): print(k, v)
print('written GoldbergRevisited/P4FaceData.lean', txt.count('\n'), 'lines')
print('FINAL ok' if len(summary) == len(HULLS) else 'FINAL FAIL')
