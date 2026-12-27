"""Part IV figure (26 Dec 2026; with Claude (Anthropic)): 8-XXX rebuilt from Goldberg's drawing (1977, p. 334), the member
z9 = -3/4 with L = 3 (regular hexagon of side 1, vertex up, axis x). Exact checks first (Fractions, in the frame
(x/L, y/sqrt3, z), where the hexagon and every motion are rational): the piece has 12 corners, 18 edges and faces
3,3,3,4,5,6,6,6 (Goldberg's 3113-(12)); its volume is a quarter of the hexagonal prism of length L; the four copies of one
period (identity, the mirror y -> -y, and both turned over z -> -z and moved by L/2) have disjoint interiors (a separating
face plane for each pair) and fill one period of the column (their volumes add up to the prism's, and every point of a grid
of the period lies in a copy). Panels: (a) the piece in the hexagonal prism of length L (see-through); (b) the four copies of
one period, assembled; (c) the same, pulled apart; (d) two periods of the column, assembled. Writes OUT.png; FINAL ok only if
every check passes. Usage: fig_p4_8xxx.py OUT.png"""
import sys, os, itertools, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction as F
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import render, view, PAL, sheet, faces as rfaces
C = [(0,0,-1), (1,0,-1), (0,0,F(-3,4)), (1,0,F(-3,4)), (0,F(1,4),F(-3,4)), (1,F(1,4),F(-3,4)),
     (F(1,12),F(1,2),F(-1,2)), (F(11,12),F(1,2),F(-1,2)), (F(5,12),F(1,2),F(1,2)), (F(7,12),F(1,2),F(1,2)),
     (F(1,2),0,F(3,4)), (F(1,2),F(1,4),F(3,4))]
