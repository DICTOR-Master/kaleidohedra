# DICTO · dictospheres.com — Tasks 2 and 3: the dodecahedron layered by cover depth k (how many of the inscribed solids contain a point):
# the five cubes (five Frustrua (cube, dodecahedron) at once), one chiral set of five tetrahedra, and all ten tetrahedra.
# DICTO 9 Dec 2026: "Frustruus in the construction between all different symmetries in dodecahedron, perhaps cancelling each other out".
# Exact in Q(√5): the dodecahedron cut by every face plane of the inscribed solids and by the 15 mirror planes (the full arrangement);
# each cell has one depth. Parts = connected parts of a layer (cells joined through common faces); rooms = parts cut by the mirror
# planes both orders keep (#132 §3); symmetry of a layer = the elements of Ih that keep it (tested on every cell, exactly).
# usage: python3 depth.py cubes|tets5|tets10        With Claude (Anthropic).
import os, sys, json, time, functools
from fractions import Fraction as Fr
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from qs import *

MODE = sys.argv[1]; T0 = time.time(); ok = True
def chk(name, cond):
    global ok; ok &= bool(cond); print(('ok   ' if cond else 'FAIL ') + name, flush=True)

G = group_Ih(); ROT = [M for M in G if mat_det(M) == 1]
I3 = tuple(tuple(ONE if i == j else ZERO for j in range(3)) for i in range(3))
def nkey(n):                      # a plane normal up to scale: first nonzero coordinate made 1
    f = next(x for x in n if x != 0); return key(tuple(x / f for x in n))

# ---- the inscribed solids, each as a list of half-spaces (n, d): n·x ≤ d, d = 1
if MODE == 'cubes':
    base_v = CUBE0; base_h = [tuple(QS(s) if i == k else ZERO for i in range(3)) for k in range(3) for s in (1, -1)]
else:
    base_v = [v for v in CUBE0 if (v[0] * v[1] * v[2]).sign() > 0]     # (1,1,1), (1,−1,−1), (−1,1,−1), (−1,−1,1)
    base_h = [tuple(-x for x in v) for v in base_v]                  # face opposite v: −v·x ≤ 1
solids = {}
for M in (ROT if MODE == 'tets5' else G):
    vs = frozenset(key(mat_apply(M, v)) for v in base_v)
    if vs not in solids: solids[vs] = [mat_apply(M, n) for n in base_h]
S = list(solids.values()); NS = len(S)
chk(f'{MODE}: {NS} inscribed solids', NS == {'cubes': 5, 'tets5': 5, 'tets10': 10}[MODE])
if MODE == 'tets10':                                                 # which chiral set (orbit under the rotations) each belongs to
    orb0 = {frozenset(key(mat_apply(M, v)) for v in base_v) for M in ROT}
    chirset = [0 if vs in orb0 else 1 for vs in solids]; chk('ten tetrahedra = two chiral sets of five', sorted(chirset) == [0] * 5 + [1] * 5)
planes = {}
for hs in S:
    for n in hs: planes.setdefault(key(n), n)
PL = [(('S', i), n, ONE) for i, n in enumerate(planes.values())]
mir = {}
for M in G:
    if mat_det(M) == -1 and mat_tr(M) == 1:
        A = [[I3[i][j] - M[i][j] for j in range(3)] for i in range(3)]
        n = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3)))
        mir.setdefault(nkey(n), n)
MP = [(('M', i), n, ZERO) for i, n in enumerate(mir.values())]
chk(f'{len(PL)} face planes of the inscribed solids; 15 mirror planes', len(MP) == 15)
pk = {key(n) for _, n, _ in PL}
chk('the face planes form one Ih-invariant set (so Ih maps the cells onto cells)', all(key(mat_apply(M, n)) in pk for M in G for _, n, _ in PL))

D, DF = dodeca_cell()
cells = arrangement([D], PL + MP)
print(f'cells: {len(cells)}  ({time.time() - T0:.0f} s)', flush=True)
def depth(p): return sum(all((dot(n, p) - 1).sign() < 0 for n in hs) for hs in S)
def member(p): return tuple(int(all((dot(n, p) - 1).sign() < 0 for n in hs)) for hs in S)
cen = [c.centroid_pt() for c in cells]; vol = [c.volume() for c in cells]; mem = [member(p) for p in cen]; dep = [sum(m) for m in mem]
chk('cell volumes sum to the dodecahedron 10 + 2√5', sum(vol, ZERO) == DODECA_VOL)
print(f'volumes, depths done ({time.time() - T0:.0f} s)', flush=True)

