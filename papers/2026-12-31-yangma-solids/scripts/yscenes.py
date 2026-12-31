"""Scenes for the yangma paper figures (31 Dec 2026; with Claude (Anthropic)), the pipeline of the tetrapak-five figures:
three.js scenes (template.html of the tetrapak study) -> shots.mjs (Playwright, 1600 px) -> ycompose.py.
Exact checks (integers, Fractions) before drawing; prints FINAL ok only if all pass.
Figures: 1 Liu Hui's pieces; 2 the 19 solids; 3 the bad corners of 4-4 and 5-1; 4 the pair tiling 2 x 4-1 + 1 x 4-4;
5 one solid, two pieces (8-V at 60 and 90 degrees); 6 the new solids of seven and eight yangmas."""
import os, sys, json, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
sys.path.insert(0, '.'); sys.path.insert(0, '../work')
from yenum import hull_exact, hull_volume_exact, shape_key
from ygold_util import similar
from tilecheck import separated, lattice
from yunion import decompose
ok = True
def check(name, c):
    global ok; print(('ok   ' if c else 'FAIL ') + name, flush=True); ok &= bool(c)
INK = '#1a140e'
NB = ['#6b3fa0', '#9a78c8', '#4f8a8b', '#b5654a', '#7d8f4e']
PAL = ['#d9a441', '#6b3fa0', '#9a78c8', '#8a5a24', '#f0d48a', '#4f8a8b', '#b5654a', '#7d8f4e', '#c98a3c', '#5d7fa3']
Y = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (1, 1, 0), (0, 0, 1)]
TP = [(0, 0, 1), (0, 2, 1), (1, 1, 0), (1, 1, 2)]
BI = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (1, 1, 1)]
def vol(P): V, F = hull_exact([tuple(p) for p in P]); return hull_volume_exact(V, F)
def pieces_ok(name, P, pieces, ref):
    c1 = all(similar([tuple(p) for p in ref], [tuple(q) for q in Q]) == 1 for Q in pieces)
    c2 = sum(vol(Q) for Q in pieces) == vol(P)
    c3 = all(separated([tuple(p) for p in A], [tuple(p) for p in B]) for A, B in itertools.combinations(pieces, 2))
    VP, FP = hull_exact([tuple(p) for p in P])
    c4 = all(all(sum(n[i] * q[i] for i in range(3)) <= d for n, d, _ in FP) for Q in pieces for q in Q)
    check(f'{name}: {len(pieces)} pieces congruent to the piece, inside, disjoint interiors, volumes add up', c1 and c2 and c3 and c4)
