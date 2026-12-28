"""Part VI (28 Dec 2026): where Goldberg's drawn cut meets the edge of 13-I, for 10-X and 10-XI (Structural Topology 7, 1982,
p. 43; page image pdftoppm -r 300 of PDF page 5). Both drawings show the whole 13-I along its 2-fold axis, the kept half solid,
the removed half dashed; the cut is the line through the centre. Under any parallel projection the ratio in which a point divides
a straight edge is kept, so the drawn point P where the cut meets the edge from the rhomb corner C to the next outline corner N
gives t = CP/CN of the solid, whatever the view, the scale or the member's height h. The plane x + y + s z = 1/2 (z in units of
h) meets that edge at t exactly when s = -U(t)/Z(t), U = x + y - 1/2, Z = z/h, linear along the edge.
Pixel positions read from the 300 dpi page (centres of the ink lines, +-2 px):
  10-X : the cut ends at the rhomb corner C = (1393, 40): t = 0.
  10-XI: C = (2192, 27), P = (2227, 63), N = (2279, 117).
For each member of the 13-I grid of halves13_ten.py the script checks that C-N is an edge of the exact cell and prints s for
t = 0 and for the measured t, with the formula of the half there. Usage: drawratio13_ten.py [a_num a_den] (one a per run keeps runs short). With Claude (Anthropic)."""
import os, sys, math
from fractions import Fraction as Fr
K = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
P5 = os.path.join(K, '2026-12-23-goldberg-part5-enneahedra', 'scripts')
__file__ = os.path.join(P5, 'attempt13b.py'); HERE = P5
src = open(os.path.join(P5, 'attempt13b.py')).read(); exec(src[:src.index('seen = {}')])
src = open(os.path.join(P5, 'check13b.py')).read(); exec(src[src.index('def cellVH'):src.index('ok = True')])
def clean(act):
    W = polyF(act); act = [nd for nd in act if sum(1 for v in W if dot(nd[0], v) == nd[1]) >= 3]; return polyF(act), act
C, P, N = (2192, 27), (2227, 63), (2279, 117)
d = lambda p, q: math.hypot(p[0] - q[0], p[1] - q[1])
t = d(C, P) / d(C, N); colin = abs((P[0] - C[0]) * (N[1] - C[1]) - (P[1] - C[1]) * (N[0] - C[0])) / d(C, N)
print(f'10-XI drawing: t = CP/CN = {t:.3f} (P off the line CN by {colin:.1f} px)')
T = Fr(round(t * 100), 100); ok = True
for A_ in ([Fr(int(sys.argv[1]), int(sys.argv[2]))] if len(sys.argv) > 2 else (Fr(1, 10), Fr(1, 7), Fr(1, 6), Fr(1, 5), Fr(2, 9))):
    for H2_ in (Fr(1, 100), Fr(1, 20), Fr(1, 10)):
        V, Hh = cellVH((A_, Fr(1, 2) - A_, 0), A_, H2_)
        if sig(V, Hh) != 'F13 E32 1(10)20-1(20)': continue
        Cv = (Fr(1, 2), Fr(1, 2), Fr(1, 2)); assert Cv in V
        top = [v for v in V if v[2] == 1]; Nv = max(top, key=lambda v: v[0] + v[1])     # outline corner next to C
        edge = sum(1 for nd in Hh if dot(nd[0], Cv) == nd[1] and dot(nd[0], Nv) == nd[1]) >= 2
        out = []
        for tt in (Fr(0), T):
            Q = tuple(Cv[k] + tt * (Nv[k] - Cv[k]) for k in range(3)); s = -(Q[0] + Q[1] - Fr(1, 2)) / Q[2]
            W, act = clean(Hh + [((Fr(1), Fr(1), s), Fr(1, 2))]); out.append(f't = {tt}: s = {s} ({float(s):.3f}) -> {sig(W, act)}')
        ok &= edge and '541-2(12)' in out[0] and '640-1(14)' in out[1]
        print(f'  a = {A_}, h^2 = {H2_}: N = {tuple(str(x) for x in Nv)}, C-N an edge: {edge}; ' + '; '.join(out), flush=True)
print('FINAL ok: 10-X drawing -> 541-2(12), 10-XI drawing -> 640-1(14) at every member tested' if ok else 'FINAL FAIL')
