"""Part IV Figure 1 (18 Dec 2026): gallery card of the octahedra of Goldberg's 1981 table rebuilt exactly in this study, one shaded
solid per symbol (one member of its construction, corners from octahedra_cat.py, which takes each construction from the exact
script that checks that symbol), labelled with Goldberg's numeral, a short name and his face-vertex formula. House style of Parts
II and III (figs_part2_common.py: render_cleo renderer, best_view, panel, sheet with the DICTO mark, first colour tan).
CHECKS (exact, before drawing): for every drawn piece, every corner returned is a vertex, the piece has 8 faces, and its number of
edges and its face-vertex formula equal Goldberg's printed ones, read from the symbol table of the study's README.md; the one text
point followed instead is 8-I-1-0 (named in Goldberg's Section 2, no table row; the README records 17 edges, 2042-1(10)). Also: the
hexagons of 8-I, 8-II, 8-III are convex and meet the conditions of their family (type 1; type 2 and not 1; type 3 and not 1).
One line per symbol; "FINAL ok" only if every check passes. Not drawn: 8-XXXVI (not found), 8-I-2-0 (a heptahedron).
23 Dec: 8-I, 8-II, 8-III and the halves 8-II-s, 8-III-s, 8-II-s-0, 8-III-s-0 (exact_hexprisms.py) added: forty-nine. 26 Dec: 8-XXX, rebuilt from Goldberg's drawing (x30_build.py; z9 = -3/4), added: fifty; it is checked
in the rational frame (x/L, y/sqrt3, z), an affine image with the same faces and incidences, and drawn at L = 3 in true shape. Usage: fig_p4_gallery.py OUT.png [README.md]. With Claude (Anthropic)."""
import sys, os, itertools, re
from fractions import Fraction as Fr
from collections import Counter
OUT = sys.argv[1]; README = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'README.md')
sys.argv = sys.argv[:1]
from figs_part2_common import *
import octahedra_cat as C

# Goldberg's printed numbers from the README symbol table
GOLD = {}
for line in open(README):
    if not line.startswith('| 8-'): continue
    cells = [c.strip() for c in line.strip().strip('|').split('|')]
    syms = [s.strip() for s in cells[0].split(',')]
    base = syms[0]; syms = [s if s.startswith('8-') else base.rsplit('-', 1)[0] + s for s in syms]
    E = [e.strip() for e in cells[3].split(',')]; fv = [f.strip() for f in cells[4].split(',')]
    for i, s in enumerate(syms):
        if fv[0]: GOLD[s] = (int(E[i if len(E) > 1 else 0]), fv[i if len(fv) > 1 else 0])
TEXT = {'8-I-1-0': (17, '2042-1(10)')}     # README: text only (Section 2), rebuilt exactly with 17 edges, 2042-1(10)

def sgn(x): return x.sign() if hasattr(x, 'sign') else (x > 0) - (x < 0)
def dot(a, b): return sum((x * y for x, y in zip(a, b)), 0)
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def combin(P):
    """faces of the hull of P (index sets), whether every point is a vertex (on >= 3 faces), and the signature as in exact_parts.py"""
    Fs = set()
    for i, j, k in itertools.combinations(range(len(P)), 3):
        n = cross(sub(P[j], P[i]), sub(P[k], P[i]))
        if all(sgn(x) == 0 for x in n): continue
        d = dot(n, P[i]); s = {sgn(dot(n, p) - d) for p in P} - {0}
        if len(s) <= 1: Fs.add(frozenset(m for m, p in enumerate(P) if sgn(dot(n, p) - d) == 0))
    Fs = list(Fs); allv = all(sum(1 for f in Fs if m in f) >= 3 for m in range(len(P)))
    E = {frozenset(e) for f in Fs for e in itertools.combinations(f, 2) if sum(1 for g in Fs if set(e) <= g) == 2}
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in Fs); dg = Counter(deg.values())
    fmt = lambda Cn: ''.join(str(Cn[k]) if Cn[k] < 10 else f'({Cn[k]})' for k in range(max(Cn), 2, -1))
    return len(Fs), len(E), f'{fmt(fs)}-{fmt(dg)}', allv

