# 7-II (12 Dec 2026; with Claude (Anthropic)): the straight line through B, C, D' = G(D) (G = glide^-1). This side: P's BC
# and G(P)'s image of DE (C to D'). Far side: sg(P) (its DE) and sgg(P) (its BC). Check, for random convex members, that
# the far side's two edges cover exactly the segment B..D' (same endpoints), and report where their break point F lies.
import numpy as np
cr2 = lambda u, v: u[0] * v[1] - u[1] * v[0]
rng = np.random.default_rng(5)
def member(a2, b1, b2, lam):
    A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
    C = B + lam * (Dp - B); E = np.array([C[0] + 1, -C[1]]); return np.array([A, B, C, D, E])
def convex_ccw(P): return all(cr2(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) > 1e-2 for i in range(5))
def comp(g, h): return (g[0] @ h[0], g[0] @ h[1] + g[1])
def app(g, x): return g[0] @ x + g[1]
ok = True; n = 0; cases = {}
while n < 400:
    a2, b1, b2, lam = rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(0.02, 0.98)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P): continue
    n += 1
    A, B, C, D, E = P; Dp = np.array([-2, a2])
    s = (-np.eye(2), A + B); g = (np.diag([1.0, -1.0]), np.array([1.0, 0]))
    sg = comp(s, g); sgg = comp(sg, g)
    DE1 = (app(sg, D), app(sg, E)); BC2 = (app(sgg, B), app(sgg, C))
    ends = {tuple(np.round(x, 9)) for x in (*DE1, *BC2)}
    pts = sorted([DE1[0], DE1[1], BC2[0], BC2[1]], key=lambda x: (x - B) @ (Dp - B))
    same_ends = np.allclose(pts[0], B) and np.allclose(pts[3], Dp) and np.allclose(pts[1], pts[2])
    F = pts[1]
    tF = (F - B) @ (Dp - B) / ((Dp - B) @ (Dp - B)); tC = lam
    collinear = all(abs(cr2(Dp - B, x - B)) < 1e-9 for x in pts)
    key = 'F before C' if tF < tC - 1e-9 else ('F after C' if tF > tC + 1e-9 else 'F = C')
    cases[key] = cases.get(key, 0) + 1
    # F formula guess: |B F| = |D E| (far side starts with sg(P)'s DE at B)
    guess = np.allclose(np.linalg.norm(F - B), np.linalg.norm(E - D))
    ok &= same_ends and collinear and guess
    if not (same_ends and collinear and guess) and n < 400: print('member', n, same_ends, collinear, guess); break
print('members', n, cases, 'FINAL ok' if ok else 'FINAL fail')
