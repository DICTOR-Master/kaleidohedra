#!/usr/bin/env python3
"""Area 3 Lean (29 Dec 2026): Goldberg's rows (corners, faces, edges, faces by corners, corners by faces) in Lean for the
cut pieces and the certificate cells: one generated file lean/Area3Row<piece>.lean per piece.

Each piece is proved equal to the convex hull of its listed corners: a parent (the truncated octahedron, 16-I, or a
certificate cell) cut by planes, one plane at a time (`hull_cut` of the Part IV library, the method of that library's own
generator of cut pieces); then `faceData_of_slack` (Part IV library) gives `Octahedra.FaceData` from the corners, the face
planes, the incidences and the slacks. All data are computed here in exact arithmetic (Fractions). The rows found are
compared with the printed rows (results/area3_rows.out of this study).

Run on the compute host (never on the interface machine):  python3 area3_gen_rows.py [piece ...]
The parents' corner lists are read from the built library (AREA3_LIB, default ~/lean/goldberg-revisited-part7-lean) and
from the Area3 files next to this script (../lean). With Claude (Anthropic).
"""
import re, itertools, os, sys
from fractions import Fraction as R
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.environ.get('AREA3_LIB', os.path.expanduser('~/lean/goldberg-revisited-part7-lean')) + '/GoldbergRevisited/'
LEAN = os.path.join(HERE, '..', 'lean')
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def ev(e): return eval(re.sub(r'\d+', lambda m: f'R({m.group()})', e), {'R': R})
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
vec = lambda v: '!₂[' + ', '.join(fr(x) for x in v) + ']'
def lib_pts(fname, name, pat=r'!₂\[([^\]]*)\]', root=LIB):
    S = open(root + fname).read()
    m = re.search(r'^def ' + name + r'\b[^\n]*:=\s*(.*?)\n\s*\n', S, re.M | re.S)
    return [tuple(ev(c) for c in p.split(',')) for p in re.findall(pat, m.group(1))]
def prim(n, d):
    den = 1
    for x in list(n) + [d]: den = den * x.denominator // __import__('math').gcd(den, x.denominator)
    m = [int(x * den) for x in list(n) + [d]]; g = 0
    for x in m[:3]: g = __import__('math').gcd(g, abs(x))
    return tuple(R(x, g) for x in m[:3]), R(m[3], g)
def data(P):
    planes = {}
    for a, b, c in itertools.combinations(P, 3):
        n = cr(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); sd = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in sd): pass
        elif all(x >= 0 for x in sd): n, d = tuple(-x for x in n), -d
        else: continue
        key = prim(n, d)
        planes[key] = frozenset(i for i, p in enumerate(P) if dot(key[0], p) == key[1])
    N = sorted(planes); I = [[i in planes[k] for k in N] for i in range(len(P))]
    return N, I
def vertices(Cn):
    Cn = list(dict.fromkeys(Cn)); N, I = data(Cn)
    return [c for c, r in zip(Cn, I) if sum(r) >= 3]
def edges(P):
    N, I = data(P)
    return [(i, j) for i, j in itertools.combinations(range(len(P)), 2) if sum(1 for k in range(len(N)) if I[i][k] and I[j][k]) >= 2]
def conv3(x, U, idx):
    for k in idx:
        if U[k] == x: return (k, k, k, R(1), R(0), R(0))
    for a, b in itertools.combinations(idx, 2):
        e = sub(U[b], U[a]); w = sub(x, U[a])
        if not any(cr(e, w)):
            s = dot(w, e) / dot(e, e)
            if 0 <= s <= 1: return (a, b, b, 1 - s, s, R(0))
    for a, b, c in itertools.combinations(idx, 3):
        e, f, w = sub(U[b], U[a]), sub(U[c], U[a]), sub(x, U[a]); n = cr(e, f)
        if not any(n) or dot(w, n) != 0: continue
        s = dot(cr(w, f), n) / dot(n, n); r = dot(cr(e, w), n) / dot(n, n)
        if s >= 0 and r >= 0 and s + r <= 1: return (a, b, c, 1 - s - r, s, r)
    raise AssertionError(('no certificate', x))
