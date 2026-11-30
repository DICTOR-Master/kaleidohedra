# Renders of the two snub Archimedean solids from DICTO Heptahedra (1 Dec 2026, DICTO "add the snubs ... restore color figs";
# with Claude (Anthropic)). Vertices from snubs.py (/tmp/snubs_vertices.npy). Pieces coloured by the face they come from, in the
# palette of render_arch.py (triangle gold, square slate, pentagon brown). Per snub: the body, and the body with shell 1 (every pit
# covered by the moved pieces, lighter). Usage: render_snubs.py OUT LOGO
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_snubs.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
PAL = {3: np.array([214, 160, 60]) / 255, 4: np.array([120, 132, 150]) / 255, 5: np.array([170, 120, 90]) / 255}
VV = np.load('/tmp/snubs_vertices.npy', allow_pickle=True); names = ['snub cube', 'snub dodecahedron']
cutp = lambda T: np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
ims = []
for V, nm in zip(VV, names):
    V = np.array(V, float); h = ConvexHull(V); fac = {}
    for s, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 7)), set()).update(s)
    L = min(np.linalg.norm(V[i] - V[j]) for i, j in itertools.combinations(range(len(V)), 2)); O = np.zeros(3); tets = []
    for vs in fac.values():
        vs = sorted(vs)
        if len(vs) == 3: tets.append(([O] + [V[i] for i in vs], PAL[3]))
        else:
            C = V[vs].mean(0)
            tets += [([O, C, V[i], V[j]], PAL[len(vs)]) for i, j in itertools.combinations(vs, 2) if abs(np.linalg.norm(V[i] - V[j]) - L) < 1e-7]
    body = [(cutp(T), c) for T, c in tets]
    sh1 = [(cutp(T) + 2 / 3 * (np.array(T[m]) - np.array(T[0])), 1 - 0.45 * (1 - c)) for T, c in tets for m in (1, 2, 3)]
    vw = view(np.array([0.45, -1.0, 0.6]))
    lim = np.linalg.norm(np.vstack([p for p, _ in sh1]), axis=1).max() * 1.03
    ims.append((nm, len(tets), render(body, vw, lim, O), render(body + sh1, vw, lim, O)))
W1_, H1_ = ims[0][2].size; s = 0.5; w2, h2 = int(W1_ * s), int(H1_ * s)
W, Hh = 4 * w2 + 40, h2 + 170
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)
d.text((25, 12), 'The snub cube and snub dodecahedron from heptahedra: body, and body with shell 1 (pits covered)', fill=(30, 30, 30), font=fb)
x = 20
for nm, n, a, b in ims:
    for k, im in enumerate((a, b)):
        cv.paste(im.resize((w2, h2), Image.LANCZOS), (x, 55))
        d.text((x + 10, 55 + h2 + 5), nm if k == 0 else f'{nm} + shell 1', fill=(30, 30, 30), font=fb)
        d.text((x + 10, 55 + h2 + 38), f'{n} heptahedra' if k == 0 else f'{n} + {3 * n} heptahedra', fill=(90, 90, 90), font=fr)
        x += w2
d.text((25, Hh - 38), 'pieces coloured by the face they come from: triangle gold, square slate, pentagon brown; shell 1 lighter', fill=(90, 90, 90), font=fr)
cv.save(OUT); print("FINAL ok")
