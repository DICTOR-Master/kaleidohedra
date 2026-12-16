"""Part IV, 8-XXXVI search (17 Dec 2026): Goldberg 1981 table, "8-XXXVI: F105, 16 edges, 2024-28, 1/4 of 16-faced space-filler,
1/2 of 11-faced space-filler". exact_16i.py found no congruent halving of the 11-faced halves of 16-I within the symmetries of 16-I.
Here the two parts need only be congruent by SOME isometry (proper or improper, reported): for each 11-faced half of 16-I (x >= 0,
the perpendicular bisector plane of two opposite edges' common perpendicular; and y >= z, a mirror plane), every plane through three
of {corners, edge midpoints, face centres} of the half; parts of equal volume and equal formula tested for congruence exactly: an
ordered corner triple of one part is matched with every ordered corner triple of the other with the same three distances, the
orthogonal map (with its sign) is solved in rationals and must carry every corner onto a corner. Reports every 8-faced congruent
halving; FINAL ok when the search completes (the finding is the list); 2024-28 flagged. With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, dot, det3, solve

def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(a[i] - b[i] for i in range(3))
def sq(a): return dot(a, a)
def hull_H(pts):
    out = []
    for a, b, c in itertools.combinations(pts, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(R(x) / g for x in n), R(d) / g)
        if key not in out: out.append(key)
    return out
C = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
pts = []
for i, a in enumerate(C):
    for j, b in enumerate(C):
        if i != j: pts.append(tuple(R(a[k]) + R(b[k] - a[k], 3) for k in range(3)))
    pts.append(tuple(R(2 * a[k], 3) for k in range(3)))
H16 = hull_H(pts)

def congruent(A, B):
    """an isometry carrying the corner set B onto A (exact); returns 'proper' / 'improper' / None"""
    A, B = list(A), list(B)
    if len(A) != len(B): return None
    SA = set(A)
    a0, a1, a2 = None, None, None
    for x, y, z in itertools.permutations(A, 3):
        if any(cross(sub(y, x), sub(z, x))): a0, a1, a2 = x, y, z; break
    da = (sq(sub(a1, a0)), sq(sub(a2, a0)), sq(sub(a2, a1)))
    ua, va = sub(a1, a0), sub(a2, a0); wa = cross(ua, va)
    for want in (1, -1):   # a proper motion first, then an improper one
      for b0, b1, b2 in itertools.permutations(B, 3):
        if (sq(sub(b1, b0)), sq(sub(b2, b0)), sq(sub(b2, b1))) != da: continue
        ub, vb = sub(b1, b0), sub(b2, b0); wb = cross(ub, vb)
        for sgn in (1, -1):
            # linear M with M ub = ua, M vb = va, M wb = sgn wa: rows by solving for each coordinate
            rows = []
            for k in range(3):
                r = solve([ub, vb, wb], [ua[k], va[k], sgn * wa[k]])
                if r is None: break
                rows.append(r)
            if len(rows) < 3: continue
            img = {tuple(dot(rows[k], sub(p, b0)) + a0[k] for k in range(3)) for p in B}
            if img == SA and (det3(*rows) > 0) == (want > 0):
                return 'proper' if det3(*rows) > 0 else 'improper'
    return None

# CONTROL: the known halving of the x >= 0 half by the plane y = -z (8-XXXIII, exact_16i.py) must be found congruent
Hx = H16 + [((R(-1), R(0), R(0)), R(0))]
Pa = polytope(Hx + [((R(0), R(1), R(1)), R(0))]); Pb = polytope(Hx + [((R(0), R(-1), R(-1)), R(0))])
c1 = congruent(Pa, Pb)
Pc = polytope(Hx + [((R(0), R(1), R(2)), R(0))]); Pd = polytope(Hx + [((R(0), R(-1), R(-2)), R(0))])
print(f'control: 8-XXXIII halves congruent: {c1}; control 2 (plane y + 2z = 0, halves congruent by the half-turn): '
      f'{congruent(Pc, Pd)}', flush=True)
if not c1: print('FINAL FAIL (control)'); sys.exit(1)

halves = {'x >= 0': H16 + [((R(-1), R(0), R(0)), R(0))], 'y >= z': H16 + [((R(0), R(-1), R(1)), R(0))]}
found = {}
for name, Hh in halves.items():
    Vh = polytope(Hh); Fh = faces(Vh, Hh); volh = volume(Vh, Fh)
    E = {frozenset((p, q)) for f in Fh for p, q in itertools.combinations(f, 2) if sum(1 for g in Fh if {p, q} <= g) == 2}
    cand = list(Vh) + [tuple((p[i] + q[i]) / 2 for i in range(3)) for p, q in (tuple(e) for e in E)] + \
        [tuple(sum(v[i] for v in f) / len(f) for i in range(3)) for f in Fh]
    planes = set()
    for a, b, c in itertools.combinations(cand, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        g = next(x for x in n if x != 0); n = tuple(x / g for x in n); planes.add((n, dot(n, a)))
    print(f'{name}: {signature(Vh, Fh)}; {len(cand)} points, {len(planes)} planes', flush=True)
    done = 0
    for n, d in sorted(planes):
        done += 1
        if done % 2000 == 0: print(f'PROGRESS {name} {done}/{len(planes)}', flush=True)
        H1 = Hh + [(n, d)]; H2 = Hh + [(tuple(-x for x in n), -d)]
        V1 = polytope(H1)
        if len(V1) < 4: continue
        F1 = faces(V1, H1)
        if len(F1) != 8 or volume(V1, F1) * 2 != volh: continue
        V2 = polytope(H2); F2 = faces(V2, H2); s1 = signature(V1, F1)
        if signature(V2, F2) != s1: continue
        kind = congruent(V1, V2)
        if kind:
            found.setdefault((name, s1, kind), []).append((tuple(str(x) for x in n), str(d)))
            print(f'{name}: plane {tuple(str(x) for x in n)} . p = {d}: congruent 8-faced halves {s1} ({kind})', flush=True)
for k, L in sorted(found.items()): print(f'SUMMARY {k}: {len(L)} planes')
print('8-XXXVI (2024-28) found:', any(k[1].endswith(' 2024-28') for k in found))
print('FINAL ok (search complete)')
