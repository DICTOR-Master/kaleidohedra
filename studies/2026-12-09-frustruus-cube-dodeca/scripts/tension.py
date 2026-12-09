# DICTO · dictospheres.com — Task 4: the tension map of the cube inside the dodecahedron ("the tension between cubic and icosahedral",
# DICTO 9 Dec 2026). Every symmetry element and every plane family of the dodecahedron sorted as SHARED with Euclid's cube (in Th, order 24),
# ICOSAHEDRAL-ONLY (in Ih, not in Oh), and, for completeness, CUBIC-ONLY (in Oh, not in Ih). Sections compared exactly. With Claude (Anthropic).
import itertools, json, os, sys, functools
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from qs import *

ok = True; out = {}
def chk(name, cond):
    global ok; ok &= bool(cond); print(('ok   ' if cond else 'FAIL ') + name)

G = group_Ih(); Gk = {mat_key(M) for M in G}
Oh = [tuple(tuple(QS(s[i]) if j == perm[i] else ZERO for j in range(3)) for i in range(3)) for perm in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
Ohk = {mat_key(M) for M in Oh}
I3 = tuple(tuple(ONE if i == j else ZERO for j in range(3)) for i in range(3))
def dkey(n):
    f = next(x for x in n if x != 0); return key(tuple(x / f for x in n))

def classify(grp):
    """axes by order and mirror planes of a group of matrices: {('axis', n): {dir}, ('mirror',): {normal}}"""
    res = {}
    for M in grp:
        d, tr = mat_det(M), mat_tr(M)
        if d == 1 and M != I3:
            c = (tr - 1) / 2                       # cos θ
            A = [[M[i][j] + M[j][i] - (tr - 1) * I3[i][j] for j in range(3)] for i in range(3)]
            a = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3)))
            n = {QS(-1): 2, QS(Fr(-1, 2)): 3, QS(0): 4, (PHI - 1) / 2: 5, -PHI / 2: 5}[c]
            res.setdefault(('axis', n), set()).add(dkey(a))
        if d == -1 and tr == 1:
            A = [[I3[i][j] - M[i][j] for j in range(3)] for i in range(3)]
            a = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3)))
            res.setdefault(('mirror',), set()).add(dkey(a))
    # the axis order is the largest rotation order about it
    ax = {}
    for (k, *n), s in res.items():
        if k == 'axis':
            for a in s: ax[a] = max(ax.get(a, 0), n[0])
    return ax, res.get(('mirror',), set())

axI, mI = classify(G); axO, mO = classify(Oh)
tab = []
for n in (5, 3, 2):
    A = {a for a, m in axI.items() if m == n}
    sh = {a for a in A if a in axO}
    tab.append((f'{n}-fold axes of the dodecahedron', len(A), len(sh), len(A) - len(sh), ', '.join(f'{axO[a]}-fold of the cube' for a in sorted(sh)[:1]) if sh else '—'))
cube_only_ax = {a for a in axO if a not in axI}
tab.append(('axes of the cube that are no axis of the dodecahedron', len(cube_only_ax), 0, 0, f'{len(cube_only_ax)} two-fold (edge-midpoint) axes, cubic-only'))
tab.append(('mirror planes of the dodecahedron', len(mI), len(mI & mO), len(mI - mO), f'cube has {len(mO)}: {len(mO - mI)} diagonal ones cubic-only'))
for r in tab: print('  ' + ' | '.join(map(str, r)))
chk('5-fold: 6 axes, none shared; 3-fold: 10, 4 shared (the cube diagonals); 2-fold: 15, 3 shared (the cube\'s 4-fold axes, here 2-fold)',
    [r[1:4] for r in tab[:3]] == [(6, 0, 6), (10, 4, 6), (15, 3, 12)] and all(axO[a] == 4 for a in axI if axI[a] == 2 and a in axO))
chk('mirrors: 15, 3 shared (coordinate planes); cube\'s 6 diagonal mirrors and 6 edge-midpoint 2-fold axes are cubic-only',
    (len(mI), len(mI & mO), len(mO - mI), len(cube_only_ax)) == (15, 3, 6, 6))
