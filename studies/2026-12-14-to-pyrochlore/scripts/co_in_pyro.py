# Where do the cells sit relative to each pyrochlore of the truncated octet? exact (with Claude (Anthropic))
import itertools, sys
from fractions import Fraction as Fr
from collections import Counter
sys.argv = ['x', '/dev/null']; src = open('fig_octet_scenes.py').read(); exec(src[:src.index("cam = (26")])
ALL[:] = [c for c in cells(4)]
def pyro(kind, gon):
    pts = set()
    for a in ALL:
        if a[0] != kind or max(map(abs, a[1])) > 18: continue
        for b in ALL:
            if b[0] != 'TTu' or sum((a[1][i]-b[1][i])**2 for i in range(3)) > 200: continue
            sh = set(a[2]) & set(b[2])
            if len(sh) == gon: pts.add(tuple(Fr(sum(p[i] for p in sh), gon) for i in range(3)))
    return pts
for name, kind, gon in (('hexagon pyrochlore (TO-TTup)', 'TO', 6), ('triangle pyrochlore (CO-TTup)', 'CO', 3)):
    P = pyro(kind, gon)
    print(name, len(P), 'points')
    for c in ALL:
        if c[1] not in ((0, 0, 0), (6, 0, 0), (3, 3, 3), (-3, -3, -3)): continue
        d = sorted(sum((p[i]-c[1][i])**2 for i in range(3)) for p in P)
        sh = [x for x in d if x == d[0]]; nxt = next(x for x in d if x > d[0])
        nearest = [p for p in P if sum((p[i]-c[1][i])**2 for i in range(3)) == d[0]]
        e = Counter(sum((p[i]-q[i])**2 for i in range(3)) for p, q in itertools.combinations(nearest, 2))
        inside = 'ON a point' if d[0] == 0 else f'nearest {len(sh)} points at dist^2 {d[0]}, next {nxt}; pair dist^2 among them {dict(sorted(e.items())[:3])}'
        print(f'  {c[0]:3s} at {c[1]}: {inside}')