def fmt(Cn): return ''.join(str(Cn[k]) if Cn[k] < 10 else f'({Cn[k]})' for k in range(max(Cn), 2, -1))
class Mod:
    def __init__(self, name): self.name, self.out, self.nd = name, [], 0
    def W(self, s): self.out.append(s)
    def newdef(self, V):
        nm = f'rv{self.name}_{self.nd}'; self.nd += 1
        self.W(f'noncomputable def {nm} : Fin {len(V)} → Space := ![' + ', '.join(vec(v) for v in V) + ']\n'); return nm
    def step(self, Vn, V, cut):
        """one cut of the hull of V (Lean name Vn): (name of U, U, name of the step theorem)"""
        sense, n0 = cut; ns = '!₂[' + ', '.join(str(x) for x in n0) + ']'; d = R(0); ds = '0'
        n0 = tuple(R(x) for x in n0); n = tuple(-x for x in n0) if sense == 'ge' else n0
        nL = f'(-({ns} : Space))' if sense == 'ge' else f'({ns} : Space)'
        f = [dot(n, v) for v in V]; below = [x <= d for x in f]
        E = edges(V); cross = {}
        for i, j in itertools.product(range(len(V)), repeat=2):
            if below[i] and not below[j]:
                t = (d - f[i]) / (f[j] - f[i]); cross[(i, j)] = (t, tuple((1 - t) * a + t * b for a, b in zip(V[i], V[j])))
        cand = [V[i] for i in range(len(V)) if below[i]] + sorted(cross[p][1] for p in cross if p in E or (p[1], p[0]) in E)
        U = vertices(cand)
        assert all(dot(n, u) <= d for u in U)
        Un = self.newdef(U); nU = len(U)
        onp = [k for k in range(nU) if dot(n, U[k]) == d]
        sm = f'[{Vn}, {Un}, lin3_apply, lin3_neg]'
        vq = f'(by ext c; fin_cases c <;> norm_num [{Vn}, {Un}])'
        L = []
        for k, u in enumerate(U):
            i, j, t = next(((i, i, R(0)) for i in range(len(V)) if V[i] == u), None) or next((i, j, t) for (i, j), (t, x) in sorted(cross.items()) if x == u)
            L.append(f'    · exact ⟨mem_hull_two {Vn} {i} {j} {fr(t)} (by norm_num) (by norm_num) {vq}, by norm_num {sm}⟩')
        hU = '\n'.join(L); L = []
        for i, v in enumerate(V):
            if not below[i]: L.append('    · intro h; exact absurd h (by decide)'); continue
            k1, k2, k3, w1, w2, w3 = conv3(v, U, range(nU))
            L.append(f'    · intro _; exact mem_hull_three {Un} {k1} {k2} {k3} {fr(w1)} {fr(w2)} {fr(w3)} (by norm_num) (by norm_num) (by norm_num) (by norm_num) {vq}')
        hK = '\n'.join(L); L = []
        for (i, j), (t, x) in sorted(cross.items()):
            k1, k2, k3, w1, w2, w3 = conv3(x, U, onp)
            L.append(f'    · exact cross_mem {Vn} {Un} {nL} {fr(d)} {i} {j} {k1} {k2} {k3} {fr(w1)} {fr(w2)} {fr(w3)} {fr(t)} (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num {sm}) (by norm_num {sm}) {vq}')
        hC = '\n'.join(L)
        bl = '![' + ', '.join('true' if b else 'false' for b in below) + ']'
        sn = f'rs{self.name}_{self.nd - 1}'
        if sense == 'le':
            stmt = f'convexHull ℝ (Set.range {Vn}) ∩ {{z | inner ℝ ({ns} : Space) z ≤ {ds}}} = convexHull ℝ (Set.range {Un})'
            wrap = f'hull_cut_le {Vn} {Un} _ _'
        else:
            stmt = f'convexHull ℝ (Set.range {Vn}) ∩ {{z | 0 ≤ inner ℝ ({ns} : Space) z}} = convexHull ℝ (Set.range {Un})'
            wrap = f'hull_cut_ge {Vn} {Un} _'
        tail = ('''  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
''' + hC) if cross else '  · intro i j hi hj\n    fin_cases i <;> fin_cases j <;> first | exact absurd hi (by decide) | exact absurd hj (by decide)'
        self.W(f'''set_option maxHeartbeats 8000000 in
/-- {len(V)} corners cut by `{ns} · z {'≥' if sense == 'ge' else '≤'} {ds}`: {nU} corners ({len(cross)} crossing segments) -/
theorem {sn} : {stmt} := by
  refine {wrap} (hull_cut {Vn} {Un} {nL} {fr(d)} {bl} ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num {sm}
  · intro i; fin_cases i <;> norm_num {sm}
  · intro k; fin_cases k
{hU}
  · intro i; fin_cases i
{hK}
{tail}
''')
        return Un, U, sn
    def facedata(self, thm, doc, lean_set, hullthm, P):
        N, I = data(P); nv, nf = len(P), len(N)
        assert all(sum(I[i]) >= 3 for i in range(nv)), 'a point is not a vertex'
        E = sum(1 for j, k in itertools.combinations(range(nf), 2) if sum(1 for i in range(nv) if I[i][j] and I[i][k]) >= 2)
        fs = Counter(sum(I[i][j] for i in range(nv)) for j in range(nf)); vs = Counter(sum(I[i]) for i in range(nv))
        form = f'{fmt(fs)}-{fmt(vs)}'; assert nv - E + nf == 2
        fsl = [(k, fs[k]) for k in range(max(fs), 2, -1)]; vsl = [(k, vs[k]) for k in range(max(vs), 2, -1)]
        Sl = [[c - dot(n, v) for (n, c) in N] for v in P]
        Wt = []
        for j in range(nf):
            on = [i for i in range(nv) if I[i][j]]; got = None
            for a_, b_, c_ in itertools.permutations(on, 3):
                j1 = [k for k in range(nf) if I[a_][k] and I[b_][k] and not I[c_][k]]; j2 = [k for k in range(nf) if I[a_][k] and not I[b_][k]]
                if j1 and j2: got = (a_, b_, c_, j1[0], j2[0]); break
            assert got, j; Wt.append(got)
        bl = lambda x: 'true' if x else 'false'
        out = ['set_option maxHeartbeats 8000000 in', f'/-- {doc}: {nv} corners, {nf} faces, {E} edges, formula {form} -/',
               f'theorem {thm} :\n    Octahedra.FaceData ({lean_set}) {nv} {nf} {E} {fsl} {vsl} := by',
               '  refine faceData_of_slack ![' + ', '.join(vec(v) for v in P) + ']\n    ![' + ', '.join(f'({vec(n)}, {fr(c)})' for n, c in N) + ']\n    ![' +
               ', '.join('![' + ', '.join(bl(x) for x in r) + ']' for r in I) + ']\n    ![' + ', '.join('![' + ', '.join(fr(s) for s in r) + ']' for r in Sl) + ']\n    ![' +
               ', '.join('(' + ', '.join(map(str, w)) + ')' for w in Wt) + f'] {hullthm} ?_ (by decide) (by decide) (by decide) (by decide)',
               '  intro i j\n  fin_cases i <;> fin_cases j']
        for i in range(nv):
            for j in range(nf):
                s = Sl[i][j]; n, c = N[j]
                out.append(f'  · show inner ℝ ({vec(n)} : Space) ({vec(P[i])} : Space) + {fr(s)} = {fr(c)} ∧ (0:ℝ) ' + ('= 0' if s == 0 else f'< {fr(s)}'))
                out.append('    exact ⟨by rw [inner3v]; norm_num, ' + ('rfl' if s == 0 else 'by norm_num') + '⟩')
        self.W('\n'.join(out) + f'\n\n#print axioms {thm}\n')
        return (nv, nf, E, fsl, vsl, form)

