"""Part IV Lean (17 Dec 2026): generate GoldbergRevisited/P4TruncOct.lean, the four sixths of the truncated octahedron
(8-XVIII, 8-XIX, 8-XXVII: three planes through the 3-fold axis; 8-XXXI: 120-degree wedges halved by x + y + z = 0), each as
truncOct ∩ C with C a cone of three half-spaces through 0, proved to fill space by fillsSpace_inter_of_cover (Part III,
Hepta7XXII). The generator finds, exactly (Fractions): the six parts (sign regions), a signed permutation tau_k with
tau_k(first) = part k (a symmetry of the truncated octahedron), the case split for the cover (signs of all boundary forms; in each
cell a k with cell ⊆ tau_k C, by vertices of the cell cut by a box), and for each pair a separating plane. Lean then checks all of it.
With Claude (Anthropic)."""
import itertools, sys
src = open(__file__.replace('gen_lean_to.py', 'exact_parts.py')).read(); exec(src[:src.index('h = Fr(1, 2)')])
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
BOX = [((s * (i == 0), s * (i == 1), s * (i == 2)), 1) for i in range(3) for s in (1, -1)]
def cone_H(forms): return [(tuple(-x for x in f), 0) for f in forms]          # f.x >= 0
def verts(forms): return polytope(BOX + cone_H(forms))
def inside(forms, g): return all(dot(g, v) >= 0 for v in verts(forms))        # cone(forms) ⊆ {g.x >= 0}
def matrix(g):   # act(g, v)_i = s_i v_{p_i}
    p, s = g; return [[s[i] if j == p[i] else 0 for j in range(3)] for i in range(3)]
def apply_m(M, v): return tuple(sum(M[i][j] * v[j] for j in range(3)) for i in range(3))
def inv(M): return [[M[j][i] for j in range(3)] for i in range(3)]
def img_form(M, f): return apply_m(M, f)     # (M f).x >= 0 describes M(cone) for orthogonal M
def setup(name, cones):
    # the six parts are given (cones); C = cones[0]; find a TO symmetry tau_k with tau_k(TO ∩ C) = TO ∩ cones[k]
    C = cones[0]
    V0 = polytope(TO); vol0 = volume(V0, faces(V0, TO))
    first = polytope(TO + cone_H(C)); F1 = faces(first, TO + cone_H(C))
    tot = sum(volume(polytope(TO + cone_H(K)), faces(polytope(TO + cone_H(K)), TO + cone_H(K))) for K in cones)
    assert tot == vol0, (name, tot, vol0)
    chosen = []
    for K in cones:
        target = frozenset(polytope(TO + cone_H(K)))
        M = next((matrix(g) for g in SYM if frozenset(apply_m(matrix(g), v) for v in first) == target), None)
        assert M is not None, name
        chosen.append(M)
    forms_all = []
    for M in chosen:
        for f in C:
            h = img_form(M, f); g_ = tuple(-x for x in h)
            if h not in forms_all and g_ not in forms_all: forms_all.append(h)
    def sep(Ma, Mb):
        A = [img_form(Ma, f) for f in C]; B = [img_form(Mb, f) for f in C]
        for N in forms_all:
            for sgn in (1, -1):
                Nn = tuple(sgn * x for x in N)
                if inside(A, tuple(-x for x in Nn)) and inside(B, Nn): return Nn
        return None
    # cut forms for the cover = distinct boundary forms of the chosen images
    cuts = []
    for M in chosen:
        for f in C:
            h = img_form(M, f)
            if h not in cuts and tuple(-x for x in h) not in cuts: cuts.append(h)
    cells = []
    for sg in itertools.product((1, -1), repeat=len(cuts)):
        cf = [tuple(s * x for x in h) for s, h in zip(sg, cuts)]
        k = next((k for k, M in enumerate(chosen) if all(inside(cf, img_form(M, f)) for f in C)), None)
        assert k is not None, (name, sg)
        cells.append(k)
    seps = {(a, b): sep(chosen[a], chosen[b]) for a in range(6) for b in range(6) if a != b}
    assert all(v is not None for v in seps.values()), name
    return dict(name=name, C=C, M=chosen, cuts=cuts, cells=cells, seps=seps, sig=signature(first, F1))
ax = (1, 1, 1)
def wedges31():
    start = (1, -1, 0); dirs = [start, (start[2], start[0], start[1]), (start[1], start[2], start[0])]
    out = []
    for j in range(3):
        u, v = dirs[j], dirs[(j + 1) % 3]
        na, nb = cross(ax, u), cross(v, ax)
        if dot(na, v) < 0: na, nb = cross(u, ax), cross(ax, v)
        for s_ in (1, -1): out.append([na, nb, tuple(s_ * x for x in ax)])
    return out
