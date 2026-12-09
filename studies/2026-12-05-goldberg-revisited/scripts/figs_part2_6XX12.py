# Part II figure: 6-XX-1 and 6-XX-2 as Goldberg's captions describe them (1977, p. 103): "doubly truncated isosceles right triangle
# prism", 11 and 10 edges, "1/4 of square prism". SCHEMATIC, NOT A RECONSTRUCTION: the text gives no construction, so no lengths
# can be taken from it. Drawn: a right prism on an isosceles right triangle (legs 2), its top cut by two planes meeting in a ridge
# from the top of the right-angle edge to the face opposite it; for 6-XX-2 one outer lateral edge is reduced to zero. The heights
# are arbitrary. Checks (exact): the drawn solids have 7 corners, 11 edges, 6 faces and 6 corners, 10 edges, 6 faces, as in his
# captions. Nothing is claimed about filling space. With Claude (Anthropic).
# Usage: figs_part2_6XX12.py OUT.png
import sys
from figs_part2_common import *
OUT = sys.argv[1]
h = Fr(1, 2)
X1 = Piece([(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 0, 1), (0, 2, 1), (1, 1, 1 + h)])       # roof z = min(2 - x/2, 2 - y/2)
X2 = Piece([(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (0, 2, 1), (1, 1, 1 + h)])                  # lateral edge at B reduced to zero
t1, t2 = H6.ftype(X1), H6.ftype(X2)
ok = (t1['V'], t1['E'], t1['F']) == (7, 11, 6) and (t2['V'], t2['E'], t2['F']) == (6, 10, 6)
# the roof planes: every top corner lies on z = min of the two roof planes
ok &= all(p[2] == min(2 - p[0] / 2, 2 - p[1] / 2) for p in X1.pts if p[2] > 0)
ok &= all(p[2] == min(2 - p[0] + p[1] / 2, 2 - p[1] / 2) for p in X2.pts if p[2] > 0 or p == (2, 0, 0))
print('6-XX-1 schematic', t1, '; 6-XX-2 schematic', t2)
R = view((1.0, 0.55, 0.75)); cells = []
for P, k, t in ((X1, '6-XX-1 (schematic)', '7 corners, 11 edges, 6 faces'), (X2, '6-XX-2 (schematic)', '6 corners, 10 edges, 6 faces')):
    V = npts(P); c = V.mean(0); im = render([(V, GREY)], R, 2.3, c, size=700)
    dr = ImageDraw.Draw(im); f = font(34, True)
    dr.text((22, 18), 'SCHEMATIC', fill=(160, 60, 50), font=f); dr.text((22, 60), 'not reconstructable from the text', fill=(160, 60, 50), font=font(24))
    cells.append((im, k, t + '; heights arbitrary'))
sheet(cells, 2, '6-XX-1 and 6-XX-2 as their captions describe them (schematic)', cell=420, out=OUT)
print('FINAL ok' if ok else 'FINAL FAIL')
