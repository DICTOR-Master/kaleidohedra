# Is a layer plane free? (30 Nov 2026, DICTO "do they form the diamond and pyrochlore networks of every stacking"; with Claude
# (Anthropic)). In the regular tiling (Lean M1: H0 + t, HI0 + t, t in fcc) the hexagon faces lie on the planes x+y+z = 2 mod 4.
# If such a plane meets no piece's interior, the tiling splits there and the part above can be turned (a stacking flip).
# Test: random points on the planes x+y+z = c, c in {2, 6, 0, 4}; a point lying strictly inside a piece = the plane crosses it.
import random
from fractions import Fraction as Fr
def f(p): x, y, z = p; return (x + y + z, x - y - z, -x + y - z, -x - y + z)
def inside_H0(q):
    a, b, c, d = f(q); return a < 6 and b < 0 and c < 0 and d < 0 and -b < 4 and -c < 4 and -d < 4
def inside_HI0(q):
    a, b, c, d = f(q); return a > 6 and b < 0 and c < 0 and d < 0 and -b < 4 and -c < 4 and -d < 4
def crosses(p):
    # reduce like Lean's cover: shift by the fcc vector from the floors of -f2/4, -f3/4, -f4/4
    a, b, c, d = f(p)
    A, B, C = (-b) // 4, (-c) // 4, (-d) // 4
    t = (2 * (B + C), 2 * (A + C), 2 * (A + B)); q = tuple(pi - ti for pi, ti in zip(p, t))
    return inside_H0(q) or inside_HI0(q)
random.seed(5); res = {}
for cval in (2, 6, 0, 4):
    hits = 0; N = 4000
    for _ in range(N):
        x = Fr(random.randint(-4000, 4000), 997); y = Fr(random.randint(-4000, 4000), 991); z = cval - x - y
        hits += crosses((x, y, z))
    res[cval] = hits
    print(f"plane x+y+z = {cval}: {hits}/{N} sample points strictly inside a piece")
ok = res[2] == 0 and res[6] == 0
print("FINAL ok (the hexagon planes x+y+z = 2 mod 4 are free: no piece crosses them)" if ok else "FINAL (hexagon planes are crossed by pieces)")