HEAD = '''import {imp}
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of {sym} in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. {what}
The piece is proved equal to the convex hull of its listed corners (`{hull}`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`{thm}`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

'''
TO = lib_pts('Hepta7XXII.lean', 'toPts'); C16 = lib_pts('P4Cell16.lean', 'cell16Pts')
def q3(fname, name): return lib_pts(fname, name, r'!\[([^\]]*)\]', LEAN + '/')
PARENT = {'TO': (TO, 'truncOct', 'simp only [truncOct, toPts, {V}, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]', 'Area3Instances'),
          'C16': (C16, 'cell16', 'simp only [cell16, cell16Pts, {V}, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]', 'Area3Instances')}
for key, f, cn, cell in (('14IV', 'Area3Cell14', 'c14', 'cell14IV'), ('14V', 'Area3Layers14V', 'c14v', 'cell14V'), ('14V0', 'Area3Layers14V', 'c14v0', 'cell14V0'),
                         ('13II', 'Area3Layers13II', 'c13ii', 'cell13II'), ('13II0', 'Area3Layers13II', 'c13ii0', 'cell13II0')):
    PARENT[key] = (q3(f + '.lean', cn + 'Corners'), cell,
                   f'rw [{cell}, Cert.piece, hullL]; congr 1\n  simp only [{cn}Cert, {cn}Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, {{V}}, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]\n  norm_num', f)
