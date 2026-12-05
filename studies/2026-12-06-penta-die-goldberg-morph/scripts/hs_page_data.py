#!/usr/bin/env python3
"""Hollow-straw page data for the Penta-die <-> GP(2,1) (C140) (6 Dec 2026). With Claude (Anthropic).

DICTO ("hollow straws are good"): show the Penta-die <-> Goldberg GP(2,1) change on the Scutoid-Frusta bridging shelf the
same way as the Hollow-straw pairs (k-mix hollow-straw/index.html, data format of
2026-11-27-hollow-straw-criterion/scripts/hs_page_data.py: title, inner, outer, nswaps, exact, colour, legend, swaps [{lam}],
frames [{lam, v, f}], straws [{k, v, t, e}], checks).

Construction (as scripts/layer.py, with more levels): the morph surfaces P(t) (data/morph_samples.json: parameters linear in t
from the Penta-die, t = 0, to the canonical GP(2,1), t = 1; 72 half-spaces, so flat faces and convex) scaled radially by
r = 1 + 0.6 lam, lam = k / (GRIDN - 1). DIR=fwd: t = lam (the Penta-die inside, GP(2,1) x 1.6 outside); DIR=rev: t = 1 - lam
(GP(2,1) inside, the Penta-die x 1.6 outside). Every level carries the 140 GP(2,1) corner labels; on the Penta-die the two
corners of each new edge coincide (frames list the merged corners: 110 on the Penta-die). Straw k = the cell of face k: its two
end faces and, along each side, the strips of quadrilaterals between consecutive levels, each split into four triangles from
its centre (layer.py's rule; neighbouring straws share their walls exactly); zero-area triangles dropped.
Checks (double precision): each frame strictly inside the next (least margin printed); every corner of each frame with
t > 0 clears every other plane (GP(2,1) pattern); the Penta-die frame has 110 corners, 30 of them four-face; every straw
closed and consistently oriented with positive volume; straw volumes sum to vol(outer) - vol(inner); contacts along edges
180 on the Penta-die, 210 on GP(2,1) (the 30 new pairs = the swaps); the end frames match morph_samples.json (x r).
Usage: DIR=fwd|rev GRIDN=61 OUT=... python3 scripts/hs_page_data.py   (from the study folder)
"""
import os, sys, json, collections, numpy as np
from scipy.spatial import ConvexHull
sys.path.insert(0, 'scripts')
from common import *

ok = True
def check(cond, msg):
    global ok
    ok &= bool(cond); print(('  ok   ' if cond else '  FAIL ') + msg, flush=True)

DIR = os.environ.get('DIR', 'fwd'); REV = DIR == 'rev'; GRIDN = int(os.environ.get('GRIDN', '61')); THICK = 0.6
M = json.load(open('data/morph_samples.json'))
p0, p1 = np.array(M['params_at']['t0']), np.array(M['params_at']['t1'])
T21 = [tuple(x) for x in M['corner_triples_plus']]; F21 = M['faces_plus']
lams = [k / (GRIDN - 1) for k in range(GRIDN)]
levels = []
for lam in lams:
    t = 1 - lam if REV else lam; p = p0 + t * (p1 - p0); N = normals(p[0], p[1]); H0 = np.r_[p[2] * np.ones(12), p[3] * np.ones(60)]
    r = 1 + THICK * lam; X = np.array([r * vertex(N, H0, tr) for tr in T21])
    gap = r * H0[None, :] - X @ N.T
    for k, tr in enumerate(T21): gap[k, list(tr)] = np.inf
    levels.append(dict(lam=lam, t=t, r=r, N=N, H=r * H0, X=X, clear=gap.min()))

# ---- checks on the frames
marg = [float((levels[k + 1]['H'][None, :] - levels[k]['X'] @ levels[k + 1]['N'].T).min()) for k in range(GRIDN - 1)]
check(min(marg) > 1e-6, f'each of the {GRIDN} frames lies strictly inside the next (least margin {min(marg):.3e})')
cl = [L['clear'] for L in levels if L['t'] > 0]
check(min(cl) > 0, f'every frame with t > 0: all 140 corners clear every other plane (least {min(cl):.3e}): GP(2,1)')
def merged(X, tol=1e-9):
    uid, P = [], []
    for x in X:
        j = next((i for i, q in enumerate(P) if np.linalg.norm(x - q) < tol), None)
        if j is None: j = len(P); P.append(x)
        uid.append(j)
    return np.array(P), uid
def frame_faces(uid):
    out = []
    for f in F21:
        g = [uid[v] for v in f]; h = [v for i, v in enumerate(g) if v != g[i - 1]]
        out.append(h)
    return out
die = levels[-1] if REV else levels[0]; gpL = levels[0] if REV else levels[-1]
Pd, ud = merged(die['X']); Fd = frame_faces(ud)
deg = collections.Counter(v for f in Fd for v in f)
check(len(Pd) == 110 and sum(1 for v in deg.values() if v == 4) == 30 and all(len(f) == 5 for f in Fd),
      'the Penta-die frame: 110 corners, 30 where four faces meet, 72 pentagons')
