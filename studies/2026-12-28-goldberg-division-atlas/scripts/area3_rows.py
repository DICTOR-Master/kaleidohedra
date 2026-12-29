"""Area 3 Lean (29 Dec 2026): Goldberg's row of every piece as it is typed in lean/Area3*.lean. Exact (fractions; dc_lib.py).
Each piece is parent ∩ {n.z >= 0 for the listed n}, the parent with the corner list of the Lean library (truncOct: the 24
arrangements of (0, ±1, ±2); cell16: P16_points). For each: faces, edges, Goldberg formula, 1/k of the parent's volume; compared
with the printed row of goldberg-concordance.json (13-V: the row of the 1979 text, build13v.py; 6-XII: no printed formula, the
text gives 6 faces and 12 edges, and the Lean corner list of Part II is compared with the cone part). Control: a wrong normal
must give another row. The two-layer cells of 1979 (14-IV, 14-V, 14-V-0, 13-II, 13-II-0; 13-IV as the half of 14-IV): the
corner lists typed in lean/Area3Cell14.lean, Area3Layers14V.lean, Area3Layers13II.lean are read back, compared with the cell
of fa2_1979.py (half-spaces; fa_lib.Poly), and the rows compared with the rows established in area 2 (14-IV printed row;
14-V, 13-II the true rows; 13-IV the printed eight-entry row). FINAL ok when every row agrees and every control differs.
With Claude (Anthropic)."""
import json, os, sys
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dc_lib import parent, part, signature, volume6, hull_faces
HERE = os.path.dirname(os.path.abspath(__file__))
CON = json.load(open(os.path.join(HERE, '..', 'goldberg-concordance.json')))
neg = lambda n: tuple(-x for x in n)
def p7cone(a, b, c): return [(a, b, c), neg((b, c, a))]            # 0 <= (a,b,c).z and (b,c,a).z <= 0
def orbit(u): return [tuple(u[0][i] - v[i] for i in range(3)) for v in u[1:]]   # u_k.z <= u_0.z
t = Fr(1, 6)
PIECES = [  # symbol, Lean name, parent, normals (>= 0), k, printed row override
 ('12-VIII', 'area3_12VIII', 'TO', [neg((0, 1, 3))], 2, None),
 ('12-VIII', 'goldberg12VIII (1/3) (library)', 'TO', [neg((Fr(1, 3), -1, 0))], 2, None),
 ('10-XXII', 'area3_10XXII', 'TO', [neg((1, 2, 2))], 2, None),
 ('10-XXVI', 'area3_10XXVI', 'TO', [neg((0, 0, 1))], 2, None),
 ('13-V', 'area3_13V', 'P16', [neg((0, 1, -2))], 2, (27, '110227-6(10)')),
 ('12-IX', 'goldberg12IX (1/6) (library)', 'P16', p7cone(3 * t - 1, -3 * t - 1, 2), 3, None),
 ('10-VI', 'area3_10VI', 'P16', orbit([(-1, 0, 0), (0, -1, 0), (0, 0, -1), (1, 0, 0), (0, 1, 0), (0, 0, 1)]), 6, None),
 ('10-XVIII', 'area3_10XVIII', 'TO', orbit([(-1, -1, 1), (-1, 1, -1), (1, -1, -1), (1, 1, 1)]), 4, None),
 ('10-XIX', 'area3_10XIX', 'TO', p7cone(0, 1, -1), 3, None),
 ('8-XVIII', 'goldberg8XVIII (library)', 'TO', [(1, 2, -1), (-1, 1, -2), (-2, -1, -1)], 6, None),
 ('8-XIX', 'goldberg8XIX (library)', 'TO', [(0, 1, -1), (-1, 0, -1), (-1, -1, 0)], 6, None),
 ('8-XXVII', 'goldberg8XXVII (library)', 'TO', [(-3, -1, -2), (-2, -3, 1), (1, -2, 3)], 6, None),
 ('8-XXXI', 'goldberg8XXXI (library)', 'TO', [(1, 1, -2), (2, -1, -1), (1, 1, 1)], 6, None),
 ('6-XII', 'area3_6XII (truncOct ∩ XII.W)', 'TO', [(-1, 1, 0), (1, 1, 0), (0, -1, 1)], 24, (12, None)),
]
CONTROLS = [  # a wrong normal: the row must differ
 ('12-VIII', 'TO', [neg((0, 1, 2))]), ('10-XXII', 'TO', [neg((1, 1, 2))]), ('10-XXVI', 'TO', [neg((0, 1, 1))]),
 ('13-V', 'P16', [neg((0, 1, -4))]), ('10-XIX', 'TO', p7cone(1, 1, -2)), ('10-VI', 'P16', [(-1, 1, 0), (-1, -1, 0)]),
]
ok = True; PAR = {}
for name in ('TO', 'P16'):
    F, V, E = parent(name); PAR[name] = (F, volume6(F)); print(f'parent {name}: {signature(F)}, 6 x volume {volume6(F)}')
