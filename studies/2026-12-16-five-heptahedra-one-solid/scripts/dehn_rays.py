"""DICTO 16 Dec 2026: "compute the Dehn rays of AXE CLEO FUJI". Dehn invariant of each piece (and J11, the dodecahedron, the five
solids as controls) in the basis a = arctan(1/sqrt2), b = arctan 2, c = arcsin(2/3) (mod pi): sum over edges of length x (coefficient
of the dihedral angle). Angles classified by common_search.classify (r pi/120 + (i a + j b + k c)/2); an angle outside that span is
reported with PSLQ against pi, a, b, c, arctan(sqrt(1/5))... and listed as 'other'. Lengths in the units of nets/pieces.json
(icosahedron edge 1). With Claude (Anthropic)."""
import json, sys, itertools, numpy as np, mpmath as mp
import common_search as CS
P = json.load(open(sys.argv[1]))
import sympy as sp
def snap(x):   # coordinates are printed to 9 decimals: restore exact values in Q(sqrt5), checked to 2e-9
    e = sp.nsimplify(x, [sp.sqrt(5)], tolerance=2e-9, rational=False); assert abs(float(e) - x) < 2e-9, x; return float(e)
for d in P.values(): d['vertices'] = [[snap(x) for x in v] for v in d['vertices']]
def dehn(V, F):
    V = np.array(V, float); acc = np.zeros(3); other = []
    nrm = []
    for f in F:
        n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]); n /= np.linalg.norm(n)
        if n @ (V[f].mean(0) - V.mean(0)) < 0: n = -n
        nrm.append(n)
    E = {}
    for k, f in enumerate(F):
        for i in range(len(f)):
            e = tuple(sorted((f[i], f[(i + 1) % len(f)]))); E.setdefault(e, []).append(k)
    for e, fs in E.items():
        assert len(fs) == 2, (e, fs)
        th = np.pi - np.arccos(np.clip(nrm[fs[0]] @ nrm[fs[1]], -1, 1)); L = np.linalg.norm(V[e[0]] - V[e[1]])
        c = CS.classify(th)
        if c is None: other.append((round(np.degrees(th), 6), round(L, 6)))
        else: acc += L * np.array(c[1:]) / 2
    return acc, other, len(E)
ok = True
for name, d in P.items():
    acc, other, ne = dehn(d['vertices'], d['faces'])
    if name == 'dodecahedron': ok &= abs(acc[1] + 30) < 1e-9 and abs(acc[0]) + abs(acc[2]) < 1e-9   # control: 30 edges of length 1 at pi - b
    print(f'{name:13s} edges {ne:3d}  Dehn (a, b, c) = ({acc[0]:+.6f}, {acc[1]:+.6f}, {acc[2]:+.6f})  other-class edges: {len(other)} {sorted(set(x for x, _ in other))[:6]}', flush=True)
print('FINAL ok' if ok else 'FINAL FAIL (dodecahedron control)')
