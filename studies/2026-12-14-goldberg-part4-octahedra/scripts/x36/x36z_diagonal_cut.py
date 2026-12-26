# 8-XXXVI, DICTO's reading + his earlier "diagonal cut": Y = 16-I with x >= y (11 faces) cut by the plane a(x - y) + z = 2
# through the drawn line BL-BR (the cap apices (-2,-2,2), (2,2,2)); the kept part holds the whole top hexagon x - y + z = 3
# exactly when a >= 3/4. For a = 3/4 ... 6 in steps of 1/8: code of both parts, volumes, and a congruence test of the two parts
# (sorted squared edge lengths and sorted face sizes equal). Exact Fractions.
from fractions import Fraction as F
exec(open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)), 'x36z_hexagon_top.py')).read().split("hexa = [")[0])
Ypl = [((-1,1,0),0)]
out = []
for k in range(6, 49):
    a = F(k, 8)
    up = clip(S, Ypl + [((-a, a, -1), F(-2))])       # a(x-y) + z >= 2
    lo = clip(S, Ypl + [((a, -a, 1), F(2))])
    if len(up) < 4 or len(lo) < 4: continue
    iu, il = info(up), info(lo); vu, vl = vol(up), vol(lo)
    def sig(V, inf):
        P = planes(V); E = []
        for i in range(len(V)):
            for j in range(i+1, len(V)):
                if sum(1 for n,d in P if dot(n,V[i])==d and dot(n,V[j])==d) >= 2: E.append(dot(sub(V[i],V[j]), sub(V[i],V[j])))
        return sorted(E), sorted(len(f) for f in inf[4])
    cong = sig(up, iu) == sig(lo, il)
    out.append((str(a), iu[3], il[3], str(vu), str(vl), cong))
for o in out: print('a', o[0], ' kept part', o[1], ' other part', o[2], ' volumes', o[3], o[4], ' congruent', o[5])
print('2024-28 in kept parts:', [o[0] for o in out if o[1] == '2024-28'])
print('halves of Y (16, 16):', [o[0] for o in out if o[3] == '16'])
print('FINAL ok' if out else 'FINAL FAIL')
