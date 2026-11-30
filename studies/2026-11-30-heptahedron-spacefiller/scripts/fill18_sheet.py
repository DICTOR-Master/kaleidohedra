# Contact sheets of the filled shells of the 7 Catalan and 11 Archimedean solids (1 Dec 2026, DICTO "too few images overall"; with
# Claude (Anthropic)). Each row: build | build + window pieces | cut-away, with the solid's name. Usage: fill18_sheet.py OUTPREFIX
import sys, os
from PIL import Image, ImageDraw, ImageFont
CAT = ['triakis tetrahedron', 'tetrakis hexahedron', 'triakis octahedron', 'disdyakis dodecahedron', 'pentakis dodecahedron', 'triakis icosahedron', 'disdyakis triacontahedron']
ARC = ['truncated tetrahedron', 'truncated octahedron', 'truncated cube', 'truncated cuboctahedron', 'truncated icosahedron', 'truncated dodecahedron',
       'truncated icosidodecahedron', 'cuboctahedron', 'icosidodecahedron', 'rhombicuboctahedron', 'rhombicosidodecahedron']
try: F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 34)
except Exception: F = ImageFont.load_default()
n_ok = 0
for title, names in (('catalan7', CAT), ('archimedean11a', ARC[:6]), ('archimedean11b', ARC[6:])):
    ims = [(nm, Image.open(f"fr_{nm.replace(' ', '_')}.png")) for nm in names if os.path.exists(f"fr_{nm.replace(' ', '_')}.png")]
    if not ims: continue
    w = 1500; rows = [(nm, im.resize((w, w * im.height // im.width))) for nm, im in ims]
    H = sum(im.height + 50 for _, im in rows); S = Image.new('RGB', (w, H), 'white'); y = 0; d = ImageDraw.Draw(S)
    for nm, im in rows: d.text((20, y + 8), nm, fill=(40, 40, 40), font=F); S.paste(im, (0, y + 50)); y += im.height + 50
    S.save(f"{sys.argv[1]}-{title}.png"); n_ok += len(rows)
print("FINAL ok" if n_ok == 18 else f"FINAL FAIL ({n_ok} of 18 rendered)")
