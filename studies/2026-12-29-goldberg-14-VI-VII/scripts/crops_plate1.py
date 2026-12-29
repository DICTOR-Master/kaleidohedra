"""Crops of Plate 1 (p. 492) of Goldberg 1979 at 300 dpi: 14-II, 14-III and (calibration of the plate's drawing accuracy) 14-I, plus 2x enlargements with a 20 px grid."""
from PIL import Image, ImageDraw
BOX = {'plate_14II': (500, 960, 830, 1420), 'plate_14III': (1180, 920, 1560, 1470), 'plate_14I': (1200, 320, 1560, 660)}
im0 = Image.open('pages/p-02.png').convert('L')
for k, (x0, y0, x1, y1) in BOX.items():
    im = im0.crop((x0, y0, x1, y1)); im.save(f'out/crop_{k}.png')
    s = 2
    big = im.resize((im.width * s, im.height * s), Image.NEAREST).convert('RGB'); d = ImageDraw.Draw(big)
    for x in range(0, im.width, 20): d.line([(s * x, 0), (s * x, big.height)], fill=(255, 200, 200) if x % 100 else (255, 90, 90))
    for y in range(0, im.height, 20): d.line([(0, s * y), (big.width, s * y)], fill=(200, 200, 255) if y % 100 else (90, 90, 255))
    for x in range(0, im.width, 100): d.text((s * x + 3, 2), str(x), fill=(200, 0, 0))
    for y in range(0, im.height, 100): d.text((2, s * y + 2), str(y), fill=(0, 0, 200))
    big.save(f'out/grid_{k}.png'); print(k, im.size)
