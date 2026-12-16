"""Part IV (16 Dec 2026): EXACT check of 8-XXIV = 7-XXVII (square pinwheel, Part III; 8 congruent pieces of the prism over the square |x|+|y| <= 1 (area 2), z in [-1,1]
under quarter turns about z and a half-turn about a horizontal axis) sliced to |z| <= h. The slab is carried onto itself by that group,
so the 8 sliced pieces stay congruent and tile the shorter prism (Part III's tiling of the prism, cut by the slab). Exact here: the
piece's corners (Fractions, hull facets by brute force), its volume = 1/8 of the sliced prism (= h/2), and Goldberg's formula F8 E17
2204-1(10), for rational f < 1/2 and several h. With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
import itertools
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hull_H(P):
    H = set()
    for a, b, c in itertools.combinations(P, 3):
        n = cross(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
        if not any(n): continue
        d = dot(n, a); s = {(dot(n, p) > d) - (dot(n, p) < d) for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: H.add((n, d))
    return list(H)
def corners(f):
    return [(1 - f, f, -1), (f, f - 1, -1), (0, 0, 0), (1, 0, 0), (1 - f, -f, 1), (1, 0, -1), (0, 0, -1)]
res = []
for f in (Fr(1, 4), Fr(1, 3), Fr(2, 5)):
    P = [tuple(Fr(x) for x in p) for p in corners(f)]; Hp = hull_H(P)
    V7 = polytope(Hp); vol7 = volume(V7, faces(V7, Hp))
    for h in (Fr(1, 4), Fr(1, 2), Fr(3, 4)):
        H = Hp + [((0, 0, 1), h), ((0, 0, -1), h)]
        V = polytope(H); F = faces(V, H); vol = volume(V, F); s = signature(V, F)
        ok = vol7 == Fr(1, 2) and vol == h / 2 and s == 'F8 E17 2204-1(10)'
        res.append(ok)
        print(f'f {f}, h {h}: uncut piece volume {vol7} (1/8 of 4), sliced piece volume {vol} (1/8 of {4 * h}), {s}{"  ok" if ok else "  FAIL"}')
print('FINAL ok (8-XXIV exact)' if all(res) else 'FINAL: failures above')
