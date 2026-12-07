# Hybrid-Vacuus members along the Bain line (DICTO 7 Dec 2026: "start tabling all potential members for classification"). With Claude
# (Anthropic). Float. Hull: bct cell (truncated octahedron with odd hexagons, 1 <= c/a < sqrt2); only the 8 hexagon faces excavated
# (#123 §3: tip on the face axis at distance t x the face distance; t = 0 tips at the centre, t = 1 flat). Special depth t*: the walls of two
# neighbouring pits across a shared hexagon-hexagon edge are coplanar (the two walls merge into one face; the analogue of t = 1/φ for the
# 12-dented icosahedron, whose walls lie in a core's face planes). Also: all edges equal is impossible (pit edges exceed the hexagon's).
import numpy as np
from scipy.optimize import brentq
exec(open('bain_render.py').read().split('BLUE, SAND, GREY')[0])
def tstar(r):
    F = faces(r); H = [(n, h, f) for n, h, f, body in F if body]
    out = set()
    for i in range(len(H)):
        for j in range(i + 1, len(H)):
            A, B = H[i][2], H[j][2]; sh = [p for p in A if np.min(np.linalg.norm(B - p, axis=1)) < 1e-8]
            if len(sh) != 2: continue
            a, b = sh
            g = lambda t: np.linalg.det(np.array([b - a, t * H[i][1] * H[i][0] - a, t * H[j][1] * H[j][0] - a]))
            ts = np.linspace(0.0, 0.999, 400); v = [g(t) for t in ts]
            for k in range(len(ts) - 1):
                if np.sign(v[k]) != np.sign(v[k + 1]): out.add(round(brentq(g, ts[k], ts[k + 1], xtol=1e-13), 9))
    return sorted(out)
print('c/a    t* (hexagon-hexagon walls coplanar)')
rows = []
for r in (1.0, 1.05, 1.1, 1.2, 1.3, 1.4):
    t = tstar(r); rows.append((r, t)); print(f'{r:.3f}  {t}')
ok = len(rows[0][1]) >= 1
if ok: print('bcc value t* =', rows[0][1][0], '; check 1/3:', abs(rows[0][1][0] - 1 / 3) < 1e-9, '| 1/2:', abs(rows[0][1][0] - .5) < 1e-9)
print('FINAL ok' if ok else 'FINAL: no coplanar depth found at bcc')
