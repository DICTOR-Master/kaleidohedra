# Golden-angle helix chain: search for a piece that is BOTH a heptahedron and a Scutoid-Frustum (DICTO 5 Dec 2026 "1 ok").
# With Claude (Anthropic). Double precision scan.
# Piece of p_0 = Voronoi cell of the helix points p_k (radius 1, turn = golden angle, rise h) capped by one plane with outward normal
# u = (cos b, 0, sin b) rotated to p_0's radial direction (b = tilt toward the axis direction) at distance R from the axis point.
# Scutoid test (exact in intent, sampled here): slice the piece by cylinders of radius rho around the helix axis; the piece's
# neighbour set N(rho) = the neighbour faces met by that slice. Scutoid iff N(rho) is not constant over the radii the piece spans.
# For each face, the radii it spans are found by sampling the face polygon (corners plus a fine barycentric grid).
# Usage: helix_scutoid_scan.py OUT.json
import sys, json, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); M = 30
def piece(h, R, b):
    ks = np.arange(-M, M + 1); P = np.c_[np.cos(ks * GA), np.sin(ks * GA), ks * h]; p = np.array([1.0, 0, 0])
    hs, lab = [], []
    for k, q in zip(ks, P):
        if k == 0: continue
        hs.append(np.r_[q - p, -(q @ q - p @ p) / 2]); lab.append(int(k))
    u = np.array([np.cos(b), 0, np.sin(b)]); hs.append(np.r_[u, -R]); lab.append('cap')
    hs = np.array(hs)
    try: hi = HalfspaceIntersection(hs, p * 0.999)
    except Exception: return None
    V = hi.intersections; F = {}
    for i, eq in enumerate(hs):
        on = np.abs(V @ eq[:3] + eq[3]) < 1e-9 * max(1, np.linalg.norm(eq[:3]))
        if on.sum() >= 3: F[lab[i]] = V[on]
    return F
def radial_span(C):
    c = C.mean(0); S = [C, c[None, :]]
    n = len(C)
    for i in range(n):
        for j in range(i + 1, n):
            for t in np.linspace(0, 1, 9): S.append(((1 - t) * C[i] + t * C[j])[None, :])
            for s in np.linspace(0.1, 0.9, 5): S.append((s * C[i] + (1 - s) * c)[None, :])
    S = np.vstack(S); r = np.hypot(S[:, 0], S[:, 1]); return r.min(), r.max()
out = []
for h in np.arange(0.30, 1.61, 0.05):
    for R in np.arange(1.15, 3.01, 0.15):
        for b in np.radians([0, 10, 20, 30, 40, 50]):
            F = piece(h, R, b)
            if F is None: continue
            nf = len(F)
            spans = {k: radial_span(C) for k, C in F.items() if k != 'cap'}
            lo = min(s[0] for s in spans.values()); hi_ = max(s[1] for s in spans.values())
            rhos = np.linspace(lo + 1e-6, hi_ - 1e-6, 60)
            sets = {tuple(sorted(k for k, (a, z) in spans.items() if a <= r <= z)) for r in rhos}
            scut = len(sets) > 1
            out.append({'rise': round(float(h), 3), 'cap_R': round(float(R), 3), 'tilt_deg': round(float(np.degrees(b)), 1), 'faces': nf,
                        'neighbours': sorted(k for k in F if k != 'cap'), 'scutoid': scut, 'neighbour_sets_by_radius': [list(s) for s in sorted(sets)]})
hits = [o for o in out if o['faces'] == 7 and o['scutoid']]
print('scanned', len(out), '; heptahedral', sum(o['faces'] == 7 for o in out), '; heptahedral AND scutoid', len(hits))
for o in hits[:15]: print(o)
json.dump({'scan': out, 'hits': hits}, open(sys.argv[1], 'w'), indent=0)
print('FINAL ok' if out else 'FINAL FAIL (empty scan)')
