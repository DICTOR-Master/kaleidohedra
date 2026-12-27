"""Part V Figure 2 (26 Dec 2026): 13-I and 13-I-0 rebuilt from interlocking layers (check13b.py, halves13b.py) and their halves
9-XV, 9-XVI, 9-XIII, 9-XIV, one shaded solid each, in the true metric (z multiplied by h). House style of Figure 1 (fig_p5_gallery.py:
render_cleo renderer of figs_part2_common.py, best_view, panel, sheet with the DICTO mark, first colour tan; parents second colour).
CHECKS (exact, before drawing): each cell has Goldberg's row (13-I: F13 E32 1(10)20-1(20); 13-I-0: F13 E30 850-3(16)) and each half
his printed row (9 faces, edges, formula), the two halves of each cut with the same row.
Usage: fig_p5_13.py OUT.png. "FINAL ok" only if every drawn piece passes. With Claude (Anthropic)."""
import sys, os
from fractions import Fraction as Fr
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts'))
NS = {'__file__': os.path.join(HERE, 'attempt13b.py')}
c13 = open(os.path.join(HERE, 'check13b.py')).read()
exec(c13.split('ok = True')[0].split("A, H2 = ")[0], NS); exec(c13[c13.index('def cellVH'):c13.index('ok = True')], NS)
polyF, sig, dot = NS['polyF'], NS['sig'], NS['dot']
def clean(act):
    W = polyF(act); act = [nd for nd in act if sum(1 for v in W if dot(nd[0], v) == nd[1]) >= 3]; return polyF(act), act
CASES = [('13-I', Fr(1, 6), Fr(1, 20), 'F13 E32 1(10)20-1(20)', '1(10)20-1(20)',
          [('9-XV', (Fr(0), Fr(0), Fr(1)), Fr(0), 'F9 E21 10512-(14)', 'half by z = 0'), ('9-XVI', (Fr(1), Fr(1), Fr(0)), Fr(1, 2), 'F9 E21 630-(14)', 'half by x + y = 1/2')]),
         ('13-I-0', Fr(1, 8), Fr(1, 4), 'F13 E30 850-3(16)', '850-3(16)',
          [('9-XIII', (Fr(0), Fr(0), Fr(1)), Fr(0), 'F9 E20 10413-1(12)', 'half by z = 0'), ('9-XIV', (Fr(1), Fr(1), Fr(0)), Fr(1, 2), 'F9 E19 513-2(10)', 'half by x + y = 1/2')])]
from figs_part2_common import *
allok = True; cells = []; CELL = 300
# 27 Dec 2026 (DICTO: reconstructions and doubtful constructions in different colours, clearly labelled): Goldberg gives 13-I and 13-I-0
# only by two top views without measures, so all six solids are built from his drawings: green (parents paler), each labelled.
GREEN, PALEGREEN, INK = np.array([162, 198, 152]) / 255, np.array([196, 222, 188]) / 255, (45, 105, 45)
def draw(V, h, col, sym, label):
    Vf = np.array([[float(p[0]), float(p[1]), float(p[2]) * h] for p in V])
    Rv = best_view(Vf); im = panel([(Vf, col)], Rv, size=700, pad=1.08); cells.append((im, sym, label, ('built from his drawing', INK)))
for sym, A, H2, want, form, halves in CASES:
    V, Hh = NS['cellVH']((A, Fr(1, 2) - A, Fr(0)), A, H2); s = sig(V, Hh); ok = s == want; allok &= ok
    print(sym, s, 'Goldberg', want, 'ok' if ok else 'FAIL', flush=True)
    h = float(H2) ** 0.5
    if ok: draw(V, h, PALEGREEN, sym, f'parent · {form}')
    for hs, n, d, hw, how in halves:
        W, act = clean(Hh + [(n, d)]); W2, act2 = clean(Hh + [(tuple(-c for c in n), -d)])
        s1, s2 = sig(W, act), sig(W2, act2); ok = s1 == hw and s2 == hw; allok &= ok
        print('  ', hs, s1, '| other half', s2, 'Goldberg', hw, 'ok' if ok else 'FAIL', flush=True)
        if ok: draw(W, h, GREEN, hs, f'{how} · {hw.split()[2]}')
note = 'Coordinates (x, y, z): the solids of the Lean entry with z multiplied by h (13-I: h² = 1/20; 13-I-0: h² = 1/4).'
sheet(cells, 3, "13-I, 13-I-0 and their halves 9-XIII to 9-XVI", cell=CELL, lab=80, out=OUT, note=note, key=[((196, 222, 188), INK, 'parent, built from his top views'), ((162, 198, 152), INK, 'half, built from his top views')])
print('drawn', len(cells), 'of 6'); print('FINAL ok' if allok and len(cells) == 6 else 'FINAL FAIL')
