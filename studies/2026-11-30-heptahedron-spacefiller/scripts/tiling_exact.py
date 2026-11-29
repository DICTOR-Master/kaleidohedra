# The three-corner-cut tetrahedron fills space: exact check (30 Nov 2026, with Claude (Anthropic)).
# H = the regular tetrahedron (0,0,0),(3,3,0),(3,0,3),(0,3,3) with the corners at (3,3,0),(3,0,3),(0,3,3) cut a third of the
# way along each edge (7 faces: 3 triangles, 3 pentagons, 1 hexagon); its corner at the origin stays whole.
# Tiling: copies of H translated by the fcc lattice of cube side 4 (vectors (a,b,c), all even, a+b+c divisible by 4), and copies
# of its point reflection through (2,2,2), translated the same way (= the quarter-cubic honeycomb with each small tetrahedron
# glued to one truncated tetrahedron). Checked exactly (fractions):
#  (1) two pieces per fcc cell (volume 16) and each piece has volume 8, so the pieces have exactly the volume of space;
#  (2) the two pieces of one cell have interiors disjoint from every other piece near them (a face plane of one has the whole
#      other on its far side).
# (1) + (2) give a tiling. Negative control: the uniform truncated tetrahedron alone (all four corners cut) must fail (1).
from fractions import Fraction as F
import itertools, math

def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])

T = [(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)]
def piece(cuts):
    V = [tuple(map(F, T[c])) for c in range(4) if c not in cuts]
    for c in cuts:
        V += [tuple(F(2, 3) * T[c][i] + F(1, 3) * T[d][i] for i in range(3)) for d in range(4) if d != c]
    return V

def planes(V):
    """Supporting planes (n, d) with every vertex at n.v <= d, one per face (normalised exactly)."""
    out = set()
    for a, b, c in itertools.combinations(V, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        d = dot(n, a); s = [dot(n, v) - d for v in V]
        if all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
        elif not all(x <= 0 for x in s): continue
        g = max(abs(x) for x in n); out.add((tuple(x / g for x in n), d / g))
    return sorted(out)

def faces(V, P): return [[v for v in V if dot(n, v) == d] for n, d in P]

def volume(V):
    P = planes(V); c = tuple(sum(v[i] for v in V) / len(V) for i in range(3)); vol = F(0)
    for (n, d), fv in zip(P, faces(V, P)):
        ctr = tuple(sum(v[i] for v in fv) / len(fv) for i in range(3))
        u = sub(fv[0], ctr); w = cross(n, u)
        fv = sorted(fv, key=lambda v: math.atan2(float(dot(sub(v, ctr), w)), float(dot(sub(v, ctr), u))))
        for i in range(1, len(fv) - 1):
            vol += abs(dot(sub(fv[0], c), cross(sub(fv[i], c), sub(fv[i + 1], c)))) / 6
    return vol

def separated(p, q):
    return any(all(dot(n, v) >= d for v in q) for n, d in planes(p)) or \
           any(all(dot(n, v) >= d for v in p) for n, d in planes(q))

def check(cuts, label):
    H = piece(cuts); Hi = [tuple(F(4) - x for x in v) for v in H]      # point reflection through (2,2,2)
    vol = volume(H); P = planes(H); kinds = sorted(len(f) for f in faces(H, P))
    fcc = [(a, b, c) for a in range(-8, 9, 2) for b in range(-8, 9, 2) for c in range(-8, 9, 2) if (a + b + c) % 4 == 0]
    pcs = [[tuple(v[i] + t[i] for i in range(3)) for v in S] for S in (H, Hi) for t in fcc]
    near = [p for p in pcs if all(-6 <= x <= 10 for v in p for x in v)]
    bad = sum(1 for b in (H, Hi) for p in near if p != b and not separated(b, p))
    vol_ok = 2 * vol == 16
    print(f"{label}: {len(P)} faces {kinds}, {len(H)} vertices, volume {vol}; two per fcc cell of volume 16: {vol_ok}; "
          f"neighbours checked {len(near) - 2}, overlapping pairs {bad}")
    return len(P), kinds, vol_ok, bad, H

nf, kinds, vok, bad, H = check([1, 2, 3], "H, three corners cut")
_, _, vok2, _, _ = check([0, 1, 2, 3], "control, truncated tetrahedron alone")
print("vertices of H:", [tuple(str(x) for x in v) for v in H])
ok = nf == 7 and kinds == [3, 3, 3, 5, 5, 5, 6] and vok and bad == 0 and not vok2
print("FINAL ok" if ok else "FINAL FAIL")
