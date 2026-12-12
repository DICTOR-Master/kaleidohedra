"""7-III-s pilot: corners, faces, edges of the half of the type-3 prism (e = 1/2, height h = 1)
cut by the plane z = h/2 + m x through the half-turn axis, for slopes m = k/12, -30 <= k <= 30.
Exact (Fractions): sqrt3 is replaced by 1 (y is scaled; the cut plane does not involve y), which keeps
the face structure. Edges from Euler: E = V + F - 2 (convex).
Pass: 9 corners, 7 faces, 14 edges exactly at m = +-2/3 (plane through B, E) and +-1 (through C, D); 12, 8, 18
(an octahedron, not a heptahedron) exactly for 2/3 < |m| < 1; 10, 7, 15 at every other sampled m."""
from fractions import Fraction as Fr
from itertools import combinations
from collections import Counter

h = Fr(1)
P = [(Fr(0), Fr(0)), (Fr(-3, 4), Fr(-1, 4)), (Fr(-1, 2), Fr(-1, 2)), (Fr(1, 2), Fr(-1, 2)), (Fr(3, 4), Fr(-1, 4))]
cx = sum(p[0] for p in P) / 5
cy = sum(p[1] for p in P) / 5
facets = [((Fr(0), Fr(0), Fr(-1)), Fr(0)), ((Fr(0), Fr(0), Fr(1)), h)]
for i in range(5):
    (x1, y1), (x2, y2) = P[i], P[(i + 1) % 5]
    n = (y2 - y1, -(x2 - x1), Fr(0))
    b = n[0] * x1 + n[1] * y1
    if n[0] * cx + n[1] * cy > b:
        n = (-n[0], -n[1], Fr(0)); b = -b
    facets.append((n, b))


def dot(a, z):
    return sum(ai * zi for ai, zi in zip(a, z))


def det3(M):
    return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
            + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))


def solve3(M, r):
    d = det3(M)
    out = []
    for j in range(3):
        Mj = [list(row) for row in M]
        for i in range(3):
            Mj[i][j] = r[i]
        out.append(det3(Mj) / d)
    return tuple(out)


def half(m):
    F = facets + [((-m, Fr(0), Fr(1)), h / 2)]
    V = set()
    for tri in combinations(F, 3):
        M = [f[0] for f in tri]
        if det3(M) == 0:
            continue
        z = solve3(M, [f[1] for f in tri])
        if all(dot(a, z) <= b for a, b in F):
            V.add(z)
    nF = sum(1 for f in F if len({z for z in V if dot(f[0], z) == f[1]}) >= 3)
    return len(V), nF, len(V) + nF - 2


if __name__ == '__main__':
    out = {}
    for k in range(-30, 31):
        m = Fr(k, 12)
        out[m] = half(m)
        print(f"m = {str(m):>6}: corners {out[m][0]}, faces {out[m][1]}, edges {out[m][2]}")
    e14 = sorted(m for m, v in out.items() if v[2] == 14)
    e18 = sorted(m for m, v in out.items() if v[2] == 18)
    print("14 edges at m =", [str(m) for m in e14])
    print("18 edges (8 faces) at m =", [str(m) for m in e18])
    print("counts:", Counter(out.values()))
    ok = (set(e14) == {Fr(-1), Fr(-2, 3), Fr(2, 3), Fr(1)} and all(out[m] == (9, 7, 14) for m in e14)
          and set(e18) == {m for m in out if Fr(2, 3) < abs(m) < 1} and all(out[m] == (12, 8, 18) for m in e18)
          and all(v == (10, 7, 15) for m, v in out.items() if m not in e14 and m not in e18))
    print("FINAL ok" if ok else "FINAL fail")