for sym, lean, par, N, k, over in PIECES:
    F, vol = PAR[par]; P = part(F, N); sig = signature(P); v = volume6(P)
    row = over if over else tuple(CON[sym]['printed'])
    f, e, form = sig.split()
    good = (int(e[1:]) == row[0]) and (row[1] is None or form == row[1]) and v * k == vol and int(f[1:]) == int(sym.split('-')[0])
    ok &= good
    print(f'  {sym:9s} {lean:34s} {sig:28s} volume 1/{k}: {v * k == vol}; printed: E{row[0]} {row[1]}  {"ok" if good else "FAIL"}')
# 6-XII: the corner list of Part II (Statement.lean, goldberg6XII) is the cone part
F, vol = PAR['TO']; P = part(F, [(-1, 1, 0), (1, 1, 0), (0, -1, 1)]); VP = sorted({v for f in P for v in f})
L = sorted(tuple(Fr(x) for x in p) for p in [(0, 0, 0), (0, 1, 2), (0, 0, 2), (1, 1, 1), (-1, 1, 1), (Fr(1, 2), Fr(1, 2), 2), (Fr(-1, 2), Fr(1, 2), 2), (0, Fr(3, 2), Fr(3, 2))])
same = VP == L; ok &= same
print(f'  6-XII: corners of truncOct ∩ W = the 8 corners of goldberg6XII (Part II): {same}')
for sym, par, N in CONTROLS:
    F, vol = PAR[par]; P = part(F, N); sig = signature(P); row = dict((s, o) for s, _, _, _, _, o in PIECES).get(sym) or tuple(CON[sym]['printed'])
    differs = sig.split()[2] != row[1]; ok &= differs
    print(f'  control {sym:9s} wrong cut {N}: {sig}  differs from the printed row: {differs}')
# ---- the two-layer cells in the hexagonal frame
import re
from fa_lib import Poly
from area3_gen_14iv import cell_H
A1 = (Fr(1, 2), Fr(0)); A2 = (Fr(0), Fr(1, 2)); BP = (Fr(1, 3), Fr(1, 3))
def lean_corners(fn, pfx):
    txt = open(os.path.join(HERE, '..', 'lean', fn)).read()
    m = re.search(r'def %sCorners : List Q3 :=\n  \[(.*)\]\n' % pfx, txt)
    return sorted(tuple(Fr(x.replace(' ', '')) for x in v.split(',')) for v in re.findall(r'!\[([^\]]*)\]', m.group(1)))
def poly(top, bot, delta, extra=()): return Poly([n + (l,) for n, l in cell_H(top, bot, delta)] + list(extra))
LAYER = [  # symbol, file, prefix, top, bot, delta, face sizes, edges, corner degrees
 ('14-IV', 'Area3Cell14.lean', 'c14', A1, A1, Fr(1), [6]*8 + [4]*6, 36, [3]*24),
 ('14-V', 'Area3Layers14V.lean', 'c14v', A1, A2, Fr(1), [6]*6 + [5]*4 + [4]*4, 36, [3]*24),
 ('14-V-0', 'Area3Layers14V.lean', 'c14v0', A1, A2, Fr(1, 4), [6]*4 + [4]*6 + [3]*4, 30, [4]*6 + [3]*12),
 ('13-II', 'Area3Layers13II.lean', 'c13ii', BP, A1, Fr(1), [6]*2 + [5]*4 + [4]*7, 30, [4]*3 + [3]*16),
 ('13-II-0', 'Area3Layers13II.lean', 'c13ii0', BP, A1, Fr(7, 24), [6]*2 + [4]*9 + [3]*2, 27, [4]*6 + [3]*10),
]
for sym, fn, pfx, top, bot, delta, sizes, E, degs in LAYER:
    P = poly(top, bot, delta); same = sorted(P.V) == lean_corners(fn, pfx)
    good = same and P.sizes() == sorted(sizes, reverse=True) and len(P.E) == E and sorted(P.deg.values()) == sorted(degs) and P.volume() == delta
    ok &= good
    print(f'  {sym:9s} {fn:22s} corners typed in Lean = cell of fa2_1979.py: {same}; {P.row()}; volume = hexagon x layer distance: {P.volume() == delta}  {"ok" if good else "FAIL"}')
P14 = poly(A1, A1, Fr(1)); H13 = poly(A1, A1, Fr(1), [(Fr(7), Fr(5), Fr(0), Fr(0))])
good = H13.sizes() == [10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3] and len(H13.E) == 33 and sorted(H13.deg.values()) == [3]*22 and 2 * H13.volume() == P14.volume()
ok &= good
print(f'  13-IV     area3_13IV (7u + 5v <= 0)    {H13.row()}; half the volume: {2 * H13.volume() == P14.volume()}  {"ok" if good else "FAIL"}')
W13 = poly(A1, A1, Fr(1), [(Fr(1), Fr(0), Fr(0), Fr(0))]); differs = W13.sizes() != [10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3]; ok &= differs
print(f'  control 13-IV wrong plane u <= 0: {W13.row()}  differs from the printed row: {differs}')
print('FINAL ok' if ok else 'FINAL FAIL')
