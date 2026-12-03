# Preparation for Lean step 2 (whole shared hexagons; small-tetrahedron corners in pairs), scale 6, with Claude (Anthropic), 2 Dec.
# Kinds of core in the turned tiling: below H (s = 15 mod 24), below HI (s = 9), above turned H (s = 15), above turned HI (s = 9).
# Offsets from the core centre: core vertices (12) and small-tetrahedron corners (4); HI = minus H; turned = R times.
from fractions import Fraction as Fr
import itertools
OH = [(-9,-3,-3),(-9,3,3),(-3,-9,-3),(-3,-3,-9),(-3,3,9),(-3,9,3),(3,-9,3),(3,-3,9),(3,3,-9),(3,9,-3),(9,-3,3),(9,3,-3)]
SH = [(-9,-9,-9),(-3,-3,-9),(-3,-9,-3),(-9,-3,-3)]  # O and X_i/3 = (1,1,0),(1,0,1),(0,1,1), minus the centre (3/2,3/2,3/2), times 6
R = [[Fr(2,3),Fr(1,3),Fr(-2,3)],[Fr(-2,3),Fr(2,3),Fr(-1,3)],[Fr(1,3),Fr(2,3),Fr(2,3)]]
rot = lambda v: tuple(int(sum(R[i][j]*v[j] for j in range(3))) for i in range(3))
neg = lambda v: tuple(-x for x in v)
K = {'bH': (OH, SH), 'bHI': ([neg(o) for o in OH], [neg(o) for o in SH]),
     'tH': ([rot(o) for o in OH], [rot(o) for o in SH]), 'tHI': ([rot(neg(o)) for o in OH], [rot(neg(o)) for o in SH])}
B = {'bH': [(-6,-6,6),(-6,6,-6),(6,-6,-6),(6,6,6)], 'bHI': [(-6,-6,-6),(-6,6,6),(6,-6,6),(6,6,-6)],
     'tHI': [(-6,6,6),(-2,-10,2),(-2,2,-10),(10,2,2)], 'tH': [(-10,-2,-2),(2,-2,10),(2,10,-2),(6,-6,-6)]}
# core sets (from Bonds.lean), to find the kind at the other end of each bond
isH = lambda q: all(x % 12 == 9 for x in q) and (sum(q) - 27) % 24 == 0
isHI = lambda q: all(x % 12 == 3 for x in q) and (sum(q) - 45) % 24 == 0
s = lambda q: q[0] - q[1] - q[2]
def tH(e):
    w = [e[0]-9, e[1]-9, e[2]-9]; return (5*w[0]+w[1]+w[2]) % 72 == 0 and (w[0]+5*w[1]-w[2]) % 72 == 0 and (w[0]-w[1]-w[2]) % 24 == 0
def tHI(e):
    w = [e[0]-11, e[1]-7, e[2]-19]; return (5*w[0]+w[1]+w[2]) % 72 == 0 and (w[0]+5*w[1]-w[2]) % 72 == 0 and (w[0]-w[1]-w[2]) % 24 == 0
def kind(e):
    if s(e) < 0: return 'bH' if isH(e) else 'bHI' if isHI(e) else None
    return 'tH' if tH(e) else 'tHI' if tHI(e) else None
dot = lambda a, b: sum(x*y for x, y in zip(a, b))
add = lambda a, b: tuple(x+y for x, y in zip(a, b))
ok = True; trans = {}
cores = [e for e in itertools.product(range(-100, 101), repeat=3) if abs(e[0] - e[1] - e[2]) <= 64 and kind(e)]
for e in cores:
    if abs(s(e)) > 40 or max(abs(x) for x in e) > 70: continue
    A = kind(e)
    for v in B[A]:
        f = add(e, v); Bk = kind(f)
        trans.setdefault((A, v, 's<0' if s(e) < 0 else 's>0', 'f s<0' if s(f) < 0 else 'f s>0'), set()).add(Bk)
        top = max(dot(o, v) for o in K[A][0]); hexA = sorted(o for o in K[A][0] if dot(o, v) == top)
        topB = max(dot(o, neg(v)) for o in K[Bk][0]); hexB = sorted(add(v, o) for o in K[Bk][0] if dot(o, neg(v)) == topB)
        ok &= len(hexA) == 6 and hexA == hexB
print("every bond: the 6 vertices of each core facing it coincide (whole shared hexagon):", ok)
for k, v in sorted(trans.items()): print("   ", k, "->", v)
# corners in pairs
allS = sorted({o for k in K for o in K[k][1]})
okc = True; partners = {}
coreset = set(cores)
for e in cores:
    if max(abs(x) for x in e) > 68 or abs(s(e)) > 64 - 18: continue  # partners lie within 30 in each coordinate and 18 in s
    for q in K[kind(e)][1]:
        p = add(e, q)
        owners = [f for w in allS for f in [tuple(p[k]-w[k] for k in range(3))] if f in coreset and kind(f) and w in K[kind(f)][1]]
        okc &= len(set(owners)) == 2
        partners.setdefault((kind(e), s(e) if abs(s(e)) <= 15 else ('far below' if s(e) < 0 else 'far above'), q), set()).add(tuple(sorted({tuple(f[k]-e[k] for k in range(3)) for f in owners})))
print("every small-tetrahedron corner near the plane is a corner of exactly 2 small tetrahedra:", okc)
for k, v in sorted(partners.items(), key=str): print("   ", k, "partners (offsets of the two owners):", v)
print("all corner offsets (16 or fewer):", len(allS))
print('FINAL ok' if ok and okc else 'FINAL FAIL')
