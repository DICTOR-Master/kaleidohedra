# 7-VI to 7-IX, decision 2 (12 Dec 2026; with Claude (Anthropic)): tilings by k-tile blocks, found by side pairings of the
# block boundary (Poincare's polygon theorem in search form). Float pilot.
# Block: P and congruent copies glued along equal full sides (k = 2: one copy; k = 3: a copy on P or on the first copy).
# Boundary nodes: block corners and points on block sides at a pentagon side length (or a difference) from a corner.
# Pairing: the boundary is covered by arcs (polylines between nodes, up to MAXP pieces); each arc is paired with itself
# (half-turn about its midpoint, or the mirror in its line when straight) or with a congruent arc (direct motion taking it to
# the other reversed, or opposite motion taking it to the other in the same direction). The pairing motions are the
# generators; accepted when the grown copies never overlap (convex pentagon pieces, separating-line test) and cover a disc.
# Usage: python t_block.py TYPE [k]   (k = 2 default)
import sys, itertools, numpy as np
from scipy.optimize import fsolve
exec(open('t_lib.py').read())
_src = open('t69_explore.py').read()
exec(_src[_src.index('def build'):_src.index('CONFIGS =')])
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union

MAXP = 3
TOL = 1e-7


def apply(g, X): return (g[0] @ np.asarray(X).T).T + g[1]


def glue(P, i, Qs, j, refl):
    """copy of P with its side j laid on side i of the polygon Qs (outside); refl: mirror copy"""
    n = len(Qs); u, v = Qs[i], Qs[(i + 1) % n]
    p0, p1 = P[j], P[(j + 1) % 5]
    if not refl: g = iso_pts(p0, p1, v, u, False)
    else: g = iso_pts(p0, p1, u, v, True)
    return g


def blocks(P, k):
    """lists of pentagons (k of them), P first, glued along equal full sides, no overlap"""
    L = [np.linalg.norm(P[(i + 1) % 5] - P[i]) for i in range(5)]
    out = []
    def rec(pieces, how=()):
        if len(pieces) == k: out.append((how, pieces)); return
        for host in pieces:
            for i in range(5):
                for j in range(5):
                    if abs(np.linalg.norm(host[(i + 1) % 5] - host[i]) - L[j]) > 1e-9: continue
                    for refl in (False, True):
                        g = glue(P, i, host, j, refl); Q = apply(g, P)
                        if refl: Q = Q[::-1].copy()          # keep ccw
                        if any(sat_overlap(Q, X) for X in pieces): continue
                        rec(pieces + [Q], how + ((pieces.index(host) if False else [id(x) for x in pieces].index(id(host)), i, j, refl),))
    rec([P])
    # dedupe by the union's corner set up to the P-fixed frame
    uniq = []
    for how, b in out:
        key = sorted(np.round(np.vstack(b[1:]), 6).tolist()) if len(b) > 1 else []
        if key not in [u[0] for u in uniq]: uniq.append((key, how, b))
    return [(how, b) for _, how, b in uniq]


def boundary(pieces):
    U = unary_union([Polygon(X) for X in pieces]).buffer(0)
    if U.geom_type != 'Polygon' or len(U.interiors): return None
    B = np.array(U.exterior.coords)[:-1]
    if Polygon(B).area < 0: B = B[::-1]
    # orient ccw
    a = 0.5 * sum(B[i][0] * B[(i + 1) % len(B)][1] - B[(i + 1) % len(B)][0] * B[i][1] for i in range(len(B)))
    if a < 0: B = B[::-1]
    return B


def nodes(B, lens):
    """arclength positions of candidate nodes and their points"""
    n = len(B); cum = [0.0]
    for i in range(n): cum.append(cum[-1] + np.linalg.norm(B[(i + 1) % n] - B[i]))
    pos = []
    for i in range(n):
        s = cum[i + 1] - cum[i]; pos.append(cum[i])
        for l in lens:
            for d in (l, s - l):
                if 1e-6 < d < s - 1e-6: pos.append(cum[i] + d)
    pos = sorted(pos)
    keep = [pos[0]]
    for p in pos[1:]:
        if p - keep[-1] > 1e-6: keep.append(p)
    Ltot = cum[-1]
    def point(x):
        x = x % Ltot
        i = max(q for q in range(n) if cum[q] <= x + 1e-12)
        i = min(i, n - 1)
        t = (x - cum[i]) / (cum[i + 1] - cum[i]); return B[i] + t * (B[(i + 1) % n] - B[i])
    corner_pos = cum[:-1]
    return keep, Ltot, point, corner_pos


