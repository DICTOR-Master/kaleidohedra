# Render of body + two shells for one Platonic solid (30 Nov 2026; with Claude (Anthropic)); gold body, slate shell 1, light grey
# shell 2 (pieces and rule from layer2.py; checked there: no overlaps). Usage: render_layer2.py <solid> <out.png>
import sys, numpy as np
nm, OUT = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_layer2.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, '/tmp/dicto-logo.png']; exec(src)
L = open(__file__.replace('render_layer2.py', 'layer2.py')).read(); L = L[:L.index('names = sys.argv')]
exec(L)
tets = solids()[nm]
L0 = [(T, O) for T in tets]
L1 = list({key(*p): p for p in spawn(L0)}.values())
have = {key(*p) for p in L0 + L1}
L2 = [p for p in {key(*p): p for p in spawn(L1)}.values() if key(*p) not in have]
geo = lambda p: cut(p[0]) + p[1]
LG = np.array([0.74, 0.77, 0.81])
pieces = [(geo(p), RED) for p in L0] + [(geo(p), SLATE) for p in L1] + [(geo(p), LG) for p in L2]
lim = np.linalg.norm(np.vstack([g for g, _ in pieces]), axis=1).max() * 1.04
im = render(pieces, view(np.array([0.45, -1.0, 0.6])), lim, O)
im.save(OUT); print(nm, len(L0), len(L1), len(L2), 'FINAL ok')
