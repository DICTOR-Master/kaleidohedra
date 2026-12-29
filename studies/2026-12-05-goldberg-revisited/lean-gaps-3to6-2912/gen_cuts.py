"""Lean gaps Parts III-VI (29 Dec 2026): generate Gaps36CutsP4.lean: the Part IV pieces cut by a free plane, at one member
each on every stretch of the plane named in the paper (Section 4.1, 4.4, 4.7): the parent as a rational hull, the cut
(ratHull_cut), and the face data of the cut (faceData_of_rat). Every formula is asserted against the paper's before any Lean
is written. Usage: python3 gen_cuts.py > Gaps36CutsP4.lean. With Claude (Anthropic)."""
import itertools, sys
from fdlib import *
def clip(P, n, d):
    N, I = data(P); f = [dot(n, p) for p in P]
    E = [(i, j) for i, j in itertools.combinations(range(len(P)), 2) if sum(1 for k in range(len(N)) if I[i][k] and I[j][k]) >= 2]
    U = []; src = []; kp = {}
    for i, p in enumerate(P):
        if f[i] <= d: kp[i] = len(U); U.append(p); src.append((i, i, R(0)))
    for i, j in E:
        if (f[i] - d) * (f[j] - d) < 0:
            if f[i] > d: i, j = j, i
            t = (d - f[i]) / (f[j] - f[i]); x = tuple((1 - t) * a + t * b for a, b in zip(P[i], P[j]))
            if x not in U: U.append(x); src.append((i, j, t))
    # crossing certificates
    onp = [k for k, u in enumerate(U) if dot(n, u) == d]
    cw = {}
    for i in range(len(P)):
        for j in range(len(P)):
            if f[i] <= d < f[j]:
                t = (d - f[i]) / (f[j] - f[i]); x = tuple((1 - t) * a + t * b for a, b in zip(P[i], P[j]))
                cw[(i, j)] = conv3(x, U, onp)
    return U, src, kp, cw
def conv3(x, U, idx):
    for k in idx:
        if U[k] == x: return (k, k, k, R(1), R(0))
    for k1, k2, k3 in itertools.combinations(idx, 3):
        a, b = sub(U[k1], U[k3]), sub(U[k2], U[k3]); r = sub(x, U[k3])
        for p, q in ((0, 1), (0, 2), (1, 2)):
            det = a[p] * b[q] - a[q] * b[p]
            if det == 0: continue
            w1 = (r[p] * b[q] - r[q] * b[p]) / det; w2 = (a[p] * r[q] - a[q] * r[p]) / det
            if w1 >= 0 and w2 >= 0 and 1 - w1 - w2 >= 0 and all(r[c] == w1 * a[c] + w2 * b[c] for c in range(3)):
                return (k1, k2, k3, w1, w2)
            break
    raise Exception('no certificate')
