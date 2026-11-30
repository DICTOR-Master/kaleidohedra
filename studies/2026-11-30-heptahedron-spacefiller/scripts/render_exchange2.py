# Render of the exchange (30 Nov 2026, DICTO "can we have a render of the exchange"; with Claude (Anthropic)): the hollow-straw
# transformation from the dodecahedron DICTO-Heptahedra hull (32 faces) into the Aequus Kuo #90, from hs_page_data.py frames, at
# four moments; faces coloured as on the app's Aequi pages.
import sys, json, numpy as np
OUT, LOGO, DATA = sys.argv[1], sys.argv[2], sys.argv[3]; SWAPLAM = float(sys.argv[4]) if len(sys.argv) > 4 else 0.709744583329
src = open(__file__.replace('render_exchange2.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
import os
TITLE = os.environ.get('TITLE', 'The exchange'); CAPS = os.environ.get('CAPS', 'start|on the way|just after the swaps|end').split('|')
J = json.load(open(DATA)); fr = J['frames']; col = J['colour']
def hexc(h): return np.array([int(h[1 + 2 * i:3 + 2 * i], 16) for i in range(3)]) / 255
swap_lam = SWAPLAM
want = [float(x) for x in os.environ.get('LAMS', '0,0.3333,0.6667,1').split(',')]; pick = [min(fr, key=lambda f: abs(f['lam'] - w)) for w in want]
def pieces(f):
    V = np.array(f['v']); out = []
    for k, face in enumerate(f['f']):
        if len(face) < 3: continue
        Q = V[face]; c0 = Q.mean(0); nrm = np.linalg.svd(Q - c0)[2][2]
        Q = Q - np.outer((Q - c0) @ nrm, nrm)          # snap onto one plane (the page data rounds vertices to 6 decimals)
        out.append((Q, hexc(col[k])))
    return out
# render each face as a thin slab: the renderer draws convex solids, so each face polygon gets a small inward thickness
def slabs(f):
    """each face as a pyramid from the solid's centre: the pyramids fill the convex solid exactly, so only true face edges show"""
    V = np.array(f['v']); c = V.mean(0)
    return [(np.vstack([P, c[None, :]]), cl) for P, cl in pieces(f)]
Rv = view(np.array([0.35, -1.0, 0.5])); lim = max(np.linalg.norm(np.array(f['v']), axis=1).max() for f in pick) * 1.05
ims = [render(slabs(f), Rv, np.linalg.norm(np.array(f['v']), axis=1).max() * 1.05, np.zeros(3)) for f in pick]   # each scaled to the same size: shape, not growth
s = 0.5; w2, h2 = int(W1 * s), int(H1 * s)
W, Hh = 4 * w2 + 40, h2 + 200
cv = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 26); frt = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)
d.text((25, 12), TITLE, fill=(30, 30, 30), font=fb)
caps = CAPS
for k, im in enumerate(ims):
    x = 20 + k * w2; cv.paste(im.resize((w2, h2), Image.LANCZOS), (x, 55))
    d.text((x + 12, 65 + h2), caps[k], fill=(30, 30, 30), font=frt)
    d.text((x + 12, 100 + h2), f"lam = {pick[k]['lam']:.4f}", fill=(90, 90, 90), font=frt)
d.text((25, Hh - 38), 'faces coloured by the Aequus face they grow into (as on the app); exact: (A)-(D) hold, ' + os.environ.get('NSW', '') + ' swaps = the needed ones', fill=(90, 90, 90), font=frt)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((120, 48)); cv.paste(lg, (W - lg.width - 20, Hh - lg.height - 10), lg)
cv.save(OUT); print("FINAL ok")
