"""The straw loft shared by app_data.py and loft_full.py (28 Nov 2026). With Claude (Anthropic)."""
import numpy as np

def unit(a): return a / (np.linalg.norm(a) or 1)
def pnormal(Q): return unit(sum(np.cross(Q[i], Q[(i + 1) % len(Q)]) for i in range(len(Q))))
def clean(Q):
    out = []
    for q in Q:
        if not out or np.linalg.norm(q - out[-1]) > 1e-12: out.append(q)
    while len(out) > 1 and np.linalg.norm(out[0] - out[-1]) <= 1e-12: out.pop()
    return np.array(out)
def shrink(Q, h):
    n = pnormal(Q); out = [q.copy() for q in Q]
    for e in range(len(Q)):
        p_, q_ = Q[e], Q[(e + 1) % len(Q)]; ed = q_ - p_
        if np.linalg.norm(ed) < 1e-12: continue
        m = unit(np.cross(n, ed)); off = m @ p_ + h; res = []
        for i in range(len(out)):
            a, b = out[i], out[(i + 1) % len(out)]; fa, fb = m @ a - off, m @ b - off
            if fa >= 0: res.append(a)
            if (fa >= 0) != (fb >= 0): t = fa / (fa - fb); res.append(a + t * (b - a))
        out = res
        if not out: break
    return clean(out) if len(out) >= 3 else np.array([Q.mean(0)])
def loft(F, k, h):
    polys = [clean(P[fc[k]]) for P, fc, labs, A_ in F]
    if h > 0: polys = [shrink(Q, h) for Q in polys]
    Pts, T, ids = [], [], []
    for Q in polys: ids.append(list(range(len(Pts), len(Pts) + len(Q)))); Pts += list(Q)
    a0, aN = ids[0], ids[-1]
    for t in range(1, len(a0) - 1): T.append([a0[0], a0[t + 1], a0[t]])
    for t in range(1, len(aN) - 1): T.append([aN[0], aN[t], aN[t + 1]])
    for f in range(len(polys) - 1):
        A, B, ia, ib = polys[f], polys[f + 1], ids[f], ids[f + 1]
        nc = unit((pnormal(A) if len(A) > 2 else 0) + (pnormal(B) if len(B) > 2 else 0))
        u = unit(np.cross(nc, [1, 0, 0]) if abs(nc[0]) < 0.9 else np.cross(nc, [0, 1, 0])); w = np.cross(nc, u)
        def ang(Q, i): e = Q[(i + 1) % len(Q)] - Q[i]; m = np.cross(e, nc); return np.arctan2(m @ w, m @ u)
        frm = lambda x: ((x - np.pi) % (2 * np.pi) + 2 * np.pi) % (2 * np.pi)
        sa, sb = int(np.argmin(A @ u + 1e-9 * (A @ w))), int(np.argmin(B @ u + 1e-9 * (B @ w)))
        na, nb = (len(A) if len(A) > 1 else 0), (len(B) if len(B) > 1 else 0); x = y = 0
        while x < na or y < nb:
            ca, cb = ia[(sa + x) % len(A)], ib[(sb + y) % len(B)]
            if y >= nb or (x < na and frm(ang(A, (sa + x) % na)) <= frm(ang(B, (sb + y) % nb))):
                T.append([ca, ia[(sa + x + 1) % len(A)], cb]); x += 1
            else:
                T.append([ca, ib[(sb + y + 1) % len(B)], cb]); y += 1
    return np.array(Pts), np.array(T)


# ---- 30 Nov 2026: loft_labelled, the root-cause fix (with Claude (Anthropic)). ----
# loft() pairs the vertices of consecutive face outlines by edge angle; some strips cross, a first-order volume error that does
# not refine away (Kuo #90 -> C60 reverse: -1.05% at any frame count; the convex-hull pieces of the same frames converge to the
# shell). loft_labelled() stitches by the planes themselves: each edge of face k is labelled by the neighbouring plane j it
# shares; edges are matched by label between frames; an edge that appears or vanishes (a swap) closes with one triangle; each wall
# quad is split along the diagonal fixed by the plane labels, so the two straws sharing a wall cut it the same way.
def _edges(P, poly, A_, k, tol=1e-8):
    """cyclic list of (neighbour label j, start point, end point) for face k"""
    out = []
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        pa, pb = P[a], P[b]
        ja = set(np.where(np.abs(A_ @ pa - 1) < tol)[0]); jb = set(np.where(np.abs(A_ @ pb - 1) < tol)[0])
        common = (ja & jb) - {k}
        j = min(common) if common else -1
        out.append((j, pa, pb))
    return out
def loft_labelled(F, k, h=0.0):
    Pts, T = [], []
    def add(p): Pts.append(np.asarray(p, float)); return len(Pts) - 1
    E = [_edges(P, fc[k], A_, k) for P, fc, labs, A_ in F]
    # caps (same orientation as loft())
    first = [add(e[1]) for e in E[0]]; last = [add(e[1]) for e in E[-1]]
    for t in range(1, len(first) - 1): T.append([first[0], first[t + 1], first[t]])
    for t in range(1, len(last) - 1): T.append([last[0], last[t], last[t + 1]])
    for f in range(len(E) - 1):
        A, B = E[f], E[f + 1]
        la = [e[0] for e in A]; lb = [e[0] for e in B]
        common = [j for j in la if j in lb]
        if not common:                                        # no label in common (not met so far): the old stitch for this pair, side strips only
            V2, T2 = loft(F[f:f + 2], k, 0.0); base = len(Pts); Pts.extend(list(V2))
            ncap = max(len(E[f]) - 2, 0) + max(len(E[f + 1]) - 2, 0)
            T.extend([[base + x for x in t] for t in T2[ncap:]]); continue
        ia = la.index(common[0]); ib = lb.index(common[0])
        A = A[ia:] + A[:ia]; B = B[ib:] + B[:ib]
        x = y = 0
        while x < len(A) or y < len(B):
            ja = A[x][0] if x < len(A) else None; jb = B[y][0] if y < len(B) else None
            if ja is not None and ja == jb:                     # same edge in both frames: a wall quad
                a0, a1, b0, b1 = add(A[x][1]), add(A[x][2]), add(B[y][1]), add(B[y][2])
                if k < ja: T.extend([[a0, a1, b1], [a0, b1, b0]])
                else: T.extend([[a0, a1, b0], [a1, b1, b0]])
                x += 1; y += 1
            elif ja is not None and (jb is None or ja not in lb[y:] + lb[:0]):   # edge only in A: it vanishes
                a0, a1, b = add(A[x][1]), add(A[x][2]), add(B[y][1] if y < len(B) else B[0][1])
                T.append([a0, a1, b]); x += 1
            else:                                               # edge only in B: it appears
                a, b0, b1 = add(A[x][1] if x < len(A) else A[0][1]), add(B[y][1]), add(B[y][2])
                T.append([a, b1, b0]); y += 1
    return np.array(Pts), np.array(T)