NAME = {'8-I': 'right prism, hexagon type 1', '8-II': 'right prism, hexagon type 2', '8-III': 'right prism, hexagon type 3',
        '8-I-s': 'truncated hexagonal prism', '8-I-s-0': '8-I-s, shortest edge zero', '8-II-s': '1/2 symmetric 8-II', '8-II-s-0': '8-II-s, shortest edge zero', '8-III-s': '1/2 symmetric 8-III', '8-III-s-0': '8-III-s, shortest edge zero', '8-I-1': '1/6 of the sliced column',
        '8-I-2': '1/3 of the sliced column', '8-I-1-0': '8-I-1, shortest edge zero', '8-IV': '1/2 symmetric hexagonal prism',
        '8-V': 'stretched square bipyramid', '8-VI': 'gabled rhombohedron', '8-VI-0': 'fused triangular prisms',
        '8-VII-1': '1/2 capped cube (7-cube star)', '8-VII-2': '1/2 capped cube (13-cube star)', '8-VII-3': '1/2 capped cube (half-cube star)',
        '8-VIII': '1/2 double bee-cell', '8-IX': '1/2 rectangular cell 12-II', '8-X': '1/4 ten-of-diamonds', '8-XI': '1/4 ten-of-diamonds',
        '8-XII': '1/4 pencil cube', '8-XIII': '1/4 rhombic dodecahedron', '8-XIV': '1/3 triangular-prism cell 13-III',
        '8-XV': '1/4 square honeycomb cell', '8-XVI': '1/4 square honeycomb cell', '8-XVII': '1/4 square honeycomb cell',
        '8-XVIII': '1/6 truncated octahedron', '8-XIX': '1/6 truncated octahedron', '8-XXXI': '1/6 truncated octahedron',
        '8-XX': '1/2 trapezoidal cell 12-V', '8-XXI': 'join of two 7-XXVII', '8-XXII': 'join of two 7-XXVIII', '8-XXIII': 'join of two 7-XXIX',
        '8-XXI-1': 'join of two 7-XXVII + prism', '8-XXII-1': 'join of two 7-XXVIII + prism', '8-XXIII-1': 'join of two 7-XXIX + prism',
        '8-XXIV': '1/8 square prism (sliced 7-XXVII)', '8-XXV': '1/12 hexagonal prism (sliced 7-XXVIII)', '8-XXVI': '1/6 triangular prism (sliced 7-XXIX)',
        '8-XXVII': '1/6 truncated octahedron', '8-XXVII-0': '8-XXVII, bottom prism removed', '8-XXVIII': '1/2 symmetric pentagonal prism',
        '8-XXIX': '1/2 of 8-V', '8-XXXII': '1/12 of 16-I', '8-XXXIII': '1/4 of 16-I', '8-XXXIV': '1/4 of 16-I', '8-XXXV': '1/2 pencil cube', '8-XXX': '1/4 hexagonal prism (column)'}
NOTE = {'8-I-1-0': 'named in the text; no table row', '8-XI': 'Goldberg\'s text says 1/2', '8-VI-0': 'by his Section 6 (fusion)'}

allok = True
for name, P, want in (('8-I', C.HEX1, lambda t: 1 in t), ('8-II', C.HEX2, lambda t: 2 in t and 1 not in t), ('8-III', C.HEX3, lambda t: 3 in t and 1 not in t)):
    cv, t = C.hexagon_types(P); ok = cv and want(t); allok &= ok
    print(f'{name} hexagon: convex {cv}, families {sorted(t)}  {"ok" if ok else "FAIL"}')
cells = []; CELL = 340
meas = ImageDraw.Draw(Image.new('RGB', (10, 10)))
DROP = {'8-I-1-0'}   # 23 Dec: the gallery shows the paper's forty-nine rebuilt symbols (8-I to 8-III and the -s halves added)
# the halves 8-II-s, 8-III-s and their -0 forms, as checked in exact_hexprisms.py (symmetric members, prism |z| <= 1, plane z = m s
# through the 2-fold axis, m half the critical slope or the critical slope)
_hx = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'exact_hexprisms.py')).read(); _g = {'__name__': 'hx', '__file__': 'exact_hexprisms.py'}
exec(_hx[:_hx.index('res = []')], _g)
def _half(Hx, crit):
    if _g['area2'](Hx).sign() < 0: Hx = Hx[::-1]
    q = _g['q']; p0, d = _g['mirror_line'](Hx); HP = _g['prism_H'](Hx, 1)
    nrm = (-d[1], d[0]); s_of = lambda p: nrm[0] * (p[0] - p0[0]) + nrm[1] * (p[1] - p0[1])
    mcrit = q(1) / max((s_of(p) for p in Hx), key=float); m = mcrit if crit else mcrit / 2
    cut = ((-m * nrm[0], -m * nrm[1], _g['Q3'](1)), -m * (nrm[0] * p0[0] + nrm[1] * p0[1]))
    return sorted(_g['polytope'](HP + [cut]), key=lambda v: tuple(float(x) for x in v))
