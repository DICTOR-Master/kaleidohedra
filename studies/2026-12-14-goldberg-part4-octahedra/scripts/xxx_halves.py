"""Part IV (16 Dec 2026): 8-XXX, 1/4 of the regular hexagonal prism, 3113-(12), not found by two central cuts. Second reading: halve
the prism by a plane through its axis (through two opposite lateral edges, or through two opposite lateral faces), then halve each half
by a plane through THAT half's centre (its own symmetry centre or axis), keeping 2 congruent parts. Scan normals of the second plane on
a fine sphere grid; heights h (half height) 0.5 .. 1.5 (regular: edge 1 means h = 0.5). Float survey. With Claude (Anthropic)."""
import itertools, numpy as np
exec(open('fractions_search2.py').read().split('def plane_sets')[0])
def region_off(H0, cuts):   # cuts: (sign, normal, offset point)
    H = np.r_[H0, [np.r_[-s * n, s * (n @ c)] for s, n, c in cuts]]
    A, b = H[:, :3], -H[:, 3]
    r = linprog([0, 0, 0, -1], A_ub=np.c_[A, np.linalg.norm(A, axis=1)], b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-6: return None
    return np.unique(HalfspaceIntersection(H, r.x[:3]).intersections.round(8), axis=0)
found = {}
for h in (0.5, 0.75, 1.0, 1.5):
    C = np.array([(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (h, -h)]); H0 = ConvexHull(C).equations
    for first, n1 in (('through edges', np.array([0, 1., 0])), ('through faces', np.array([1., 0, 0]))):
        half = region_off(H0, [(1, n1, np.zeros(3))]); Hh = ConvexHull(half).equations; c = half.mean(0)
        for a in np.radians(np.arange(0, 181, 3)):
            for b in np.radians(np.arange(0, 181, 3)):
                n2 = np.array([np.sin(a) * np.cos(b), np.sin(a) * np.sin(b), np.cos(a)])
                R = [region_off(Hh, [(s, n2, c)]) for s in (1, -1)]
                if any(r is None for r in R): continue
                S = [sig(r) for r in R]
                if S[0] != S[1]: continue
                found.setdefault((h, first, S[0][0]), (round(np.degrees(a)), round(np.degrees(b))))
for (h, first, s), v in sorted(found.items()):
    print(f'h {h}, first cut {first}: {s} at (a, b) = {v}{"   <- Goldberg 8-XXX" if s == "3113-(12)" else ""}')
print('survey report (no claim)')
