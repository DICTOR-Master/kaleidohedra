"""Part VI (23 Dec 2026): the consolidated exact check and Figure 1 (gallery) of Goldberg's decahedra rebuilt in this study.
Purpose: for every rebuilt symbol, build the piece exactly (Fractions) from the parent and the planes that the Lean statements
use (one member of each family), compute faces, edges and the face-vertex formula, the share of the parent's volume and, for
10-XII and 10-XIII, the faces around the hexagon, and compare cell by cell with Goldberg's printed row (rows6.py, read from the
scan). Then draw one shaded solid per symbol in the house style of Parts II-IV (figs_part2_common.py of the 5 Dec study).
Parents: ten-of-diamonds and pencil cube and 12-V and the double bee-cell as in the Part IV library; 12-VI-0 as gen_bee0.py;
12-II cell12(1, 2, 1/2, 1/2, 1); the truncated octahedron |x|+|y|+|z| <= 3, |x|,|y|,|z| <= 2; 74-74 the cluster of four 7-XXVII
found by fusion.py (clusters.py). "FINAL ok" only if every cell agrees. Usage: p6_final.py [OUT.png]. With Claude (Anthropic)."""
import sys, os, itertools
from fractions import Fraction as R
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else None
sys.argv = sys.argv[:1]
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(HERE, '..', 'lean'))
from exact_cuts import piece, hullH, signature, volume, hex_border, polytope, faces
import rows6
PRINTED = {s: (f, E) for s, f, E in rows6.ROWS}

def H_of(P): return hullH([tuple(R(x) for x in p) for p in P])
TOD = H_of([(1, 0, 0), (-1, 0, 0), (0, R(1, 2), 0), (0, R(-1, 2), 0), (0, 1, 1), (0, -1, 1), (R(1, 2), 0, 1), (R(-1, 2), 0, 1)])
PEN = H_of([(a, b, c) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)] + [(0, 0, -2), (0, 0, 2)])
TRAP = H_of([(R(-3, 2), 1, -2), (R(-3, 2), 1, 2), (-1, 0, R(-29, 12)), (-1, 0, R(29, 12)), (R(-1, 2), -1, -2), (R(-1, 2), -1, 2),
             (0, -1, R(-25, 12)), (0, -1, R(25, 12)), (0, R(1, 2), R(-17, 6)), (0, R(1, 2), R(17, 6)), (0, 1, R(-11, 4)), (0, 1, R(11, 4)),
             (R(1, 2), -1, -2), (R(1, 2), -1, 2), (1, 0, R(-29, 12)), (1, 0, R(29, 12)), (R(3, 2), 1, -2), (R(3, 2), 1, 2)])
def c12(a, b, u, w, L):
    return H_of([(sa * a, sb * b, sl * L) for sa in (1, -1) for sb in (1, -1) for sl in (1, -1)] +
                [(sa * a, 0, sl * (L + w)) for sa in (1, -1) for sl in (1, -1)] + [(0, sb * b, sl * (L + u)) for sb in (1, -1) for sl in (1, -1)] +
                [(0, 0, L + u + w), (0, 0, -(L + u + w))])
