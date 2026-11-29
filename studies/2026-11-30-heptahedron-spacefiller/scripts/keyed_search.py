# Keyed half-cube search (30 Nov 2026, DICTO "yup" to the SAT search; with Claude (Anthropic)).
# Discrete model in the u, v, w coordinates of Lean M1: the half-cube = voxels of [0,N)^3 with u+v+w < 3(N-1)/2 (N even: an exact
# split, its complement in the cube = the point reflection). A keyed piece A' = A + {bump voxel b outside A} - {notch voxel c in A}.
# Tilings use translates of A' and of -A' only (translations + point reflection, as for the DICTO Heptahedra).
# For each keying: (T) does some axis-aligned torus with sides in SIDES admit a tiling? (periodic witness)
#                  (B) can the box [0,L)^3 be covered exactly once (pieces may stick out)? (necessary for tiling space)
# Flag: B yes and T no for every tested torus = candidate for non-periodic-only (weak evidence, to be studied).
# Control: the unkeyed half-cube must have T yes.
import sys, itertools, time
from pysat.solvers import Cadical153
from pysat.card import CardEnc, EncType
N = int(sys.argv[1]) if len(sys.argv) > 1 else 4; L = int(sys.argv[2]) if len(sys.argv) > 2 else 10
SIDES = [N, 2 * N, 3 * N]; LIMIT = int(sys.argv[3]) if len(sys.argv) > 3 else 10 ** 9
A = {(u, v, w) for u in range(N) for v in range(N) for w in range(N) if 2 * (u + v + w) < 3 * (N - 1)}
NB = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
add = lambda p, q: (p[0] + q[0], p[1] + q[1], p[2] + q[2])
def connected(S):
    S = set(S); st = [next(iter(S))]; seen = {st[0]}
    while st:
        p = st.pop()
        for d in NB:
            q = add(p, d)
            if q in S and q not in seen: seen.add(q); st.append(q)
    return len(seen) == len(S)
def exact_one(lits, top):
    enc = CardEnc.equals(lits=lits, bound=1, top_id=top, encoding=EncType.seqcounter); return enc.clauses, max(top, enc.nv)
def solve(shapes, cells, wrap=None):
    """cells: set of target cells; placements: translates covering >= 1 target cell; wrap: torus sides or None (box)"""
    places = []; cover = {c: [] for c in cells}
    mins = [min(p[i] for S in shapes for p in S) for i in range(3)]; maxs = [max(p[i] for S in shapes for p in S) for i in range(3)]
    if wrap:
        rng = [range(wrap[i]) for i in range(3)]
    else:
        lo = [min(c[i] for c in cells) - maxs[i] for i in range(3)]; hi = [max(c[i] for c in cells) - mins[i] for i in range(3)]
        rng = [range(lo[i], hi[i] + 1) for i in range(3)]
    for k, S in enumerate(shapes):
        for t in itertools.product(*rng):
            img = [add(p, t) for p in S]
            if wrap: img = [(x % wrap[0], y % wrap[1], z % wrap[2]) for x, y, z in img]
            if wrap and len(set(img)) < len(img): continue
            hit = [c for c in img if c in cells]
            if not hit: continue
            places.append(hit)
    var = {}
    for i, hit in enumerate(places):
        for c in hit: cover[c].append(i + 1)
    top = len(places); s = Cadical153()
    for c, lits in cover.items():
        if not lits: return False
        cl, top = exact_one(lits, top); [s.add_clause(x) for x in cl]
    r = s.solve(); s.delete(); return r
def test(Ap):
    neg = {(-p[0], -p[1], -p[2]) for p in Ap}; shapes = [sorted(Ap), sorted(neg)]
    vol = len(Ap); per = None
    box = solve(shapes, {(x, y, z) for x in range(L) for y in range(L) for z in range(L)})
    if not box: return None, False
    for a, b, c in itertools.product(SIDES, repeat=3):
        if (a * b * c) % vol: continue
        if solve(shapes, {(x, y, z) for x in range(a) for y in range(b) for z in range(c)}, wrap=(a, b, c)): per = (a, b, c); break
    return per, box
t0 = time.time()
per, box = test(A)
print(f"CONTROL unkeyed half-cube N={N} ({len(A)} voxels): periodic torus {per}, box {L}^3 {box}  [{time.time() - t0:.1f}s]", flush=True)
if per is None or not box: print("FINAL FAIL (control: the plain half-cube must tile a torus)"); sys.exit()
out = [p for p in A if any(add(p, d) not in A for d in NB)]
bumps = sorted({add(p, d) for p in A for d in NB if add(p, d) not in A})
seen = set(); flagged = []; n = 0
for b in bumps:
    for c in out:
        Ap = (A | {b}) - {c}
        key = tuple(sorted(Ap))
        if key in seen or not connected(Ap): continue
        seen.add(key); n += 1
        if n > LIMIT: break
        per, box = test(Ap)
        if box and per is None: flagged.append((b, c)); print(f"FLAG bump {b} notch {c}: tiles the {L}^3 box, no torus tiling with sides in {SIDES}", flush=True)
        if n % 25 == 0: print(f"progress {n} keyings, {len(flagged)} flagged, {time.time() - t0:.0f}s", flush=True)
    if n > LIMIT: break
print(f"done: {min(n, LIMIT)} keyings tested, {len(flagged)} flagged")
print("FINAL ok (search complete; flags are candidates only)")
