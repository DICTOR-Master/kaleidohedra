"""Lean gaps Parts III-VI (29 Dec 2026): generate Gaps36Cell13Id.lean: the entry's solid goldberg13I (a = 1/6, h^2 = 1/20) and goldberg13I0 (a = 1/8,
h^2 = 1/4) ARE the Dirichlet regions of the family (coordinates (x, y, z/h)). The chain: the box of the six translation neighbours, cut in
turn by the bisector planes of the other face neighbours (ratHull_cut), ends at the entry's 21 corners (asserted here before
any Lean is written). Usage: python3 gen_c13id.py 13I > Gaps36Cell13Id.lean; python3 gen_c13id.py 13I0 > Gaps36Cell13Id0.lean. With Claude (Anthropic)."""
import sys, itertools
from fdlib import *
exec(open(__file__.replace('gen_c13id.py', 'gen_cuts.py')).read().split("out = []")[0])
F = lambda s: R(s)
MEM = {'13I': dict(a=R(1, 6), D=R(1, 20), imp='GoldbergRevisited.P5C13b', solid='goldberg13I', piece='p5c13Cert_piece', cert='p5c13Cert', corners='p5c13Corners', ns='', title='13-I',
                   C="-13/80,27/80,0;-7/80,33/80,-1;-7/80,33/80,1;-3/50,3/100,0;0,0,-1/2;0,0,1/2;3/100,3/50,-1;3/100,3/50,1;3/50,-3/100,0;7/80,47/80,-1;7/80,47/80,1;13/80,53/80,0;27/80,13/80,-1;27/80,13/80,1;33/80,7/80,0;11/25,47/100,-1;11/25,47/100,1;47/100,14/25,0;1/2,1/2,-1/2;1/2,1/2,1/2;53/100,11/25,0"),
       '13I0': dict(a=R(1, 8), D=R(1, 4), imp='GoldbergRevisited.P5C130b', solid='goldberg13I0', piece='p5c130Cert_piece', cert='p5c130Cert', corners='p5c130Corners', ns='M130', title='13-I-0',
                    C="-1/3,1/6,0;-3/10,1/10,0;0,0,-1/2;0,0,1/2;0,1/2,-1;0,1/2,1;1/10,3/10,-1;1/10,3/10,1;1/6,1/3,-1;1/6,1/3,1;1/5,2/5,-1;1/5,2/5,1;3/10,-1/10,0;1/3,5/6,0;2/5,4/5,0;1/2,0,0;1/2,1/2,-1/2;1/2,1/2,1/2;3/5,1/5,0")}
MEM['14a'] = dict(a=R(1, 4), D=R(1, 20), free=True, ns='M14a', title='the member a = 1/4, h² = 1/20 (candidate for 14-VIII)', want=(24, 14, 36, '8060-(24)'))
MEM['14b'] = dict(a=R(5, 24), D=R(1, 10), free=True, ns='M14b', title='the member a = 5/24, h² = 1/10 (candidate for 14-VIII)', want=(24, 14, 36, '8060-(24)'))
MEM['12a'] = dict(a=R(1, 6), D=R(1, 2), free=True, ns='M12a', title='the member a = 1/6, h² = 1/2 (twelve faces)', want=(18, 12, 28, '4080-2(16)'))
MEM['12b'] = dict(a=R(1, 4), D=R(1, 4), free=True, ns='M12b', title='the member a = 1/4, h² = 1/4 (twelve rhombs)', want=(14, 12, 24, '(12)0-68'))
M = MEM[sys.argv[1]]
FREE = M.get('free', False)
ENTRY = [] if FREE else [tuple(F(x) for x in c.split(',')) for c in M['C'].split(';')]
a = M['a']; D = M['D']; p = (a, R(1, 2) - a, R(0))
TX = [a, a - R(1, 2), -a, R(1, 2) - a]; TY = [R(1, 2) - a, a, a - R(1, 2), -a]; PAR = [0, 1, 0, 1]
oq = lambda k, l, m, n: (l + TX[k], m + TY[k], R(PAR[k] + 2 * n))
qq = lambda v: v[0] ** 2 + v[1] ** 2 + v[2] ** 2 * D
bn = lambda o: (2 * (o[0] - p[0]), 2 * (o[1] - p[1]), o[2] * 2 * D); bd = lambda o: qq(o) - qq(p)
box = [(x, y, z) for x in (a - R(1, 2), a + R(1, 2)) for y in (p[1] - R(1, 2), p[1] + R(1, 2)) for z in (R(-1), R(1))]
cands = sorted(((k, l, m, n) for k in range(4) for l in range(-2, 3) for m in range(-2, 3) for n in range(-2, 3) if oq(k, l, m, n) != p),
               key=lambda i: qq(sub(oq(*i), p)))
