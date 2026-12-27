"""12-VIII as drawn (Fig. 8, 27 Dec 2026): the top view shows the cut line through the centre at 30.8 deg to the octagon's long
(hexagon-edge) sides, measured from the crop at 400 dpi: endpoints (70, 112) and (322, 262) px, so the plane through the 4-fold
axis is at 45 - 30.8 = 14.2 deg to a square face, t = tan 14.2 = 0.253. Counts the exact half at t = 1/4 and at the ends of
the range of planes giving the row (the planes through the corners (2, 1, z): t = 1/2, and the square face: t = 0). FINAL ok when
t = 1/4 gives the row and both ends do not."""
import math
src = open('p7_viii.py').read(); g = {}; exec(src[:src.index("AXES =")], g)
half, counts, F = g['half'], g['counts'], g['F']
want = ([8, 6, 6, 6, 6, 5, 4, 4, 4, 4, 4, 3], 30, (0, 20))
print('drawn angle: %.2f deg to the long sides -> t = %.3f' % (math.degrees(math.atan2(262 - 112, 322 - 70)), math.tan(math.radians(45 - math.degrees(math.atan2(150, 252))))))
res = {}
for t in (F(0), F(1, 8), F(1, 4), F(3, 8), F(1, 2)):
    fc, e, dv, nv, nf = counts(half((-t, 1, 0))); res[t] = (fc, e, dv) == want
    print('t = %-4s faces %d %s edges %d vertices %s %s' % (t, nf, fc, e, dv, 'ROW' if res[t] else ''))
ok = res[F(1, 4)] and not res[F(0)] and not res[F(1, 2)]
print('the drawn member lies inside the open range 0 < t < 1/2 that gives the row' if ok else 'unexpected')
print('FINAL ok' if ok else 'FINAL FAIL')
