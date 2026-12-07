# Gap pilot by REPRESENTATIVE SECTORS (DICTO 8 Dec 2026: not complete shells): for each cell, the #126 heptahedra of its centre cones, their flips, and NSH shells of copies (DICTO's shell rule)
# with their flips; random points in balls of radius f x the cell's circumradius: points in no piece (gaps) and in two or more (overlaps).
# Control: the regular dodecahedron (no gaps expected inside its build, as in the Penta-die study). With Claude (Anthropic). Float.
import json, os, glob, itertools, numpy as np
from scipy.spatial import ConvexHull, cKDTree
os.environ.setdefault('DIE', glob.glob('../data/*.json')[0])
src = open('../../2026-12-07-ekp-fair-die/scripts/ekp_shells.py').read()
exec(src.split('\ngrow(tets(DV, DF)')[0].replace('NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1', 'NS = 1'))
def flipT(T):
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)
def pieces(core, nsh):
    P = [cut(T) for T in core] + [flipT(T) for T in core]; seen = {tuple(np.round(T.ravel(), 7)) for T in core}; layer = list(core)
    for _ in range(nsh):
        new = []
        for T in layer:
            for x in (1, 2, 3):
                U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
                if k not in seen: seen.add(k); new.append(U)
        P += [cut(T) for T in new] + [flipT(T) for T in new]; layer = new
    return P
def sectors(V, F):
    # one representative per corner-distance class and per face-size class (DICTO: representative sectors, not complete shells)
    reps = {}
    for v in V: reps.setdefault(('corner', round(float(np.linalg.norm(v)), 5)), v)
    for f in F: reps.setdefault(('face', len(f)), np.array(V)[f].mean(0))
    return reps
def test(V, F, label, nsh=int(os.environ.get('NSH', '1')), n=1500, seed=1):
    core = tets(V, F); P = pieces(core, nsh); R = np.linalg.norm(V, axis=1).max(); rb = 0.2 * R
    cen = np.array([p.mean(0) for p in P]); rad = max(np.ptp(p, 0).max() for p in P); rng = np.random.default_rng(seed); out = []
    for key, s0 in sectors(V, F).items():
        near = [j for j in range(len(P)) if np.linalg.norm(cen[j] - s0) < rb + rad]; H = [ConvexHull(P[j]).equations for j in near]
        x = rng.normal(size=(n, 3)); x /= np.linalg.norm(x, axis=1)[:, None]; x = s0 + x * rb * rng.random(n)[:, None] ** (1 / 3)
        cnt = np.array([sum(1 for h in H if np.all(h[:, :3] @ p + h[:, 3] <= 1e-9)) for p in x])
        out.append((key, int((cnt == 0).sum()), int((cnt >= 2).sum())))
    print(f'{label}: ' + '; '.join(f'{k[0]} {k[1]}: gaps {g}, overlaps {o}' for k, g, o in out), flush=True); return out
c = test(DV, DF, 'CONTROL dodecahedron')
for path in sorted(glob.glob('../data/' + os.environ.get('ONLY', '*') + '.json')):
    d = json.load(open(path))['die']; test(np.array(d['vertices'], float), d['faces'], os.path.basename(path)[:-5])
print('FINAL ok' if all(g == 0 and o == 0 for _, g, o in c) else 'FINAL FAIL (control)')