# name, symbol, parent, kind, cuts (sense, normal), Lean set, cone lemma, printed (faces, edges, formula), frame image
def half(n): return ('half', [('le', n)])
PIECES = [
 ('12VIII', '12-VIII', 'TO', [('le', (0, 1, 3))], 'truncOct ∩ {z | inner ℝ (!₂[0, 1, 3] : Space) z ≤ 0}', None, (12, 30, '104151-(20)'), False, 'The half of the truncated octahedron of `area3_12VIII`.'),
 ('10XXII', '10-XXII', 'TO', [('le', (1, 2, 2))], 'truncOct ∩ {z | inner ℝ (!₂[1, 2, 2] : Space) z ≤ 0}', None, (10, 24, '3250-(16)'), False, 'The half of the truncated octahedron of `area3_10XXII`.'),
 ('10XXVI', '10-XXVI', 'TO', [('le', (0, 0, 1))], 'truncOct ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0}', None, (10, 24, '104014-(16)'), False, 'The half of the truncated octahedron of `area3_10XXVI`.'),
 ('13V', '13-V', 'C16', [('le', (0, 1, -2))], 'cell16 ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0}', None, (13, 27, '110227-6(10)'), False, 'The half of 16-I of `area3_13V`.'),
 ('10XIX', '10-XIX', 'TO', [('ge', (0, 1, -1)), ('le', (1, -1, 0))], 'truncOct ∩ p7cone 0 1 (-1)', 'p7', (10, 24, '1630-(16)'), False, 'The third of the truncated octahedron of `area3_10XIX`.'),
 ('12IX', '12-IX', 'C16', [('ge', ('-1/2', '-3/2', 2)), ('le', ('-3/2', 2, '-1/2'))], 'cell16 ∩ p7cone (-1/2) (-3/2) 2', 'p7', (12, 25, '3135-5(10)'), False, 'The third of 16-I of `area3_12IX` at `t = 1/6` (one member of the family; the row holds on a range of `t`).'),
 ('10XVIII', '10-XVIII', 'TO', [('le', (0, 1, -1)), ('le', (1, 0, -1)), ('le', (1, 1, 0))], 'truncOct ∩ orbitCone a3u4', 'a3u4', (10, 24, '1630-(16)'), False, 'The quarter of the truncated octahedron of `area3_10XVIII`.'),
 ('10VI', '10-VI', 'C16', [('le', (1, -1, 0)), ('le', (1, 0, -1)), ('le', (1, 0, 0)), ('le', (1, 1, 0)), ('le', (1, 0, 1))], 'cell16 ∩ orbitCone a3u6', 'a3u6', (10, 19, '244-56'), False, 'The sixth of 16-I of `area3_10VI`.'),
 ('6XII', '6-XII', 'TO', [('le', (1, -1, 0)), ('le', (-1, -1, 0)), ('le', (0, 1, -1))], 'truncOct ∩ orbitCone vtx24', 'vtx24', (6, 12, '60-8'), False, 'The 24th part of the truncated octahedron of `area3_6XII`.'),
 ('14IV', '14-IV', '14IV', [], 'cell14IV', None, (14, 36, '8060-(24)'), True, 'The certificate cell of `area3_14IV`.'),
 ('13IV', '13-IV', '14IV', [('le', (7, 5, 0))], 'cell14IV ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0}', None, (13, 33, '10022224-(22)'), True, 'The central half of the certificate cell, of `area3_13IV`.'),
 ('14V', '14-V', '14V', [], 'cell14V', None, (14, 36, '6440-(24)'), True, 'The certificate cell of `area3_14V`.'),
 ('14V0', '14-V-0', '14V0', [], 'cell14V0', None, (14, 30, '4064-6(12)'), True, 'The certificate cell of `area3_14V0_image`.'),
 ('13II', '13-II', '13II', [], 'cell13II', None, (13, 30, '2470-3(16)'), True, 'The certificate cell of `area3_13II`.'),
 ('13II0', '13-II-0', '13II0', [], 'cell13II0', None, (13, 27, '2092-6(10)'), True, 'The certificate cell of `area3_13II0_image`.'),
]
def cone_lemma(nm, par, lean_set, kind, cuts):
    hs = lambda c: f'{{z | inner ℝ (!₂[{", ".join(str(x) for x in c[1])}] : Space) z ≤ 0}}' if c[0] == 'le' else f'{{z | 0 ≤ inner ℝ (!₂[{", ".join(str(x) for x in c[1])}] : Space) z}}'
    rhs = par
    for c in cuts: rhs = f'{rhs} ∩ {hs(c)}'
    k = len(cuts); pat = ', '.join(f'h{i}' for i in range(1, k + 1)); hol = ', '.join('?_' for _ in range(k))
    if kind == 'p7':
        return f'theorem rc{nm} : {lean_set} = {rhs} := by\n  simp only [p7cone, ← inter_assoc]\n'
    if kind == 'vtx24':
        return f'theorem rc{nm} : {lean_set} = {rhs} := by\n  rw [orbitCone_vtx24]\n  ext z\n  simp only [mem_inter_iff, mem_ofPred_eq, inner3, and_assoc]\n  simp\n'
    m = {'a3u4': 4, 'a3u6': 6}[kind]; hc = ' '.join(f'c{i}' for i in range(1, m)); nest = 'h'
    for i in range(1, k + 1): nest = f'⟨{nest}, h{i}⟩'
    hole = 'h'
    for i in range(1, k + 1): hole = f'⟨{hole}, ?_⟩'
    hh = ' '.join(f'h{i}' for i in range(1, k + 1))
    return (f'theorem rc{nm} : {lean_set} = {rhs} := by\n  ext z\n  constructor\n  · rintro ⟨h, hc⟩\n'
            + ''.join(f'    have c{i} := hc {i}\n' for i in range(1, m)) +
            f'    simp only [{kind}, inner3] at {hc}\n    simp at {hc}\n'
            f'    refine {hole} <;> (show inner ℝ _ z ≤ 0; rw [inner3]; simp; linarith)\n'
            f'  · rintro {nest}\n    simp only [mem_ofPred_eq, inner3] at {hh}\n    simp at {hh}\n    refine ⟨h, fun k => ?_⟩\n'
            f'    fin_cases k <;> simp [{kind}, inner3] <;> linarith\n')
