"""Compose the TO-pyrochlore figures from the Blender panels (with Claude (Anthropic)); #43 gold-standard layout: dark ground,
title, subtitle, one bold caption + one plain line per panel, DICTO mark bottom right. python fig_compose.py RENDERDIR LOGO OUTDIR"""
import sys, os
from PIL import Image, ImageDraw, ImageFont
RD_, LOGO, OUT = sys.argv[1:4]
FB = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; FR = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
f = lambda s, b=False: ImageFont.truetype(FB if b else FR, s)
CREAM = (240, 232, 215); GREY = (178, 168, 152)
FIGS = {
 'FIG-topy-unit': ("The unit: one truncated octahedron and four alternate hexagons",
   "DICTO's five-TO cluster: every other hexagon is shared, tetrahedrally; red = regular tetrahedron",
   [('unit_a', 'One TO, four alternate hexagons', 'the four point to the corners of a regular tetrahedron'),
    ('unit_b', 'The five-TO cluster', 'four TOs on the four hexagons (DICTO)'),
    ('unit_c', 'The shared hexagons’ centres', 'one regular tetrahedron round the centre TO')]),
 'FIG-topy-network': ("The TO-pyrochlore network",
   "The cluster continued: each TO meets four through hexagons (a diamond net of TOs); TO classes sand and slate are labels only",
   [('net_a', 'The network of TOs', 'every TO linked through four hexagons'),
    ('net_b', 'Inside, the tetrahedra', 'shared-hexagon centres, two tetrahedra at each'),
    ('net_c', 'The pyrochlore alone', 'corner-sharing regular tetrahedra')]),
 'FIG-topy-four': ("Four pyrochlores in the truncated-octahedron honeycomb",
   "All hexagons of the honeycomb (Petrie’s {6,4|4}), coloured by their pyrochlore; the four colours are labels only",
   [('four_a', 'The hexagons round one TO and its neighbours', 'each hexagon in exactly one of four pyrochlores'),
    ('four_b', 'One corner, pulled apart', 'four hexagons meet, one of each pyrochlore')]),
 'FIG-topy-cube-rd': ("The cube and RD equivalents",
   "DICTO's proposal: cubes give the flat version (kagome); the rhombic dodecahedra are the pyrochlore themselves, the other half of them a second",
   [('cube_a', 'Cubes: one layer', 'three faces round a corner; face centres form a kagome (ivory)'),
    ('rd_a', 'RDs on the pyrochlore points', 'each shares 6 of its 12 faces'),
    ('rd_b', 'The pyrochlore of their centres', 'corner-sharing regular tetrahedra')]),
}
logo = Image.open(LOGO).convert('RGBA')
ok = True
for name, (title, sub, panels) in FIGS.items():
    P = [Image.open(os.path.join(RD_, p + '.png')).convert('RGB') for p, _, _ in panels]
    bg = P[0].getpixel((5, 5)); S = 1100; n = len(P); pad = 60
    Wd = pad * 2 + n * S + (n - 1) * 30; Ht = 240 + S + 190
    im = Image.new('RGB', (Wd, Ht), bg); d = ImageDraw.Draw(im)
    d.text((pad, 50), title, font=f(68, True), fill=CREAM); d.text((pad, 140), sub, font=f(34), fill=GREY)
    ok &= max(d.textlength(title, font=f(68, True)), d.textlength(sub, font=f(34))) <= Wd - 2 * pad
    for i, (pim, (_, cap, line)) in enumerate(zip(P, panels)):
        x0 = pad + i * (S + 30); im.paste(pim.resize((S, S), Image.LANCZOS), (x0, 220))
        cx = x0 + S // 2
        for txt, ft, col, y in ((cap, f(44, True), CREAM, 220 + S + 10), (line, f(31), GREY, 220 + S + 70)):
            w = d.textlength(txt, font=ft)
            if w > S: ft = f(int(ft.size * S / w * 0.97), ft is not None and col == CREAM); w = d.textlength(txt, font=ft)
            ok &= w <= S; d.text((cx - w / 2, y), txt, font=ft, fill=col)
    mark = 'DICTO · dictospheres.com'; ft = f(32); w = d.textlength(mark, font=ft)
    lg = logo.resize((90, int(90 * logo.height / logo.width)), Image.LANCZOS)
    im.paste(lg, (Wd - pad - lg.width, Ht - lg.height - 25), lg)
    d.text((Wd - pad - lg.width - 20 - w, Ht - 70), mark, font=ft, fill=GREY)
    im.save(os.path.join(OUT, name + '.png')); print('composed', name, im.size)
    ok &= Image.open(os.path.join(OUT, name + '.png')).size == (Wd, Ht)
print('FINAL ok' if ok else 'FINAL FAIL: a caption or title runs outside its space, or an output did not save')
