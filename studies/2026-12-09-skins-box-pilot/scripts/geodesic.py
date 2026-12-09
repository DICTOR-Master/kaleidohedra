# DICTO · dictospheres.com — comparison row: a round geodesic vessel of radius 2 m (class-I geodesic icosahedron of frequency f,
# Buckminster Fuller's geodesic subdivision; geodesic() of study 2026-12-09-heptahedral-sphere, unchanged). Which f gives struts
# nearest 0.31 m, and how many distinct strut lengths it needs. Coordinates in mpmath at 50 digits; two lengths count as one when they
# agree to 1e-30 (the lengths are algebraic; this is a numerical count, labelled so). With Claude (Anthropic).
import os, sys, json
import mpmath as mp
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-09-heptahedral-sphere', 'scripts'))
from common import geodesic, d2
mp.mp.dps = 50
RAD = mp.mpf(2); A = mp.mpf('0.31')
out = {}
for f in range(6, 13):
    P, T, _, R = geodesic(f); s = RAD / R
    E = {tuple(sorted((t[i], t[(i + 1) % 3]))) for t in T for i in range(3)}
    L = sorted(mp.sqrt(d2(P[a], P[b])) * s for a, b in E)
    dist = []
    for x in L:
        if not dist or x - dist[-1] > mp.mpf('1e-30'): dist.append(x)
    mean = sum(L) / len(L)
    nb = {}
    for x, y in E: nb.setdefault(x, []).append(y); nb.setdefault(y, []).append(x)
    hubs = set()                                    # hub kinds: multiset of pairwise angles between the strut directions at a node
    for x, ys in nb.items():
        U = []
        for y in ys:
            w = [P[y][i] - P[x][i] for i in range(3)]; nn = mp.sqrt(sum(t * t for t in w)); U.append([t / nn for t in w])
        ang = sorted(mp.nstr(mp.acos(sum(U[i][k] * U[j][k] for k in range(3))), 25) for i in range(len(U)) for j in range(i + 1, len(U)))
        hubs.add((len(ys), tuple(ang)))
    out[f] = {'nodes': len(P), 'struts': len(E), 'panels': len(T), 'min': float(L[0]), 'max': float(L[-1]), 'mean': float(mean),
              'distinct_lengths': len(dist), 'hub_angle_sets': len(hubs)}
    print(f, out[f], flush=True)
best = min(out, key=lambda f: abs(out[f]['mean'] - 0.31))
print('frequency with mean strut nearest 0.31 m:', best, out[best])
# controls: Euler counts V - E + F = 2 and V = 10 f^2 + 2 (positive); frequency 1 has exactly one length (positive);
# a perturbed count (frequency 2 must have more than one length) (negative)
P1, T1, _, _ = geodesic(1); E1 = {tuple(sorted((t[i], t[(i + 1) % 3]))) for t in T1 for i in range(3)}
l1 = {mp.nstr(mp.sqrt(d2(P1[a], P1[b])), 30) for a, b in E1}
P2, T2, _, _ = geodesic(2); E2 = {tuple(sorted((t[i], t[(i + 1) % 3]))) for t in T2 for i in range(3)}
l2 = {mp.nstr(mp.sqrt(d2(P2[a], P2[b])), 30) for a, b in E2}
ok = all(v['nodes'] - v['struts'] + v['panels'] == 2 and v['nodes'] == 10 * f * f + 2 for f, v in out.items()) and len(l1) == 1 and len(l2) > 1
json.dump({'by_f': out, 'best': best}, open(os.path.join(HERE, '..', 'logs', 'geodesic.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