def build(p):
    nm, sym, par, cuts, lean_set, kind, printed, frame, what = p
    V, pname, pproof, imp = PARENT[par]; M = Mod(nm)
    if kind == 'vtx24': imp = 'Area3XII'
    thm = f'area3_{nm}_row'; hull = f'area3_{nm}_hull'
    Vn = M.newdef(V)
    M.W(f'theorem rp{nm} : {pname} = convexHull ℝ (Set.range {Vn}) := by\n  ' + pproof.format(V=Vn) + '\n')
    rws = [f'rp{nm}']
    for c in cuts:
        c = (c[0], tuple(c[1])); Vn, V, sn = M.step(Vn, [tuple(R(x) for x in v) for v in V], (c[0], c[1])); rws.append(sn)
    if kind: M.W(cone_lemma(nm, pname, lean_set, kind, cuts)); rws = [f'rc{nm}'] + rws
    M.W(f'/-- {sym}: the piece is the hull of its {len(V)} corners -/\ntheorem {hull} : {lean_set} = convexHull ℝ (Set.range {Vn}) := by\n  rw [{", ".join(rws)}]\n')
    row = M.facedata(thm + ('_frame' if frame else ''), f"**Goldberg's row of {sym}**" + (' (the cell in the frame of the layers)' if frame else ''), lean_set, f'({hull}.trans rfl)', V)
    if frame:
        M.W(f"/-- **Goldberg's row of {sym}**: the true cell, the image by `hexF` -/\ntheorem {thm} :\n    Octahedra.FaceData (hexF '' ({lean_set})) {row[0]} {row[1]} {row[2]} {row[3]} {row[4]} :=\n"
            f'  faceData_image {thm}_frame hexF.toContinuousLinearEquiv\n\n#print axioms {thm}\n')
    if kind == 'vtx24':
        M.W(f"""/-- **the 24th part of the truncated octahedron is Part II's 6-XII**: the two sets are equal -/
theorem area3_6XII_eq : truncOct ∩ orbitCone vtx24 = goldberg6XII := by
  rw [{hull}]; unfold goldberg6XII; congr 1; ext z
  simp only [{Vn}, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union, mem_insert_iff, mem_singleton_iff]
  norm_num
  tauto

#print axioms area3_6XII_eq
""")
    ok = (row[1], row[2], row[5]) == printed
    open(os.path.join(LEAN, f'Area3Row{nm}.lean'), 'w').write(HEAD.format(imp=imp, sym=sym, what=what, hull=hull, thm=thm) + '\n'.join(M.out) + '\nend GoldbergRevisited\n')
    print(f'  {sym:9s} Area3Row{nm}.lean  corners {row[0]} faces {row[1]} edges {row[2]} formula {row[5]}; printed row {printed}: {"ok" if ok else "DIFFERS"}')
    return ok
if __name__ == '__main__':
    want = sys.argv[1:]; res = [build(p) for p in PIECES if not want or p[0] in want]
    print('FINAL ok' if res and all(res) else 'FINAL FAIL: a row differs from the printed row')
