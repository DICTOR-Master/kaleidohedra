"""Part VII (28 Dec): which Fig. 6-8 models have a centre of symmetry? For those, the view from below = the view from above turned
a half turn, which the fitters already try, so first- vs third-angle cannot change their fits. Test: corners reflected through the
centroid of the corners give the same corner set (tol 1e-6). Control: a cube (centred) passes; a tetrahedron fails."""
import sys, numpy as np
sys.argv = [sys.argv[0], 'p6-06.png' if len(sys.argv) < 2 else sys.argv[1], 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
def central(V):
    V = np.asarray(V, float); c = V.mean(0); W = 2 * c - V
    return all(np.min(np.linalg.norm(V - w, axis=1)) < 1e-6 for w in W)
cube = np.array([[x, y, z] for x in (0, 1) for y in (0, 1) for z in (0, 1)], float); tet = np.array([[1,1,1],[1,-1,-1],[-1,1,-1],[-1,-1,1]], float)
ctl = central(cube) and not central(tet); print('control cube yes, tetrahedron no:', ctl)
for name, (mk, ps, pb) in MODELS.items():
    out = []
    for p in ps:
        try: out.append(central(mk(tuple(p))))
        except Exception as e: out.append(f'err {e}')
    print(f'{name}: centrally symmetric at starts {ps}: {out}', flush=True)
print('FINAL ok' if ctl else 'FINAL FAIL')
