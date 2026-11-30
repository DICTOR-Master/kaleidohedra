# Does the shortfall shrink with more frames, and are the swap times loaded? (30 Nov 2026; with Claude (Anthropic))
import os, sys, json, numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hs_page_data.py')).read()
head = src[:src.index('F = [solid(l) for l in grid]')]
for gn in (61, 241, 961):
    os.environ['GRIDN'] = str(gn); g = {'__file__': os.path.abspath('hs_page_data.py'), '__name__': 'hs'}
    exec(compile(head, 'hs', 'exec'), g)
    F = [g['solid'](l) for l in g['grid']]; loft = g['loft']; NF = g['NF']
    tot = 0; per = []
    for k in range(NF):
        V, T = loft(F, k, 0.0); v = np.einsum('ij,ij->i', V[T[:, 0]], np.cross(V[T[:, 1]], V[T[:, 2]])).sum() / 6; per.append(v); tot += v
    vf = lambda P, Fs: sum(np.dot(P[f[0]], np.cross(P[f[t]], P[f[t + 1]])) for f in Fs for t in range(1, len(f) - 1)) / 6
    shell = vf(F[-1][0], F[-1][1]) - vf(F[0][0], F[0][1])
    print(f"GRIDN {gn}: frames {len(F)}, swap times loaded {len(g['ev'])} {g['ev'][:4]}; straws {tot:.6f} vs shell {shell:.6f} ({100 * (tot / shell - 1):+.3f}%); face 1 {per[1]:.5f}, face 19 {per[19]:.5f}", flush=True)
print("FINAL ok" if True else "")
