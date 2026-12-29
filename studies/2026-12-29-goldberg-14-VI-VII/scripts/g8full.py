"""Full-plan overlay at the exact member (fit_exact.json): the six upper cells (red) and the visible edges of the layers below
(blue, z-buffer, classes 1, 3 at zeta = -1 and 0, 2 at zeta = -2), for checking Goldberg's hatched regions by eye. With Claude (Anthropic)."""
import sys, json
sys.path.insert(0, '.')
from g8fit import *
from g8plan import zbuffer, edges_of
J = json.load(open('out/fit_exact.json')); a, D = Fr(J['a']), Fr(J['D']); s, phi, X0, Y0 = J['x']
v, f, P = own_cell(a, D); V = np.array([[float(x) for x in w] for w in v]); F = [(cyc, None, None) for j, cyc in f]
p = np.array([float(a), .5 - float(a)]); ex, ey = frame(J['sgn'], J['refl']); downs, up = trans(p, ex, ey)
c, sn = np.cos(phi), np.sin(phi); ex2 = c * ex - sn * ey; ey2 = sn * ex + c * ey
cells = [(placed(V, 0, T, 0), 0) for T in downs] + [(placed(V, 2, T + up, 0), 0) for T in downs]
for k in range(4):
    for l in range(-4, 5):
        for m in range(-4, 5):
            cells.append((placed(V, k, (l, m), -2), 1))
fid, tag = zbuffer(cells, F, ex2, ey2, s, X0, Y0, SH)
e = edges_of(fid)
upm = np.zeros(SH, bool); upm[:, 1:] |= (tag[:, 1:] == 0) | (tag[:, :-1] == 0); upm[1:, :] |= (tag[1:, :] == 0) | (tag[:-1, :] == 0)
rgb = np.full(SH + (3,), 255, np.uint8); rgb[IM] = [165, 165, 165]; rgb[e & ~upm] = [30, 80, 255]; rgb[e & upm] = [225, 0, 0]
Image.fromarray(rgb).save('out/fit_own_exact_full.png'); print('saved out/fit_own_exact_full.png')
