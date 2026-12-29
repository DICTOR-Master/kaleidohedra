"""Lean gaps Parts III-VI (29 Dec 2026): the 14-faced cell of the earlier rebuild (Part V scripts/attempt13.py, its own
code: layers of the full p4g orbit, odd layers moved by (t, -t)), faces classified as for region R3. With Claude (Anthropic)."""
import sys, os
from fractions import Fraction as Fr
sys.argv_saved = sys.argv[:]
HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'figs')
src = open(os.path.join(HERE, 'attempt13.py')).read()
src = src.replace("HERE = os.path.dirname(os.path.abspath(__file__))", f"HERE = {HERE!r}")
src = src[:src.index('seen = {}')]
src = src.replace("    V = polyF(act); return sig(V, act)", "    V = polyF(act); return V, act")
exec(src)
a, h2, t = (Fr(x) for x in sys.argv_saved[1:4])
V, act = cell(a, h2, (t, -t))
print(f'earlier rebuild a = {a}, h^2 = {h2}, t = {t}: {len(V)} corners, {len(act)} faces')
for nd in act:
    n, d = nd
    on = [v for v in V if dot(n, v) == d]
    # n = (2dx, 2dy, 2 k h2) in coordinates (x, y, z/h)
    if n[2] == 0: orient = 'vertical'
    elif n[0] == 0 and n[1] == 0: orient = 'horizontal'
    else: orient = f'inclined, slope^2 {(n[0] ** 2 + n[1] ** 2) / (n[2] ** 2 / h2)}'
    kind = ''
    if len(on) == 4:
        # order: the 4-cycle of shortest closed tour
        import itertools
        best = None
        for perm in itertools.permutations(on[1:]):
            cyc = [on[0]] + list(perm)
            L = [(cyc[k][0] - cyc[k - 1][0]) ** 2 + (cyc[k][1] - cyc[k - 1][1]) ** 2 + h2 * (cyc[k][2] - cyc[k - 1][2]) ** 2 for k in range(4)]
            # a convex quadrilateral's boundary: diagonals cross; choose the tour whose edges are not the diagonals (max diag sum)
            dg = ((cyc[0][0]-cyc[2][0])**2+(cyc[0][1]-cyc[2][1])**2+h2*(cyc[0][2]-cyc[2][2])**2) + ((cyc[1][0]-cyc[3][0])**2+(cyc[1][1]-cyc[3][1])**2+h2*(cyc[1][2]-cyc[3][2])**2)
            if best is None or dg > best[0]: best = (dg, L)
        s = best[1]
        kind = 'rhomb' if len(set(s)) == 1 else 'kite' if (s[0] == s[1] and s[2] == s[3]) or (s[1] == s[2] and s[3] == s[0]) else 'opposite sides equal' if (s[0] == s[2] and s[1] == s[3]) else 'other quadrilateral'
    print(f'   {len(on)}-gon: {orient} {kind}')
