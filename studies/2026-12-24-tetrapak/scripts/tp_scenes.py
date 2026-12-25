"""Scenes for the five-tetrapak paper figures (25 Dec 2026; with Claude (Anthropic)), gold-standard pipeline:
three.js scenes (template from studies 2026-12-09-dehn-zero-sweep) -> shots.mjs (Playwright, 1600 px) -> tp_compose.py.
Exact checks (integers) before drawing; prints FINAL ok only if all pass.
Scenes: 0 tetrapak; 1 twice-enlarged tetrapak = 8 tetrapaks (pulled apart); 2 Seamons' seven (one corner piece lifted off,
see-through); 3 our five (three corner pieces lifted off, see-through); 4 five (Lean coordinates) assembled; 5 five pulled
apart; 6 the other convex complex of five; 7 its face-to-face tiling (patch); then for tetrapak, two, three, fourA, fourB:
assembled and a patch of the periodic face-to-face tiling (8..17)."""
import os, sys, json, itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
HERE = os.path.dirname(os.path.abspath(__file__)); ST = os.path.join(HERE, '..')
D = json.load(open(os.path.join(HERE, 'results_q3.json')))
ok = True
def check(name, c):
    global ok; print(('ok   ' if c else 'FAIL ') + name, flush=True); ok &= bool(c)
def d2(p, q): return int(sum((a - b) ** 2 for a, b in zip(p, q)))
def vol6(T):
    a, b, c = [np.array(T[i]) - np.array(T[0]) for i in (1, 2, 3)]; return int(round(abs(np.linalg.det(np.array([a, b, c])))))
def is_tp(T):
    e = {(i, j): d2(T[i], T[j]) for i, j in itertools.combinations(range(4), 2)}
    f = [k for k, v in e.items() if v == 4]
    return sorted(e.values()) == [3, 3, 3, 3, 4, 4] and len(f) == 2 and not set(f[0]) & set(f[1])
def hull6(P):
    h = ConvexHull(np.array(P, float)); return sum(vol6([P[0]] + [P[i] for i in s]) for s in h.simplices)
def hs(P):   # facet half-spaces, normalised: rows (n, -d) with n.x <= d
    h = ConvexHull(np.array(P, float)); E = np.unique(np.round(h.equations, 9), axis=0); return E
def depth(P, Q):
    A = np.r_[hs(P), hs(Q)]; r = linprog([0, 0, 0, -1], A_ub=np.c_[A[:, :3], np.ones(len(A))], b_ub=-A[:, 3], bounds=[(None, None)] * 3 + [(None, 1)], method='highs')
    return -r.fun if r.status == 0 else 0.0
def apply(pl, P, conv):
    (perm, sg), t = pl
    out = []
    for p in P:
        if conv == 0: q = [sg[k] * p[perm[k]] for k in range(3)]
        else:
            q = [0, 0, 0]
            for k in range(3): q[perm[k]] = sg[k] * p[k]
        out.append([q[k] + t[k] for k in range(3)])
    return out
def row(n, tiles=None, tag=None):
    rs = [r for r in D[str(n)]['rows'] if r.get('convex', True) and (tiles is None or r['tiles'] == tiles)]
    if tag == 'fourB': rs = [r for r in rs if 'E=12' in r['desc']]
    if tag == 'fourA': rs = [r for r in rs if 'E=12' not in r['desc']]
    return rs[0]
def patch(r, reach):
    """copies of the solid from the placements and lattice; choose the convention that gives no overlaps"""
    P = r['corners']; L = np.array(r['lattice']); best = None
    for conv in (0, 1):
        base = [apply(pl, P, conv) for pl in r['placements']]
        cop = []
        for n in itertools.product(range(-2, 3), repeat=3):
            sh = np.array(n) @ L
            for B in base:
                Q = (np.array(B) + sh).tolist()
                if np.linalg.norm(np.mean(Q, 0) - np.mean(P, 0)) <= reach: cop.append(Q)
        rad = max(np.linalg.norm(np.array(P) - np.mean(P, 0), axis=1)) * 2 + 1e-9
        bad = sum(1 for A, B in itertools.combinations(cop, 2) if np.linalg.norm(np.mean(A, 0) - np.mean(B, 0)) < rad and depth(A, B) > 1e-9)
        if bad == 0: return (0, conv, cop)
        if best is None or bad < best[0]: best = (bad, conv, cop)
    return best
