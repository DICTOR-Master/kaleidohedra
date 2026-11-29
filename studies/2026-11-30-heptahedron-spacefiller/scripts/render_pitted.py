# The pitted truncated icosahedron (30 Nov 2026, DICTO "could I see a render of pitted truncated icosahedron vacuus"; with Claude
# (Anthropic)): the twenty Cleo-Icos heptahedra (each Cleo-Icos = centre-to-face pyramid of the icosahedron, its three face corners
# cut at one third) put back round the centre. Icosahedron edge 3: the result is the truncated icosahedron of edge 1 with a shallow
# pentagonal pit in each of its 12 pentagons (depth R/(3 sqrt5), R = circumradius). Renderer and colours from render_cleo.py.
import sys, itertools, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_pitted.py', 'render_cleo.py')).read()
src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
P = (1 + 5 ** 0.5) / 2
I = []
for s1 in (1, -1):
    for s2 in (1, -1):
        I += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
I = np.array(I, float); I *= 3 / 2                       # edge 2 -> edge 3
E = 3.0; Rc = np.linalg.norm(I[0])
tri = [c for c in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(I[a] - I[b]) - E) < 1e-9 for a, b in itertools.combinations(c, 2))]
assert len(tri) == 20
O = np.zeros(3); pieces = []
for (a, b, c) in tri:
    Tt = [O, I[a], I[b], I[c]]
    Hh = [O] + [2 / 3 * Tt[x] + 1 / 3 * Tt[y] for x in (1, 2, 3) for y in range(4) if y != x]
    pieces.append(np.array(Hh))
# check: the pit tip at a vertex lies R/3 inward, the pentagon plane R*cos(edge angle)/3 inward; depth = R/(3 sqrt5)
v = I[0] / Rc; cosA = (E / 2) / Rc
depth = Rc / 3 - (E / 3) * cosA
assert abs(depth - Rc / (3 * 5 ** 0.5)) < 1e-12, depth
Rv = view(np.array([0.30, -1.0, 0.55]) + 0.0)
lim = Rc * 1.08
pa = render([(Hx, RED) for Hx in pieces], Rv, lim, O)
apart = [(Hx + 0.55 * Hx.mean(0) / np.linalg.norm(Hx.mean(0)) * Rc, RED) for Hx in pieces]
pb = render(apart, Rv, lim * 1.55, O)
W, Hh2 = 2 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh2), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((pa, '(a) twenty heptahedra round the centre', 'a truncated icosahedron with a pentagonal pit in each pentagon'),
                                   (pb, '(b) pulled apart', '20 Cleo-Icos, each with three corners cut at one third'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The pitted truncated icosahedron', fill=(30, 30, 30), font=fb)
try:
    logo = Image.open(LOGO).convert('RGBA'); logo.thumbnail((150, 60)); canvas.paste(logo, (W - logo.width - 30, Hh2 - logo.height - 20), logo)
except Exception:
    pass
canvas.save(OUT)
print('20 pieces, pit depth', round(depth, 6), '= R/(3 sqrt5); FINAL ok')
