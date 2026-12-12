# 7-II band lemma pilot (12 Dec 2026, DICTO "yes to all 123"; with Claude (Anthropic)). Float, random convex members of the
# type-2 normal form. Band B = union of gamma^k(P) (k integer), gamma(x, y) = (x + 1, -y); bands sigma^e B + n t2.
# (a) the shared edge lines L_k = gamma^k(line AE) have their far normal (away from gamma^k P) with x-component of one sign;
# (b) order: for |j - k| <= 8, gamma^j P lies on the near side of L_k when j <= k, on the far side when j >= k + 1;
# (c) a vertical line meets each band in one interval, and the bands B + n t2, sigma B + n t2 in disjoint intervals.
import numpy as np, itertools
exec(open('t2_pairs.py').read().split('tot = {}')[0])
F = np.array([[1.0, 0], [0, -1]])
def gam_k(Q, k):
    for _ in range(abs(k)):
        Q = Q @ F.T + np.array([1.0, 0]) if k > 0 else (Q - np.array([1.0, 0])) @ F.T
    return Q
rng = np.random.default_rng(23); res = {'a': [], 'b': [], 'c': []}; n = 0
while n < 300:
    a2, b1, b2, lam = rng.uniform(-4, 4), rng.uniform(-4, 4), rng.uniform(-4, 4), rng.uniform(0.01, 0.99)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P): continue
    n += 1
    T = {k: gam_k(P, k) for k in range(-10, 11)}
    def line(Q):  # line through Q's E -> A, far normal pointing away from Q
        p, q = Q[4], Q[0]; e = q - p; nn = np.array([e[1], -e[0]])
        if max((v - p) @ nn for v in Q) > 1e-9: nn = -nn
        return p, nn
    xs = [line(T[k])[1][0] for k in range(-3, 4)]
    res['a'].append(all(x > 1e-12 for x in xs) or all(x < -1e-12 for x in xs))
    okb = True
    for k in range(-2, 3):
        p, nn = line(T[k])
        for j in range(k - 8, k + 9):
            s = [(v - p) @ nn for v in T[j]]
            if j <= k and max(s) > 1e-9:
                if okb: firstb = (k, j, max(s))
                okb = False
            if j >= k + 1 and min(s) < -1e-9:
                if okb: firstb = (k, j, min(s))
                okb = False
    res['b'].append(okb)
    # (c) vertical lines
    sig = lambda Q: np.array([b1, a2 + b2]) - Q
    t2 = np.array([0, 2 * (a2 + b2)])
    bands = []
    for e_ in (0, 1):
        for m in range(-6, 7):
            bands.append([((sig(T[k]) if e_ else T[k]) + m * t2) for k in range(-10, 11)])
    okc = True
    for xc in np.linspace(-3, 3, 13):
        ivs = []
        for B in bands:
            segs = []
            for Q in B:
                ys = []
                for i in range(5):
                    p, q = Q[i], Q[(i + 1) % 5]
                    if (p[0] - xc) * (q[0] - xc) <= 0 and abs(q[0] - p[0]) > 1e-12:
                        t = (xc - p[0]) / (q[0] - p[0]); ys.append(p[1] + t * (q[1] - p[1]))
                if len(ys) >= 2: segs.append((min(ys), max(ys)))
            if not segs: continue
            segs.sort(); lo, hi = segs[0]
            for s0, s1 in segs[1:]:
                if s0 > hi + 1e-7: okc = False
                hi = max(hi, s1)
            ivs.append((lo, hi))
        ivs.sort()
        for (l0, h0), (l1, h1) in zip(ivs, ivs[1:]):
            if l1 < h0 - 1e-7: okc = False
    res['c'].append(okc)
    if not okb or not okc:
        ang = [np.degrees(np.arccos(np.clip((P[(i+1)%5]-P[i]) @ (P[(i-1)%5]-P[i]) / np.linalg.norm(P[(i+1)%5]-P[i]) / np.linalg.norm(P[(i-1)%5]-P[i]), -1, 1))) for i in range(5)]
        print('fail b' if not okb else '      ', 'fail c' if not okc else '      ', 'params', np.round([a2, b1, b2, lam], 2), 'angles', np.round(ang, 1), 'first', firstb if not okb else '')
for k in 'abc': print(k, sum(res[k]), 'of', n)