INK = '#1a140e'
NB = ['#6b3fa0', '#9a78c8', '#4f8a8b', '#b5654a', '#7d8f4e']   # neighbours: no gold, so the central copy stands out
PAL = ['#d9a441', '#6b3fa0', '#9a78c8', '#8a5a24', '#f0d48a', '#4f8a8b', '#b5654a', '#7d8f4e']
def faces(P):
    P = np.array(P, float); h = ConvexHull(P); G = {}
    for s, e in zip(h.simplices, h.equations): G.setdefault(tuple(np.round(e, 8)), set()).update(s)
    out = []
    for e, ids in G.items():
        ids = list(ids); c = P[ids].mean(0); n = np.array(e[:3]); u = P[ids[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        ids.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); out.append(ids)
    return out
def part(P, col, a=1.0, edges=True):
    P = np.array(P, float); F = faces(P); t = []
    for f in F: t += [[f[0], f[k], f[k + 1]] for k in range(1, len(f) - 1)]
    E = sorted({tuple(sorted((f[k], f[(k + 1) % len(f)]))) for f in F for k in range(len(f))})
    return {'v': np.round(P, 5).tolist(), 't': [list(map(int, x)) for x in t], 'c': [col] * len(t), 'a': a,
            'tubes': [[int(x), int(y), INK, None] for x, y in E] if edges else [], 'rad': 0.006, 'balls': []}
def score(P, d):
    P = np.array(P, float); d = d / np.linalg.norm(d); ar = []
    for f in faces(P):
        Q = P[f]; n = np.cross(Q[1] - Q[0], Q[2] - Q[0]); n /= np.linalg.norm(n)
        if n @ (Q.mean(0) - P.mean(0)) < 0: n = -n
        if n @ d > 0.05: ar.append(0.5 * abs(sum(np.cross(Q[k] - Q[0], Q[k + 1] - Q[0]) @ d for k in range(1, len(Q) - 1))))
    return (len(ar) >= 3) * min(ar) if ar else 0
CANDS = [np.array((np.cos(t) * np.cos(e), np.sin(e), np.sin(t) * np.cos(e))) for t in np.linspace(0, 2 * np.pi, 72, endpoint=False) for e in np.radians([12, 22, 32, 42])]
def bestdir(P): return max(CANDS, key=lambda d: score(P, d))
def scene(parts, d, pad=1.10, title='', sub=''):
    pts = np.vstack([np.array(p['v']) for p in parts]); ctr = (pts.max(0) + pts.min(0)) / 2
    for p in parts: p['v'] = (np.array(p['v']) - ctr).round(5).tolist()
    d = np.array(d) / np.linalg.norm(d); up = np.array([0, 1, 0.]); x = np.cross(up, d); x /= np.linalg.norm(x); y = np.cross(d, x)
    q = (pts - ctr) @ np.c_[x, y]; E = float(np.abs(q).max()) * pad
    for p in parts: p['rad'] = 0.006
    return {'E': round(E, 4), 'dir': [round(float(c), 5) for c in d], 'parts': parts, 'title': title, 'sub': sub}
def corona(cop, P0):
    """the central copy and the copies that share a whole facet (three corners) with it"""
    c0 = min(cop, key=lambda Q: np.linalg.norm(np.mean(Q, 0) - np.mean(P0, 0)))
    S0 = {tuple(np.round(p, 6)) for p in c0}
    nb = [Q for Q in cop if Q is not c0 and len(S0 & {tuple(np.round(p, 6)) for p in Q}) >= 3]
    return c0, nb
def explode(Ps, k):
    c0 = np.vstack(Ps).mean(0); return [(np.array(P) + k * (np.mean(P, 0) - c0)).tolist() for P in Ps]
SC = []
# --- history row: tetrapak, 8 in the twice-enlarged one, Seamons' seven, our five
tp = row(1)['corners']; check('tetrapak corners', sorted(map(tuple, tp)) == sorted([(0, 0, 0), (0, 0, 2), (1, -1, 1), (1, 1, 1)]))
_, conv1, tcells = patch(row(1), 4.5)
big = [[2 * c for c in p] for p in tp]; bh = hs(big)
inside = [T for T in tcells if all((bh[:, :3] @ np.array(p, float) + bh[:, 3] <= 1e-9).all() for p in T)]
check('the twice-enlarged tetrapak holds exactly 8 tetrapak cells of the tiling', len(inside) == 8 and sum(vol6(T) for T in inside) == hull6(big))
corner = lambda c: [T for T in inside if c in T][0]
cc = [corner(c) for c in big]; check('four corner cells, distinct', len({tuple(map(tuple, T)) for T in cc}) == 4)
mid = [T for T in inside if T not in cc]
dB = bestdir(big)
SC.append(scene([part(tp, PAL[0])], bestdir(tp), title='The tetrapak', sub="Sommerville's No. 1: edges 2, 2 and √3 (four times)"))
SC.append(scene([part(T, PAL[i]) for i, T in enumerate(explode(inside, 0.55))], dB, title='Eight tetrapaks', sub='the tetrapak enlarged twice, pulled apart'))
lift = lambda T, k=0.9: (np.array(T) + k * (np.mean(T, 0) - np.mean(big, 0))).tolist()
seven = [T for T in inside if T is not cc[1]]
SC.append(scene([part(T, PAL[0]) for T in seven] + [part(lift(cc[1]), '#bfb6a8', a=0.30)], dB, title="Seamons' seven (2026)", sub='one corner tetrapak lifted off'))
fiv = mid + [cc[0]]
SC.append(scene([part(T, PAL[1] if T is not cc[0] else PAL[0]) for T in fiv] + [part(lift(cc[k]), '#bfb6a8', a=0.30) for k in (1, 2, 3)], dB,
                title='Five (this paper)', sub='three corner tetrapaks lifted off'))
for T in inside + seven: check('cell is a tetrapak', is_tp(T))
# congruence of the history-row five with the Lean five
FL = [(0, 0, 0), (0, 0, 2), (1, -1, -1), (1, -1, 1), (1, 1, -1), (1, 1, 1), (2, 0, 0)]
fc = sorted({tuple(p) for T in fiv for p in T}); fc = [p for p in fc if p in [tuple(q) for q in np.array(fiv).reshape(-1, 3)[ConvexHull(np.array(fiv, float).reshape(-1, 3)).vertices].astype(int).tolist()]]
check('the octahedron plus one corner cell is congruent to the Lean five (sorted squared distances)',
      sorted(d2(a, b) for a, b in itertools.combinations(fc, 2)) == sorted(d2(a, b) for a, b in itertools.combinations(FL, 2)))
# --- five, Lean coordinates
r5 = row(5, tiles=False); check('five row has the Lean corners', sorted(map(tuple, r5['corners'])) == sorted(FL))
cells5 = r5['cells']; d5 = bestdir(r5['corners'])
SC.append(scene([part(T, PAL[i]) for i, T in enumerate(cells5)], d5, title='five', sub='7 corners · 4 triangles + 3 quadrilaterals · volume 10/3'))
SC.append(scene([part(T, PAL[i]) for i, T in enumerate(explode(cells5, 0.7))], d5, title='five, pulled apart', sub='five tetrapaks, glued face to face'))
r5t = row(5, tiles=True); d5t = bestdir(r5t['corners'])
SC.append(scene([part(T, PAL[i]) for i, T in enumerate(r5t['cells'])], d5t, title='the other convex complex of five', sub='a pentahedron'))
bad, conv, cop = patch(r5t, 3.2); check(f'other five: tiling patch of {len(cop)} copies, no overlaps', bad == 0)
c0, nb = corona(cop, r5t['corners']); check(f'other five: {len(nb)} face neighbours', len(nb) >= 4)
ex = explode([c0] + nb, 0.9)
SC.append(scene([part(Q, PAL[0] if i == 0 else NB[i % 5]) for i, Q in enumerate(ex)], d5t, pad=1.04,
                title='its face-to-face tiling', sub=f'one copy (gold) and its {len(nb)} face neighbours, pulled apart'))
# --- the small ones
for n, tag, sub in [(1, 'tetrapak', '1 tetrapak'), (2, 'two', '2 tetrapaks'), (3, 'three', '3 tetrapaks'), (4, 'fourA', '4 tetrapaks'), (4, 'fourB', '4 tetrapaks: an octahedron')]:
    r = row(n, tag=tag); dd = bestdir(r['corners'])
    check(f'{tag}: cells are tetrapaks and fill the hull', all(is_tp(T) for T in r['cells']) and sum(vol6(T) for T in r['cells']) == hull6(r['corners']))
    SC.append(scene([part(T, PAL[i]) for i, T in enumerate(r['cells'])], dd, title=tag, sub=sub))
    bad, conv, cop = patch(r, 3.0); check(f'{tag}: tiling patch of {len(cop)} copies, no overlaps', bad == 0)
    nper = len(r['placements']); check(f'{tag}: {nper} copies per period x volume = covolume', nper * hull6(r['corners']) == 6 * abs(round(np.linalg.det(np.array(r['lattice'], float)))))
    c0, nb = corona(cop, r['corners']); check(f'{tag}: {len(nb)} face neighbours', len(nb) >= 4)
    ex = explode([c0] + nb, 0.9)
    SC.append(scene([part(Q, PAL[0] if i == 0 else NB[i % 5]) for i, Q in enumerate(ex)], dd, pad=1.04, title=f'{tag}: face-to-face tiling', sub=f'one copy (gold), its {len(nb)} face neighbours; {nper} copies per period'))
# --- five tiles space, not face to face (26 Dec 2026): the periodic tiling of the Lean entry (FiveTiles.lean)
FT = json.load(open(os.path.join(HERE, 'five_sol.json')))
def _near(pp, sg, t):
    """the same copy moved by a lattice vector so that its centroid is nearest the centroid of five (as gen_small does)"""
    c = np.array([[sg[k] * v[pp[k]] for k in range(3)] for v in FL], float).mean(0) + t; best = None
    for n in itertools.product(range(-6, 7), repeat=3):
        sh = np.array(n) @ np.array(FT['period']); d = np.linalg.norm(c + sh - np.mean(FL, 0))
        if best is None or d < best[0]: best = (d, sh)
    return [int(x) for x in np.array(t) + best[1]]
rft = {'corners': [list(p) for p in FL], 'placements': [[[pp, sg], _near(pp, sg, t)] for pp, sg, t in FT['placements']], 'lattice': FT['period']}
check('five tiling: 6 copies per period x volume = covolume', len(rft['placements']) * hull6(FL) == 6 * abs(round(np.linalg.det(np.array(FT['period'], float)))))
bad, conv, cop = patch(rft, 3.6); check(f'five tiling: patch of {len(cop)} copies, no overlaps', bad == 0)
from fractions import Fraction as Fq
def _facets(P):
    """the facets of a convex polytope with integer corners, as sets of corners (exact)"""
    P = [tuple(int(round(x)) for x in p) for p in P]; F = set()
    for a, b, c in itertools.combinations(P, 3):
        n = np.cross(np.subtract(b, a), np.subtract(c, a)).astype(int)
        if not n.any(): continue
        sd = [int(n @ np.subtract(p, a)) for p in P]
        if min(sd) >= 0 or max(sd) <= 0: F.add(frozenset(p for p, x in zip(P, sd) if x == 0))
    return F
def _hull2(pts):
    pts = sorted(set(pts)); cr = lambda o, a, b: (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0]); lo, up = [], []
    for q in pts:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], q) <= 0: lo.pop()
        lo.append(q)
    for q in reversed(pts):
        while len(up) >= 2 and cr(up[-2], up[-1], q) <= 0: up.pop()
        up.append(q)
    return lo[:-1] + up[:-1]