q3 = lambda v: '![' + ', '.join(fr(x) for x in v) + ']'
def piece(name, doc, parent_term, defs, P, nexpr, dexpr, n, d, piece_term, want):
    U, src, kp, cw = clip(P, n, d)
    s, (nv, nf, E, fsl, vsl) = lean_piece(name + 'U', U, doc)
    form = f'{fmt(fsl)}-{fmt(vsl)}'
    assert nf == 8 and (E, form) == want, (name, nf, E, form, want)
    np_, m = len(P), len(U)
    srcs = '![' + ', '.join(f'({i}, {j}, {fr(t)})' for i, j, t in src) + ']'
    kps = '![' + ', '.join(str(kp.get(i, 0)) for i in range(np_)) + ']'
    cws = '![' + ', '.join('![' + ', '.join((lambda c: f'({c[0]}, {c[1]}, {c[2]}, {fr(c[3])}, {fr(c[4])})')(cw.get((i, j), (0, 0, 0, R(0), R(0)))) for j in range(np_)) + ']' for i in range(np_)) + ']'
    return f'''/-- corners of the parent of {doc} -/
def {name}V : Fin {np_} → Q3 := ![{', '.join(q3(p) for p in P)}]
theorem {name}_parent : {parent_term} = ratHull {name}V := by
  rw [ratHull, show (fun i => toSp ({name}V i)) = toSp ∘ {name}V from rfl, Set.range_comp]
  simp only [{defs}, {name}V, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union,
    Set.image_insert_eq, Set.image_singleton, Set.insert_union, toSp_vec]
  norm_num
{s}/-- the cut: {doc} is the hull of the {m} corners `{name}UV` -/
theorem {name}_cut : {parent_term} ∩ {{z | inner ℝ ({nexpr} : Space) z ≤ {dexpr}}} = ratHull {name}UV := by
  have hn : ({nexpr} : Space) = toSp {q3(n)} := by rw [toSp_vec]; norm_num
  have hd : (({dexpr} : ℝ)) = (({fr(d)} : ℚ) : ℝ) := by norm_num
  rw [hn, hd, {name}_parent]
  exact ratHull_cut {name}V {name}UV {q3(n)} {fr(d)}
    {srcs}
    {kps}
    {cws}
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
/-- **{doc}**: {nv} corners, 8 faces, {E} edges, formula {form} -/
theorem {name}_faces : Octahedra.FaceData ({piece_term}) {nv} 8 {E} {fsl} {vsl} := by
  have h : {piece_term} = ratHull {name}UV := {name}_cut
  rw [h]; exact {name}U_faces

'''
out = []
# 8-II-s, 8-II-s-0: the symmetric prism p8IIsPrism, planes through its 2-fold axis (the y axis): -(44/25) t x + r z <= 0
P2 = [(R(a), R(b), R(c)) for a, b in [('-39/50', '24/25'), ('-1/2', '0'), ('-9/50', '44/25'), ('9/50', '44/25'), ('1/2', '0'), ('39/50', '24/25')] for c in (-1, 1)]
for nm, sym, r, want in [('c8IIs', '8-II-s (plane below the critical slope)', R(11, 5), (18, '2060-(12)')),
                         ('c8IIs0', '8-II-s-0 (plane at the critical slope)', R(858, 625), (17, '2042-1(10)'))]:
    out.append(piece(nm, sym, 'Octahedra.p8IIsPrism', 'Octahedra.p8IIsPrism', P2, f'!₂[(-44/25) * (1 : ℝ), 0 * (1 : ℝ), ({r.numerator}/{r.denominator} : ℝ)]',
                     '0 * (1 : ℝ)', (R(-44, 25), R(0), r), R(0), f'Octahedra.goldberg8IIs 1 ({r.numerator}/{r.denominator})', want))
# 8-VII-1, -2, -3: halves of the capped cubes by the plane x + 2 y = 0 through the axis (it contains no edge)
for nm, sym, par, h in [('c8VII1', '8-VII-1', 'capPrism2', 2), ('c8VII2', '8-VII-2', 'capPrism4', 4), ('c8VII3', '8-VII-3', 'capPrism1', 1)]:
    P = [(R(-1), R(-1), R(0)), (R(-1), R(-1), R(h)), (R(-1), R(1), R(0)), (R(-1), R(1), R(h)), (R(1), R(-1), R(0)), (R(1), R(-1), R(h)),
         (R(1), R(1), R(0)), (R(0), R(0), R(h + 1)), (R(1), R(1), R(h))]
    out.append(piece(nm, sym + ' (plane x + 2y = 0)', 'Octahedra.' + par, 'Octahedra.' + par, P, '!₂[(1 : ℝ), (2 : ℝ), 0]', '0', (R(1), R(2), R(0)), R(0),
                     f'Octahedra.goldberg{nm[1:]} 1 2', (15, '143-36')))
