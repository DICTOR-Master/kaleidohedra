# Preparation for the Lean local checks, step 1 (bonds at one c plane and one h plane); with Claude (Anthropic), 2 Dec 2026.
# Coordinates scaled by 6: every core of the regular tiling and of the tiling turned at the plane s = 0 is an integer point.
# Regular cores: H cores (9,9,9) + 6l and HI cores (15,15,15) + 6l, l in L (even, sum = 0 mod 4), i.e.
#   isH(q):  q_i = 9 mod 12 and q1 + q2 + q3 - 27 = 0 mod 24;   isHI(q): q_i = 3 mod 12 and q1 + q2 + q3 - 45 = 0 mod 24.
# s(q) = q1 - q2 - q3 (scaled). The h tiling T_h: cores with s < 0 as regular; cores with s > 0 turned by 60 degrees about the line
# through M = (12, 6, 6) along N = (1,-1,-1) (the bond from (9,9,9) to (15,3,3)): e is a turned core iff d = M + R^T (e - M) is a
# regular core with s > 0, where 3R^T = [[2,-2,1],[1,2,2],[-2,-1,2]] (the division by 3 must be exact).
# Bond vectors: integer v with |v|^2 = 108 (bond length sqrt 3, scaled by 6). Prints: the 32 candidate vectors; for each core of
# both tilings in a box, its bond vectors; the classes (residue of the core mod 72 per coordinate, and its s) with their bond sets;
# and the letter of every bond across s = 0 (staggered: the other bonds at the two ends are opposite; eclipsed: mirror images in the
# plane through the bond's middle perpendicular to it).
import itertools
from collections import defaultdict
isH = lambda q: all(x % 12 == 9 for x in q) and (sum(q) - 27) % 24 == 0
isHI = lambda q: all(x % 12 == 3 for x in q) and (sum(q) - 45) % 24 == 0
reg = lambda q: isH(q) or isHI(q)
s = lambda q: q[0] - q[1] - q[2]
M = (12, 6, 6); RT3 = [[2, -2, 1], [1, 2, 2], [-2, -1, 2]]; R3 = [[2, 1, -2], [-2, 2, -1], [1, 2, 2]]
def unturn(e):
    w = [e[k] - M[k] for k in range(3)]; t = [sum(RT3[i][j] * w[j] for j in range(3)) for i in range(3)]
    if any(x % 3 for x in t): return None
    return tuple(M[i] + t[i] // 3 for i in range(3))
def inT(e, kind):
    if kind == 'c' or s(e) < 0: return reg(e)
    d = unturn(e); return d is not None and reg(d) and s(d) > 0
V = [v for v in itertools.product(range(-10, 11), repeat=3) if sum(x * x for x in v) == 108]
print(f"integer vectors of squared length 108: {len(V)}")
ok = True
for kind in ('c', 'h'):
    cores = [e for e in itertools.product(range(-80, 81), repeat=3) if inT(e, kind) and abs(s(e)) <= 40]
    bad = [e for e in cores if sum(inT(tuple(e[k] + v[k] for k in range(3)), kind) for v in V) != 4]
    ok &= not bad
    across = defaultdict(int)
    for e in cores:
        if s(e) < 0:
            for v in V:
                f = tuple(e[k] + v[k] for k in range(3))
                if s(f) > 0 and inT(f, kind):
                    A = [v2 for v2 in V if v2 != v and inT(tuple(e[k] + v2[k] for k in range(3)), kind)]
                    B = [v2 for v2 in V if v2 != tuple(-x for x in v) and inT(tuple(f[k] + v2[k] for k in range(3)), kind)]
                    stag = sorted(B) == sorted(tuple(-x for x in a) for a in A)
                    # mirror in the plane perpendicular to v: a - 2 (a.v)/(v.v) v
                    mir = sorted(B) == sorted(tuple(a[k] - 2 * sum(a[j] * v[j] for j in range(3)) * v[k] // 108 for k in range(3)) for a in A)
                    across[('staggered' if stag else '') + ('eclipsed' if mir else '') + f' along {v}'] += 1
    print(f"{kind} plane: cores with |s| <= 40 in the box: {len(cores)}; every one has exactly 4 bond vectors: {not bad}; bonds across s = 0: {dict(across)}")
    # classes near the plane: (q mod 72, s) -> bond vectors
    cls = defaultdict(set)
    for e in cores:
        if abs(s(e)) <= 18:
            vs = tuple(sorted(v for v in V if inT(tuple(e[k] + v[k] for k in range(3)), kind)))
            cls[s(e)].add(vs)
    for sv in sorted(cls): print(f"   s = {sv}: bond-vector sets {sorted(cls[sv])}")
print('FINAL ok' if ok else 'FINAL FAIL')
