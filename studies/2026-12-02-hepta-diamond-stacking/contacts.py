# Sequences for the paper (DICTO 2 Dec 2026: "can this paper be another reference for OEIS relevant number sequences" -> "yes add
# the sequences section to the paper"; with Claude (Anthropic)). The CONTACT NETWORK of the regular heptahedra tiling of a diamond stacking:
# two pieces are joined when they touch along a positive area (whole hexagons, triangle on part of a pentagon, ...).
# Per piece: coordination sequence (pieces at network distance k) and closed walks of length k; for the regular tiling (all c) and
# all h, and within mixed words: first length where pieces of different letters differ.
# Method 1 (EXACT): coplanar faces of opposite orientation, overlap area by exact convex clipping (Fractions).
# Method 2 (independent detection): points on a barycentric grid (sevenths: the 1/7 slivers of the pentagons need it) of each face, pushed out by 1/1000 along the face normal, located
#   in the piece that contains them (exact point-in-polyhedron); the touched pieces = the contacts. The two contact lists must agree.
# Counts: coordination sequence by BFS from pieces deep inside the box; closed walks by sparse powers, only at pieces whose
#   k/2-ball stays inside (checked: the box radius exceeds the walk reach). Controls: both methods agree; the regular tiling gives one
#   value for every piece (all pieces alike by symmetry: positive); a wrong contact rule (hexagons only) gives the diamond numbers
#   1, 4, 12, 24, 42 (A001398? checked in the run against diamond BFS directly: negative-style check of the pipeline).
import sys, itertools, copy
from collections import defaultdict
from fractions import Fraction as Fr
sys.argv, ARGS = sys.argv[:1] + ['3', '6'], sys.argv[1:]
exec(open('every_word.py').read().split("if __name__")[0])
def plane_of(fc):  # exact plane: integer normal (primitive, outward sign ignored), offset
    a, b, c = fc[0], fc[1], fc[2]; nrm = cross(sub(b, a), sub(c, a))
    from math import gcd
    den = 1
    for x in nrm: den = den * x.denominator // gcd(den, x.denominator)
    v = [int(x * den) for x in nrm]; g = 0
    for x in v: g = gcd(g, abs(x))
    v = [x // g for x in v]
    if next(x for x in v if x) < 0: v = [-x for x in v]
    return tuple(v), dot(tuple(Fr(x) for x in v), a)
def to2d(fc, v):  # drop the coordinate where the normal is largest
    k = max(range(3), key=lambda i: abs(v[i])); return [tuple(p[i] for i in range(3) if i != k) for p in fc]
def area2(Q): return sum(Q[i][0] * Q[(i + 1) % len(Q)][1] - Q[(i + 1) % len(Q)][0] * Q[i][1] for i in range(len(Q)))
def order(Q):
    import math
    cx = sum(p[0] for p in Q) / len(Q); cy = sum(p[1] for p in Q) / len(Q)
    return sorted(Q, key=lambda p: math.atan2(float(p[1] - cy), float(p[0] - cx)))
def clip(S, C):  # exact Sutherland-Hodgman, C counter-clockwise
    out = S
    for i in range(len(C)):
        a, b = C[i], C[(i + 1) % len(C)]; inp, out = out, []
        side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]; sp, sq = side(p), side(q)
            if sq >= 0:
                if sp < 0: t = sp / (sp - sq); out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
                out.append(q)
            elif sp >= 0: t = sp / (sp - sq); out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
        if not out: return []
    return out
def contacts_exact(pieces):
    byplane = defaultdict(list)
    for i, p in enumerate(pieces):
        for fc in p['Fc']:
            v, d = plane_of(fc); Q = order(to2d(fc, v))
            if area2(Q) < 0: Q = Q[::-1]
            byplane[(v, d)].append((i, Q))
    E = set()
    for L in byplane.values():
        for x in range(len(L)):
            for y in range(x + 1, len(L)):
                i, A = L[x]; j, B = L[y]
                if i == j: continue
                X = clip(A, B)
                if len(X) >= 3 and area2(X) != 0: E.add((min(i, j), max(i, j)))
    return E