C = [tuple(F(v) for v in p) for p in C]
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(u, v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
def planes(P):
    out = []
    for a, b, c in itertools.combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            if all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
            g = max(abs(x) for x in n); n = tuple(x / g for x in n); d = d / g
            if (n, d) not in out: out.append((n, d))
    return out
def volume(P):
    c = tuple(sum(p[i] for p in P) / len(P) for i in range(3)); v = F(0)
    for n, d in planes(P):
        on = [p for p in P if dot(n, p) == d]; f0 = tuple(sum(p[i] for p in on) / len(on) for i in range(3))
        u = sub(on[0], f0); w = cross(n, u)
        on.sort(key=lambda p: np.arctan2(float(dot(sub(p, f0), w)), float(dot(sub(p, f0), u))))
        for i in range(len(on)):
            v += abs(dot(sub(on[i], c), cross(sub(on[(i+1) % len(on)], c), sub(f0, c)))) / 6
    return v
ok = True
PL = planes(C); fs = sorted(sum(1 for p in C if dot(n, p) == d) for n, d in PL); E = sum(fs) // 2
print("corners", len(C), "edges", E, "faces", fs); ok &= (len(C), E, fs) == (12, 18, [3, 3, 3, 4, 5, 6, 6, 6])
# hexagonal prism of length 1 in the frame: |z| <= 1 - |y'| sqrt3 * sqrt3 ... in the frame y' = y/sqrt3: hexagon |z| + 3|y'| <= 1? no:
# true hexagon: |y| <= sqrt3/2, |y|/sqrt3 + |z| <= 1  ->  frame: |y'| <= 1/2, |y'| + |z| <= 1; area in the frame = 3/2
prism = F(3, 2); vp = volume(C); print("volume / prism =", vp / prism); ok &= vp / prism == F(1, 4)
M = [lambda p: p, lambda p: (p[0], -p[1], p[2]), lambda p: (p[0] + F(1, 2), p[1], -p[2]), lambda p: (p[0] + F(1, 2), -p[1], -p[2])]
cop = [[m(p) for p in C] for m in M]
def separated(A, B):
    for n, d in planes(A):
        if all(dot(n, q) >= d for q in B): return True
    for n, d in planes(B):
        if all(dot(n, q) >= d for q in A): return True
    return False
sep = all(separated(cop[i], cop[j]) for i, j in itertools.combinations(range(4), 2)); print("pairwise separated:", sep); ok &= sep
vs = sum(volume(c) for c in cop); print("four copies / prism =", vs / prism); ok &= vs == prism
# every grid point of the period x in [1/2, 1] (where all four copies overlap the window), |y'| <= 1/2, |y'| + |z| <= 1, lies in a copy (x mod 1)
def inside(p, P):
    return all(dot(n, p) <= d for n, d in planes(P))
miss = 0; Pc = [(planes(c), c) for c in cop]
for i in range(1, 12):
    for j in range(-5, 6):
        for k in range(-11, 12):
            p = (F(1, 2) + F(i, 24), F(j, 11), F(k, 12))
            if abs(p[1]) > F(1, 2) or abs(p[1]) + abs(p[2]) > 1: continue
            if not any(all(dot(n, q) <= d for n, d in pl) for pl, _ in Pc for q in (p, (p[0] - 1, p[1], p[2]), (p[0] + 1, p[1], p[2]))): miss += 1
print("grid points of the period in no copy:", miss); ok &= miss == 0
L = 3.0; S = np.diag([L, np.sqrt(3), 1.0])
tr = lambda P: np.array([[float(x) for x in p] for p in P]) @ S
hexp = tr([(x, y, z) for x in (0, 1) for (y, z) in [(0, 1), (F(1, 2), F(1, 2)), (F(1, 2), F(-1, 2)), (0, -1), (F(-1, 2), F(-1, 2)), (F(-1, 2), F(1, 2))]])
pieces = [tr(c) for c in cop]; cols = [np.array(c) / 255 for c in [(162, 198, 152), (190, 190, 186), (165, 165, 160), (140, 140, 136)]]   # 27 Dec 2026: the piece green (built from his drawing), its copies grey
R1 = view(np.array([-0.55, 0.7, 0.45]) / np.linalg.norm([-0.55, 0.7, 0.45]))
def fit(Vs, c, pad=1.08): return max(np.abs(((V - c) @ R1.T)[:, :2]).max() for V in Vs) * pad
c0 = hexp.mean(0)
A = render([(pieces[0], cols[0])], R1, fit([hexp], c0), c0, glass=hexp, size=700)
cen = np.vstack(pieces).mean(0)
B = render(list(zip(pieces, cols)), R1, fit(pieces, cen), cen, size=700)
ex = [V + 0.9 * np.r_[0, np.sign(V[:, 1].mean()), np.sign(V[:, 2].mean())] * 1.0 for V in pieces]
ce = np.vstack(ex).mean(0); Cc = render(list(zip(ex, cols)), R1, fit(ex, ce), ce, size=700)
two = pieces + [V + np.r_[L, 0, 0] for V in pieces]
ct = np.vstack(two).mean(0); D = render(list(zip(two, cols + cols)), R1, fit(two, ct), ct, size=700)
sheet([(A, '(a) 8-XXX in the hexagonal prism', 'z9 = -3/4, L = 3; 3113-(12), 18 edges;\na quarter of the prism by volume'),
       (B, '(b) one period: four copies', 'the piece, its mirror, and both turned\nover and moved by L/2'),
       (Cc, '(c) the four copies pulled apart', 'the half-column y >= 0 holds the piece\nand its turned-over copy'),
       (D, '(d) two periods of the column', 'the columns stack in the hexagonal\nhoneycomb (lattice (L,0,0), (0,sqrt3,0), (0,sqrt3/2,3/2))')],
      2, "8-XXX from Goldberg's drawing and its column", out=OUT, key=[((162, 198, 152), (45, 105, 45), 'the piece, built from his drawing'), ((180, 180, 176), (80, 80, 80), 'its copies')])
print('FINAL ok' if ok else 'FINAL FAIL')