def _clip_area(sub_, clp):
    cr = lambda o, a, b: (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0]); out = sub_
    for i in range(len(clp)):
        a, b = clp[i], clp[(i+1) % len(clp)]; inp, out = out, []
        for j in range(len(inp)):
            p, q = inp[j], inp[(j+1) % len(inp)]; dp, dq = cr(a, b, p), cr(a, b, q)
            if dp >= 0: out.append(p)
            if (dp >= 0) != (dq >= 0): t = Fq(dp) / (dp - dq); out.append((p[0] + t*(q[0]-p[0]), p[1] + t*(q[1]-p[1])))
        if not out: return 0
    return abs(sum(out[i][0]*out[(i+1) % len(out)][1] - out[(i+1) % len(out)][0]*out[i][1] for i in range(len(out)))) / 2
def contact(A, B):
    """exact: 0 = no contact of positive area; 2 = a whole common face; 1 = a polygon of positive area, not a whole face"""
    FA, FB = _facets(A), _facets(B)
    if FA & FB: return 2
    Bi = [tuple(int(round(x)) for x in p) for p in B]
    for f in FA:
        fl = list(f); a, b, c = fl[:3]; n = np.cross(np.subtract(b, a), np.subtract(c, a)).astype(int)
        sA = [int(n @ np.subtract(p, a)) for p in [tuple(int(round(x)) for x in q) for q in A]]
        sB = [int(n @ np.subtract(p, a)) for p in Bi]
        if not ((max(sA) > 0 and max(sB) <= 0) or (min(sA) < 0 and min(sB) >= 0)): continue
        on = [p for p, x in zip(Bi, sB) if x == 0]
        if len(on) < 3: continue
        k = int(np.argmax(np.abs(n))); pr = lambda p: tuple(p[i] for i in range(3) if i != k)
        if _clip_area(_hull2([pr(p) for p in fl]), _hull2([pr(p) for p in on])) > 0: return 1
    return 0
