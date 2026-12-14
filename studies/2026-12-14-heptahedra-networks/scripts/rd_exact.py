"""Theorem 2b of #136, exact (14 Dec 2026; DICTO: "yes add to paper highly important finding"; with Claude (Anthropic)).
The cube's corners (+-1,+-1,+-1) fixed, its six face centres moved to (+-s,0,0) and permutations; 24 cones (centre, face centre,
two corners of one cube edge), 36 walls. For each wall Z' = iX + jY + kZ is solved in rationals; the lattice continues iff i, j are
whole and k = -1. Expected: s = 1 (cube) 24 continue, cone |det| 2; s = 3/2 (tetrakis hexahedron) 0 continue, convex; s = 2 (rhombic
dodecahedron) 36 continue, cone |det| 4, every cone corner in the body-centred cubic lattice (coordinates all even or all odd), so
the cones generate it (index 4), convex. Control that must fail: s = 3 is not convex (some cone not on a supporting plane).
FINAL ok iff all of these hold."""
import itertools
from fractions import Fraction as Fr
def det(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
def solve(X, Y, Z, W):
    d = det(X, Y, Z); return (Fr(det(W, Y, Z), d), Fr(det(X, W, Z), d), Fr(det(X, Y, W), d))
def run(s):
    corners = list(itertools.product((1, -1), repeat=3))
    cents = [tuple(s*sg if k == i else 0 for k in range(3)) for i in range(3) for sg in (1, -1)]
    cones = []
    for f in cents:
        i = [k for k in range(3) if f[k]][0]; sg = 1 if f[i] > 0 else -1
        fc = [c for c in corners if c[i] == sg]
        cones += [(f, a, b) for a, b in itertools.combinations(fc, 2) if sum(x != y for x, y in zip(a, b)) == 1]
    assert len(cones) == 24
    walls = cont = 0
    for A, B in itertools.combinations(cones, 2):
        sh = set(A) & set(B)
        if len(sh) != 2: continue
        X, Y = sorted(sh); Z = (set(A) - sh).pop(); W = (set(B) - sh).pop(); walls += 1
        c = solve(X, Y, Z, W); cont += all(x.denominator == 1 for x in c) and c[2] == -1
    dets = {abs(det(*c)) for c in cones}
    pts = corners + cents; convex = True
    for f, a, b in cones:
        u = tuple(x-y for x, y in zip(a, f)); v = tuple(x-y for x, y in zip(b, f))
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]); h = sum(x*y for x, y in zip(n, f))
        if h < 0: n = tuple(-x for x in n); h = -h
        convex &= all(sum(x*y for x, y in zip(n, p)) - h <= 0 for p in pts)
    bcc = all(Fr(x).denominator == 1 and len({int(x) % 2 for x in p}) == 1 for c in cones for p in c for x in p)
    print(f"s = {s}: walls {walls}, lattice continues at {cont}, cone |det| {sorted(dets)}, convex {convex}, cone corners in bcc {bcc}")
    return walls, cont, dets, convex, bcc
r1 = run(1); r32 = run(Fr(3, 2)); r2 = run(2); r3 = run(3)
ok = (r1[:3] == (36, 24, {2}) and r1[3] and r32[0] == 36 and r32[1] == 0 and r32[3]
      and r2[:3] == (36, 36, {4}) and r2[3] and r2[4] and not r3[3])
print("control: s = 3 not convex (must be):", not r3[3])
print("FINAL ok" if ok else "FINAL FAIL")