C12 = c12(R(1), R(2), R(1, 2), R(1, 2), R(1))
TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + \
     [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
# the trapezo-rhombic dodecahedra (Part IV P4Bee and gen_bee0.py): the twelve neighbour planes
N12 = [p for p in set(itertools.permutations((1, -1, 0)))] + [p for p in set(itertools.permutations((-1, -1, 0)))]
N12 += [tuple(R(x) - R(2 * sum(p), 3) for x in p) for p in set(itertools.permutations((-1, -1, 0)))]
N12 = sorted(tuple(R(x) for x in n) for n in N12)
BEE = [(n, R(1)) for n in N12]
RBEE = [(n, R(1)) if sum(n) == 0 else (n, R(2, 3)) for n in N12]
def XIXcone(t):
    n0 = (-1 - 2 * t, 2 + t, t - 1); n1 = (t - 1, -1 - 2 * t, 2 + t)
    return [(tuple(-x for x in n0), 0), (n1, 0)]
XVIIIcone = [((-1, -1, 0), 0), ((0, -1, -1), 0), ((-1, 0, -1), 0)]

def cluster74():
    """74-74, the cluster of four 7-XXVII (fusion.py), its frame Gram matrix, and the half by a plane through its centre"""
    from fusion import HP, glue_all, key_of, mirror
    e = next(x for x in HP.ENTRIES if x['key'] == '7-XXVII'); G = e['G']
    P, _, _ = HP.numeric(e['build'], (R(1, 4), 1)); pts = [tuple(R(x) for x in p) for p in P.pts]
    for VU, FU, pr, img in glue_all(pts, mirror(pts, G), G):
        U = sorted(VU)
        for Q in (mirror(U, G), U):
            for VW, FW, pr2, img2 in glue_all(U, Q, G):
                F_, E_, code = key_of(VW, FW)
                if f'{E_} {code}' == '20 74-74': return sorted(VW), G
    raise Exception('74-74 not found')

# symbol: (parent name, parent H, cuts, share of the parent, member, Lean theorem)
CAT = [
 ('10-II', 'ten-of-diamonds', TOD, [], 1, 'the ten-of-diamonds (Part IV)', 'goldberg10II_fillsSpace'),
 ('10-XII', '12-VI-0', RBEE, [((1, 1, 1), 0)], R(1, 2), 'mirror plane x + y + z = 0', 'goldberg10XII_fillsSpace'),
 ('10-XIII', 'pencil cube 12-I', PEN, [((1, 0, 0), 0)], R(1, 2), 'plane x = 0 through the axis', 'goldberg10XIII_fillsSpace'),
 ('10-XIV', '12-VI-0', RBEE, [((1, 0, 2), 0)], R(1, 2), 'normal (1, 0, 2) through the 2-fold axis (-2, 1, 1)', 'goldberg10XIV_fillsSpace'),
 ('10-XV', 'double bee-cell 12-VI', BEE, [((2, 1, 3), 0)], R(1, 2), 'normal (2, 1, 3) through the 2-fold axis', 'goldberg10XV_fillsSpace'),
 ('10-XVI', 'double bee-cell 12-VI', BEE, [((1, 1, 1), 0)], R(1, 2), 'mirror plane x + y + z = 0', 'goldberg10XVI_fillsSpace'),
 ('10-XVII', 'double bee-cell 12-VI', BEE, [((1, 0, 2), 0)], R(1, 2), 'normal (1, 0, 2) through the 2-fold axis', 'goldberg10XV_fillsSpace'),
 ('10-XVIII', 'truncated octahedron', TO, XVIIIcone, R(1, 4), 'cone x + y, y + z, x + z >= 0', 'goldberg10XVIII_fillsSpace'),
 ('10-XIX', 'truncated octahedron', TO, XIXcone(R(1, 3)), R(1, 3), 'wedge t = 1/3', 'goldberg10XIX_fillsSpace'),
 ('10-XX', '12-V', TRAP, [((8, 0, 1), 0)], R(1, 2), 'normal (8, 0, 1) through the y-axis', 'goldberg10XX_fillsSpace'),
 ('10-XXI', '12-II', C12, [((3, 1, 0), 0)], R(1, 2), 'cell12(1, 2, 1/2, 1/2, 1), normal (3, 1, 0) through the axis', 'goldberg10XXI_fillsSpace'),
 ('10-XXII', 'truncated octahedron', TO, [((2, 2, -1), 0)], R(1, 2), 'normal (2, 2, -1) through two opposite edges', 'goldberg10XXII_fillsSpace'),
 ('10-XXIII', '74-74 (four 7-XXVII)', None, None, R(1, 2), 'normal (51, 0, 52) through the 2-fold axis', None),
 ('10-XXV', 'ten-of-diamonds', TOD, [((0, 0, 1), R(1, 2))], R(1, 2), 'plane z = 1/2', 'goldberg10XXV_fillsSpace'),
 ('10-XXVI', 'truncated octahedron', TO, [((0, 0, 1), 0)], R(1, 2), 'plane z = 0 through four squares', 'goldberg10XXII_fillsSpace'),
]
NAME = {'10-II': 'ten-of-diamonds', '10-XII': '1/2 of 12-VI-0 (mirror)', '10-XIII': '1/2 pencil cube', '10-XIV': '1/2 of 12-VI-0',
        '10-XV': '1/2 double bee-cell', '10-XVI': '1/2 double bee-cell (mirror)', '10-XVII': '1/2 double bee-cell',
        '10-XVIII': '1/4 truncated octahedron', '10-XIX': '1/3 truncated octahedron', '10-XX': '1/2 trapezoidal cell 12-V',
        '10-XXI': '1/2 rectangular cell 12-II', '10-XXII': '1/2 truncated octahedron', '10-XXIII': '1/2 of four 7-XXVII',
        '10-XXV': 'octagon-ten, 1/2 ten-of-diamonds', '10-XXVI': '1/2 truncated octahedron'}
BORDER = {'10-XII': [3, 3, 3, 3, 3, 3], '10-XIII': [3, 4, 3, 3, 4, 3]}   # Goldberg's text: the faces around the hexagon
from exact_cuts import cyc_eq
allok = True; drawn = []; G74 = None
for sym, pname, H0, cuts, share, member, thm in CAT:
    if H0 is None:
        V74, G74 = cluster74(); H0 = hullH(V74); V0, F0 = piece(H0)
        c = tuple(sum(p[k] for p in V0) / len(V0) for k in range(3)); n = (51, 0, 52); cuts = [(n, sum(a * b for a, b in zip(n, c)))]
    V0, F0 = piece(list(H0)); V, F = piece(list(H0) + list(cuts))
    nf, ne, fv = signature(V, F); fp, Ep = PRINTED[sym]
    sh = volume(V, F) / volume(V0, F0)
    ok = (nf, ne, fv) == (10, Ep, fp) and sh == share
    if sym in BORDER:
        hb = hex_border(V, F); okb = len(hb) == 1 and (cyc_eq(hb[0], BORDER[sym]) or cyc_eq(hb[0][::-1], BORDER[sym])); ok &= okb
    else: hb = None
    allok &= ok
    print(f'{sym}: {pname}, {member}: F{nf} E{ne} {fv}, share {sh}; printed E{Ep} {fp}, share {share}'
          f'{"; hexagon border " + str(hb) if hb else ""}; Lean {thm or "not in Lean (the tiling of 74-74 is not proved)"}  {"ok" if ok else "FAIL"}')
    drawn.append((sym, V, fp, sym == '10-XXIII'))
print(f'{len(CAT)} symbols rebuilt; every printed edge count and formula found: {allok}')
if OUT:
    sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'scripts'))
    import figs_part2_common as FC
    import numpy as np
    cells = []; CELL = 340
    meas = FC.ImageDraw.Draw(FC.Image.new('RGB', (10, 10)))
    M74 = FC.Mof(G74) if G74 is not None else None
    # 27 Dec 2026 (DICTO: reconstructions and doubtful constructions in different colours, clearly labelled), from the drawing check (p6_drawfit.py)
    KINDS = {'mismatch': ((224, 158, 152), (150, 40, 35), 'not matched to his drawing'), 'proportion': ((132, 196, 192), (20, 105, 100), 'his drawing: other proportions')}
    MARK = {'10-XIV': 'mismatch', '10-XV': 'mismatch', '10-XVII': 'mismatch', '10-XX': 'mismatch', '10-XII': 'proportion', '10-XVI': 'proportion'}
    for sym, V, fp, inframe in drawn:
        Vf = np.array([[float(x) for x in p] for p in V])
        if inframe: Vf = Vf @ M74.T
        Rv = FC.best_view(Vf); im = FC.panel([(Vf, np.array(KINDS[MARK[sym]][0]) / 255 if sym in MARK else FC.PAL[0])], Rv, size=700, pad=1.08)
        l1 = f'{NAME[sym]} · {fp}'
        lines = [l1] if meas.textlength(l1, font=FC.font(15)) <= CELL - 14 else [NAME[sym], fp]
        cells.append((im, sym, '\n'.join(lines)) + (((KINDS[MARK[sym]][2], KINDS[MARK[sym]][1]),) if sym in MARK else ()))
    note = ('One member of each construction. Not drawn: 10-I, 10-III to 10-XI, 10-XXIV (not rebuilt; Section 6).')
    FC.sheet(cells, 5, f"Goldberg's space-filling decahedra (1982), rebuilt exactly: {len(cells)} symbols", cell=CELL, lab=80, out=OUT, note=note, key=[((201, 180, 138), (80, 80, 80), "Goldberg's construction, agrees with his drawing"), KINDS['proportion'], KINDS['mismatch']])
    print('drawn', len(cells), 'to', OUT)
print('FINAL ok' if allok else 'FINAL FAIL')
