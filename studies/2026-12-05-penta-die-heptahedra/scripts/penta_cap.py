# What closes the outer surface of the Penta-die's shells with whole pieces? (DICTO 6 Dec 2026, on the film: "why didn't it cap
# completely on the last cycle"). With Claude (Anthropic). Double precision; run from this study folder.
# Model (from #126): in the cone of each of the 360 tetrahedra (apex 0, X1 = face centre, X2, X3 = corners), put a_j = (2/3) X_j and
# t = coordinates of a point in the basis a_j. A shell-n copy is the cell m + [0,1]^3 (m >= 0, |m| = n) cut to sum(t - m) <= 3/2, its
# flip is the rest of the cell. The level s = sum t is constant on the die scaled by 2s/3 (X1, X2, X3 lie in one face plane), so
# "level" measures how far out a point is, in shell steps, with the same value on every face.
# Endings tested (whole pieces only):
#   E0  shells 0-3 with flips (the v1 film's end);   Ea  E0 + shell-4 copies (no flips);   Eb  shells 0-2 with flips + shell-3 copies.
# Measured with the real pieces (hull planes of cut(T) and the flips, as penta_fill.py), by random points:
#   (1) every sample point: number of pieces containing it, and agreement with the cell model's prediction (must be 100%);
#   (2) coverage by level band; L = lowest level of an uncovered point, U = highest corner level of any piece;
#   (3) rays from the centre: the level where each ray first leaves the solid, and whether it re-enters (a window under an overhang).
# Overlaps: the shell-4 copies (new for the film) against every near piece of Ea, LP depth as penta_shells.py.
# Control: the regular dodecahedron's 60, the same code. FINAL ok only if both have 0 overlapping pairs and 100% model agreement.
import sys, numpy as np
import multiprocessing as mp
from scipy.spatial import ConvexHull, cKDTree
_src = open('scripts/penta_shells.py').read(); exec(_src.split('\ngrow(tets(DV, DF)')[0].replace('NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1', 'NS = 1'))
NPTS = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
NRAY = int(sys.argv[2]) if len(sys.argv) > 2 else 3000
def flipT(T):
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)
def multisets(n): return [(i, j, n - i - j) for i in range(n + 1) for j in range(n + 1 - i)]
ENDINGS = {'E0': {(s, k) for s in range(4) for k in ('copy', 'flip')},
           'Ea': {(s, k) for s in range(4) for k in ('copy', 'flip')} | {(4, 'copy')},
           'Eb': {(s, k) for s in range(3) for k in ('copy', 'flip')} | {(3, 'copy')}}
G = {}
def setup(core):
    A = np.array([np.column_stack([(2 / 3) * T[1], (2 / 3) * T[2], (2 / 3) * T[3]]) for T in core]); Ainv = np.linalg.inv(A)
    P, lab = [], []
    for ci, T in enumerate(core):
        a = [(2 / 3) * T[x] for x in (1, 2, 3)]
        for n in range(5):
            for m in multisets(n):
                U = T + sum(mj * aj for mj, aj in zip(m, a))
                P.append(cut(U)); lab.append((n, 'copy'))
                if n <= 3: P.append(flipT(U)); lab.append((n, 'flip'))
    H = [ConvexHull(p).equations for p in P]; cen = np.array([p.mean(0) for p in P]); rad = max(np.linalg.norm(p - p.mean(0), axis=1).max() for p in P)
    G.update(core=core, A=A, Ainv=Ainv, P=P, lab=lab, H=H, cen=cen, rad=rad, tree=cKDTree(cen))
def tcoords(x):  # cone t-coordinates of points x (N,3): the cone whose smallest coordinate is largest
    t = np.einsum('kij,nj->nki', G['Ainv'], x); best = t.min(2).argmax(1); return t[np.arange(len(x)), best]
def model(x, ending):  # cell-model prediction: covered?
    t = tcoords(x); m = np.floor(t + 1e-12); n = m.sum(1).astype(int); part = np.where((t - m).sum(1) <= 1.5, 'copy', 'flip')
    return np.array([(int(a), b) in ENDINGS[ending] for a, b in zip(n, part)]), t.sum(1)
def count(x, ending):  # real pieces containing each point
    out = np.zeros(len(x), int)
    for i, p in enumerate(x):
        for j in G['tree'].query_ball_point(p, G['rad'] + 1e-9):
            if G['lab'][j] in ENDINGS[ending] and np.all(G['H'][j][:, :3] @ p + G['H'][j][:, 3] <= 1e-9): out[i] += 1
    return out
def job_points(args):
    x, ending = args; c = count(x, ending); pred, s = model(x, ending); return c, pred, s
def job_ray(args):  # one direction: covered flags along the ray at levels 0.02 .. 7.0
    u, ending = args; s = np.arange(0.02, 7.0, 0.01)
    lvl1 = tcoords(u[None])[0].sum(); x = np.outer(s / lvl1, u)  # level is linear along a ray
    c = count(x, ending) > 0; return s, c
