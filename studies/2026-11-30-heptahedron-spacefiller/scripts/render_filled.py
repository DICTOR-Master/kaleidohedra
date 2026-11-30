# Render of the filled shells (1 Dec 2026, DICTO "render the filled shells"; with Claude (Anthropic)). Left: the build (body + shells,
# element colour, shells alternating with a pale tint), windows open. Right: the same with the window pieces placed (neutral grey: the
# same solid's own pieces). Pieces from fill_windows.py / fill_windows_any.py (DUMP=file). Usage: render_filled.py solid dump.pkl out.png
import sys, pickle, numpy as np
nm, DUMPF, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(__file__.replace('render_filled.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, '/tmp/dicto-logo.png']; exec(src)
d = pickle.load(open(DUMPF, 'rb'))
EC = {'dodecahedron': (138, 92, 196), 'icosahedron': (58, 112, 205), 'cube': (72, 142, 72), 'tetrahedron': (205, 62, 40), 'octahedron': (232, 200, 82)}
base = np.array(EC[nm]) / 255 if nm in EC else np.array([0.42, 0.47, 0.55]); grey = np.array([0.80, 0.80, 0.80])
B = [(g, base) for g in d['build']]; F = [(g, grey) for g in d['fill']]
lim = np.linalg.norm(np.vstack([g for g, _ in B + F]), axis=1).max() * 1.04
V = view(np.array([0.45, -1.0, 0.6]))
from PIL import Image
from scipy.spatial import ConvexHull
H = ConvexHull(np.vstack([g for g, _ in B])); out_ = max(((g @ H.equations[:, :3].T + H.equations[:, 3]).max() for g, _ in F), default=0)
rin = -H.equations[:, 3].max()
vp = sum(ConvexHull(g).volume for g, _ in B + F); Hall = ConvexHull(np.vstack([g for g, _ in B + F]))
print(f"filled build fills its OWN hull: {100 * vp / Hall.volume:.3f}% (pieces {vp:.3f}, own hull {Hall.volume:.3f}; old build hull {H.volume:.3f})")                                    # inradius of the build hull
a = render(B, V, lim, np.zeros(3)); b = render(B + F, V, lim, np.zeros(3))
vd = V[2]; half = lambda L: [(g, c) for g, c in L if g.mean(0) @ vd < 0]     # cut-away: keep the far half, look at the cut
c = render(half(B + F), V, lim, np.zeros(3))
W = Image.new('RGB', (a.width * 3, a.height), 'white')
for k, im in enumerate((a, b, c)): W.paste(im, (k * a.width, 0))
W.save(OUT)
print(f"window pieces stick out past the build hull by at most {out_:.4f} (hull inradius {rin:.4f}, {100 * out_ / rin:.1f}%)")
print(nm, len(B), 'build pieces,', len(F), 'window pieces', 'FINAL ok' if len(F) > 0 else 'FINAL FAIL (no window pieces)')
