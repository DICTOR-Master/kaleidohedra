# Where is the volume lost? Per frame interval: lofted straws (all faces, two frames) vs the exact volume growth of the solid.
# (30 Nov 2026; with Claude (Anthropic))
import os, numpy as np
os.environ['GRIDN'] = '61'
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hs_page_data.py')).read()
g = {'__file__': os.path.abspath('hs_page_data.py'), '__name__': 'hs'}
exec(compile(src[:src.index('F = [solid(l) for l in grid]')], 'hs', 'exec'), g)
F = [g['solid'](l) for l in g['grid']]; loft = g['loft']; NF = g['NF']; grid = g['grid']
vf = lambda P, Fs: sum(np.dot(P[f[0]], np.cross(P[f[t]], P[f[t + 1]])) for f in Fs for t in range(1, len(f) - 1)) / 6
worst = []
for i in range(len(F) - 1):
    pair = F[i:i + 2]; lv = 0; per = []
    for k in range(NF):
        V, T = loft(pair, k, 0.0); v = np.einsum('ij,ij->i', V[T[:, 0]], np.cross(V[T[:, 1]], V[T[:, 2]])).sum() / 6; lv += v; per.append(v)
    dv = vf(F[i + 1][0], F[i + 1][1]) - vf(F[i][0], F[i][1])
    worst.append((lv - dv, i, grid[i], grid[i + 1], dv, int(np.argmin(per)), min(per)))
worst.sort()
tot = sum(w[0] for w in worst)
print(f"total loss over all intervals {tot:.6f}")
for w in worst[:6]: print(f"interval {w[2]:.4f}-{w[3]:.4f}: lofted - exact = {w[0]:+.6f} (exact growth {w[4]:.6f}); smallest straw piece face {w[5]} = {w[6]:+.6f}")
print("FINAL ok" if worst else "FINAL FAIL")
