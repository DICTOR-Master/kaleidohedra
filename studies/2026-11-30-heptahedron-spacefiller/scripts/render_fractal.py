# Render of the fractal dissection (Proposition 5 of #126; 1 Dec 2026, DICTO "yes add the fractal proposition"; with Claude
# (Anthropic)): the regular tetrahedron as its heptahedron, 3 at scale 1/3, 9 at 1/9, 27 at 1/27 (levels shaded light to dark,
# neutral greys: the regular tetrahedron here is not one of the five solids). Left assembled, right pulled apart.
# Usage: render_fractal.py OUT.png [LEVELS]
import sys, itertools, numpy as np
OUT = sys.argv[1]; LV = int(sys.argv[2]) if len(sys.argv) > 2 else 4
src = open(__file__.replace('render_fractal.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, '/tmp/dicto-logo.png']; exec(src)
T = np.array([(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)], float)
cutp = lambda T: np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
G = [0.86, 0.68, 0.50, 0.34, 0.22]
pieces = []; cur = [(T, np.zeros(3))]          # (tetrahedron, pull-apart offset carried from its parents)
for k in range(LV):
    nxt = []
    for S, off in cur:
        pieces.append((cutp(S), np.array([G[k]] * 3), k, off))
        for i in (1, 2, 3):
            d = S[i] - S.mean(0); nxt.append((S[i] + (S - S[i]) / 3, off + 0.45 * d))
    cur = nxt
c0 = T.mean(0)
V = view(np.array([0.9, -1.0, 0.55]))
a = render([(p, c) for p, c, k, o in pieces], V, 3.2, c0)
ex = [(p + o, c) for p, c, k, o in pieces]; allp = np.vstack([p for p, _ in ex]); ce = (allp.max(0) + allp.min(0)) / 2
b = render(ex, V, np.abs((allp - ce) @ V.T)[:, :2].max() * 1.08, ce)
from PIL import Image
W = Image.new('RGB', (a.width * 2, a.height), 'white'); W.paste(a, (0, 0)); W.paste(b, (a.width, 0)); W.save(OUT)
n = [sum(1 for _, _, k, _ in pieces if k == j) for j in range(LV)]
print('pieces per level', n, 'FINAL ok' if n == [3 ** j for j in range(LV)] else 'FINAL FAIL')
