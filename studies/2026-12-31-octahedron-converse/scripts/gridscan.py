"""Regenerates DICTO's grid survey (kit huge.py) without any pickle: same ten grids, same candidate rule, same float
edge filter (kit law.edge_dead) and rhombohedron test (kit law.rhomb), copied here.  FLOAT SEARCH ONLY: the survivors
it prints are then decided exactly by gridexact.py.
Usage: python3 gridscan.py count
       python3 gridscan.py run LO HI NPROC OUTFILE     (jobs LO..HI-1 of the fixed job list)"""
import itertools, sys, json, time, numpy as np, multiprocessing as mp

h = lambda c: np.array([[1, .5, 0], [.5, 1, 0], [0, 0, c]])
MET = [('cubic', np.eye(3), 4), ('hex 1', h(1.), 4), ('hex 8/3', h(8 / 3), 4), ('hex 3/2', h(1.5), 4), ('hex 3', h(3.), 3),
       ('hex 3/4', h(.75), 3), ('tet 2', np.diag([1, 1, 2.]), 3), ('tet 1/2', np.diag([1, 1, .5]), 3),
       ('tet 3', np.diag([1, 1, 3.]), 3), ('ortho 1 2 3', np.diag([1, 2, 3.]), 3)]
SG = np.array([s for s in itertools.product((1, -1), repeat=3)])

def edge_dead(an):                       # kit law.edge_dead, unchanged logic
    L = an + [180.]; mx = 360 - min(an) + .01; seen = {0}; st = [0]
    I = [round(l * 1e4) for l in L]
    while st:
        x = st.pop()
        for l in I:
            y = x + l
            if y <= mx * 1e4 and y not in seen: seen.add(y); st.append(y)
        if len(seen) > 400000: return []
    v = np.sort(np.array(list(seen))); out = []
    for a in an:
        t = round((360 - a) * 1e4); i = np.searchsorted(v, t)
        d = min([abs(int(v[j]) - t) for j in (i - 1, i) if 0 <= j < len(v)])
        if d > 30: out.append(a)
    return out

def rhomb(U, M):                         # kit law.rhomb
    U = np.array(U, float) / 2
    for i in range(3):
        u = U[i]; v, w = U[[j for j in range(3) if j != i]]; e = [v + w, v - w, 2 * u]
        g = np.array([[a @ M @ b for b in e] for a in e])
        if np.ptp(np.diag(g)) < 1e-9 and np.ptp(np.abs([g[0, 1], g[0, 2], g[1, 2]])) < 1e-9:
            return round(float(np.degrees(np.arccos(np.clip(g[0, 1] / g[0, 0], -1, 1)))), 2)
    return None

def jobs():
    J = []
    for mi, (nm, M, R) in enumerate(MET):
        for par in itertools.product((0, 1), repeat=3):
            vs = [v for v in itertools.product(*[[x for x in range(-R, R + 1) if x % 2 == p] for p in par]) if any(v) and next(x for x in v if x) > 0]
            for i0 in range(len(vs) - 2): J.append((mi, par, i0))
    return J

def work(a):
    mi, par, i0 = a; nm, M, R = MET[mi]; C = np.linalg.cholesky(M)
    vs = np.array([v for v in itertools.product(*[[x for x in range(-R, R + 1) if x % 2 == p] for p in par]) if any(v) and next(x for x in v if x) > 0]); n = len(vs)
    j, k = np.triu_indices(n - i0 - 1, 1); j = j + i0 + 1; k = k + i0 + 1
    U = np.stack([np.broadcast_to(vs[i0], (len(j), 3)), vs[j], vs[k]], 1); D = np.linalg.det(U.astype(float)); U = U[abs(D) > .5]
    if not len(U): return 0, []
    Gc = np.gcd.reduce(U.reshape(len(U), 9), axis=1); U = U[Gc == 1] if par != (0, 0, 0) else U[Gc == 2]
    if not len(U): return 0, []
    Q = U / 2 @ C; inv = np.linalg.inv(Q)
    n_ = np.einsum('aij,sj->asi', inv, SG); n_ /= np.linalg.norm(n_, axis=2)[:, :, None]
    idx = [(s, [t for t in range(8) if (SG[t] != SG[s]).sum() == 1 and SG[t][ax] != SG[s][ax]][0]) for ax in range(3) for s in range(8) if SG[s][ax] == 1]
    A = np.stack([180 - np.degrees(np.arccos(np.clip((n_[:, s] * n_[:, t]).sum(1), -1, 1))) for s, t in idx], 1)
    keep = []
    for u, a in zip(U, A):
        an = sorted(set(np.round(a, 4).tolist()))
        if edge_dead(an): continue
        keep.append((nm, u.tolist(), an, rhomb(u, M)))
    return len(U), keep

if __name__ == '__main__':
    J = jobs()
    if sys.argv[1] == 'count': print('jobs', len(J)); sys.exit()
    lo, hi, npr, out = int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
    t0 = time.time(); tot = 0; K = []
    with mp.Pool(npr) as p:
        for c, k in p.imap_unordered(work, J[lo:hi], chunksize=1):
            tot += c; K += k
    with open(out, 'a') as f:
        f.write(json.dumps({'lo': lo, 'hi': hi, 'candidates': tot, 'keep': K}) + '\n')
    print('jobs', lo, hi, 'candidates', tot, 'kept', len(K), 'rhombohedral', sum(1 for x in K if x[3] is not None), 'secs', round(time.time() - t0))