_, _, cop5 = patch(rft, 5.5)
c0 = min(cop5, key=lambda Q: np.linalg.norm(np.mean(Q, 0) - np.mean(FL, 0)))
kinds = [(Q, contact(c0, Q)) for Q in cop5 if Q is not c0]
whole = [Q for Q, t in kinds if t == 2]; partial = [Q for Q, t in kinds if t == 1]
check(f'five tiling: the central copy meets {len(whole)} copies in a whole common face and {len(partial)} in part of a face (8 or 10 in all, faces_check.py)', len(partial) >= 1 and len(whole) + len(partial) in (8, 10))
dft = bestdir(FL)
SC.append(scene([part(Q, PAL[0] if i == 0 else ('#6b3fa0' if i <= len(whole) else '#4f8a8b')) for i, Q in enumerate(explode([c0] + whole + partial, 0.9))], dft, pad=1.04,
                title='five tiles space', sub=f'gold: one copy · violet: {len(whole)} whole common faces · teal: {len(partial)} part faces'))
per = [Q for Q in cop5 if np.linalg.norm(np.mean(Q, 0) - np.mean(c0, 0)) <= 3.0]
SC.append(scene([part(Q, PAL[0] if Q is c0 else NB[i % 5]) for i, Q in enumerate(per)], dft, title='a patch of the tiling', sub=f'{len(per)} copies; period (2,0,0), (0,2,0), (1,1,5)'))
tpl = open(os.path.join(ST, 'renders', 'html', 'template.html')).read()
i0 = tpl.index('const SC = '); i1 = tpl.index(';\n', i0)
html = tpl[:i0] + 'const SC = ' + json.dumps([{k: s[k] for k in ('E', 'dir', 'parts')} for s in SC], separators=(',', ':')) + '; const PX = 1600' + tpl[i1:]
open(os.path.join(ST, 'renders', 'html', 'tp.html'), 'w').write(html)
json.dump([{'title': s['title'], 'sub': s['sub']} for s in SC], open(os.path.join(ST, 'renders', 'tp-labels.json'), 'w'), indent=1)
print(len(SC), 'scenes'); print('FINAL ok' if ok else 'FINAL FAIL')
