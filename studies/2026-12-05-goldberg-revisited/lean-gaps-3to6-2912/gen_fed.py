"""Lean gaps Parts III-VI (29 Dec 2026): generate Gaps36FedA to F.lean: Federico's symmetry and complexity (spanning trees) of
the edge graph, from the incidence table of the exact solid, for the hexagonal prism of 8-II-s (F54), its half below the
critical slope (F54) and the halves at the critical slope of 8-II-s and 8-I-s (F74), the half 8-XXVIII (F46) and the gabled rhombohedron 8-VI (F58). Values asserted against p4fed.py's
method before any Lean is written. Usage: python3 gen_fed.py <outdir>. With Claude (Anthropic)."""
import sys, itertools
from fdlib import *
src = open(__file__.replace('gen_fed.py', 'gen_cuts.py')).read().split("out = []")[0]; exec(src)
def trees(n, E):
    L = [[R(0)] * n for _ in range(n)]
    for a, b in E: L[a][b] -= 1; L[b][a] -= 1; L[a][a] += 1; L[b][b] += 1
    M = [r[1:] for r in L[1:]]; m = len(M); det = R(1)
    for c in range(m):
        p = next(r for r in range(c, m) if M[r][c] != 0)
        if p != c: M[c], M[p] = M[p], M[c]; det = -det
        det *= M[c][c]
        for r in range(c + 1, m):
            f = M[r][c] / M[c][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return int(det)
def auts(n, E):
    adj = lambda a, b: (a, b) in E or (b, a) in E
    ms = [[]]
    for _ in range(n):
        ms = [m + [v] for m in ms for v in range(n) if v not in m and all(adj(i, len(m)) == adj(m[i], v) for i in range(len(m)))]
    return len(ms)
def block(name, P, hull, hulleq, doc, want):
    N, I = data(P); nv, nf = len(P), len(N)
    E = [(a, b) for a in range(nv) for b in range(nv) if a < b and sum(1 for j in range(nf) if I[a][j] and I[b][j]) >= 2]
    s, c = auts(nv, E), trees(nv, E); assert (len(E), s, c) == want, (name, len(E), s, c, want)
    Ns = '![' + ', '.join(f'({q3(n)}, {fr(d)})' for n, d in N) + ']'
    Is = '![' + ', '.join('![' + ', '.join('true' if x else 'false' for x in r) + ']' for r in I) + ']'
    return f'''/-- the corner-face table of {doc} -/
def {name}I : Fin {nv} → Fin {nf} → Bool := {Is}
theorem {name}_incidence : HasIncidence ({hull}) {name}I := by
  rw [show ({hull}) = _ from {hulleq}]
  exact hasIncidence_of_rat _ {Ns} {name}I (by decide +kernel) (by decide +kernel)
/-- **{doc}**: {len(E)} edges, symmetry {s}, {c} spanning trees -/
theorem {name}_federico : (edgesOf {name}I).length = {len(E)} ∧ autCount {nv} (edgesOf {name}I) = {s} ∧
    treeCount {nv} (edgesOf {name}I) = {c} := by decide +kernel

'''
P2 = [(R(a), R(b), R(c)) for a, b in [('-39/50', '24/25'), ('-1/2', '0'), ('-9/50', '44/25'), ('9/50', '44/25'), ('1/2', '0'), ('39/50', '24/25')] for c in (-1, 1)]
PG = [(R(a), R(b), R(c)) for c in (0, 1) for a, b in [(0, 0), (1, 0), (0, 1), (1, 1), ('1/2', 2), ('1/2', -1)]]
n2 = lambda r: (R(-44, 25), R(0), r)
U1 = clip(P2, n2(R(11, 5)), R(0))[0]; U0 = clip(P2, n2(R(858, 625)), R(0))[0]
G0 = clip(PG, (R(0), R(-1, 3), R(1)), R(1, 2) - R(1, 6))[0]
files = {'A': [('f8II', P2, 'Octahedra.p8IIsPrism', 'c8IIs_parent', 'the hexagonal prism of 8-II-s (Federico F54)', (18, 24, 8100))],
         'B': [('f8IIs', U1, 'Octahedra.goldberg8IIs 1 (11/5)', 'c8IIs_cut', 'the half 8-II-s below the critical slope (Federico F54)', (18, 24, 8100))],
         'C': [('f8IIs0', U0, 'Octahedra.goldberg8IIs 1 (858/625)', 'c8IIs0_cut', 'the half 8-II-s-0 at the critical slope (Federico F74)', (17, 4, 4680))],
         'D': [('f8Is0', G0, 'Octahedra.goldberg8Is (1/2) (1/2) 1 1 0 (-(1/3 : ℝ)) 1 ((1/2 : ℝ) - (1/3 : ℝ) / 2)', 'c8Is0_cut', 'the half 8-I-s-0 at the critical slope (Federico F74)', (17, 4, 4680))]}
PP = [(R(0), R(3, 8)), (R(-1, 4), R(5, 8)), (R(-9, 8), R(1, 2)), (R(-1), R(-3, 8)), (R(-1, 8), R(-1, 2))]
P28 = [(x, y, R(0)) for x, y in PP] + [(x, y, R(1)) for x, y in PP]
U28 = clip(P28, (R(1), R(-1), R(1)), R(-1, 8))[0]
PVI = [tuple(R(x) for x in c.split(',')) for c in "0,0,0;0,1,1;1/6,-1/3,1/2;1/6,2/3,3/2;1,0,1;1,1,0;1,1,2;1,2,1;4/3,11/6,1/2;2,1,1;2,2,2;7/3,11/6,3/2".split(';')]
files['E'] = [('f8XXVIII', U28, 'Octahedra.goldberg8XXVIII 1 1', 'c8XXVIII_cut', 'the half 8-XXVIII at H = 1, k = 1 (Federico F46)', (18, 1, 6235))]
files['F'] = [('f8VI', PVI, 'Octahedra.goldberg8VI', 'f8VI_hull', 'the gabled rhombohedron 8-VI, the member of the entry (Federico F58)', (18, 8, 8640))]
pre = {'F': f'''/-- corners of the gabled rhombohedron of the entry -/
def f8VIV : Fin 12 → Q3 := ![{', '.join(q3(c) for c in PVI)}]
theorem f8VI_hull : Octahedra.goldberg8VI = ratHull f8VIV := by
  rw [ratHull, show (fun i => toSp (f8VIV i)) = toSp ∘ f8VIV from rfl, Set.range_comp]
  simp only [Octahedra.goldberg8VI, Octahedra.gable, f8VIV, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union,
    Set.image_insert_eq, Set.image_singleton, Set.insert_union, toSp_vec]
  norm_num

'''}
# 8-VI: the count of the spanning trees in a file of its own (Gaps36FedG), to keep each run short
def split_trees(text, name, nv, c):
    i = text.index(f'theorem {name}_federico'); j = text.index(' ∧\n    treeCount', i)
    head = text[:j] + ' := by decide +kernel\n\n'
    return head, f'/-- **the gabled rhombohedron 8-VI**: {c} spanning trees -/\ntheorem {name}_trees : treeCountP {nv} (edgesOf {name}I) = {c} := by decide +kernel\n\n'
for k, bl in files.items():
    body = pre.get(k, '') + ''.join(block(*b) for b in bl)
    if k == 'F':
        body, trees = split_trees(body, 'f8VI', 12, 8640)
        open(f'{sys.argv[1]}/Gaps36FedG.lean', 'w').write('import Gaps36FedF\nimport Gaps36Graph2\n/-! Lean gaps Parts III-VI (29 Dec 2026): Federico numbers, file G (the spanning trees of 8-VI, counted edge by edge with `treeCountP`). Generated by `gen_fed.py`. With Claude (Anthropic). -/\nnamespace GoldbergRevisited\n\n' + trees + 'end GoldbergRevisited\n')
    open(f'{sys.argv[1]}/Gaps36Fed{k}.lean', 'w').write(f'''import Gaps36Graph
import Gaps36CutsP4
/-!
# Lean gaps Parts III-VI (29 Dec 2026): Federico numbers from the solid (Part IV, Section 4.1), file {k}

For each solid: its corner-face table is proved from the exact corners (`HasIncidence`), and the edge graph read from the
table has the number of edges, the symmetry and the number of spanning trees of the row of Federico's list that Goldberg
printed. The spanning trees are counted by enumeration in the kernel. Generated by `gen_fed.py`. With Claude (Anthropic).
-/
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false

namespace GoldbergRevisited

{body}end GoldbergRevisited
''')
