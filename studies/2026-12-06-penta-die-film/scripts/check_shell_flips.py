# Do the flips of the shell pieces fit? (for the Penta-die film, DICTO 6 Dec 2026: "I would like a few shells"). With Claude (Anthropic).
# Double precision, LP pair test as in the 2026-12-05-penta-die-heptahedra study (penta_shells.py, penta_flips.py; run from that folder).
# Pieces: the 360 body heptahedra and their copies through shell S by the shell rule (copies moved by (2/3)(X - apex) for the three cut
# corners X; duplicates removed), and the flip of every one of them (point reflection through its parallelepiped centre). Every flip is
# tested against every nearby piece (copies and other flips); overlapping pairs counted by class (flip of shell n vs copy/flip of shell m).
# Control first: the regular dodecahedron's 60, same code. FINAL ok only if both have no overlapping pairs.
import sys, numpy as np
import multiprocessing as mp
from scipy.spatial import cKDTree
_src = open('scripts/penta_shells.py').read(); exec(_src.split('\ngrow(tets(DV, DF)')[0].replace('NS = int(sys.argv[1]) if len(sys.argv) > 1 else 1', 'NS = 1'))
S = int(sys.argv[1]) if len(sys.argv) > 1 else 3
def flipT(T):
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)
def shells(core):
    seen = {tuple(np.round(T.ravel(), 7)) for T in core}; layer = list(core); out = [(T, 0) for T in core]
    for s in range(1, S + 1):
        new = []
        for T in layer:
            for x in (1, 2, 3):
                U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
                if k not in seen: seen.add(k); new.append(U)
        out += [(T, s) for T in new]; layer = new
    return out
P = None
def work(args):
    i, js = args; res = []
    for j in js:
        dd = depth(P[i], P[j])
        if dd > 1e-7: res.append((j, dd))
    return i, res
def check(core, label):
    global P
    Ts = shells(core); n = len(Ts)
    P = [cut(T) for T, _ in Ts] + [flipT(T) for T, _ in Ts]; sh = [s for _, s in Ts] * 2; kind = ['copy'] * n + ['flip'] * n
    cen = np.array([p.mean(0) for p in P]); rad = max(np.ptp(p, 0).max() for p in P); tree = cKDTree(cen)
    jobs = [(i, [j for j in tree.query_ball_point(cen[i], 2 * rad) if j != i and not (n <= j < i)]) for i in range(n, 2 * n)]
    print(f'{label}: {n} copies (shells 0..{S}), {n} flips, {sum(len(j) for _, j in jobs)} near pairs to test', flush=True)
    bad = {}; worst = 0.0
    with mp.get_context("fork").Pool(20) as pool:
        for c, (i, res) in enumerate(pool.imap_unordered(work, jobs, chunksize=20)):
            for j, dd in res:
                k = f'flip{sh[i]}-{kind[j]}{sh[j]}'; bad[k] = bad.get(k, 0) + 1; worst = max(worst, dd)
            if c % 1000 == 0: print(f'PROGRESS {c / len(jobs):.2f} {label}', flush=True)
    print(f'{label}: overlapping pairs {bad or 0}, worst depth {worst:.3e}', flush=True)
    return not bad
ok1 = check(tets(DV, DF), 'CONTROL dodecahedron')
ok2 = check(tets(V, F), 'Penta-die')
print('FINAL ok' if ok1 and ok2 else 'FINAL FAIL (flips of shell pieces overlap; see pairs)')
