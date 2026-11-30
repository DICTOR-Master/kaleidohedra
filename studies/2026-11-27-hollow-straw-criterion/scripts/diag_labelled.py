# Decisive test (30 Nov 2026; with Claude (Anthropic)): per frame interval, straw piece = convex hull of the face at the two times
# (no vertex matching). If the hulls sum to the exact growth while the lofts fall short, the loft stitching is the root cause.
import os, numpy as np
from scipy.spatial import ConvexHull
import importlib.util, sys
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-24-aequi-vacuus-scutoids/scripts'))
from straw_loft import loft_labelled as LL
for gn in ('61', '241'):
    os.environ['GRIDN'] = gn
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hs_page_data.py')).read()
    g = {'__file__': os.path.abspath('hs_page_data.py'), '__name__': 'hs'}
    exec(compile(src[:src.index('F = [solid(l) for l in grid]')], 'hs', 'exec'), g)
    F = [g['solid'](l) for l in g['grid']]; loft = g['loft']; NF = g['NF']
    vf = lambda P, Fs: sum(np.dot(P[f[0]], np.cross(P[f[t]], P[f[t + 1]])) for f in Fs for t in range(1, len(f) - 1)) / 6
    hv = lv = 0.0; per_hull = np.zeros(NF)
    for i in range(len(F) - 1):
        for k in range(NF):
            A = F[i][0][F[i][1][k]]; B = F[i + 1][0][F[i + 1][1][k]]
            try: v = ConvexHull(np.vstack([A, B])).volume
            except Exception: v = 0.0
            hv += v; per_hull[k] += v
            V, T = LL(F[i:i + 2], k, 0.0); lv += np.einsum('ij,ij->i', V[T[:, 0]], np.cross(V[T[:, 1]], V[T[:, 2]])).sum() / 6
    shell = vf(F[-1][0], F[-1][1]) - vf(F[0][0], F[0][1])
    print(f"GRIDN {gn}: shell {shell:.6f}; convex-hull straws {hv:.6f} ({100 * (hv / shell - 1):+.3f}%); LABELLED straws {lv:.6f} ({100 * (lv / shell - 1):+.3f}%); hull straw face 1 {per_hull[1]:.5f}, face 19 {per_hull[19]:.5f}", flush=True)
print("FINAL ok" if hv > 0 else "FINAL FAIL")
