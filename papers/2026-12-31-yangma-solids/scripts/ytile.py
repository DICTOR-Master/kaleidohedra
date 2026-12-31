# Periodic tilings on the cubic grid for the new convex unions (yangma solids of 7 to 9 pieces, unions of bienao).
# Search: the exact-cover method of DICTO's yangma kit (tile.py): each unit cube is cut into 24 cells (cube centre, a face
# centre, two adjacent corners of that face); copies by the 48 signed permutations and integer shifts, periodic under a
# sublattice in Hermite normal form of index m; every cell covered exactly once (SAT, CaDiCaL via python-sat); for
# face-to-face, every face of a copy must be matched by a copy on the other side with the same face.
# Every tiling found is then re-verified exactly: pieces pairwise interior-disjoint modulo the lattice (separating plane),
# volumes adding to the covolume (tilecheck.check of the study), and, for face-to-face, every two copies within reach meet
# in a common face of both (ftf_exact below; integer arithmetic and Fractions only).
# A search that finds nothing up to its bounds is a bounded search, not a proof.
import sys, os, json, itertools, time
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
from pysat.solvers import Cadical153
from pysat.card import CardEnc, EncType
sys.path.insert(0, '.'); sys.path.insert(0, '../work')
import yenum
from yenum import hull_exact, hull_volume_exact
from tilecheck import check, lattice

G = yenum.G48; act = yenum.act
C = []
for ax in range(3):
    for s in (0, 2):
        fc = [1, 1, 1]; fc[ax] = s; o = [i for i in range(3) if i != ax]
        cs = [(0, 0), (0, 2), (2, 2), (2, 0)]
        for k in range(4):
            q = []
            for c in (cs[k], cs[(k + 1) % 4]):
                p = [0, 0, 0]; p[ax] = s; p[o[0]], p[o[1]] = c; q.append(p)
            C.append(tuple(np.sum([[1, 1, 1], fc, *q], axis=0)))
C = np.array(C)
def fhull(S):
    P = np.array(S, float); h = ConvexHull(P); E = []
    for q in h.equations:
        if not any(np.allclose(q, e) for e in E): E.append(q)
    return P, [(e, frozenset(np.where(abs(P @ e[:3] + e[3]) < 1e-9)[0])) for e in E]