# elements by class
def cls(M):
    d, tr = mat_det(M), mat_tr(M)
    if M == I3: return 'identity'
    if d == 1: return {QS(-1): 'C2', QS(0): 'C3', PHI: 'C5', 1 - PHI: 'C5²'}[tr]
    if tr == -3: return 'inversion'
    if tr == 1: return 'mirror'
    return {QS(0): 'S6', -PHI: 'S10', PHI - 1: 'S10³'}[tr]
from collections import Counter
cI = Counter(cls(M) for M in G); cT = Counter(cls(M) for M in G if mat_key(M) in Ohk)
print('  Ih elements by class (shared with Th):', {k: f'{cI[k]} ({cT.get(k, 0)})' for k in cI})
chk('elements: 120 of Ih, 24 shared: 1 identity, 3 C2, 8 C3, inversion, 3 mirrors, 8 S6; all 48 five-fold elements (C5, S10) icosahedral-only',
    sum(cT.values()) == 24 and cT == Counter({'identity': 1, 'C2': 3, 'C3': 8, 'inversion': 1, 'mirror': 3, 'S6': 8}) and
    cI['C5'] + cI['C5²'] + cI['S10'] + cI['S10³'] == 48)
out['elements'] = {k: [cI[k], cT.get(k, 0)] for k in cI}; out['axes'] = tab

# ---- plane families: the section of the dodecahedron and of Euclid's cube by each plane, exact
D, DF = dodeca_cell()
cubeH = [(('C', k, s), tuple(QS(s) if i == k else ZERO for i in range(3)), ONE) for k in range(3) for s in (1, -1)]
Cc = arrangement([D], cubeH); Cc = [c for c in Cc if all(sd < 0 for pid, sd in c.hs if pid[0] == 'C')][0]
def section(cell, n, d):
    try: a, b = split(cell, 'x', n, d)
    except RuntimeError: return None
    if a is None or b is None:                                    # the plane is a face plane of the cell or misses it
        for pid, P in cell.faces:
            if all((dot(n, p) - d).sign() == 0 for p in P): return P
        return None
    return [P for pid, P in a.faces if pid == 'x'][0]
def area2(P, n):                                                  # (2 × area × |n|) exactly, as a Q(√5) number; |n| reported apart
    s = (ZERO, ZERO, ZERO)
    for i in range(1, len(P) - 1): s = add(s, cross(sub(P[i], P[0]), sub(P[i + 1], P[0])))
    return dot(s, n)
def sides2(P): return sorted({str(dot(sub(P[(i + 1) % len(P)], P[i]), sub(P[(i + 1) % len(P)], P[i]))) for i in range(len(P))})
three = {a for a, m in axI.items() if m == 3}; two = {a for a, m in axI.items() if m == 2}; five = {a for a, m in axI.items() if m == 5}
unk = lambda a: tuple(QS(x[0], x[1]) for x in a)
fam = []
def family(name, normals_d, shared_fn):
    rows = []
    for n, d in normals_d:
        Pd = section(D, n, d); Pc = section(Cc, n, d)
        rows.append({'shared': shared_fn(n), 'dodeca_n': len(Pd), 'dodeca_sides2': sides2(Pd), 'cube_n': len(Pc) if Pc else 0,
                     'cube_sides2': sides2(Pc) if Pc else [], 'ratio': str(area2(Pd, n) / area2(Pc, n)) if Pc else '—'})
    kinds = Counter((r['shared'], r['dodeca_n'], tuple(r['dodeca_sides2']), r['cube_n'], tuple(r['cube_sides2']), r['ratio']) for r in rows)
    print(f'  {name}: {len(rows)} planes')
    for k, m in sorted(kinds.items(), key=lambda kv: -kv[0][0]):
        print(f'     {m:2d} × {"SHARED" if k[0] else "icosahedral-only"}: dodecahedron {k[1]}-gon, sides² {list(k[2])} | cube {k[3]}-gon {list(k[4])} | area dodeca/cube {k[5]}')
    fam.append({'family': name, 'planes': len(rows), 'kinds': [list(map(str, k)) + [m] for k, m in kinds.items()]})
    return rows