def arc_pts(x, y, Ltot, point, corner_pos):
    """polyline from x to y (y > x, arclength), through the block corners in between"""
    inner = sorted(c + Ltot * m for c in corner_pos for m in (0, 1) if x + 1e-9 < c + Ltot * m < y - 1e-9)
    return np.array([point(x)] + [point(c) for c in inner] + [point(y)])


def congruent(X, Y, refl):
    """motion taking polyline X onto Y (as point lists, same order) or None"""
    if abs(np.linalg.norm(X[-1] - X[0]) - np.linalg.norm(Y[-1] - Y[0])) > TOL: return None
    if len(X) != len(Y): return None
    if np.linalg.norm(X[-1] - X[0]) < 1e-9: return None
    g = iso_pts(X[0], X[-1], Y[0], Y[-1], refl)
    if np.max(np.linalg.norm(apply(g, X) - Y, axis=1)) > 1e-6: return None
    return g


def grow(pieces, gens, R0):
    cen = np.vstack(pieces).mean(0); rad = np.max(np.linalg.norm(np.vstack(pieces) - cen, axis=1))
    placed = [[X.copy() for X in pieces]]; cens = [cen.copy()]; frontier = [(np.eye(2), np.zeros(2))]
    while frontier:
        nf = []
        for g in frontier:
            for h in gens:
                g2 = compose(g, h); c2 = apply(g2, cen[None])[0]
                if np.linalg.norm(c2 - cen) > R0: continue
                if any(np.linalg.norm(c2 - c) < 1e-5 for c in cens):
                    q = [ci for ci, c in enumerate(cens) if np.linalg.norm(c2 - c) < 1e-5][0]
                    new = [apply(g2, X) for X in pieces]
                    if all(min(np.max(np.linalg.norm(Y - Z, axis=1)) for Z in placed[q]) < 1e-5 for Y in new): continue
                new = [apply(g2, X) for X in pieces]
                for ci, c in enumerate(cens):
                    if np.linalg.norm(c - c2) > 2 * rad + 1e-6: continue
                    for Y in new:
                        for Z in placed[ci]:
                            if sat_overlap(Y, Z, 1e-6): return 'overlap'
                placed.append(new); cens.append(c2); nf.append(g2)
                if len(placed) > 400: return 'too many'
        frontier = nf
    U = unary_union([Polygon(Y) for b in placed for Y in b])
    disc = Point(cen).buffer(R0 - 2.5 * rad)
    return 'tiles' if disc.difference(U).area < 1e-6 else 'gap'


def signature(pieces, gens):
    """member-independent description: for every motion, which corner (piece a, corner p) goes onto which corner
    (piece b, corner q) of the block, and whether it turns or mirrors"""
    sig = set()
    for g in gens:
        d = int(round(np.linalg.det(g[0])))
        pairs = []
        for a, X in enumerate(pieces):
            Y = apply(g, X)
            for p_, y in enumerate(Y):
                for b, Z in enumerate(pieces):
                    for q, z in enumerate(Z):
                        if np.linalg.norm(y - z) < 1e-6: pairs.append((a, p_, b, q))
        sig.add((d, tuple(sorted(pairs))))
    return frozenset(sig)


def clash(pieces, g, nbrs):
    """the copy g(block) overlaps the block or a chosen neighbour"""
    new = [apply(g, X) for X in pieces]
    for Y in new:
        for Z in pieces:
            if sat_overlap(Y, Z, 1e-6): return True
        for nb in nbrs:
            for Z in nb:
                if np.max(np.abs(Y - Z)) < 1e-6 or (len(Y) == len(Z) and False): pass
                if sat_overlap(Y, Z, 1e-6) and not any(np.max(np.linalg.norm(Y - W, axis=1)) < 1e-6 for W in nb): return True
    return False


