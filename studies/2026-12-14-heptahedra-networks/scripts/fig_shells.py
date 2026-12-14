"""Figure: the shell surfaces of the icosahedral network. The plane u+v+w = s + 3/2 in every cone's frame (the icosahedron scaled
1 + 2s/3) meets the network in hexagons (real faces: heptahedron against window, cubes of corner sum s) and triangles (sections
through pieces, cubes of sum s - 1 and s + 1); as shell_surfaces_exact.py (whose counts are exact; this script only draws). Shells s = 0, 1, 2; s = 0 is twenty hexagons with the twelve
pentagons each split into five triangles (the truncated icosahedron's pattern). Checks: hexagons per shell
20 T(s+1) with T(m) = m(m+1)/2 (README), Euler characteristic 2. Writes FIG-net-shells.png; FINAL ok only if all checks pass."""
import sys; OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from netfig_common import *
def section(n, t):
    pts = []
    for e in itertools.product((0, 1), repeat=3):
        for k in range(3):
            if e[k] == 0:
                a = np.array(n, float) + e; b = a.copy(); b[k] += 1
                sa, sb = a.sum() - t, b.sum() - t
                if sa * sb < 0: pts.append(a + (b - a) * sa / (sa - sb))
    P = np.array(pts); c = P.mean(0); nrm = np.ones(3) / 3 ** .5; x = P[0] - c; y = np.cross(nrm, x)
    return P[np.argsort(np.arctan2((P - c) @ y, (P - c) @ x))]
V = jitter(PHI); F = ico_faces(); ok = True; cells = []
R = view((0.62, 0.38, 0.69))
for s in range(3):
    t = s + 1.5; items = []; key = lambda p: tuple(np.round(p, 7)); VS = set(); ES = set(); nf = 0; nh = 0
    for f in F:
        M = (2 / 3) * np.array([V[i] for i in f]).T
        for n in itertools.product(range(s + 2), repeat=3):
            if sum(n) not in (s - 1, s, s + 1): continue
            P = section(n, t) @ M.T; hexa = sum(n) == s; nh += hexa; nf += 1
            ks = [key(p) for p in P]; VS.update(ks); ES.update(tuple(sorted(e)) for e in zip(ks, ks[1:] + ks[:1]))
            nrm = P.mean(0) / np.linalg.norm(P.mean(0))                            # thin plate just under the surface
            items.append((np.vstack([P - 0.012 * nrm, P]), TAN if hexa else SLATE))
    euler = len(VS) - len(ES) + nf; good = euler == 2 and nh == 20 * (s + 1) * (s + 2) // 2; ok &= good
    print('s =', s, 'hexagons', nh, 'triangles', nf - nh, 'Euler', euler, 'ok' if good else 'FAIL')
    allv = np.vstack([P for P, _ in items]); lim = 1.06 * np.abs((allv @ R.T)[:, :2]).max()
    im = render(items, R, lim, np.zeros(3), size=900)
    cells.append((im, 'shell s = %d' % s, '%d hexagons, %d triangles' % (nh, nf - nh)))
sheet(cells, 3, 'Shells of the icosahedral network: hexagons are faces, triangles are sections', out=OUT, cell=420,
      note='hexagons tan (heptahedron against window), triangles slate; s = 0: twenty hexagons, twelve pentagons each split in five')
print('FINAL ok' if ok else 'FAIL')
