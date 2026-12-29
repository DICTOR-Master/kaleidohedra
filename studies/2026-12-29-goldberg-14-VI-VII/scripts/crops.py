"""Crops of Goldberg 1979 at the scan's own 300 dpi (pages 493, 494, 495), and 3x enlargements with a 20 px grid for reading corners."""
from PIL import Image, ImageDraw
BOX = {'plate_14VI': ('pg-000.png', 290, 340, 770, 760), 'plate_14VII': ('pg-000.png', 1080, 340, 1480, 740),
       'plate_13III': ('pg-000.png', 990, 1720, 1540, 2240),
       'fig2': ('pg-001.png', 540, 890, 1330, 1500), 'fig3': ('pg-001.png', 640, 1580, 1230, 2410), 'fig4': ('pg-002.png', 560, 2010, 1320, 2450)}
if __name__ == '__main__':
    for k, (pg, x0, y0, x1, y1) in BOX.items():
        im = Image.open('pages/' + pg).convert('L').crop((x0, y0, x1, y1)); im.save(f'out/crop_{k}.png')
        big = im.resize((im.width * 3, im.height * 3), Image.NEAREST).convert('RGB'); d = ImageDraw.Draw(big)
        for x in range(0, im.width, 20): d.line([(3 * x, 0), (3 * x, big.height)], fill=(255, 190, 190) if x % 100 else (255, 90, 90)); 
        for y in range(0, im.height, 20): d.line([(0, 3 * y), (big.width, 3 * y)], fill=(190, 190, 255) if y % 100 else (90, 90, 255))
        for x in range(0, im.width, 100): d.text((3 * x + 3, 2), str(x), fill=(200, 0, 0))
        for y in range(0, im.height, 100): d.text((2, 3 * y + 2), str(y), fill=(0, 0, 200))
        big.save(f'out/grid_{k}.png'); print(k, im.size)
