"""Does the outline of DICTO's five-TO cluster (its convex hull) fill space? (DICTO 14 Dec 2026: "check that", after "if it does, the
five-TO block becomes a building brick"). Exact. (1) By shifted copies only: Minkowski (1897) and Venkov-McMullen: a convex polytope
that tiles space by translations is centrally symmetric with centrally symmetric faces; test both exactly. (2) By any copies (turned or
mirrored): around every edge of a tiling the dihedral angles of the blocks meeting there sum to 360 degrees (or 180 where the edge lies
inside a face of a neighbour). List the block's dihedral angles (exact cosines) and test, for every edge kind, whether any combination
of the block's angles completes it. With Claude (Anthropic)."""
import itertools, math
from fractions import Fraction as F
src = open('resin_pockets.py').read(); exec(src[:src.index("TOS = [TOat(c)")])
V = sorted(inter(HULL)); cen = tuple(sum(v[i] for v in V) / len(V) for i in range(3))
Vs = set(V); sym = all(tuple(2*cen[i] - v[i] for i in range(3)) in Vs for v in V)
print('hull: corners', len(V), ', centre', tuple(map(str, cen)), ', centrally symmetric:', sym)
faces = {}
for n, d in HULL:
    on = [v for v in V if sum(n[i]*v[i] for i in range(3)) == d]; fc = tuple(sum(v[i] for v in on) / len(on) for i in range(3))
    faces[(n, d)] = on
    print('  face normal', n, len(on), 'corners, centrally symmetric:', all(tuple(2*fc[i] - v[i] for i in range(3)) in set(on) for v in on))
# edges: pairs of faces sharing two corners; dihedral angle cos = -(n1.n2)/(|n1||n2|) as exact (num, squared denominator)
ang = {}
for (f1, o1), (f2, o2) in itertools.combinations(faces.items(), 2):
    sh = set(o1) & set(o2)
    if len(sh) == 2:
        n1, n2 = f1[0], f2[0]; dot = sum(n1[i]*n2[i] for i in range(3)); nn = sum(x*x for x in n1) * sum(x*x for x in n2)
        key = (-dot, nn); ang[key] = ang.get(key, 0) + 1
def deg(k): return math.degrees(math.acos(k[0] / math.sqrt(k[1])))
for k, m in sorted(ang.items(), key=lambda kv: deg(kv[0])): print(f'  dihedral cos = {k[0]}/sqrt({k[1]})  ({deg(k):.4f} deg, screen only) x {m} edges')
# (2) the angle test cannot decide: the block's edge angles are exactly the TO's (109.47 and 125.26 deg: cos -1/3, -1/sqrt3), and
# the TO fills space (one 109.47 + two 125.26 = 360 at every edge of Kelvin's honeycomb). So test directly: can copies placed on the
# honeycomb's own grid (shifts by honeycomb steps, the block or its inverted copy: the cube's symmetries give these two) surround one
# block completely (a first corona)? No corona = no tiling by such copies. Control: the same search for a single TO must find one.
def sat_overlap(P, Q, axes):
    for a in axes:
        p = [sum(a[i]*v[i] for i in range(3)) for v in P]; q = [sum(a[i]*v[i] for i in range(3)) for v in Q]
        if max(p) <= min(q) or max(q) <= min(p): return False
    return True
DIRS = sorted({tuple(x) for x in signed(perms((1, 1, 0)))})
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def corona(base, Hb, name):
    base = [tuple(int(x) for x in v) for v in base]
    axes = sorted({n for n, d in Hb} | {tuple(-x for x in n) for n, d in Hb} | {c for u in DIRS for v in DIRS for c in [cross(u, v)] if any(c)})
    inv = sorted(tuple(-x for x in v) for v in base); orients = [1] + ([-1] if inv != sorted(base) else [])
    def corners(o, t): return [tuple(o*v[i] + t[i] for i in range(3)) for v in base]
    def planes(o, t): return [(tuple(o*x for x in n), d + o*sum(n[i]*t[i] for i in range(3))) for n, d in Hb]   # o*n.(x - t) <= d
    cands = []
    for o in orients:
        for t in itertools.product(range(-28, 29, 4), repeat=3):
            if len({(x // 4) % 2 for x in t}) != 1 or (o, t) == (1, (0, 0, 0)): continue
            if not sat_overlap(base, corners(o, t), axes): cands.append((o, t, corners(o, t), planes(o, t)))
    # sample points just outside the base, nudged off every plane (generic small vector), exact
    eps = F(1, 16); nud = (F(1, 997), F(1, 1009), F(1, 1013)); samp = set()
    for (n, d) in Hb:
        on = [v for v in base if sum(n[i]*v[i] for i in range(3)) == d]; fc = [F(sum(v[i] for v in on), len(on)) for i in range(3)]
        samp.add(tuple(fc[i] + eps*n[i] + nud[i] for i in range(3)))
        for v in on:                                        # near each corner of the face, also nudged
            samp.add(tuple(v[i] + F(1, 8)*(fc[i] - v[i]) + eps*n[i] + nud[i] for i in range(3)))
    for (n1, d1), (n2, d2) in itertools.combinations(Hb, 2):
        sh = [v for v in base if sum(n1[i]*v[i] for i in range(3)) == d1 and sum(n2[i]*v[i] for i in range(3)) == d2]
        if len(sh) == 2:
            m = [F(sh[0][i] + sh[1][i], 2) for i in range(3)]; samp.add(tuple(m[i] + eps*(n1[i] + n2[i]) + nud[i] for i in range(3)))
    def inside_strict(P, x): return all(sum(n[i]*x[i] for i in range(3)) < d for n, d in P)
    samp = [x for x in samp if not inside_strict(Hb, x)]
    cov = {x: [j for j, c in enumerate(cands) if inside_strict(c[3], x)] for x in samp}
    print(f'{name}: {len(cands)} grid copies touching without overlap; {len(samp)} sample points round it; uncoverable: {sum(1 for x in samp if not cov[x])}', flush=True)
    for x in samp:
        if not cov[x]:
            near = min(Hb, key=lambda nd: abs(sum(nd[0][i]*x[i] for i in range(3)) - nd[1]) / sum(c*c for c in nd[0])**0.5)
            print('   uncoverable point next to the face with normal', near[0], '(', len([v for v in base if sum(near[0][i]*v[i] for i in range(3)) == near[1]]), 'corners )')
    clash = {}
    def ok(a, b):
        k = (min(a, b), max(a, b))
        if k not in clash: clash[k] = not sat_overlap(cands[a][2], cands[b][2], axes)
        return clash[k]
    sol = []
    def go(chosen, left):
        if not left: sol.append(list(chosen)); return True
        x = min(left, key=lambda y: len(cov[y]))
        for j in cov[x]:
            if all(ok(j, c) for c in chosen):
                if go(chosen + [j], [y for y in left if j not in cov[y]]): return True
        return False
    found = go([], samp)
    print(f'{name}: first corona found: {found}' + (f' ({len(sol[0])} copies; orientations {Counter(cands[j][0] for j in sol[0])})' if found else ''), flush=True)
    return found
TOcs = sorted(TOc)
ctrl = corona(TOcs, TOh, 'control, one TO')
blk = corona(V, HULL, 'five-TO block')
print('shifted copies can tile:', sym, '; grid copies (shifted, turned) can surround the block:', blk)
print('FINAL ok' if ctrl and not blk else 'FINAL FAIL')
