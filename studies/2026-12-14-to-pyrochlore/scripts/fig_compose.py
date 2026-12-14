"""Compose the TO-pyrochlore figures from the Blender panels (with Claude (Anthropic)); #43 gold-standard layout: dark ground,
title, subtitle, one bold caption + one plain line per panel, DICTO mark bottom right. python fig_compose.py RENDERDIR LOGO OUTDIR"""
import sys, os
from PIL import Image, ImageDraw, ImageFont
RD_, LOGO, OUT = sys.argv[1:4]; ONLY = sys.argv[4:]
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
   "The cluster continued: each TO meets four through hexagons, never through squares (a diamond of TOs); sand and slate are labels only",
   [('net_v2', 'The network alone', 'half the honeycomb; dark: its twin\u2019s space'),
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
FIGS['FIG-topy-node'] = ("One node, three networks",
   "One octet node (rhombic dodecahedron, 12 ports) and one strut build the octet truss, the pyrochlore and the truncated-octahedron honeycomb",
   [('node_12', 'Octet truss: all 12 ports', 'octahedra (yellow) and tetrahedra (red)'),
    ('node_6', 'Pyrochlore: 6 ports', 'two tetrahedra at every node'),
    ('node_4', 'Truncated octahedra: 4 ports', 'unused ports dark'),
    ('node_block', 'The three in one block', 'one grid, one strut; a ruling cell in each region')])
FIGS['FIG-topy-octet-hex'] = ("The truncated octet: truncated octahedra and truncated tetrahedra through hexagons",
   "A classical honeycomb, read by one face kind: TO (sand), TT (slate), CO (ivory) are labels only; red = regular tetrahedra of shared-face centres",
   [('oct_a', 'The truncated octet', 'TO, TT and CO (cantic cubic honeycomb)'),
    ('oct_hex_a', 'One diamond: TOs and TTs', 'linked through hexagons (teal), pulled apart'),
    ('oct_hex_b', 'A breathing pyrochlore', 'large tetrahedra round TOs, small round TTs'),
    ('oct_hex_c', 'The pyrochlore alone', 'tetrahedra of two sizes, edges 2 : 1'),
    ('oct_cage', 'A CO in every cage (DICTO)', 'at the centre of a pyrochlore void')])
FIGS['FIG-topy-octet-tri'] = ("The truncated octet through its triangles",
   "COs (ivory) and TTs (slate): a second diamond and breathing pyrochlore; TOs sit in its cages",
   [('oct_tri_a', 'One diamond: COs and TTs', 'linked through triangles (teal), pulled apart'),
    ('oct_tri_b', 'A breathing pyrochlore', 'tetrahedra round COs and round TTs, edges 4 : 5'),
    ('oct_tri_c', 'The pyrochlore alone', 'tetrahedra of two sizes, edges 4 : 5')])
logo = Image.open(LOGO).convert('RGBA')
ok = True
for name, (title, sub, panels) in FIGS.items():
    if ONLY and name not in ONLY: continue
    P = [Image.open(os.path.join(RD_, p + '.png')).convert('RGB') for p, _, _ in panels]
    bg = P[0].getpixel((5, 5)); S = 1100; pad = 60
    if name == 'FIG-topy-node':             # three nodes in a row, the block below at full width
        Wd = pad * 2 + 3 * S + 60; BH = (Wd - 2 * pad) // 2; Ht = 240 + S + 150 + BH + 190
        im = Image.new('RGB', (Wd, Ht), bg); d = ImageDraw.Draw(im)
        d.text((pad, 50), title, font=f(68, True), fill=CREAM); d.text((pad, 140), sub, font=f(34), fill=GREY)
        ok &= max(d.textlength(title, font=f(68, True)), d.textlength(sub, font=f(34))) <= Wd - 2 * pad
        boxes = [(pad + i * (S + 30), 220, S, S) for i in range(3)] + [(pad, 220 + S + 150, Wd - 2 * pad, BH)]
        for pim, (_, cap, line), (x0, y0, w0, h0) in zip(P, panels, boxes):
            im.paste(pim.resize((w0, h0), Image.LANCZOS), (x0, y0)); cx = x0 + w0 // 2
            for txt, ft, col, y in ((cap, f(44, True), CREAM, y0 + h0 + 10), (line, f(31), GREY, y0 + h0 + 70)):
                w = d.textlength(txt, font=ft); ok &= w <= w0; d.text((cx - w / 2, y), txt, font=ft, fill=col)
        mark = 'DICTO \u00b7 dictospheres.com'; ft = f(32); w = d.textlength(mark, font=ft)
        lg = logo.resize((90, int(90 * logo.height / logo.width)), Image.LANCZOS)
        im.paste(lg, (Wd - pad - lg.width, Ht - lg.height - 25), lg); d.text((Wd - pad - lg.width - 20 - w, Ht - 70), mark, font=ft, fill=GREY)
        im.save(os.path.join(OUT, name + '.png')); print('composed', name, im.size); continue
    n = len(P)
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
