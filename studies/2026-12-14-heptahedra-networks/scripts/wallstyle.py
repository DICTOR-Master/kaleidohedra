"""Wall line style for the v2 figures (DICTO 14 Dec 2026: "break points need a stronger graphic signal, some lines black some white,
confusion as to which is which"). Seam (the lattice breaks): thick black line with a white edge. Wall where the lattice continues:
thin dashed white line. key(img, x, y): a drawn key showing both. With Claude (Anthropic)."""
from PIL import ImageDraw, ImageFont
def seg(dr, a, b, seam, k=1.0):
    if seam:
        dr.line([a, b], fill=(255, 255, 255), width=max(1, round(22*k))); dr.line([a, b], fill=(15, 15, 15), width=max(1, round(12*k)))
    else:
        (x0, y0), (x1, y1) = a, b; L = ((x1 - x0)**2 + (y1 - y0)**2) ** 0.5; n = max(1, int(L // (26*k)))
        for i in range(n):
            if i % 2: continue
            t0, t1 = i / n, min(1, (i + 1) / n)
            dr.line([(x0 + (x1 - x0)*t0, y0 + (y1 - y0)*t0), (x0 + (x1 - x0)*t1, y0 + (y1 - y0)*t1)], fill=(255, 255, 255), width=max(1, round(5*k)))
def keyed(path, cell, render=900):
    """insert a key band under the sheet's title and note: both line kinds, drawn at the scale the panels show them."""
    from PIL import Image
    im = Image.open(path).convert('RGB'); W, H = im.size; band = 46; top = 78
    out = Image.new('RGB', (W, H + band), (255, 255, 255)); out.paste(im.crop((0, 0, W, top)), (0, 0)); out.paste(im.crop((0, top, W, H)), (0, top + band))
    dr = ImageDraw.Draw(out); k = cell / render
    try: f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
    except OSError: f = ImageFont.load_default()
    y = top + band // 2
    for i, (seam, lab) in enumerate(((True, 'seam: the lattice of points breaks across this wall'), (False, 'wall where the lattice continues'))):
        x0 = 20 + i*560
        dr.rectangle([x0, y - 15, x0 + 96, y + 15], fill=(110, 110, 110)); seg(dr, (x0 + 8, y), (x0 + 88, y), seam, k)
        dr.text((x0 + 108, y - 11), lab, fill=(40, 40, 40), font=f)
    out.save(path)