def hnf(m):
    for a in range(1, m + 1):
        if m % a: continue
        for b in range(1, m // a + 1):
            if (m // a) % b: continue
            c = m // a // b
            for d in range(b):
                for e in range(c):
                    for f in range(c): yield (a, b, c, d, e, f)
def search(S, ncell, maxm, ftf, limit):
    P, F = fhull(S); lo0 = P.min(0).astype(int); P = P - lo0; S = [tuple(int(x) for x in p) for p in P]; hi = P.max(0).astype(int)
    X = np.array([C + 8 * np.array(t) for t in itertools.product(*[range(k) for k in hi])]).reshape(-1, 3)
    cells = X[np.all([(X / 8) @ e[:3] + e[3] < 0 for e, _ in F], axis=0)]
    if len(cells) != ncell: return 'cells', 0
    ors = {}
    for M in G:
        Q = np.array([act(M, tuple(x)) for x in cells]); W = np.array([act(M, tuple(map(int, p))) for p in P])
        ors.setdefault(tuple(sorted(map(tuple, (Q - 8 * W.min(0)).tolist()))), (Q - 8 * W.min(0), W - W.min(0)))
    t0 = time.time(); tried = 0
    for m in range(1, maxm + 1):
        if (24 * m) % ncell: continue
        for a, b, c, d, e, f in hnf(m):
            if time.time() - t0 > limit: return None, tried
            tried += 1
            def red(z):
                x, y, w = z; q = x // a; x -= q * a; y -= q * d; w -= q * e; q = y // b; y -= q * b; w -= q * f; return (x, y, w % c)
            pl = {}
            for Q, W in ors.values():
                for t in itertools.product(range(a), range(b), range(c)):
                    T = np.array(t); Z = Q + 8 * T; cz = Z // 8; r = Z - 8 * cz
                    k = frozenset((red(tuple(map(int, u))), tuple(v)) for u, v in zip(cz, r.tolist()))
                    if len(k) == ncell: pl.setdefault(k, W + T)
            K = list(pl); idx = {}
            for i, k in enumerate(K, 1):
                for x in k: idx.setdefault(x, []).append(i)
            if len(idx) != 24 * m: continue
            s = Cadical153(); top = len(K)
            for l in idx.values():
                E = CardEnc.equals(l, 1, top_id=top, encoding=EncType.pairwise if len(l) < 7 else EncType.seqcounter); top = max(top, E.nv)
                for q in E.clauses: s.add_clause(q)
            if ftf:
                side = {}
                def key(W, fv):
                    pts = sorted(tuple(map(int, W[i])) for i in fv); cand = []
                    for p in pts:
                        r = red(p); dl = tuple(x - y for x, y in zip(r, p)); cand.append(tuple(sorted(tuple(x + y for x, y in zip(q, dl)) for q in pts)))
                    return min(cand)
                info = []
                for i, k in enumerate(K, 1):
                    W = pl[k]; cen = W.mean(0); L = []
                    for _, fv in F:
                        pts = W[list(fv)]; kk = key(W, fv); A = np.array(kk); nn = np.cross(A[1] - A[0], A[2] - A[0])
                        sg = int(np.sign(nn @ (cen - pts.mean(0)))); L.append((kk, sg)); side.setdefault((kk, sg), []).append(i)
                    info.append(L)
                for i, L in enumerate(info, 1):
                    for kk, sg in L: s.add_clause([-i] + side.get((kk, -sg), []))
            if s.solve():
                M = s.get_model()
                return (m, (a, b, c, d, e, f), [[tuple(int(x) for x in p) for p in pl[K[i]].tolist()] for i in range(len(K)) if M[i] > 0]), tried
    return False, tried

def edges_of(V, F):
    E = set()
    for (n1, d1, a), (n2, d2, b) in itertools.combinations(F, 2):
        c = [p for p in a & b if p in V]
        if len(c) == 2: E.add(tuple(sorted(c)))
    return E
def common_face(A, B):
    """exact: A and B (corner lists) have disjoint interiors and meet in a common face of both (possibly empty)"""
    VA, FA = hull_exact(A); VB, FB = hull_exact(B)
    EA, EB = edges_of(VA, FA), edges_of(VB, FB)
    dirs = [n for n, d, s in FA] + [n for n, d, s in FB] + [yenum.cross(yenum.sub(*e), yenum.sub(*g)) for e in EA for g in EB]
    if not any(max(yenum.dot(n, p) for p in VA) <= min(yenum.dot(n, p) for p in VB) or
               max(yenum.dot(n, p) for p in VB) <= min(yenum.dot(n, p) for p in VA) for n in dirs if n != (0, 0, 0)):
        return False
    inA = lambda x: all(yenum.dot(n, x) <= d for n, d, s in FA); inB = lambda x: all(yenum.dot(n, x) <= d for n, d, s in FB)
    SA = frozenset(p for p in VA if inB(p)); SB = frozenset(p for p in VB if inA(p)); X = set(SA) | set(SB)
    for E_, F_ in ((EA, FB), (EB, FA)):
        for p, q in E_:
            for n, d, s in F_:
                den = yenum.dot(n, yenum.sub(q, p))
                if den == 0: continue
                t = Fr(d - yenum.dot(n, p), den)
                if 0 <= t <= 1:
                    x = tuple(p[k] + t * (q[k] - p[k]) for k in range(3))
                    if inA(x) and inB(x): X.add(x)
    if SA != SB: return False
    if not SA: return not X
    for F_, V_ in ((FA, VA), (FB, VB)):
        pl = [(n, d) for n, d, s in F_ if SA <= s]
        if not pl: return False
        if frozenset(p for p in V_ if all(yenum.dot(n, p) == d for n, d in pl)) != SA: return False
        if not all(all(yenum.dot(n, x) == d for n, d in pl) for x in X): return False
    return True
def ftf_exact(copies, h):
    L = lattice(h)
    for i, Pi in enumerate(copies):
        for j, Pj in enumerate(copies):
            for t in itertools.product(range(-3, 4), repeat=3):
                if i > j or (i == j and t == (0, 0, 0)): continue
                s = tuple(sum(t[k] * L[k][x] for k in range(3)) for x in range(3))
                Q = [tuple(p[x] + s[x] for x in range(3)) for p in Pj]
                if any(max(p[x] for p in Pi) < min(q[x] for q in Q) or max(q[x] for q in Q) < min(p[x] for p in Pi) for x in range(3)): continue
                if not common_face(Pi, Q): return False
    return True

def job(arg):
    name, corners, ncell, maxm, lim1, lim2 = arg
    S = [tuple(p) for p in corners]; out = {'name': name}
    r1, t1 = search(S, ncell, maxm, False, lim1)
    if r1 == 'cells': return dict(name=name, error='cell count')
    out['fills'] = 'yes' if r1 else ('no tiling up to index %d' % maxm if r1 is False else 'timeout after %d lattices' % t1)
    if r1:
        c = check([(name, P) for P in r1[2]], {name: r1[2][0]}, r1[1])
        out['fills_exact'] = bool(c['ok']); out['fills_period'] = r1[0]; out['fills_lattice'] = r1[1]; out['fills_copies'] = r1[2]
    r2, t2 = search(S, ncell, maxm, True, lim2)
    out['ftf'] = 'yes' if r2 else ('no tiling up to index %d' % maxm if r2 is False else 'timeout after %d lattices' % t2)
    if r2:
        c = check([(name, P) for P in r2[2]], {name: r2[2][0]}, r2[1])
        out['ftf_exact'] = bool(c['ok']) and ftf_exact(r2[2], r2[1]); out['ftf_period'] = r2[0]; out['ftf_lattice'] = r2[1]; out['ftf_copies'] = r2[2]
    return out

if __name__ == '__main__':
    jobs = json.load(open(sys.argv[1])); outf = sys.argv[2]; budget = float(sys.argv[3]) if len(sys.argv) > 3 else 90
    done = {}
    if os.path.exists(outf): done = {r['name']: r for r in json.load(open(outf))}
    todo = [j for j in jobs if j[0] not in done]
    import multiprocessing as mp
    t0 = time.time()
    with mp.get_context('fork').Pool(20) as pool:
        it = pool.imap_unordered(job, todo)
        try:
            while True:
                rem = budget - (time.time() - t0)
                if rem <= 0: break
                r = it.next(timeout=rem); done[r['name']] = r
                json.dump(list(done.values()), open(outf, 'w'))
        except (StopIteration, mp.TimeoutError):
            pass
        pool.terminate()
    json.dump(list(done.values()), open(outf, 'w'))
    print('done', len(done), 'of', len(jobs))