def depth_job(args):
    i, js = args; return i, [(j, d) for j in js if (d := depth(G['P'][i], G['P'][j])) > 1e-7]
def corner_level(ending):
    idx = [i for i, l in enumerate(G['lab']) if l in ENDINGS[ending]]
    return max(tcoords(G['P'][i]).sum(1).max() for i in idx)
def run(core, label, pool_size=20):
    setup(core); rng = np.random.default_rng(7); ok = True
    print(f'{label}: {len(G["P"])} pieces built (copies of shells 0-4, flips of shells 0-3)', flush=True)
    with mp.get_context('fork').Pool(pool_size) as pool:
        # overlaps of the shell-4 copies against every near piece of Ea
        new = [i for i, l in enumerate(G['lab']) if l == (4, 'copy')]; inEa = {i for i, l in enumerate(G['lab']) if l in ENDINGS['Ea']}
        jobs = [(i, [j for j in G['tree'].query_ball_point(G['cen'][i], 2 * G['rad']) if j in inEa and j != i and not (G['lab'][j] == (4, 'copy') and j < i)]) for i in new]
        print(f'{label}: {len(new)} shell-4 copies, {sum(len(j) for _, j in jobs)} near pairs to test', flush=True)
        bad = 0; worst = 0.0
        for c, (i, res) in enumerate(pool.imap_unordered(depth_job, jobs, chunksize=10)):
            bad += len(res); worst = max([worst] + [d for _, d in res])
            if c % 500 == 0: print(f'PROGRESS {c / len(jobs) * 0.6:.2f} {label} overlaps', flush=True)
        print(f'{label}: shell-4 copies overlapping pairs {bad}, worst depth {worst:.3e}', flush=True); ok &= bad == 0
        for e in ENDINGS:
            U = corner_level(e)
            # points uniform in the level band [3, U + 0.1] (by radius in the scaled die: sample a ball, keep the band)
            x = rng.normal(size=(NPTS, 3)); x /= np.linalg.norm(x, axis=1)[:, None]
            lev = (27 + rng.random(NPTS) * ((U + 0.1) ** 3 - 27)) ** (1 / 3)  # uniform in volume between levels 3 and U + 0.1
            x = x / tcoords(x).sum(1)[:, None] * lev[:, None]
            res = pool.map(job_points, [(x[k:k + 200], e) for k in range(0, len(x), 200)])
            c = np.concatenate([r[0] for r in res]); pred = np.concatenate([r[1] for r in res]); s = np.concatenate([r[2] for r in res])
            agree = np.mean((c > 0) == pred); over = int((c >= 2).sum()); ok &= agree == 1.0 and over == 0
            L = s[c == 0].min() if (c == 0).any() else float('nan')
            bands = ' '.join(f'{b:.2f}:{np.mean(c[(s >= b) & (s < b + 0.25)] > 0):.3f}' for b in np.arange(3.0, U + 0.01, 0.25) if ((s >= b) & (s < b + 0.25)).any())
            print(f'{label} {e}: L (lowest uncovered level) {L:.3f}, U (highest corner level) {U:.3f}; {NPTS} points, model agreement {agree:.4f}, in two or more {over}', flush=True)
            print(f'{label} {e}: coverage by level band (start:fraction) {bands}', flush=True)
            u = rng.normal(size=(NRAY, 3)); u /= np.linalg.norm(u, axis=1)[:, None]
            exit_, top, reenter = [], [], 0
            for ss, cc in pool.map(job_ray, [(v, e) for v in u], chunksize=20):
                k = np.argmin(cc) if not cc.all() else len(cc) - 1; exit_.append(ss[k]); top.append(ss[np.nonzero(cc)[0].max()]); reenter += bool(cc[k:].any())
            exit_ = np.array(exit_); top = np.array(top)
            q = np.percentile(exit_, [0, 5, 25, 50, 75, 95, 100])
            print(f'{label} {e}: rays {NRAY}: first exit level percentiles 0/5/25/50/75/95/100 = ' + ' '.join(f'{v:.2f}' for v in q) +
                  f'; outermost covered level max {top.max():.2f}; rays that re-enter the solid after leaving it (spike or overhang beside the ray) {reenter / NRAY:.3f}', flush=True)
            print(f'PROGRESS {0.6 + 0.4 * (list(ENDINGS).index(e) + 1) / 3:.2f} {label} endings', flush=True)
    return ok
ok1 = run(tets(DV, DF), 'CONTROL dodecahedron')
ok2 = run(tets(V, F), 'Penta-die')
print('FINAL ok' if ok1 and ok2 else 'FINAL FAIL (overlaps or the cell model disagrees with the real pieces)')
