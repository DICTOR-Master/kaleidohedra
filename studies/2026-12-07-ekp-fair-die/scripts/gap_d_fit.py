# Can either EKP fair die fill gap (d) of the stellation cycle (#42; studies/2026-11-25-stellation-cycle): a solid between D0 and the
# Sunstar's hull touching both, ideally at a phi-step? (DICTO 7 Dec 2026.) With Claude (Anthropic). Double precision scan.
# D0 and the Sunstar exactly as in that study's scripts/gaps.py. Each die keeps its fair shape (catalogue ratio) and is scaled by lam
# about the centre; D0's face planes give the dodecahedron directions. Reports the lam range with D0 ⊂ die ⊂ hull(Sunstar), contacts.
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
phi = (1 + 5 ** .5) / 2
D0 = np.array([s for s in itertools.product((1, -1), repeat=3)] + [np.roll((0, a / phi, b * phi), k) for a in (1, -1) for b in (1, -1) for k in range(3)], float)
Is = np.array([np.roll((0, a * phi, b), k) for a in (1, -1) for b in (1, -1) for k in range(3)], float)
sun = [D0]
for i in range(3):
    for sg in (1, -1):
        c = np.zeros(3); c[i] = 2 * sg; sun += [c + Is / phi ** 2, c + np.array(list(itertools.product((1, -1), repeat=3)), float)]
H = ConvexHull(np.vstack(sun)); Hn, Hh = H.equations[:, :3], -H.equations[:, 3]
hD = ConvexHull(D0); Dn = np.unique(np.round(hD.equations[:, :3], 9), axis=0); rD = -hD.equations[0, 3]
C = np.vstack([np.eye(3), -np.eye(3)]); O = np.array(list(itertools.product((1, -1), repeat=3))) / 3 ** .5
DICE = {'d18 dodecahedron+cube': (C, 1 / 1.0384442830087246), 'd20 dodecahedron+octahedron': (O, 1 / 1.0265315223283562)}
ok = True
for name, (B, ratio) in DICE.items():
    N = np.vstack([Dn, B]); d = np.r_[np.ones(len(Dn)), ratio * np.ones(len(B))]      # shape: dodecahedron planes at 1, B at ratio
    lam_in = max((N @ v / d).max() for v in D0)                                         # smallest lam with D0 inside the die
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    lam_out = min(Hh[j] / (Hn[j] @ v) for v in V for j in range(len(Hn)) if Hn[j] @ v > 1e-12)   # largest lam with die inside hull
    print(f'{name}: D0 inside for lam >= {lam_in:.9f}; inside the Sunstar hull for lam <= {lam_out:.9f}; '
          + ('FITS, touching both only at lam_in = lam_out' if abs(lam_in - lam_out) < 1e-9 else ('fits for a range' if lam_in < lam_out else 'does NOT fit')))
    for lam in (lam_in, lam_out):
        k = np.log(lam * rD) / np.log(phi) if lam > 0 else float('nan')
        print(f'   lam {lam:.9f}: dodecahedron planes at {lam:.9f} = {lam / rD:.9f} x D0 inradius (log_phi {np.log(lam / rD) / np.log(phi):.6f})')
    # contacts at lam_in with D0 and at lam_out with the hull
    cin = [v for v in D0 if abs((N @ v / d).max() - lam_in) < 1e-9]
    cout = [v * lam_out for v in V if (Hn @ (v * lam_out) - Hh).max() > -1e-9]
    print(f'   D0 contacts at lam_in: {len(cin)} corners (cube corners: {sum(1 for v in cin if np.allclose(abs(v), 1))}); die corners on the hull at lam_out: {len(cout)}')
print('FINAL ok' if ok else 'FINAL FAIL')
