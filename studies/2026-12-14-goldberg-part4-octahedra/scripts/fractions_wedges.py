"""Part IV step 1, wedge cuts (16 Dec 2026): Goldberg's 'planes through the axis making dihedral angles of 120 degrees' (his Section 5
wording for 16-I) are half-planes. Cut a parent into k congruent wedges about an axis through its own points (k half-planes at 360/k
degrees, start angle from the parent's own points), optionally halved by the central plane perpendicular to the axis (n = k or 2k).
Target here: 8-XXXI (161-28, 1/6 of the truncated octahedron), missing from the full-plane search. Float; exact rebuild follows.
With Claude (Anthropic)."""
import itertools, numpy as np
exec(open('fractions_search2.py').read().split('JOBS = ')[0])
def wedge_regions(C, ax, t0, k, half):
    H0 = ConvexHull(C).equations
    e1 = np.cross(ax, [1, 0, 0] if abs(ax[0]) < .9 else [0, 1, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
    out = []
    for j in range(k):
        a, b = t0 + j * 2 * np.pi / k, t0 + (j + 1) * 2 * np.pi / k
        na = -np.sin(a) * e1 + np.cos(a) * e2          # inside: angle > a  ->  na . x >= 0
        nb = np.sin(b) * e1 - np.cos(b) * e2           # inside: angle < b
        for s in ((1, -1) if half else (None,)):
            cuts = [(1, na), (1, nb)] + ([(s, ax)] if s else [])
            R = region(H0, cuts)
            if R is not None: out.append(R)
    return out
JOBS = [('TO', 6, ['161-28'], '8-XXXI'), ('TO', 6, ['1214-28', '440-(12)', '341-1(10)'], 'controls 8-XVIII, 8-XIX, 8-XXVII'),
        ('RD', 4, ['143-36'], 'control 8-XIII')]
for name, n, want, sym in JOBS:
    C = cell(name); P = points(C); A = unit_dirs(P); found = {}
    for ax in A:
        e1 = np.cross(ax, [1, 0, 0] if abs(ax[0]) < .9 else [0, 1, 0]); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
        ts = sorted({round(float(np.arctan2(p @ e2, p @ e1)), 9) for p in P if np.linalg.norm(p - (p @ ax) * ax) > 1e-7})
        for k, half in ((n, False), (n // 2, True)):
            if k < 2: continue
            for t0 in ts:
                regs = wedge_regions(C, ax, t0, k, half)
                if len(regs) != n: continue
                S = [sig(R) for R in regs]
                if len(set(S)) != 1: continue
                found.setdefault(S[0][0], (S[0][1], S[0][2], np.round(ax, 3).tolist(), k, half, round(np.degrees(t0), 2)))
    print(f'{sym}: {name}/{n}: rows found {[w for w in want if w in found]}, missing {[w for w in want if w not in found]}; dissections: '
          + '; '.join(f'{s} F{v[0]} E{v[1]} axis {v[2]} wedges {v[3]} halved {v[4]} start {v[5]}' for s, v in found.items()), flush=True)
