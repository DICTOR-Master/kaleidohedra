# Render of the zonohedral hulls built from heptahedra (30 Nov 2026; with Claude (Anthropic)); pieces from zono_hulls.py
# (checked: no overlaps, volumes exact). Gold: Cleo-Icos heptahedra (prolate halves); slate: oblate halves; light grey: T-pieces.
# Top: assembled; bottom: pulled apart from the centre.
import sys, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_zono.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
BLUEI = np.array([58, 112, 205]) / 255   # icosahedron colour: the Cleo-Icos piece (1 Dec, colours made consistent)
LG = np.array([0.74, 0.77, 0.81])
names = ["Kepler's rhombic dodecahedron", "Bilinski's golden dodecahedron", 'rhombic triacontahedron', 'rhombic icosahedron']
subs = ['8 heptahedra (from the tetrahedron)', '4 Cleo-Icos + 4 oblate; fills space', '20 Cleo-Icos + 20 oblate', '10 Cleo-Icos + 10 oblate']
Rv = view(np.array([0.4, -1.0, 0.55])); top, bot = [], []
for k in range(4):
    Hs = np.load(f'/tmp/zono_{k}.npy'); vol = np.load(f'/tmp/zono_{k}_vol.npy')
    c = np.vstack(Hs).mean(0)
    if k == 0: cols = [LG] * len(Hs)
    else:
        big = vol.max(); cols = [BLUEI if v > 0.8 * big else SLATE for v in vol]
    lim = np.linalg.norm(np.vstack(Hs) - c, axis=1).max() * 1.05
    top.append(render(list(zip(Hs, cols)), Rv, lim, c))
    bot.append(render([(H + 0.45 * (H.mean(0) - c), col) for H, col in zip(Hs, cols)], Rv, lim * 1.5, c))
s = 0.55; w2, h2 = int(W1 * s), int(H1 * s)
W, Hh = 4 * w2 + 40, 2 * h2 + 260
canvas = Image.new('RGB', (W, Hh), 'white'); d = ImageDraw.Draw(canvas)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 19)
d.text((30, 12), 'Bigger hulls from heptahedra: zonohedra cut into parallelepipeds, each parallelepiped into two heptahedra', fill=(30, 30, 30), font=fb)
for k in range(4):
    x = 20 + k * w2
    canvas.paste(top[k].resize((w2, h2), Image.LANCZOS), (x, 60)); canvas.paste(bot[k].resize((w2, h2), Image.LANCZOS), (x, 60 + h2))
    d.text((x + 15, 70 + 2 * h2), names[k], fill=(30, 30, 30), font=fb); d.text((x + 15, 110 + 2 * h2), subs[k], fill=(90, 90, 90), font=fr)
d.text((30, Hh - 40), 'blue: Cleo-Icos heptahedra (halves of prolate golden rhombohedra) · slate: oblate halves · light grey: tetrahedron pieces', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((140, 56)); canvas.paste(lg, (W - lg.width - 25, Hh - lg.height - 12), lg)
canvas.save(OUT); print("FINAL ok")