# ---- the action of Ih on the cells (exact: g maps the arrangement to itself, and a cell's corner average to the image cell's)
ALLP = PL + MP + [(('D', k), n, d) for k, (n, d, _) in enumerate(DF)]
N = np.array([fl(n) for _, n, _ in ALLP]); Dd = np.array([d.f() for _, _, d in ALLP])
def svec(q):
    v = N @ np.array(q) - Dd; assert np.min(np.abs(v)) > 1e-9; return tuple(np.sign(v).astype(int))
loc = {svec(fl(p)): i for i, p in enumerate(cen)}
perm = []
for M in G:
    row = []
    for p in cen:
        q = mat_apply(M, p); j = loc[svec(fl(q))]; row.append(j)
    perm.append(row)
exact_ok = all(key(mat_apply(G[g], cen[i])) == key(cen[perm[g][i]]) for g in range(0, 120, 7) for i in range(len(cells)))
chk('cell images located; centroid images exact (every 7th element checked exactly on every cell)', exact_ok)
print(f'action done ({time.time() - T0:.0f} s)', flush=True)

def gname(idx):
    """name of a subgroup of Ih given by element indices: order, rotations, whether it has the inversion / mirrors"""
    n = len(idx); rot = sum(mat_det(G[g]) == 1 for g in idx)
    inv = any(all(G[g][i][j] == (-ONE if i == j else ZERO) for i in range(3) for j in range(3)) for g in idx)
    if n == rot:                                                   # pure rotations
        nm = {60: 'I', 12: 'T', 10: 'D5', 6: 'D3', 5: 'C5', 4: 'D2', 3: 'C3', 2: 'C2', 1: 'C1'}.get(n, f'rotations {n}')
    elif inv:
        nm = {120: 'Ih', 24: 'Th', 20: 'D5d', 12: 'D3d', 10: 'S10', 8: 'D2h', 6: 'S6', 4: 'C2h', 2: 'Ci'}.get(n, f'order {n} with −1')
    else:
        nm = {2: 'Cs', 4: 'C2v', 6: 'C3v', 10: 'C5v'}.get(n, f'order {n} (mirrors, no −1)')
    return f'{nm} ({n})'

res = {'mode': MODE, 'cells': len(cells), 'layers': []}; PART = {}
isM = lambda pid: pid[0] == 'M'
for k in range(NS + 1):
    ids = [i for i in range(len(cells)) if dep[i] == k]
    if not ids: res['layers'].append({'k': k, 'volume': '0'}); print(f'k = {k}: empty'); continue
    sub_ = [cells[i] for i in ids]; V = sum((vol[i] for i in ids), ZERO)
    parts = components(sub_, lambda pid: True); rooms = components(sub_, lambda pid: not isM(pid))
    pid_of = {ids[j]: parts[j] for j in range(len(ids))}; rid_of = {ids[j]: rooms[j] for j in range(len(ids))}
    P = sorted(set(parts)); R = sorted(set(rooms)); PART.update({i: f'{k}-{P.index(pid_of[i])}' for i in ids})
    pv = {}; rv = {}
    for j, i in enumerate(ids): pv[parts[j]] = pv.get(parts[j], ZERO) + vol[i]; rv[rooms[j]] = rv.get(rooms[j], ZERO) + vol[i]
    sym = [g for g in range(120) if all(dep[perm[g][i]] == k for i in ids)]
    # stabiliser of each part (g keeps the part iff it sends every one of its cells into the same part); part volumes in kinds
    stab = {}; kinds = {}
    for p in P:
        cp = [i for i in ids if pid_of[i] == p]; st = [g for g in range(120) if all(pid_of.get(perm[g][i]) == p for i in cp)]
        stab[p] = gname(st); kinds.setdefault((str(pv[p]), stab[p]), []).append(p)
    rkinds = {}
    for r in R: rkinds[str(rv[r])] = rkinds.get(str(rv[r]), 0) + 1
    # which solids (by membership pattern) — for the cubes, the number of pieces lying in each set of cubes
    pats = sorted({sum(m) for m in (mem[i] for i in ids)})
    row = {'k': k, 'volume': str(V), 'volume_float': V.f(), 'cells': len(ids), 'parts': len(P), 'rooms': len(R),
           'part_kinds': [{'volume': kv[0], 'stabiliser': kv[1], 'count': len(v)} for kv, v in kinds.items()],
           'room_volumes': rkinds, 'symmetry': gname(sym)}
    res['layers'].append(row)
    print(f'k = {k}: volume {V} ≈ {V.f():.6f} | parts {len(P)} | rooms {len(R)} | layer symmetry {gname(sym)} | part kinds ' +
          '; '.join(f'{len(v)} × {kv[0]} [{kv[1]}]' for kv, v in kinds.items()), flush=True)