_H2s = [_g['P'](*p) for p in [(Fr(-39, 50), Fr(24, 25)), (Fr(-9, 50), Fr(44, 25)), (Fr(9, 50), Fr(44, 25)), (Fr(39, 50), Fr(24, 25)), (Fr(1, 2), 0), (Fr(-1, 2), 0)]]
_Q = _g['Q3']; _H3s = [(_Q(Fr(-1, 4)), _Q(0, Fr(3, 4))), (_Q(0), _Q(0)), (_Q(Fr(5, 4)), _Q(0, Fr(-1, 4))), (_Q(2), _Q(0)), (_Q(2), _Q(0, Fr(1, 2))), (_Q(1), _Q(0, 1))]
HALVES = [('8-II-s', lambda: _half(_H2s, False)), ('8-II-s-0', lambda: _half(_H2s, True)), ('8-III-s', lambda: _half(_H3s, False)), ('8-III-s-0', lambda: _half(_H3s, True))]
CAT = [(s_, f_) for s_, f_ in C.CAT if s_ not in DROP]
_i = [s_ for s_, _ in CAT].index('8-I-s-0') + 1
CAT = CAT[:_i] + HALVES + CAT[_i:]
X30 = [(0,0,-1), (1,0,-1), (0,0,Fr(-3,4)), (1,0,Fr(-3,4)), (0,Fr(1,4),Fr(-3,4)), (1,Fr(1,4),Fr(-3,4)),
       (Fr(1,12),Fr(1,2),Fr(-1,2)), (Fr(11,12),Fr(1,2),Fr(-1,2)), (Fr(5,12),Fr(1,2),Fr(1,2)), (Fr(7,12),Fr(1,2),Fr(1,2)),
       (Fr(1,2),0,Fr(3,4)), (Fr(1,2),Fr(1,4),Fr(3,4))]
X30 = [tuple(Fr(v) for v in p) for p in X30]
_j = [s_ for s_, _ in CAT].index('8-XXIX') + 1
CAT = CAT[:_j] + [('8-XXX', lambda: X30)] + CAT[_j:]
DRAWMAP = {'8-XXX': np.diag([3.0, np.sqrt(3), 1.0])}   # frame (x/L, y/sqrt3, z) -> true shape at L = 3
C.MEMBER.update({'8-XXX': 'z9 = -3/4 (drawing), frame x/L, y/sqrt3', '8-II-s': 'symmetric 8-II, cos t = 3/5, half slope', '8-II-s-0': 'critical slope', '8-III-s': 'symmetric 8-III, half slope', '8-III-s-0': 'critical slope'})
# 27 Dec 2026 (DICTO: reconstructions and doubtful constructions in different colours, clearly labelled)
KINDS = {'recon': ((150, 176, 212), (40, 70, 130), 'our reconstruction'), 'drawing': ((162, 198, 152), (45, 105, 45), 'built from his drawing')}
MARK = {'8-XXX': 'drawing', '8-XIV': 'recon'}   # 8-XIV: a third of 13-III, whose construction is ours (Proposition 4)
for sym, fn in CAT:
    P = fn(); nf, ne, fv, allv = combin(P)
    E0, fv0 = TEXT.get(sym) or GOLD.get(sym, (None, None))
    ok = allv and nf == 8 and ne == E0 and fv == fv0; allok &= ok
    print(f'{sym} ({C.MEMBER[sym]}): {len(P)} corners, all vertices {allv}; F{nf} E{ne} {fv}; Goldberg E{E0} {fv0}'
          f'{" (text point)" if sym in TEXT else ""}  {"ok" if ok else "FAIL"}', flush=True)
    if not ok: continue
    V = np.array([[float(x) for x in p] for p in P])
    if sym in DRAWMAP: V = V @ DRAWMAP[sym]
    Rv = best_view(V); im = panel([(V, np.array(KINDS[MARK[sym]][0]) / 255 if sym in MARK else PAL[0])], Rv, size=700, pad=1.08)
    l1 = f'{NAME[sym]} · {fv0}'
    lines = [l1] if meas.textlength(l1, font=font(15)) <= CELL - 14 else [NAME[sym], fv0]
    if sym in NOTE: lines = [l1, NOTE[sym]] if len(lines) == 1 else [NAME[sym], fv0 + ' · ' + NOTE[sym]]
    for ln in lines:
        if meas.textlength(ln, font=font(15)) > CELL - 10: print('  label too wide:', ln)
    cells.append((im, sym, '\n'.join(lines)) + (((KINDS[MARK[sym]][2], KINDS[MARK[sym]][1]),) if sym in MARK else ()))
note = ('One member of each exact construction. Not drawn: 8-XXXVI (not found); 8-I-1-0 and 8-I-2-0 (no table rows; Figure 7).')
KEY = [((201, 180, 138), (80, 80, 80), "Goldberg's construction")] + [KINDS[k] for k in ('drawing', 'recon')]
sheet(cells, 8, f"Goldberg's space-filling octahedra (1981), rebuilt exactly: {len(cells)} symbols", cell=CELL, lab=80, out=OUT, note=note, key=KEY)
print(f'drawn {len(cells)} of {len(CAT)}')
print('FINAL ok' if allok and len(cells) == len(CAT) == 50 else 'FINAL FAIL')
