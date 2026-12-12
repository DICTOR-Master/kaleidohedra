# 7-II pilot (12 Dec 2026; with Claude (Anthropic)): the near pairs a Lean proof must separate, for random members of the
# type-2 normal form (t2_normal.py). Cluster = the 4 copies (id, gamma, sigma, sigma gamma); lattice (2,0), (0, 2(a2+b2)).
# Far translates: cut off by lattice-coordinate slabs once the cluster's extent is known; near pairs (|X|, |Y| <= bound) are
# classified: SHARED (an edge line of one copy contains an edge of the other, which lies beyond it: the convexity hypotheses
# settle it), or OTHER (a separating edge line exists but the other copy only touches it at a point or not at all).
import numpy as np, itertools
cr2 = lambda u, v: u[0] * v[1] - u[1] * v[0]
rng = np.random.default_rng(11)
def member(a2, b1, b2, lam):
    A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
    C = B + lam * (Dp - B); E = np.array([C[0] + 1, -C[1]]); return np.array([A, B, C, D, E])
def convex_ccw(P): return all(cr2(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) > 1e-3 for i in range(5))
def copies(P, a2, b1, b2):
    F = np.array([[1.0, 0], [0, -1]]); gam = lambda Q: Q @ F.T + np.array([1.0, 0])
    sig = lambda Q: np.array([b1, a2 + b2]) - Q
    return [P, gam(P), sig(P), sig(gam(P))]
def sep_kind(Q1, Q2, eps=1e-9):
    kinds = []
    for (U, V) in ((Q1, Q2), (Q2, Q1)):
        for i in range(5):
            p, q = U[i], U[(i + 1) % 5]; e = q - p
            sU = [cr2(e, u - p) for u in U]; sV = [cr2(e, v - p) for v in V]
            inside = 1 if max(sU) > eps else -1
            if all(inside * s <= eps for s in sV):          # V lies beyond the edge line of U
                on = sum(abs(s) <= eps for s in sV)
                kinds.append('SHARED' if on >= 2 else 'POINT' if on == 1 else 'CLEAR')
    if not kinds: return 'OVERLAP'
    return 'SHARED' if 'SHARED' in kinds else 'POINT' if 'POINT' in kinds else 'CLEAR'
tot = {}; n = 0
while n < 6:
    a2, b1, b2, lam = rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(0.02, 0.98)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P) or abs(a2 + b2) < 0.2: continue
    n += 1
    Cs = copies(P, a2, b1, b2); t1 = np.array([2.0, 0]); t2 = np.array([0, 2 * (a2 + b2)])
    Lm = np.c_[t1, t2]; Li = np.linalg.inv(Lm)
    ext = max(np.abs(Li @ v).max() for Q in Cs for v in Q)      # cluster extent in lattice coordinates
    bound = int(np.floor(2 * ext)) + 1
    cnt = {}
    for k, kk in itertools.product(range(4), repeat=2):
        for X, Y in itertools.product(range(-bound, bound + 1), repeat=2):
            if k == kk and X == 0 and Y == 0: continue
            Q2 = Cs[kk] + X * t1 + Y * t2
            # far by slabs: lattice coords of the two clusters cannot meet
            if abs(X) > 2 * ext + 1e-9 or abs(Y) > 2 * ext + 1e-9: continue
            kd = sep_kind(Cs[k], Q2); cnt[kd] = cnt.get(kd, 0) + 1
    print(f'member a2={a2:.2f} b=({b1:.2f},{b2:.2f}) lam={lam:.2f}: extent {ext:.2f}, bound {bound}, near pairs {sum(cnt.values())}: {cnt}')
    for k, v in cnt.items(): tot[k] = tot.get(k, 0) + v
print('totals', tot); print('FINAL ok' if 'OVERLAP' not in tot else 'FINAL fail')