Sd = np.array(M['samples'][[s['t'] for s in M['samples']].index(0.0)]['die']['vertices']) * die['r']
check(all(np.linalg.norm(Sd - x, axis=1).min() < 1e-9 for x in Pd) and len(Sd) == 110, f'the Penta-die frame = morph_samples die x {die["r"]}')
S1 = np.array(M['samples'][[s['t'] for s in M['samples']].index(1.0)]['vertices']) * gpL['r']
check(np.abs(S1 - gpL['X']).max() < 1e-9, f'the GP(2,1) frame = morph_samples t = 1 x {gpL["r"]}')

frames = []
for L in levels:
    P, uid = merged(L['X']); frames.append(dict(lam=round(L['lam'], 6), v=np.round(P, 6).tolist(), f=frame_faces(uid)))
    L['P'], L['F'] = P, frame_faces(uid)

# ---- straws (layer.py's cells, GRIDN levels)
def tri_area(a, b, c): return np.linalg.norm(np.cross(b - a, c - a)) / 2
def end_poly(X, f):
    g = [f[0]]
    for v in f[1:]:
        if np.linalg.norm(X[v] - X[g[-1]]) > 1e-12: g.append(v)
    if np.linalg.norm(X[g[-1]] - X[g[0]]) < 1e-12: g.pop()
    return g
def key(p): return tuple(np.round(p, 9))
straws, vols, closed = [], [], True
for i, f in enumerate(F21):
    n = len(f); tris = []; X0, XK = levels[0]['X'], levels[-1]['X']
    go = end_poly(XK, f); gi = end_poly(X0, f)
    for k in range(1, len(go) - 1): tris.append((XK[go[0]], XK[go[k]], XK[go[k + 1]]))
    for k in range(1, len(gi) - 1): tris.append((X0[gi[0]], X0[gi[k + 1]], X0[gi[k]]))
    for s in range(n):
        a, b = f[s], f[(s + 1) % n]
        for k in range(GRIDN - 1):
            A0, B0, A1, B1 = levels[k]['X'][a], levels[k]['X'][b], levels[k + 1]['X'][a], levels[k + 1]['X'][b]
            Q = (A0 + B0 + A1 + B1) / 4
            for tr in ((A0, B0, Q), (B0, B1, Q), (B1, A1, Q), (A1, A0, Q)):
                if tri_area(*tr) > 1e-14: tris.append(tr)
    E = collections.Counter()
    for a, b, c in tris:
        for x, y in ((a, b), (b, c), (c, a)): E[(key(x), key(y))] += 1
    closed &= all(v == 1 and E.get((y, x), 0) == 1 for (x, y), v in E.items())
    vols.append(sum(np.linalg.det(np.array(tr)) / 6 for tr in tris))
    idx, V, T = {}, [], []
    for tr in tris:
        tt = []
        for p in tr:
            kp = key(p)
            if kp not in idx: idx[kp] = len(V); V.append(p)
            tt.append(idx[kp])
        T.append(tt)
    V, T = np.array(V), np.array(T)
    fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); fl = np.linalg.norm(fn, axis=1); fn /= fl[:, None]
    adj = collections.defaultdict(list)
    for j, t_ in enumerate(T):
        for a_, b_ in ((t_[0], t_[1]), (t_[1], t_[2]), (t_[2], t_[0])): adj[(min(a_, b_), max(a_, b_))].append(j)
    Ecr = [[int(x[0]), int(x[1])] for x, fs in adj.items() if len(fs) == 2 and fn[fs[0]] @ fn[fs[1]] < np.cos(np.radians(20))]
    straws.append(dict(k=i, v=np.round(V, 6).tolist(), t=T.tolist(), e=Ecr))
check(closed, 'every straw is closed and consistently oriented (each edge twice, opposite directions)')
vin, vout = ConvexHull(levels[0]['X']).volume, ConvexHull(levels[-1]['X']).volume; shell = vout - vin; tot = sum(vols)
vol_ok = min(vols) > 0 and abs(tot - shell) < 1e-9 * shell
check(vol_ok, f'straw volumes positive; sum {tot:.12f} = vol(outer) - vol(inner) = {shell:.12f}')
def contacts(P, F):
    E = collections.defaultdict(set)
    for i, f in enumerate(F):
        for k in range(len(f)): E[frozenset((f[k], f[(k + 1) % len(f)]))].add(i)
    return {frozenset(s) for s in E.values()}
cd, cg = contacts(Pd, Fd), contacts(*merged(gpL['X'])[:1], frame_faces(merged(gpL['X'])[1]))
new = cg - cd
check(len(cd) == 180 and len(cg) == 210 and len(new) == 30 and cd < cg,
      'faces in contact along an edge: 180 on the Penta-die, 210 on GP(2,1); the 30 new pairs = the 30 swaps (one at each four-face corner)')
