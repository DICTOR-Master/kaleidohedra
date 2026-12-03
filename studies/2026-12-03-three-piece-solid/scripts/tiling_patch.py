# A patch of the verified tiling (data/pilot_three_6.json) for drawing: every copy (two orientations + lattice translates)
# whose centroid lies within a radius of the origin, with its 11 faces as ordered corner lists; edge-1 units, centred.
import sys, json, itertools, numpy as np
sys.path.insert(0, sys.path[0]); import kinds3
r = json.load(open(sys.argv[1])); E, T = kinds3.geom.kind_data('THREE')
B = np.array([[int(E[i, c, 0]) for c in range(3)] for i in range(3)]); L = np.array(r['lattice']) @ B
base = [np.array(T[p['template']]) @ B + np.array([int(round(x)) for x in p['apex_xyz']]) for p in r['tiling']]
def faces(V):
    out = []
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = np.cross(V[b] - V[a], V[c] - V[a])
        if not n.any(): continue
        s = (V - V[a]) @ n
        if (s <= 0).all() or (s >= 0).all():
            on = tuple(sorted(np.where(s == 0)[0]))
            if on in [f[0] for f in out]: continue
            out.append((on, n))
    res = []
    for on, n in out:
        Q = V[list(on)].astype(float); m = Q.mean(0); a = Q[0] - m; b = np.cross(n, a)
        res.append([int(on[i]) for i in np.argsort([np.arctan2((q - m) @ b, (q - m) @ a) for q in Q])])
    return res
F = [faces(V) for V in base]; assert all(len(f) == 11 for f in F)
cen0 = (base[0].mean(0) + base[1].mean(0)) / 2; unit = 18 * 2 ** 0.5
R = float(sys.argv[3]) * unit
copies = []
for k in itertools.product(range(-4, 5), repeat=3):
    t = np.array(k) @ L
    for o in range(2):
        V = base[o] + t; c = V.mean(0) - cen0
        if np.linalg.norm(c) <= R: copies.append(dict(o=o, d=float(np.linalg.norm(c) / unit), v=((V - cen0) / unit).round(6).tolist()))
copies.sort(key=lambda c: c['d'])
json.dump(dict(faces=F, copies=copies), open(sys.argv[2], 'w'))
print(len(copies), 'copies within', sys.argv[3], '; orientations', sum(c['o'] == 0 for c in copies), sum(c['o'] == 1 for c in copies))