cur = box; steps = []
for i in cands:
    o = oq(*i)
    if all(dot(bn(o), v) <= bd(o) for v in cur): continue
    U, src, kp, cw = clip(cur, bn(o), bd(o)); steps.append((i, cur, U, src, kp, cw)); cur = U
if FREE: ENTRY = list(cur)
assert set(cur) == set(ENTRY) and len(cur) == len(ENTRY), (len(cur), sorted(set(cur) ^ set(ENTRY)))
NC = len(ENTRY)
# the last step in the entry's order of corners
i, V, U, src, kp, cw = steps[-1]; ENTRY = list(U) if FREE else ENTRY; perm = [U.index(c) for c in ENTRY]; inv = {u: e for e, u in enumerate(perm)}
steps[-1] = (i, V, ENTRY, [src[u] for u in perm], {k: inv[v] for k, v in kp.items()}, {k: (inv[c[0]], inv[c[1]], inv[c[2]], c[3], c[4]) for k, c in cw.items()})
sys.stderr.write(f'neighbours beyond the box: {len(steps)}: {[s[0] for s in steps]}\n')
q3 = lambda v: '![' + ', '.join(fr(x) for x in v) + ']'
vec = lambda name, P, doc: f'/-- {doc} -/\ndef {name} : Fin {len(P)} → Q3 := ![{", ".join(q3(c) for c in P)}]\n'
out = [vec('c13U0', box, 'the corners of the box of the six translation neighbours')]
for j, (i, V, U, src, kp, cw) in enumerate(steps, 1):
    n_ = len(V); k, l, m, n = i
    srcs = '![' + ', '.join(f'({x}, {y}, {fr(t)})' for x, y, t in src) + ']'
    kps = '![' + ', '.join(str(kp.get(x, 0)) for x in range(n_)) + ']'
    cws = '![' + ', '.join('![' + ', '.join((lambda c: f'({c[0]}, {c[1]}, {c[2]}, {fr(c[3])}, {fr(c[4])})')(cw.get((x, y), (0, 0, 0, R(0), R(0)))) for y in range(n_)) + ']' for x in range(n_)) + ']'
    out.append(vec(f'c13U{j}', U, f'the corners after the cut by the bisector plane of the neighbour ({k}, {l}, {m}, {n})'))
    out.append(f'''theorem c13s{j} : ratHull c13U{j-1} ∩ {{z | inner ℝ (toSp (bn13 (oq13 {k} ({l}) ({m}) ({n})))) z ≤ ((bd13 (oq13 {k} ({l}) ({m}) ({n})) : ℚ) : ℝ)}} = ratHull c13U{j} :=
  ratHull_cut c13U{j-1} c13U{j} (bn13 (oq13 {k} ({l}) ({m}) ({n}))) (bd13 (oq13 {k} ({l}) ({m}) ({n})))
    {srcs}
    {kps}
    {cws}
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
''')
N = len(steps)
chain = '\n'.join(f'  have h{j} : x ∈ ratHull c13U{j} := by rw [← c13s{j}]; exact ⟨h{j-1}, hx {s[0][0]} ({s[0][1]}) ({s[0][2]}) ({s[0][3]})⟩' for j, s in enumerate(steps, 1))
lit = lambda x: fr(x) if x >= 0 else '-' + fr(-x)
doc = f"""/-!
# Lean gaps Parts III-VI (29 Dec 2026): the entry's {M['title']} is the Dirichlet region of the family at `a = {a}`, `h² = {D}`

`{M.get('solid', '')}` (Part V) is a hull of {NC} rational corners in the coordinates `(x, y, z/h)`. Here:

* `{M.get('solid', '')}_eq_C13`: it is the set `C13` of the points at least as near to `p = ({a}, {R(1,2)-a}, 0)` as to every other
  point of the orbit, in the metric `x² + y² + ({D}) z²` (the Euclidean metric of the true coordinates);
* `{M.get('solid', '')}_dirichlet`: for `h` with `h² = {D}`, `v ∈ {M.get('solid', '')} ↔ (v₀, v₁, h v₂) ∈ cell13 ({a}) h`.

Proof. `⊇`: `C13` lies in the box of the six translation neighbours (`C13_sub_box`), and the box cut in turn by the bisector
planes of {N} more neighbours is the hull of the entry's corners (`c13s1` to `c13s{N}`, each one `ratHull_cut`). `⊆`: every
corner is at least as near to `p` as to every orbit point: a finite check for the near ones (`chk13_ok`), an estimate for
the far ones (`tail13`). Generated by `gen_c13id.py {sys.argv[1]}` (which asserts that the chain ends at the entry's
corners).{' The names live in the namespace `' + M['ns'] + '`.' if M['ns'] else ''} With Claude (Anthropic).
-/"""
sub_ = {'@IMPORT@': M.get('imp', ''), '@TX@': q3(TX), '@TY@': q3(TY), '@A@': fr(a), '@B@': fr(R(1, 2) - a), '@D2@': fr(2 * D), '@D@': fr(D), '@PP@': fr(a * a + (R(1, 2) - a) ** 2),
        '@XL@': lit(a - R(1, 2)), '@XH@': lit(a + R(1, 2)), '@YL@': lit(-a), '@YH@': lit(1 - a), '@SOLID@': M.get('solid', ''), '@PIECE@': M.get('piece', ''), '@CERT@': M.get('cert', ''),
        '@CORNERS@': M.get('corners', ''), '@CHAIN@': chain, '@N@': str(N), '@DOC@': doc, '@NS@': f"namespace {M['ns']}\n" if M['ns'] else '', '@NSEND@': f"end {M['ns']}\n" if M['ns'] else '',
        '@NC@': str(NC)}
