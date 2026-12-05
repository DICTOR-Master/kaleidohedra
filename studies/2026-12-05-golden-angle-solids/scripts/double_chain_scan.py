# Double chain (DICTO 5 Dec 2026, "2 ok" / "1 ok"): two golden-angle helical strands; can a piece be a heptahedral Scutoid-Frustum
# with BOTH an inner and an outer cap? (In one strand the side faces pair up as +-k, so two caps give an even count: never 7.)
# With Claude (Anthropic). Double precision scan.
# Strand A: p_k = (cos k a, sin k a, k h); strand B: q_k = (cos(k a + d), sin(k a + d), k h + s); a = the golden angle.
# Piece of p_0: Voronoi cell among all p_j, q_j, capped by an inner plane (u.x >= r_in) and an outer plane (u.x <= R), u the radial
# direction of p_0 (both caps are carried by the screw, so all A-pieces are congruent; B-pieces likewise).
# Scutoid test: slices by cylinders of radius rho; the neighbour set met by the slice must change with rho.
# Usage: double_chain_scan.py OUT.json
import sys, json, numpy as np
from scipy.spatial import HalfspaceIntersection
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); M = 25
def piece(h, d, s, rin, R):
    ks = np.arange(-M, M + 1); A = np.c_[np.cos(ks * GA), np.sin(ks * GA), ks * h]; B = np.c_[np.cos(ks * GA + d), np.sin(ks * GA + d), ks * h + s]
    p = np.array([1.0, 0, 0]); hs, lab = [], []
    for k, q in zip(ks, A):
        if k == 0: continue
        hs.append(np.r_[q - p, -(q @ q - p @ p) / 2]); lab.append(f'A{int(k)}')
    for k, q in zip(ks, B):
        hs.append(np.r_[q - p, -(q @ q - p @ p) / 2]); lab.append(f'B{int(k)}')
    u = np.array([1.0, 0, 0]); hs.append(np.r_[u, -R]); lab.append('outer'); hs.append(np.r_[-u, rin]); lab.append('inner')
    hs = np.array(hs); ip = np.array([(rin + min(R, 1.0)) / 2, 0, 0])
    if not (hs[:, :3] @ ip + hs[:, 3] < -1e-9).all(): return None
    try: hi = HalfspaceIntersection(hs, ip)
    except Exception: return None
    V = hi.intersections; F = {}
    for i, eq in enumerate(hs):
        on = np.abs(V @ eq[:3] + eq[3]) < 1e-9 * max(1, np.linalg.norm(eq[:3]))
        if on.sum() >= 3: F[lab[i]] = V[on]
    return F
def span(C):
    c = C.mean(0); S = [C, c[None, :]]
    for i in range(len(C)):
        for j in range(i + 1, len(C)):
            for t in np.linspace(0, 1, 7): S.append(((1 - t) * C[i] + t * C[j])[None, :])
        for t in np.linspace(0.1, 0.9, 5): S.append((t * C[i] + (1 - t) * c)[None, :])
    S = np.vstack(S); r = np.hypot(S[:, 0], S[:, 1]); return r.min(), r.max()
out = []
for h in np.arange(0.3, 1.51, 0.1):
    for d in np.radians(np.arange(30, 181, 15)):
        for s in (0.0, 0.5):
            for rin in (0.3, 0.5):
                for R in (1.3, 1.6):
                    F = piece(h, d, s * h, rin, R)
                    if F is None or 'inner' not in F or 'outer' not in F: continue
                    sides = {k: span(C) for k, C in F.items() if k not in ('inner', 'outer')}
                    lo = min(a for a, _ in sides.values()); hi_ = max(z for _, z in sides.values())
                    sets = {tuple(sorted(k for k, (a, z) in sides.items() if a <= r <= z)) for r in np.linspace(lo + 1e-6, hi_ - 1e-6, 50)}
                    out.append({'rise': round(float(h), 2), 'offset_deg': round(float(np.degrees(d)), 1), 'lift_frac': s, 'r_in': rin, 'R': R,
                                'faces': len(F), 'sides': sorted(sides), 'scutoid': len(sets) > 1})
hits = [o for o in out if o['faces'] == 7 and o['scutoid']]
print('scanned', len(out), '; 7 faces with both caps', sum(o['faces'] == 7 for o in out), '; and scutoid', len(hits))
for o in hits[:12]: print(o)
from collections import Counter
print('face counts:', sorted(Counter(o['faces'] for o in out).items()))
json.dump({'scan': out, 'hits': hits}, open(sys.argv[1], 'w'), indent=0)
print('FINAL ok' if out else 'FINAL FAIL (empty scan)')
