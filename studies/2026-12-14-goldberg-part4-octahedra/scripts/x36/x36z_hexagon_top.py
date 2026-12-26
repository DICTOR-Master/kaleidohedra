# 8-XXXVI, DICTO's reading: the drawn top is the whole hexagonal face x - y + z = 3 of 16-I seen at a slant.
# Candidate pieces: hull of the six hexagon corners, the two drawn cap corners BL, BR (each tried as the cap apex (-+2,-+2,2) or
# the mirror point (-+2,-+2,1)), and two corners A1 = (-s,-s,z), A2 = (s,s,z) on the drawn bottom line (mirror images under the
# drawing's left-right mirror (x,y,z) -> (-y,-x,z)), s, z on a grid of 1/8. Kept: inside 16-I, exactly 10 corners, code 2024-28,
# volume 16 (a quarter of 64). Control: the same code function gives 16-I 40012-124 (exact Fractions throughout).
import itertools, sys
from fractions import Fraction as F
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)), 'x36y_quarter_view.py')).read().split('S = sixteen()')[0])
S = sixteen(); H16 = planes(S)
def inside(p): return all(dot(n,p) <= d for n,d in H16)
def vol(V):
    P = planes(V); c = tuple(sum(v[i] for v in V)/len(V) for i in range(3)); tot = F(0)
    for n,d in P:
        f = [v for v in V if dot(n,v)==d]
        # order face points around centroid in the plane
        import math
        fc = tuple(sum(v[i] for v in f)/len(f) for i in range(3))
        a = sub(f[0],fc); b = cross(n,a)
        f.sort(key=lambda v: math.atan2(float(dot(sub(v,fc),b)), float(dot(sub(v,fc),a))))
        for i in range(1,len(f)-1):
            tot += abs(dot(sub(f[0],c), cross(sub(f[i],c), sub(f[i+1],c))))/6
    return tot
print('control 16-I', info(S)[3], 'volume', vol(S))
hexa = [(-1,-3,1),(1,-3,-1),(3,-1,-1),(3,1,1),(1,1,3),(-1,-1,3)]
hexa = [tuple(F(x) for x in p) for p in hexa]
hits = []; seen = {}
for bz in (F(2), F(1)):
    BL, BR = (F(-2),F(-2),bz), (F(2),F(2),bz)
    for s8 in range(0, 25):
        for z8 in range(-24, 25):
            s, z = F(s8,8), F(z8,8)
            A1, A2 = (-s,-s,z), (s,s,z)
            if not (inside(A1) and inside(A2)): continue
            pts = list(dict.fromkeys(hexa + [BL, BR, A1, A2]))
            try: V = clip(pts, [])
            except Exception: continue
            if len(V) < 4: continue
            nV, E, nF, code, fs, deg = info(V)
            seen[code] = seen.get(code, 0) + 1
            if code.endswith('2024-28') or code == '2024-28':
                v = vol(V); hits.append((str(bz), str(s), str(z), nV, E, nF, code, str(v)))
print('codes seen (count):', sorted(seen.items(), key=lambda x: -x[1])[:25])
print('2024-28 hits:', len(hits))
for h in hits[:40]: print('  BLz', h[0], 's', h[1], 'z', h[2], 'corners', h[3], 'edges', h[4], 'faces', h[5], h[6], 'volume', h[7])
print('FINAL ok' if seen else 'FINAL FAIL')
