# Render of body + two shells for one Platonic solid (30 Nov 2026; with Claude (Anthropic)); gold body, slate shell 1, light grey
# shell 2 (pieces and rule from layer2.py; checked there: no overlaps). Usage: render_layer2.py <solid> <out.png>
import sys, numpy as np
nm, OUT = sys.argv[1], sys.argv[2]; DEPTH = int(sys.argv[3]) if len(sys.argv) > 3 else 3
src = open(__file__.replace('render_layer2.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, '/tmp/dicto-logo.png']; exec(src)
L = open(__file__.replace('render_layer2.py', 'layer2.py')).read(); L = L[:L.index('names = sys.argv')]
exec(L.replace('DEPTH = int(sys.argv[1]); ', ''))
tets = solids()[nm]
L0 = [(T, O) for T in tets]; layers = [L0]; have = {key(*p) for p in L0}
for _ in range(DEPTH):
    nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]
    have |= {key(*p) for p in nxt}; layers.append(nxt)
geo = lambda p: cut(p[0]) + p[1]
EC = {'dodecahedron': (138, 92, 196), 'icosahedron': (58, 112, 205), 'cube': (72, 142, 72), 'tetrahedron': (205, 62, 40), 'octahedron': (232, 200, 82)}
base = np.array(EC[nm]) / 255
COLS = [base if i % 2 == 0 else 1 - 0.55 * (1 - base) for i in range(DEPTH + 1)]
pieces = [(geo(p), COLS[i]) for i, Lr in enumerate(layers) for p in Lr]
lim = np.linalg.norm(np.vstack([g for g, _ in pieces]), axis=1).max() * 1.04
im = render(pieces, view(np.array([0.45, -1.0, 0.6])), lim, O)
im.save(OUT); print(nm, [len(Lr) for Lr in layers], 'FINAL ok')