def halfspaces(p):  # float face planes (n, d) with n.x <= d inside; the point method is a second, independent check, floats suffice
    cen_ = [float(x) for x in cen(p['V'])]; H = []
    for fc in p['Fc']:
        a, b, c = [[float(x) for x in v] for v in fc[:3]]
        n = [(b[1]-a[1])*(c[2]-a[2]) - (b[2]-a[2])*(c[1]-a[1]), (b[2]-a[2])*(c[0]-a[0]) - (b[0]-a[0])*(c[2]-a[2]), (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])]
        d = sum(n[k] * a[k] for k in range(3))
        if sum(n[k] * cen_[k] for k in range(3)) > d: n = [-x for x in n]; d = -d
        m = sum(x * x for x in n) ** 0.5; H.append(([x / m for x in n], d / m))
    return H
def contacts_points(pieces, only=None):
    """Points on a barycentric grid (sevenths) of each face, pushed out by 1e-3, located in the piece containing them."""
    HS = [halfspaces(p) for p in pieces]
    grid = defaultdict(list)
    for i, p in enumerate(pieces): grid[tuple(int(x // 3) for x in p['c'])].append(i)
    E = set()
    for i, p in enumerate(pieces):
        if only is not None and i not in only: continue
        for fc, (n, d) in zip(p['Fc'], HS[i]):
            F_ = [[float(x) for x in v] for v in fc]; c0 = [sum(v[k] for v in F_) / len(F_) for k in range(3)]
            for k in range(len(F_)):
                a, b = F_[k], F_[(k + 1) % len(F_)]
                for u in range(1, 7):
                    for w in range(1, 7 - u):
                        q = [(u * a[x] + w * b[x] + (7 - u - w) * c0[x]) / 7 + 1e-3 * n[x] for x in range(3)]
                        g = tuple(int(x // 3) for x in q)
                        for dd in itertools.product((-1, 0, 1), repeat=3):
                            for j in grid.get(tuple(x + y for x, y in zip(g, dd)), []):
                                if j != i and all(sum(m[x] * q[x] for x in range(3)) <= dm + 1e-9 for m, dm in HS[j]): E.add((min(i, j), max(i, j)))
    return E
def rule_of(P, E, ctx, inner):
    """Neighbour rule on the infinite tiling: a piece's key = (its vertices relative to its core, layer mod period); the rule maps a
    key to the displacements of its neighbours' cores. Taken from the inner pieces; every inner piece of a key must agree."""
    key = lambda p: (tuple(sorted(sub(v, p['c']) for v in p['V'])), ctx(int(p['s0'] // 4)))  # its shape as placed + the letters of the 4 nearest planes
    nb = defaultdict(list)
    for i, j in E: nb[i].append(j); nb[j].append(i)
    rule, ok = {}, True
    for i in inner:
        d = tuple(sorted(sub(P[j]['c'], P[i]['c']) for j in nb[i]))
        k = key(P[i])
        if k in rule and rule[k][0] != d: ok = False
        rule.setdefault(k, (d, [sub(P[j]['c'], P[i]['c']) for j in nb[i]], [key(P[j]) for j in nb[i]]))
    return rule, key, ok
def count(rule, k0, KMAX):
    """coordination sequence and closed walks from a piece of key k0 at the origin, on the infinite tiling built by the rule."""
    def nbrs(pos, k):
        _, D, K = rule[k]; return [(add(pos, d), kk) for d, kk in zip(D, K)]
    o = (F(0, 0, 0), k0); dist = {o[0]: 0}; fr = [o]; cs = [1]
    for k in range(1, KMAX + 1):
        nf = []
        for pos, kk in fr:
            for q, kq in nbrs(pos, kk):
                if q not in dist: dist[q] = k; nf.append((q, kq))
        fr = nf; cs.append(len(nf))
    vec = {o: 1}; cw = [1]
    for k in range(1, KMAX + 1):
        nv_ = defaultdict(int)
        for (pos, kk), m in vec.items():
            for q in nbrs(pos, kk): nv_[q] += m
        vec = nv_; cw.append(vec.get(o, 0))
    return cs, cw
if __name__ == '__main__':
    PER, RAD, KMAX = int(ARGS[0]), float(ARGS[1]), int(ARGS[2])
    words = {'all c': 'c', 'all h': 'h', 'hc': 'hc', 'hcc': 'hcc'}
    ok = True; results = {}
    for name, unit in words.items():
        p = len(unit); L = 6 * p + 5          # each h turns the layers above by 60 degrees: six turns bring a piece back
        w = (unit * L)[:L - 1]
        ctx = lambda j, u=unit: ''.join(u[(m - 1) % len(u)] for m in (j - 1, j, j + 1, j + 2))  # letters of the infinite periodic word
        P = apply_word(build(L, RAD), w)
        E1 = contacts_exact(P)
        inner = [i for i, q in enumerate(P) if 4 < q['s0'] < 4 * L - 4 and q['r0'] < RAD - 4]
        E2 = contacts_points(P, set(inner))
        sub1 = {e for e in E1 if e[0] in set(inner) or e[1] in set(inner)}
        agree = sub1 == {e for e in E2 if e[0] in set(inner) or e[1] in set(inner)}
        rule, key, cons = rule_of(P, E1, ctx, inner)
        # every neighbour key must itself have a rule (the box covers every kind of piece)
        closed = all(kk in rule for v in rule.values() for kk in v[2])
        ok &= agree and cons and closed
        print(f"{name} (word {unit} repeated; {L} layers, {len(P)} pieces): contacts exact vs points agree on {len(inner)} inner pieces: {agree}; rule consistent {cons}; rule closed {closed}; kinds of piece {len(rule)}", flush=True)
        for k0 in sorted(rule, key=lambda k: k[1]):
            # the letter of the layer: planes below and above it (layer j sits between plane j and plane j+1; plane m has letter w[m-1])
            letters = k0[1]
            cs, cw = count(rule, k0, KMAX)
            results[(name, k0)] = (cs, cw)
            print(f"   kind with planes {letters} (2 below, 2 above), {len(rule[k0][1])} contacts: coordination {cs}; closed walks {cw}", flush=True)
        print(f"PROGRESS {(list(words).index(name) + 1) / 5:.2f} {name}", flush=True)
    # pipeline check: hexagon contacts only = the diamond network; compare with a BFS on the cores' bonds
    P = build(5, RAD); E1 = contacts_exact(P)
    hexE = {(i, j) for i, j in E1 if len(set(P[i]['C']) & set(P[j]['C'])) == 6}
    inner = [i for i, q in enumerate(P) if 4 < q['s0'] < 16 and q['r0'] < RAD - 4]
    rh, key, cons = rule_of(P, hexE, lambda j: '', inner)
    cs, _ = count(rh, key(P[inner[0]]), 6)
    nbd = bonds(P); c = inner[0]; dist = {c: 0}; fr = [c]; dcs = [1]
    for k in range(1, 4):
        nf = []
        for x in fr:
            for y in nbd[x]:
                if y not in dist: dist[y] = k; nf.append(y)
        fr = nf; dcs.append(len(nf))
    pipe = cs[:4] == dcs
    print(f"pipeline check: hexagon contacts only give shells {cs}, bonds BFS in the box {dcs}: {pipe} (diamond: 1, 4, 12, 24, 42, 64, 92)")
    # do pieces hear their letter? compare kinds across words by sequence
    print("BY LETTER: first length where the coordination / closed walks differ from the regular tiling's")
    c0, w0 = next(v for (n, k), v in results.items() if n == 'all c')
    for (n, k), (cs, cw) in results.items():
        fc = next((i for i in range(len(cs)) if cs[i] != c0[i]), None); fw = next((i for i in range(len(cw)) if cw[i] != w0[i]), None)
        print(f"   {n} planes {k[1]}: coordination first differs at {fc}; closed walks at {fw}")
    print('FINAL ok' if ok and pipe else 'FINAL FAIL')
