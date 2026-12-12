# 7-II local structure (12 Dec 2026; with Claude (Anthropic)): for the type-2 tiling in normal form (t2_normal.py), find
# round each corner of P and across each edge the copies g(P), g a word in s (half-turn about the midpoint of AB) and
# g (glide (x, y) -> (x + 1, -y)), G = g^-1, and which corner of P (or edge interior) g puts at that point; check the
# structure is the same for random convex members. Float pilot; prints FINAL ok when all members agree.
import numpy as np, itertools
cr2 = lambda u, v: u[0] * v[1] - u[1] * v[0]
rng = np.random.default_rng(11)
def member(a2, b1, b2, lam):
    A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
    C = B + lam * (Dp - B); E = np.array([C[0] + 1, -C[1]]); return np.array([A, B, C, D, E])
def convex_ccw(P):
    return all(cr2(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) > 1e-2 for i in range(5))
def comp(g, h): return (g[0] @ h[0], g[0] @ h[1] + g[1])
def app(g, x): return g[0] @ x + g[1]
def inside(Q, x, tol=1e-9):
    return all(cr2(Q[(i + 1) % 5] - Q[i], x - Q[i]) > tol for i in range(5))
NAMES = 'ABCDE'
def structure(P):
    s = (-np.eye(2), P[0] + P[1]); g = (np.diag([1.0, -1.0]), np.array([1.0, 0])); G = (np.diag([1.0, -1.0]), np.array([-1.0, 0]))
    gens = {'s': s, 'g': g, 'G': G}
    words = {'': (np.eye(2), np.zeros(2))}
    frontier = ['']
    for _ in range(5):
        new = []
        for w in frontier:
            for k, h in gens.items():
                if w and ((w[-1] == 'g' and k == 'G') or (w[-1] == 'G' and k == 'g') or (w[-1] == 's' and k == 's')): continue
                ww = w + k; m = comp(words[w], h)
                if not any(np.allclose(m[0], v[0]) and np.allclose(m[1], v[1]) for v in words.values()):
                    words[ww] = m; new.append(ww)
        frontier = new
    def orient(m): return 1 if np.linalg.det(m[0]) > 0 else -1
    def tiles_at(x):
        out = []
        for w, m in words.items():
            Q = np.array([app(m, p) for p in P])
            if orient(m) < 0: Q = Q[::-1]
            for i in range(5):
                if np.linalg.norm(app(m, P[i]) - x) < 1e-9: out.append((w, NAMES[i])); break
            else:
                for i in range(5):
                    a, b = app(m, P[i]), app(m, P[(i + 1) % 5])
                    if abs(cr2(b - a, x - a)) < 1e-9 and 0 < (x - a) @ (b - a) < (b - a) @ (b - a):
                        out.append((w, 'edge ' + NAMES[i] + NAMES[(i + 1) % 5])); break
        return sorted(out)
    res = {}
    for i in range(5):
        res['corner ' + NAMES[i]] = tiles_at(P[i])
        mid = (P[i] + P[(i + 1) % 5]) / 2
        res['edge ' + NAMES[i] + NAMES[(i + 1) % 5] + ' mid'] = tiles_at(mid)
    return res
ref = None; ok = True; n = 0
while n < 6:
    a2, b1, b2, lam = rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(0.05, 0.95)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P): continue
    n += 1
    st = structure(P)
    if ref is None:
        ref = st
        for k, v in st.items(): print(k, v)
    elif st != ref:
        ok = False; print('DIFFERS', {k: (v, ref[k]) for k, v in st.items() if v != ref[k]})
print('members', n, 'FINAL ok' if ok else 'FINAL fail')