def sixths(planes):   # the sign regions with positive volume, in the order of exact_parts
    out = []
    for sg in itertools.product((1, -1), repeat=3):
        C = [tuple(s * x for x in n) for s, n in zip(sg, planes)]
        V = polytope(TO + cone_H(C))
        if len(V) >= 4 and volume(V, faces(V, TO + cone_H(C))) > 0: out.append(C)
    return out
pieces = [('XVIII', sixths([(1, 2, -1), (-1, 1, -2), (-2, -1, -1)]), '1214-28'), ('XIX', sixths([(0, 1, -1), (-1, 0, -1), (-1, -1, 0)]), '440-(12)'),
          ('XXVII', sixths([(-3, -1, -2), (-2, -3, 1), (1, -2, 3)]), '341-1(10)'), ('XXXI', wedges31(), '161-28')]
data = []
for nm, C, gold in pieces:
    d = setup(nm, C); assert d['sig'].endswith(gold), (nm, d['sig']); data.append(d)
    print(nm, d['sig'], 'motions', len(d['M']), 'cuts', len(d['cuts']), 'cells', len(d['cells']), file=sys.stderr)
# ---------------- Lean
L = []; w = L.append
num = lambda x: str(x) if x >= 0 else f'({x})'
vec = lambda v: '!₂[' + ', '.join(str(x) for x in v) + ']'
w('module\n\npublic import GoldbergRevisited.Hepta7XXII\n\n@[expose] public section\n')
w('/-!\n# Goldberg\'s 8-XVIII, 8-XIX, 8-XXVII, 8-XXXI (sixths of the truncated octahedron) fill space\n')
w('M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XVIII, 8-XIX, 8-XXXI "one-sixth of the')
w('truncated octahedron 14-I", 8-XXVII "one-sixth of the hexagonal prism ... one-sixth of 14-I". Each piece is `truncOct ∩ C`, `C` a')
w('cone of three half-spaces through the centre: for 8-XVIII, 8-XIX, 8-XXVII a 60-degree sector about the 3-fold axis (1,1,1)')
w('between two of three planes through it; for 8-XXXI the 120-degree wedge between the half-planes from the axis toward (1,-1,0)')
w('and (0,1,-1), halved by x + y + z = 0. Six signed permutations (symmetries of the truncated octahedron) carry `C` onto six')
w('cones that cover space with disjoint interiors, so `fillsSpace_inter_of_cover` applies (generated by')
w('`scripts/gen_lean_to.py` of the Part IV study; the exact check of the shapes is `exact_parts.py`, `exact_wedges.py`).\n-/\n')
w('namespace GoldbergRevisited\n\nopen Set MeasureTheory\n')
def key(M): return tuple(tuple(r) for r in M)
for d in data:
    nm = d['name']; P = f'p4{nm}'
    mats = {}
    for M in d['M'] + [inv(M) for M in d['M']]:
        mats.setdefault(key(M), f'{P}m{len(mats)}')
    for K, mn in mats.items():
        M = [list(r) for r in K]
        coord = lambda i: ' + '.join(f'{"" if M[i][j] == 1 else "-"}z {j}' for j in range(3) if M[i][j]).replace('+ -', '- ')
        coordp = lambda i, abc: [f'{"" if M[i][j] == 1 else "-"}{abc[j]}' for j in range(3) if M[i][j]][0]
        w(f'def {mn} : Fin 3 → Fin 3 → ℝ := ![' + ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in M) + ']\n')
        w(f'theorem {mn}_ortho : OrthoR {mn} := by\n  simp only [OrthoR, {mn}]; norm_num\n')
        w(f'theorem {mn}_apply (z : Space) : isoR {mn} {mn}_ortho 0 z = !₂[{coord(0)}, {coord(1)}, {coord(2)}] := by\n  ext i; fin_cases i <;> simp [isoR_coord, {mn}]\n')
        w(f'theorem {mn}_pt (a b c : ℝ) : isoR {mn} {mn}_ortho 0 !₂[a, b, c] = !₂[{coordp(0, "abc")}, {coordp(1, "abc")}, {coordp(2, "abc")}] := by\n  rw [{mn}_apply]; ext i; fin_cases i <;> simp\n')
        w(f'set_option maxHeartbeats 4000000 in\ntheorem {mn}_sub : isoR {mn} {mn}_ortho 0 \'\' truncOct ⊆ truncOct := by\n  rw [truncOct, image_hull]\n  apply convexHull_min _ (convex_convexHull ℝ _)\n  rintro _ ⟨v, hv, rfl⟩\n  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv\n  apply subset_convexHull\n  rcases hv with ' + ' | '.join(['rfl'] * 24) + f' <;> rw [{mn}_pt] <;> norm_num [toPts]\n')
    tn = [mats[key(M)] for M in d['M']]
    w(f'noncomputable def {P}tau : Fin 6 → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'isoR {m} {m}_ortho 0' for m in tn) + ']\n')
    w(f'theorem {P}tau_sub : ∀ j, {P}tau j \'\' truncOct ⊆ truncOct := by\n  intro j; fin_cases j\n  exacts [' + ', '.join(f'{m}_sub' for m in tn) + ']\n')
    C = d['C']
    w(f'/-- the cone of Goldberg\'s 8-{nm} -/\ndef {P}cone : Set Space :=\n  ' + ' ∩ '.join(f'{{z | 0 ≤ inner ℝ ({vec(f)} : Space) z}}' for f in C) + '\n')
    w(f'theorem isClosed_{P}cone : IsClosed {P}cone :=\n  ((isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))).inter\n    (isClosed_le continuous_const (by fun_prop))\n')
    w(f'theorem convex_{P}cone : Convex ℝ {P}cone :=\n  ((convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)).inter\n    (convex_halfSpace_ge (isLinearMap_inner _) 0)\n')
    w(f'/-- **Goldberg\'s 8-{nm}**: the part of the truncated octahedron in the cone -/\ndef goldberg8{nm} : Set Space := truncOct ∩ {P}cone\n')
    w(f'theorem {P}tau_disj : Pairwise fun j k => Disjoint (interior ({P}tau j \'\' {P}cone)) (interior ({P}tau k \'\' {P}cone)) := by\n  intro j k hjk\n  fin_cases j <;> fin_cases k\n')
    for a in range(6):
        for b in range(6):
            if a == b: w('  · exact absurd rfl hjk'); continue
            N = d['seps'][(a, b)]; i0 = next(i for i in range(3) if N[i] != 0)
            w(f'  · refine disjoint_interior_of_sides (N := {vec(N)}) (ne_zero_of_coord {i0} (by simp)) (c := 0) ?_ ?_')
            for side, m in (('le', tn[a]), ('ge', tn[b])):
                w('    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩\n      simp only [mem_setOf_eq, inner3] at h1 h2 h3')
                w(f'      change {"inner ℝ _ (isoR " + m + " " + m + "_ortho 0 c) ≤ 0" if side == "le" else "0 ≤ inner ℝ _ (isoR " + m + " " + m + "_ortho 0 c)"}')
                w(f'      rw [{m}_apply]\n      simp [inner3] at h1 h2 h3 ⊢; nlinarith')
    w('')
    cuts = d['cuts']
    w(f'theorem {P}tau_cover : ∀ z ∈ truncOct, ∃ j, ∃ c ∈ truncOct ∩ {P}cone, {P}tau j c = z := by\n  intro z hz')
    w('  ' + ' <;> '.join(f'rcases le_total 0 ({num(h[0])} * z 0 + {num(h[1])} * z 1 + {num(h[2])} * z 2) with h{i} | h{i}' for i, h in enumerate(cuts)))
    for k in d['cells']:
        Mk = d['M'][k]; mk = tn[k]; mi = mats[key(inv(Mk))]
        w(f'  · refine ⟨{k}, isoR {mi} {mi}_ortho 0 z, ⟨{mi}_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩')
        w(f'    · simp only [{P}cone, mem_inter_iff, mem_setOf_eq, {mi}_apply]\n      simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith')
        w(f'    · show isoR {mk} {mk}_ortho 0 (isoR {mi} {mi}_ortho 0 z) = z\n      rw [{mi}_apply, {mk}_apply]; ext i; fin_cases i <;> simp')
    w(f'\n/-- **Goldberg\'s 8-{nm} fills space** -/\ntheorem goldberg8{nm}_fillsSpace : FillsSpace goldberg8{nm} :=\n  fillsSpace_inter_of_cover truncOct_fillsSpace\n    (by rw [truncOct, toPts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))\n    (by rw [truncOct]; exact convex_convexHull ℝ _) isClosed_{P}cone convex_{P}cone {P}tau {P}tau_sub {P}tau_cover {P}tau_disj\n')
w('end GoldbergRevisited')
open(sys.argv[1] if len(sys.argv) > 1 else 'P4TruncOct.lean', 'w').write('\n'.join(L) + '\n')