shared_ax = lambda n: dkey(n) in axO and axO[dkey(n)] in (3, 4)
R3 = QS(3)
# truncated triangles: ⟂ each 3-fold axis at distance √3/3 (n with |n|² = 3 → n·x = 1); ten axes, both sides
tt = []
for a in three:
    n = unk(a)                                                     # the six-corner levels of the layers 1, 3, 6, 6, 3, 1
    vals = sorted({dot(n, v) for v in DODECA_V}, key=lambda q: q.f())
    for d in (vals[2], vals[-3]): tt.append((n, d))
r_tt = family('truncated triangles (20 off-centre planes ⟂ 3-fold axes, six corners each)', tt, shared_ax)
chk('the 20 truncated-triangle planes: 8 shared (⟂ cube diagonals), 12 icosahedral-only; all hexagons with sides² 4 and 6 − 2√5',
    sum(r['shared'] for r in r_tt) == 8 and all(r['dodeca_n'] == 6 and r['dodeca_sides2'] == sorted(['4', str(EDGE2)]) for r in r_tt))
r_hex = family('regular central hexagons (10 planes through the centre ⟂ 3-fold axes)', [(unk(a), ZERO) for a in three], shared_ax)
chk('central hexagons: 4 shared; there the cube\'s own central hexagon is regular with side √2, the dodecahedron\'s side φ (squared (3 + √5)/2); '
    'area ratio φ²/2 = (3 + √5)/4', sum(r['shared'] for r in r_hex) == 4 and
    all(r['cube_n'] == 6 and r['cube_sides2'] == ['2'] and r['dodeca_sides2'] == [str(PHI * PHI)] and r['ratio'] == str(PHI * PHI / 2) for r in r_hex if r['shared']))
r_mir = family('mirror planes (15 through the centre)', [(unk(a), ZERO) for a in mI], lambda n: dkey(n) in mO)
chk('mirror hexagons: 3 shared (coordinate planes: the cube\'s section is its 2 × 2 square), 12 icosahedral-only',
    sum(r['shared'] for r in r_mir) == 3 and all(r['cube_n'] == 4 for r in r_mir if r['shared']))
# diagonal hexagons: planes through the centre and two opposite pentagon diagonals = the diagonal mirrors of the five cubes
dg = {}
for M in G:
    n = mat_apply(M, (ONE, -ONE, ZERO)); dg.setdefault(dkey(n), n)
r_dg = family('diagonal hexagons (30 planes through the centre and two opposite pentagon diagonals)', [(n, ZERO) for n in dg.values()],
              lambda n: dkey(n) in mO)
chk('the 30 diagonal-hexagon planes are the diagonal mirror planes of the five cubes (6 each); none is a mirror of the dodecahedron; '
    'the 6 of Euclid\'s cube are cubic mirrors (shared as planes of the cube, not as symmetry of the dodecahedron)',
    len(dg) == 30 and not (set(dg) & mI) and sum(r['shared'] for r in r_dg) == 6)
r_cf = family('cube face planes (6, ⟂ the shared 2-fold axes at distance 1)', [(n, ONE) for _, n, _ in cubeH], lambda n: True)
chk('on the cube\'s face planes the dodecahedron\'s section is the cube face itself (each roof meets the plane only in its base)',
    all(r['dodeca_n'] == 4 and r['ratio'] == '1' for r in r_cf))
r_5 = family('central planes ⟂ the 5-fold axes (6)', [(unk(a), ZERO) for a in five], lambda n: False)
chk('⟂ 5-fold axes: central sections are regular decagons, all icosahedral-only; no plane ⟂ a five-fold axis holds six corners '
    '(layers 5, 5, 5, 5)', all(r['dodeca_n'] == 10 for r in r_5))
out['families'] = fam
json.dump(out, open(os.path.join(HERE, '..', 'logs', 'tension.json'), 'w'), indent=1, default=str)
print('FINAL ok' if ok else 'FINAL FAIL')