layV = {l['k']: sum((vol[i] for i in range(len(cells)) if dep[i] == l['k']), ZERO) for l in res['layers']}
chk('control: the layers sum to the dodecahedron', sum(layV.values(), ZERO) == DODECA_VOL)
solid_vol = {'cubes': QS(8), 'tets5': QS(Fr(8, 3)), 'tets10': QS(Fr(8, 3))}[MODE]
chk(f'control: Σ k·vol(layer k) = {NS} × solid volume', sum((k * v for k, v in layV.items()), ZERO) == NS * solid_vol)

# ---- the common core (k = NS), the union (k ≥ 1) and the leftover (k = 0)
core = [cells[i] for i in range(len(cells)) if dep[i] == NS]
core_cell = arrangement([D], PL)                                   # without mirrors: the core is one cell
core_cell = [c for c in core_cell if depth(c.centroid_pt()) == NS]
chk('the core is one convex cell', len(core_cell) == 1)
C = core_cell[0]; nf = len(C.faces); nv = len(C.points())
fs = [len(P) for _, P in C.faces]
side2 = sorted({str(dot(sub(P[(i + 1) % len(P)], P[i]), sub(P[(i + 1) % len(P)], P[i]))) for _, P in C.faces for i in range(len(P))})
print('core:', nf, 'faces of sizes', sorted(set(fs)), ';', nv, 'corners; squared edges', side2, '; volume', C.volume())
res['core'] = {'faces': nf, 'corners': nv, 'face_sizes': sorted(set(fs)), 'edge2': side2, 'volume': str(C.volume())}
if MODE == 'cubes':
    diag = set()
    for _, P in C.faces:
        a = dot(sub(P[2], P[0]), sub(P[2], P[0])); b = dot(sub(P[3], P[1]), sub(P[3], P[1])); diag.add(str(max(a, b) / min(a, b)))
    print('core rhombi: squared diagonal ratio', diag)
    chk('core = rhombic triacontahedron: 30 rhombi, 32 corners, one edge length, diagonals in ratio φ (squared φ²)',
        nf == 30 and nv == 32 and set(fs) == {4} and len(side2) == 1 and diag == {str(PHI * PHI)})
    chk('its 32 corners lie at two distances from the centre (12 on the five-fold axes, 20 on the three-fold axes)',
        sorted(sum(1 for p in C.points() if dot(p, p) == r) for r in {dot(p, p) for p in C.points()}) == [12, 20])
else:
    chk('core = regular icosahedron: 20 triangles, 12 corners, one edge length', nf == 20 and nv == 12 and set(fs) == {3} and len(side2) == 1)
    chk('it is the heart of the roof-paths study: volume 70/3 − 10√5, edge² (2/φ²)² = 14 − 6√5', C.volume() == QS(Fr(70, 3), -10) and side2 == [str(QS(14, -6))])
union = DODECA_VOL - layV[0]
print('union (k ≥ 1):', union, '≈', union.f(), '| leftover in the hull (k = 0):', layV[0], '≈', layV[0].f())
res['union'] = str(union); res['leftover'] = str(layV[0])
json.dump(res, open(os.path.join(HERE, '..', 'logs', f'depth-{MODE}.json'), 'w'), indent=1)
# cells for the figures (float corners, depth, part id), written once per mode
fig = [{'k': dep[i], 'part': PART.get(i), 'faces': [[fl(p) for p in P] for _, P in cells[i].faces]} for i in range(len(cells))]
json.dump(fig, open(os.path.join(HERE, '..', 'logs', f'cells-{MODE}.json'), 'w'))
print(f'time {time.time() - T0:.0f} s')
print('FINAL ok' if ok else 'FINAL FAIL')