head = open(__file__.replace('gen_c13id.py', 'c13id_head.tpl')).read(); tail = open(__file__.replace('gen_c13id.py', 'c13id_tail.tpl')).read()
if FREE:
    s_, (nv, nf, E_, fsl, vsl) = lean_piece('c13F', ENTRY, 'the region')
    assert (nv, nf, E_, f'{fmt(fsl)}-{fmt(vsl)}') == M['want'], (nv, nf, E_, fmt(fsl), fmt(vsl))
    head = head.replace('import Gaps36CutBase6\nimport @IMPORT@', 'import Gaps36CutRat')
    i_ = tail.index('theorem c13U_entry'); j_ = tail.index('/-! ### every corner')
    tail = tail[:i_] + s_ + f'''/-- **the region has {nf} faces, {E_} edges and the formula {fmt(fsl)}-{fmt(vsl)}** -/
theorem cell_faces : Octahedra.FaceData (ratHull c13U@N@) {nv} {nf} {E_} {fsl} {vsl} := c13F_faces

theorem c13U_entry : ratHull c13U@N@ = ratHull c13U@N@ := rfl

''' + tail[j_:]
    tail = tail.replace('theorem @SOLID@_eq_C13 : @SOLID@ = C13', 'theorem cell_eq_C13 : ratHull c13U@N@ = C13').replace('theorem @SOLID@_dirichlet', 'theorem cell_dirichlet').replace('rw [@SOLID@_eq_C13]', 'rw [cell_eq_C13]')
    tail = tail.replace('@SOLID@', '(ratHull c13U@N@)')
    doc = f'''/-!
# Lean gaps Parts III-VI (29 Dec 2026): the Dirichlet region of the 13-I family at `a = {a}`, `h² = {D}`

{M['title']}. In the coordinates `(x, y, z/h)` the region is the hull of the {NC} rational corners `c13U{N}`:

* `cell_eq_C13`: the hull is the set `C13` of the points at least as near to `p = ({a}, {R(1,2)-a}, 0)` as to every other
  point of the orbit, in the metric `x² + y² + ({D}) z²`;
* `cell_dirichlet`: for `h` with `h² = {D}`, `v` is in the hull exactly when `(v₀, v₁, h v₂) ∈ cell13 ({a}) h`
  (which fills space for `h > 0`: `cell13_fillsSpace`);
* `cell_faces`: {nf} faces, {E_} edges, face-vertex formula {fmt(fsl)}-{fmt(vsl)}.

The box of the six translation neighbours is cut in turn by the bisector planes of {N} more neighbours (`c13s1` to
`c13s{N}`). Generated by `gen_c13id.py {sys.argv[1]}`. The names live in the namespace `{M['ns']}`. With Claude (Anthropic).
-/'''
    sub_['@DOC@'] = doc
    for k_ in ('@IMPORT@', '@SOLID@', '@PIECE@', '@CERT@', '@CORNERS@'): sub_.pop(k_, None)
txt = head + '\n'.join(out) + tail
for k_, v_ in sub_.items(): txt = txt.replace(k_, v_)
assert '@' not in txt.replace('@[', ''), [l for l in txt.split('\n') if '@' in l][:3]
sys.stdout.write(txt)
