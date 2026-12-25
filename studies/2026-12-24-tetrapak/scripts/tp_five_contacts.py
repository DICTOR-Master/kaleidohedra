"""Exact contacts in the periodic tiling of five (Lean entry, five_tiles; data five_sol.json), 26 Dec 2026, with Claude
(Anthropic). For each of the six copies of a period (convention of gen_small.py: q_i = s_i v_{p_i} + t_i), against all
copies within reach: the copies meeting it in a polygon of positive area, those sharing a whole common face, and a check
that the contact polygons cover every facet exactly (areas in exact fractions).  usage: tp_five_contacts.py five_sol.json"""
import sys, json, itertools as it
from fractions import Fraction as Fr
sol = json.load(open(sys.argv[1]))
FIVE = [(0, 0, 0), (0, 0, 2), (1, -1, -1), (1, -1, 1), (1, 1, -1), (1, 1, 1), (2, 0, 0)]
sub = lambda a, b: tuple(x - y for x, y in zip(a, b)); dot = lambda a, b: sum(x*y for x, y in zip(a, b))
cross = lambda u, v: (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def facets(P):
    F = set()
    for a, b, c in it.combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        s = [dot(n, sub(p, a)) for p in P]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            F.add(frozenset(p for p, x in zip(P, s) if x == 0))
    return F
def place(pl, conv):
    p, sg, t = pl; out = []
    for v in FIVE:
        if conv == 0: q = [sg[k]*v[p[k]] for k in range(3)]
        else:
            q = [0, 0, 0]
            for k in range(3): q[p[k]] = sg[k]*v[k]
        out.append(tuple(q[k] + t[k] for k in range(3)))
    return out
P = sol["period"]
# --- exact contact polygons (positive area) for convention 0 (the Lean convention: q_i = s_i v_{p_i})
def proj(n):
    k = max(range(3), key=lambda i: abs(n[i])); return lambda p: tuple(p[i] for i in range(3) if i != k)
def hull2(pts):
    pts = sorted(set(pts))
    if len(pts) < 3: return pts
    cr = lambda o, a, b: (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cr(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]
def clip(subj, clipper):
    cr = lambda o, a, b: (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    out = subj
    for i in range(len(clipper)):
        a, b = clipper[i], clipper[(i+1) % len(clipper)]; inp = out; out = []
        if not inp: break
        for j in range(len(inp)):
            p, q = inp[j], inp[(j+1) % len(inp)]
            ip, iq = cr(a, b, p) >= 0, cr(a, b, q) >= 0
            if ip: out.append(p)
            if ip != iq:
                d1, d2 = cr(a, b, p), cr(a, b, q); t = Fr(d1, 1) / (d1 - d2)
                out.append((p[0] + t*(q[0]-p[0]), p[1] + t*(q[1]-p[1])))
    return out
def area(poly): return abs(sum(poly[i][0]*poly[(i+1) % len(poly)][1] - poly[(i+1) % len(poly)][0]*poly[i][1] for i in range(len(poly)))) / 2
base = [place(pl, 0) for pl in sol["placements"]]
def near(B):
    c = [sum(Fr(v[i]) for v in B) / len(B) for i in range(3)]; best = None
    for n in it.product(range(-6, 7), repeat=3):
        sh = tuple(sum(n[k]*P[k][i] for k in range(3)) for i in range(3))
        d = sum((c[i] + sh[i] - 1) ** 2 for i in range(3)); 
        if best is None or d < best[0]: best = (d, sh)
    return [tuple(x + y for x, y in zip(v, best[1])) for v in B]
base = [near(B) for B in base]
cop = []
for n in it.product(range(-5, 6), repeat=3):
    sh = tuple(sum(n[k]*P[k][i] for k in range(3)) for i in range(3))
    for k, B in enumerate(base): cop.append((k, n, [tuple(x + y for x, y in zip(v, sh)) for v in B]))
res = {}
for i, (k, n, A) in enumerate(cop):
    if n != (0, 0, 0): continue
    touching = 0; whole = 0; cover = {}
    for j, (k2, n2, B) in enumerate(cop):
        if i == j: continue
        hit = False
        for f in facets(A):
            fl = list(f); a, b, c = fl[:3]; nn = cross(sub(b, a), sub(c, a)); pr = proj(nn)
            onB = [p for p in B if dot(nn, sub(p, a)) == 0]
            if len(onB) < 3: continue
            sA = [dot(nn, sub(p, a)) for p in A]; sB = [dot(nn, sub(p, a)) for p in B]
            if not ((max(sA) > 0 and max(sB) <= 0) or (min(sA) < 0 and min(sB) >= 0)): continue
            pa = hull2([pr(p) for p in fl]); pb = hull2([pr(p) for p in onB])
            # orient both counter-clockwise (hull2 gives ccw)
            ar = area(clip(pa, pb))
            if ar > 0:
                hit = True; cover[f] = cover.get(f, 0) + ar
        touching += hit
        whole += bool(facets(A) & facets(B))
    full = True
    for f in facets(A):
        fl = list(f); a, b, c = fl[:3]; nn = cross(sub(b, a), sub(c, a)); pr = proj(nn)
        tot = area(hull2([pr(p) for p in fl]))
        if cover.get(f, 0) != tot: print('  class', k, 'facet', sorted(fl), 'covered', cover.get(f, 0), 'of', tot)
        full &= cover.get(f, 0) == tot
    res[k] = (touching, whole, 'every facet covered exactly' if full else 'FACET COVER MISMATCH')
print("convention 0, by class: (copies meeting the copy in a polygon of positive area, copies sharing a whole face):", res)