nSF = sum(1 for f in F21[12:] if len(f) == 6); check(nSF == 60, '60 Scutoid-Frusta (pentagon <-> hexagon) and 12 frusta (pentagon <-> pentagon)')

# ---- colours (by plane family, as the other Hollow-straw entries): the 12 five-fold faces lie on the dodecahedron's planes
# (the shelf's dodecahedron-plane violet); the 60 others lie on no Platonic solid's planes: a neutral sand
VIOLET, SAND = '#8a5cc4', '#d6c49c'
colour = [VIOLET] * 12 + [SAND] * 60
legend = {VIOLET: 'the 12 five-fold faces (dodecahedron planes)', SAND: 'the 60 faces (pentagons on the Penta-die, hexagons on GP(2,1))'}
nfr = len(frames)
common_exact = (f'What is exact: the Penta-die\'s 30 four-face corners are forced by its symmetry, and splitting them gives GP(2,1) or its mirror GP(1,2) '
                f'and nothing else (proved on the maps). The GP(2,1) end is the canonical one, all 210 edges tangent to a sphere, solved to 40 digits. '
                f'The path between: the 12 five-fold planes and the 60 others (one orbit of the rotations) move with their directions and depths linear '
                f'in the change, so every solid is an intersection of 72 half-spaces, convex with flat faces; each is scaled outward (from 1 to 1.6) so '
                f'that it lies inside the next. Checked in double precision, not in exact arithmetic: at the {nfr} solids shown every corner clears every '
                f'other plane, each solid lies strictly inside the next (least margin {min(marg):.1e}), and the straws\' volumes sum to the shell\'s '
                f'(relative difference {abs(tot - shell) / shell:.0e}).')
credit = ('Goldberg polyhedra GP(m, n): M. Goldberg (1937). The Penta-die (DICTO\'s name) has the pattern of Hart\'s quinto-dodecahedron, and GP(2,1) '
          'is his whirled dodecahedron (extended Conway notation). Scutoid-Frusta: DICTO\'s term for these cells, distinct from the "scutoids" of '
          'biology (Gómez-Gálvez et al., 2018).')
colnote = ('Colours by plane family, as the other entries: the 12 five-fold faces lie on the dodecahedron\'s planes (the shelf\'s violet for those '
           'planes); the 60 others lie on no Platonic solid\'s planes and are shown in a neutral sand.')
if not REV:
    title, inner, outer = 'The Penta-die into GP(2,1) (C140)', 'Penta-die', 'GP(2,1)'
    swapnote = ('All 30 swaps happen at the very start, on the Penta-die itself. At each of its 30 corners where four faces meet, the four faces '
                'make a ring with two opposite pairs that touch only at that point. As soon as the change begins, one opposite pair starts to share '
                'a new edge (the same choice at all 30 corners: the hand of GP(2,1)), and the corner opens into two corners where three faces meet. '
                'On the full path GP(1,2) → Penta-die → GP(2,1) the other pair gives up its edge at the Penta-die, a complete swap; '
                'here the half from the Penta-die on is shown. So 60 straws are Scutoid-Frusta, from a pentagon on the Penta-die to a hexagon on '
                'GP(2,1), and the 12 on the five-fold faces are frusta, pentagon to pentagon, turned 13.1° about their axes.')
    swaps = [dict(lam=0)] * 30
else:
    title, inner, outer = 'GP(2,1) (C140) into the Penta-die', 'GP(2,1)', 'Penta-die'
    swapnote = ('All 30 swaps happen at the very end, on the Penta-die itself. The 30 edges of GP(2,1) that lie on its two-fold axes shrink as '
                'the faces move, and at the Penta-die each has length 0: the two faces that shared it now touch only at a point where four faces '
                'meet. On the full path GP(2,1) → Penta-die → GP(1,2) the other pair at that point would then start to share an edge, '
                'a complete swap; here the half up to the Penta-die is shown. So 60 straws are Scutoid-Frusta, from a hexagon on GP(2,1) to a '
                'pentagon on the Penta-die, and the 12 on the five-fold faces are frusta, pentagon to pentagon, turned 13.1° about their axes.')
    swaps = [dict(lam=1)] * 30
out = dict(title=title, inner=inner, outer=outer, nswaps=len(new), exact=common_exact, colour=colour, legend=legend, swaps=swaps,
           frames=frames, straws=straws, swapNote=swapnote, colourNote=colnote, credit=credit,
           checks=dict(nested_frames=bool(min(marg) > 1e-6), straws_volume_ok=bool(vol_ok), least_nesting_margin=min(marg),
                       straws_volume=tot, shell_volume=shell, contacts_penta_die=len(cd), contacts_gp21=len(cg)))
json.dump(out, open(os.environ['OUT'], 'w'), separators=(',', ':'), ensure_ascii=False)
print(title, '| frames', nfr, '| straws', len(straws), '| volume', tot, 'shell', shell, '| size', os.path.getsize(os.environ['OUT']), flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