def pairings(B, lens, pieces):
    keep, Ltot, point, corner_pos = nodes(B, lens)
    N = len(keep)
    # start at a block corner (always a node)
    s0 = keep.index(min(keep, key=lambda p: min(abs(p - c) for c in corner_pos)))
    pos = keep[s0:] + [p + Ltot for p in keep[:s0]] + [keep[s0] + Ltot]   # one turn, closed
    M = len(pos) - 1
    arcs = {}
    for a in range(M):
        for b in range(a + 1, min(M, a + MAXP + 4) + 1):
            X = arc_pts(pos[a], pos[b], Ltot, point, corner_pos)
            if len(X) - 1 > MAXP: continue
            arcs[(a, b)] = X
    res = []
    def rec(cov, gens, desc):
        if len(res) > 20000: return
        nbrs = [[apply(g, X) for X in pieces] for g in gens]
        a = next((q for q in range(M) if not cov[q]), None)
        if a is None: res.append((list(gens), list(desc))); return
        for b in range(a + 1, M + 1):
            if any(cov[q] for q in range(a, b)): break
            if (a, b) not in arcs: continue
            X = arcs[(a, b)]
            # self pairings
            g = congruent(X, X[::-1], False)
            if g is not None and abs(np.linalg.det(g[0]) - 1) < 1e-9:
                for q in range(a, b): cov[q] = True
                if not clash(pieces, g, nbrs): rec(cov, gens + [g], desc + [('C', a, b)])
                for q in range(a, b): cov[q] = False
            if len(X) == 2:
                d = X[1] - X[0]; th = np.arctan2(d[1], d[0])
                F = np.array([[np.cos(2 * th), np.sin(2 * th)], [np.sin(2 * th), -np.cos(2 * th)]])
                g = (F, X[0] - F @ X[0])
                for q in range(a, b): cov[q] = True
                if not clash(pieces, g, nbrs): rec(cov, gens + [g], desc + [('M', a, b)])
                for q in range(a, b): cov[q] = False
            # pair with a later arc
            for (c, d), Y in arcs.items():
                if c < b or any(cov[q] for q in range(c, d)): continue
                for refl, YY in ((False, Y[::-1]), (True, Y)):
                    g = congruent(X, YY, refl)         # g maps X onto the partner; the neighbour across Y is g(B)
                    if g is None: continue
                    if clash(pieces, inv(g), nbrs) or clash(pieces, g, nbrs): continue
                    for q in list(range(a, b)) + list(range(c, d)): cov[q] = True
                    rec(cov, gens + [g, inv(g)], desc + [('T' if not refl else 'G', a, b, c, d)])
                    for q in list(range(a, b)) + list(range(c, d)): cov[q] = False
    rec([False] * M, [], [])
    return res


if __name__ == '__main__':
    typ = int(sys.argv[1]); k = int(sys.argv[2]) if len(sys.argv) > 2 else 2
    if typ in (1, 5):      # CONTROL (must find tilings with k = 1): type 5 as in 7-V, type 1 with AB parallel to DE
        r3 = 3 ** .5; c1, c2 = 0.9, -0.8
        P5 = np.array([[0, 0], [0.5, -r3 / 2], [c1, c2], [1.5 * c1 - r3 * c2 / 2 - 1, r3 * c1 / 2 + 1.5 * c2], [1, 0]])
        P1 = np.array([[0, 0], [1.3, 0], [1.6, 0.7], [0.9, 1.0], [-0.2, 0.0001 + 0.9]])
        P1 = np.array([[0, 0], [1.3, 0], [1.7, 0.6], [1.0, 1.0], [-0.3, 1.0]])
        members = [((P5 if typ == 5 else P1), None)] * 2
        ts = []
    if typ not in (1, 5): ts = {6: np.linspace(0.55, 1.5, 40), 7: np.linspace(1.7, 3.0, 40), 8: np.linspace(1.6, 3.0, 40), 9: np.linspace(0.3, 2.8, 40)}[typ]
    if typ not in (1, 5):
        members = [m for m in (member(typ, t) for t in ts) if m is not None]
        members = members[:: max(1, len(members) // 5)][:5]
    print(f'type {typ} (Goldberg numbering), k = {k}: members {len(members)}', flush=True)
    per = []
    for mi, (P0, ang0) in enumerate(members):
        lens0 = sorted({round(float(np.linalg.norm(P0[(i + 1) % 5] - P0[i])), 9) for i in range(5)})
        got = set()
        for bi, (how, pieces) in enumerate(blocks(P0, k)):
            B = boundary(pieces)
            if B is None: continue
            for gens, desc in pairings(B, lens0, pieces):
                if grow(pieces, gens, 6.0) == 'tiles': got.add((how, signature(pieces, gens)))
        print(f'  member {mi}: tilings {len(got)}', flush=True)
        per.append(got)
    common = set.intersection(*per) if per else set()
    import pickle; pickle.dump({'members': [m[0].tolist() for m in members], 'per': [list(g) for g in per]}, open(f'keys_{typ}_{k}.pkl', 'wb'))
    from collections import Counter
    cnt = Counter(key for got in per for key in got)
    print('members per tiling:', sorted(Counter(cnt.values()).items()))
    for key, c in cnt.items():
        if c >= len(per) - 1: print('  in', c, 'members:', [mi for mi, got in enumerate(per) if key in got], 'block', key[0])
    found = sorted(common)
    print('in every member:', len(found))
    print('found', len(found))
    for f in found[:10]: print('  ', f)
    print('FINAL ok' if found else 'FINAL none')