def faces(P):
    P = np.array(P, float); h = ConvexHull(P); G = {}
    for s, e in zip(h.simplices, h.equations): G.setdefault(tuple(np.round(e, 8)), set()).update(s)
    out = []
    for e, ids in G.items():
        ids = list(ids); c = P[ids].mean(0); n = np.array(e[:3]); u = P[ids[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        ids.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); out.append(ids)
    return out
def part(P, col, a=1.0, edges=True, balls=()):
    P = np.array(P, float); F = faces(P); t = []
    for f in F: t += [[f[0], f[k], f[k + 1]] for k in range(1, len(f) - 1)]
    E = sorted({tuple(sorted((f[k], f[(k + 1) % len(f)]))) for f in F for k in range(len(f))})
    bl = []
    for b, col2 in balls:
        idx = [i for i, p in enumerate(P.tolist()) if tuple(p) == tuple(float(x) for x in b)]; bl += [[idx[0], col2]] if idx else []
    return {'v': np.round(P, 5).tolist(), 't': [list(map(int, x)) for x in t], 'c': [col] * len(t), 'a': a,
            'tubes': [[int(x), int(y), INK, None] for x, y in E] if edges else [], 'rad': 0.006, 'balls': bl}
def score(P, d):
    P = np.array(P, float); d = d / np.linalg.norm(d); ar = []
    for f in faces(P):
        Q = P[f]; n = np.cross(Q[1] - Q[0], Q[2] - Q[0]); n /= np.linalg.norm(n)
        if n @ (Q.mean(0) - P.mean(0)) < 0: n = -n
        if n @ d > 0.05: ar.append(0.5 * abs(sum(np.cross(Q[k] - Q[0], Q[k + 1] - Q[0]) @ d for k in range(1, len(Q) - 1))))
    return (len(ar) >= 3) * min(ar) if ar else 0
CANDS = [np.array((np.cos(t) * np.cos(e), np.sin(e), np.sin(t) * np.cos(e))) for t in np.linspace(0, 2 * np.pi, 72, endpoint=False) for e in np.radians([12, 22, 32, 42])]
def bestdir(P): return max(CANDS, key=lambda d: score(P, d))
def seedir(P, c):
    """a good direction from which the corner c is seen (it faces the camera)"""
    P = np.array(P, float); v = np.array(c, float) - P.mean(0); v /= np.linalg.norm(v)
    C2 = CANDS + [np.array((d[0], -d[1], d[2])) for d in CANDS]
    return max([d for d in C2 if d @ v > 0.45] or C2, key=lambda d: score(P, d))
def scene(parts, d, pad=1.10, title='', sub='', ballrad=None):
    pts = np.vstack([np.array(p['v']) for p in parts]); ctr = (pts.max(0) + pts.min(0)) / 2
    for p in parts: p['v'] = (np.array(p['v']) - ctr).round(5).tolist()
    d = np.array(d) / np.linalg.norm(d); up = np.array([0, 1, 0.]); x = np.cross(up, d); x /= np.linalg.norm(x); y = np.cross(d, x)
    q = (pts - ctr) @ np.c_[x, y]; E = float(np.abs(q).max()) * pad
    for p in parts: p['rad'] = 0.006 if not p['balls'] else (ballrad or 0.03)
    for p in parts:
        if p['balls']: p['tubes'] = []
    return {'E': round(E, 4), 'dir': [round(float(c), 5) for c in d], 'parts': parts, 'title': title, 'sub': sub}
def explode(Ps, k):
    c0 = np.vstack(Ps).mean(0); return [(np.array(P) + k * (np.mean(P, 0) - c0)).tolist() for P in Ps]
def marker(pt, col='#c0392b'):
    """a small invisible tetrahedron carrying one ball at pt"""
    p = tuple(pt); Q = [p, (p[0] + 1e-3, p[1], p[2]), (p[0], p[1] + 1e-3, p[2]), (p[0], p[1], p[2] + 1e-3)]
    m = part(Q, '#c0392b', a=1.0, edges=False, balls=[(p, col)]); m['t'] = []; m['c'] = []; return m
# y-up for three.js: draw (x, y, z) as (x, z, y)
def up(P): return [[p[0], p[2], p[1]] for p in P]

KIT = json.load(open('../yangma/solids.json')); KS = {s['id']: s for s in KIT}
EN = json.load(open('enum_yangma_complex_9.json'))
NEW = {o['name']: o for o in json.load(open('new_solids.json'))}
DS = json.load(open('enum_yangma_dissection_9.json'))
def to_target(V, pcs, K):
    """move the pieces by the isometry that carries the corners V onto the corners K (exact)"""
    d2 = lambda a, b: sum((x - y) ** 2 for x, y in zip(a, b)); n = len(V)
    def ext(m):
        if len(m) == n: return m
        k = len(m)
        for j in range(n):
            if j not in m and all(d2(K[j], K[m[i]]) == d2(V[k], V[i]) for i in range(k)):
                r = ext(m + [j])
                if r: return r
    m = ext([])
    base = None
    for q in itertools.combinations(range(1, n), 3):
        if np.linalg.matrix_rank(np.array([np.subtract(V[i], V[0]) for i in q], float)) == 3: base = q; break
    import sympy as sp
    A = sp.Matrix([list(np.subtract(V[i], V[0])) for i in base]).T; B = sp.Matrix([list(np.subtract(K[m[i]], K[m[0]])) for i in base]).T
    M = B * A.inv()
    f = lambda p: tuple(int(x) for x in (M * sp.Matrix(list(np.subtract(p, V[0]))) + sp.Matrix(list(K[m[0]]))))
    assert all(f(V[i]) == tuple(K[m[i]]) for i in range(n))
    return [list(p) for p in K], [[f(tuple(p)) for p in Q] for Q in pcs]
def pieces_of(corners):
    k = shape_key([tuple(p) for p in corners])
    for R in (EN, DS):
        for s in R['solids']:
            if shape_key([tuple(p) for p in s["corners"]]) == k:
                pcs = s["pieces"][0]; V, F = hull_exact([tuple(p) for Q in pcs for p in Q])   # the stored pieces sit at the cluster position
                return to_target(V, pcs, [tuple(p) for p in corners])
    raise KeyError(corners)
SC = []
# --- Figure 1: Liu Hui's pieces
cube = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
three = [[(0, y, z) for y in (0, 1) for z in (0, 1)] + [(1, 1, 1)], [(x, 0, z) for x in (0, 1) for z in (0, 1)] + [(1, 1, 1)],
         [(x, y, 0) for x in (0, 1) for y in (0, 1)] + [(1, 1, 1)]]
pieces_ok('cube = 3 yangmas', cube, three, Y)
SC.append(scene([part(up(P), PAL[i]) for i, P in enumerate(explode(three, 0.9))], bestdir(up(cube)), title='The cube is three yangmas', sub='Liu Hui: each a third of the cube'))
two = [[(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 0, 1)], [(0, 0, 0), (0, 1, 0), (1, 1, 0), (0, 0, 1)]]
pieces_ok('yangma = 2 bienao', Y, two, BI)
SC.append(scene([part(up(P), PAL[i + 5]) for i, P in enumerate(explode(two, 0.9))], bestdir(up(Y)), title='The yangma is two bienao', sub="Liu Hui's principle: yangma : bienao = 2 : 1"))
tb = decompose(TP, 'bienao'); pieces_ok('tetrapak = 4 bienao', TP, tb, BI)
SC.append(scene([part(up(P), PAL[i + 5]) for i, P in enumerate(explode(tb, 0.9))], bestdir(up(TP)), title='The tetrapak is four bienao', sub="Sommerville's No. 1 in the cube's grid"))
F1 = (0, 3)
# --- Figure 2: the 19 solids
order = sorted(KS, key=lambda s: (int(s.split('-')[0]), int(s.split('-')[1])))
F2 = (len(SC),)
for sid in order:
    C, pcs = pieces_of(KS[sid]['corners']); pieces_ok(sid, C, pcs, Y)
    V, F = hull_exact([tuple(p) for p in C])
    SC.append(scene([part(up(P), PAL[i % len(PAL)]) for i, P in enumerate(pcs)], bestdir(up(C)), title=sid,
                    sub=f'{len(V)} corners · {len(F)} faces · volume {hull_volume_exact(V, F)}'))
F2 = (F2[0], len(SC))
# --- Figure 3: the bad corners
F3 = (len(SC),)
C44, p44 = pieces_of(KS['4-4']['corners'])
halves = None
for A in itertools.combinations(range(4), 2):
    B = [i for i in range(4) if i not in A]
    hA = [p for i in A for p in p44[i]]; hB = [p for i in B for p in p44[i]]
    VA, FA = hull_exact([tuple(p) for p in hA]); VB, FB = hull_exact([tuple(p) for p in hB])
    if hull_volume_exact(VA, FA) == Fr(2, 3) and hull_volume_exact(VB, FB) == Fr(2, 3) and similar(VA, [tuple(p) for p in KS['2-3']['corners']]) == 1 and similar(VB, [tuple(p) for p in KS['2-3']['corners']]) == 1:
        halves = (VA, VB); break
check('4-4 is two copies of 2-3 glued along their rectangles', halves is not None)
d44 = seedir(up(C44), up([(0, 1, 0)])[0])
SC.append(scene([part(up(C44), PAL[0])] + [marker(up([(0, 1, 0)])[0])], d44, title='4-4 and its bad corner', sub='corner (0, 1, 0): every way to surround it fails (309 states)'))
SC.append(scene([part(up(P), PAL[k * 5]) for k, P in enumerate(explode([list(halves[0]), list(halves[1])], 0.8))], bestdir(up(C44)), title='4-4 = two 2-3', sub='glued along the 1 x 2 rectangle, points on opposite sides'))
C51, p51 = pieces_of(KS['5-1']['corners'])
SC.append(scene([part(up(C51), PAL[1])] + [marker(up([(0, 1, 1)])[0])], seedir(up(C51), up([(0, 1, 1)])[0]), title='5-1 and its bad corner', sub='corner (0, 1, 1): 53 states, none completes'))
F3 = (F3[0], len(SC))
# --- Figure 4: the pair tiling 2 x 4-1 + 1 x 4-4 (pairs.json, first entry)
F4 = (len(SC),)
PR = json.load(open('../yangma/pairs.json'))[0]
L = lattice(PR['sublattice_hnf'])
cop = [(n, [tuple(p) for p in c]) for n, c in PR['copies']]
check('pair: 2 x 4/3 + 4/3 = covolume 4', sum(vol(c) for _, c in cop) == abs(int(np.round(np.linalg.det(np.array(L, float))))))
check('pair: copies congruent to 4-1, 4-1, 4-4', all(similar([tuple(p) for p in KS[n]['corners']], c) == 1 for n, c in cop))
col = {'4-1': '#4f8a8b', '4-4': PAL[0]}
SC.append(scene([part(up(KS['4-1']['corners']), col['4-1'])], bestdir(up(KS['4-1']['corners'])), title='4-1 (DICTO: D)', sub='four yangmas; no tiling of its own on the cubic grid (kit)'))
SC.append(scene([part(up(C44), col['4-4'])], d44, title='4-4 (DICTO: E)', sub='four yangmas; cannot fill space alone'))
dP = bestdir(up([p for _, c in cop for p in c]))
SC.append(scene([part(up(c), col[n]) for (n, _), c in zip(cop, explode([c for _, c in cop], 0.8))], dP, title='2 x 4-1 + 1 x 4-4', sub='one period, pulled apart; lattice (1,0,0), (0,1,2), (0,0,4)'))
patch = []
for t in itertools.product(range(-2, 3), range(-2, 3), range(-1, 2)):
    s = tuple(sum(t[k] * L[k][x] for k in range(3)) for x in range(3))
    for n, c in cop:
        Q = [tuple(p[x] + s[x] for x in range(3)) for p in c]; m = np.mean(Q, 0)
        if -0.01 <= m[0] <= 3.0 and -0.01 <= m[1] <= 3.0 and -0.5 <= m[2] <= 4.5: patch.append((n, Q))
bad = sum(1 for (a, A), (b, B) in itertools.combinations(patch, 2) if not separated(A, B))
check(f'pair: patch of {len(patch)} copies, pairwise interior-disjoint (exact)', bad == 0)
SC.append(scene([part(up(Q), col[n]) for n, Q in patch], dP, title='The pair fills space', sub=f'{len(patch)} copies; teal 4-1, gold 4-4'))
F4 = (F4[0], len(SC))
# --- Figure 5: one solid, two pieces
F5 = (len(SC),)
C21, p21 = pieces_of(KS['2-1']['corners'])
SC.append(scene([part(up(P), PAL[i]) for i, P in enumerate(p21)], bestdir(up(C21)), title='2-1: Goldberg 8-V at 60°', sub='two yangmas'))
OCT = [(0, 0, 1), (0, 2, 1), (1, 1, 0), (1, 1, 2), (2, 0, 1), (2, 2, 1)]
oy = decompose(OCT, 'yangma'); pieces_ok('octahedron = 8 yangmas', OCT, oy, Y)
ot = decompose(OCT, 'tetrapak'); pieces_ok('octahedron = 4 tetrapaks', OCT, ot, TP)
dO = bestdir(up(OCT))
SC.append(scene([part(up(P), PAL[i % len(PAL)]) for i, P in enumerate(explode(oy, 0.6))], dO, title='8-V at 90°: eight yangmas', sub='pulled apart'))
SC.append(scene([part(up(P), PAL[i + 5]) for i, P in enumerate(explode(ot, 0.6))], dO, title='the same: four tetrapaks', sub='pulled apart'))
F5 = (F5[0], len(SC))
# --- Figure 6: the new solids of seven and eight yangmas
F6 = (len(SC),)
for nm in ('7-2', '7-3', '8-0', '8-1', '8-2', '8-3', '8-4', '8-5'):
    C, pcs = pieces_of(NEW[nm]['corners']); pieces_ok(nm, C, pcs, Y)
    V, F = hull_exact([tuple(p) for p in C])
    SC.append(scene([part(up(P), PAL[i % len(PAL)]) for i, P in enumerate(pcs)], bestdir(up(C)), title=nm,
                    sub=f'{len(V)} corners · {len(F)} faces' + ('' if NEW[nm]['complex'] else ' · not a complex')))
F6 = (F6[0], len(SC))
tpl = open('template.html').read()
i0 = tpl.index('const SC = '); i1 = tpl.index(';\n', i0)
html = tpl[:i0] + 'const SC = ' + json.dumps([{k: s[k] for k in ('E', 'dir', 'parts')} for s in SC], separators=(',', ':')) + '; const PX = 1600' + tpl[i1:]
open('ym.html', 'w').write(html)
json.dump({'labels': [{'title': s['title'], 'sub': s['sub']} for s in SC], 'figs': [F1, F2, F3, F4, F5, F6]}, open('ym-labels.json', 'w'), indent=1)
print(len(SC), 'scenes'); print('FINAL ok' if ok else 'FINAL FAIL')