# 8-XXIX at the unstretched bipyramid: the central plane 2x + z = 0 separates one face's corners from the opposite face's
PB = [(R(1), R(1), R(0)), (R(1), R(-1), R(0)), (R(-1), R(-1), R(0)), (R(-1), R(1), R(0)), (R(0), R(0), R(1)), (R(0), R(0), R(-1))]
out.append(piece('c8XXIX', '8-XXIX at the unstretched bipyramid (plane 2x + z = 0)', 'Octahedra.bipyramid', 'Octahedra.bipyramid', PB,
                 '!₂[(2 : ℝ), (0 : ℝ), (1 : ℝ)]', '(0 : ℝ)', (R(2), R(0), R(1)), R(0),
                 'Octahedra.bipyramid ∩ {z | inner ℝ (!₂[(2 : ℝ), (0 : ℝ), (1 : ℝ)] : Space) z ≤ (0 : ℝ)}', (15, '1034-36')))
# 8-I-s, 8-I-s-0: the prism over the gabled square p = q = 1/2, e1 = e2 = 1, planes through its 2-fold axis y = 1/2, z = 1/2
PG = [(R(a), R(b), R(c)) for c in (0, 1) for a, b in [(0, 0), (1, 0), (0, 1), (1, 1), ('1/2', 2), ('1/2', -1)]]
for nm, sym, m_, want in [('c8Is', '8-I-s (plane below the critical slope)', R(1, 4), (18, '2060-(12)')),
                          ('c8Is0', '8-I-s-0 (plane at the critical slope)', R(1, 3), (17, '2042-1(10)'))]:
    ms = f'({m_.numerator}/{m_.denominator} : ℝ)'
    out.append(piece(nm, sym, 'Octahedra.hexGableFam (1/2) (1/2) 1 1', 'Octahedra.hexGableFam', PG, f'!₂[(0 : ℝ), -{ms}, (1 : ℝ)]',
                     f'(1/2 : ℝ) - {ms} / 2', (R(0), -m_, R(1)), R(1, 2) - m_ / 2,
                     f'Octahedra.goldberg8Is (1/2) (1/2) 1 1 0 (-{ms}) 1 ((1/2 : ℝ) - {ms} / 2)', want))
# 8-XXVIII: half of the symmetric type-2 pentagonal prism pent7II 1 by the plane k x - k y + z = 1/2 - 5k/8 through its
# 2-fold axis, k = 1 (between the two corner slopes 1/2 and 2, where the half has seven faces)
PP = [(R(0), R(3, 8)), (R(-1, 4), R(5, 8)), (R(-9, 8), R(1, 2)), (R(-1), R(-3, 8)), (R(-1, 8), R(-1, 2))]
P28 = [(a, b, R(0)) for a, b in PP] + [(a, b, R(1)) for a, b in PP]
out.append(piece('c8XXVIII', '8-XXVIII (H = 1, k = 1, between the corner slopes 1/2 and 2)', 'Octahedra.pent7II 1', 'Octahedra.pent7II', P28,
                 '!₂[(1 : ℝ), -(1 : ℝ), 1]', '(1 : ℝ) / 2 - 5 / 8 * (1 : ℝ)', (R(1), R(-1), R(1)), R(-1, 8),
                 'Octahedra.goldberg8XXVIII 1 1', (18, '11213-(12)')))
hdr = '''import Gaps36CutRat
/-!
# Lean gaps Parts III-VI (29 Dec 2026): Part IV, faces of the pieces cut by a free plane, at the stated members

The pieces 8-I-s, 8-I-s-0, 8-II-s, 8-II-s-0, 8-VII-1, 8-VII-2, 8-VII-3, 8-XXVIII and 8-XXIX are parts of a solid cut by a plane that may
turn about an axis or a centre; their face-vertex formula holds on a stretch of positions of the plane (Part IV, Sections
4.1, 4.4, 4.7), so there is no one formula for the family. Here, at one member on each stretch: the parent is a rational
hull, the cut is the hull of the listed corners (`ratHull_cut`), and its faces, edges and formula are Goldberg's printed
ones (`faceData_of_rat`), stated for the entry's own definitions. Generated by `gen_cuts.py`. With Claude (Anthropic).
-/
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false

namespace GoldbergRevisited
open Set

'''
sys.stdout.write(hdr + ''.join(out) + 'end GoldbergRevisited\n')
