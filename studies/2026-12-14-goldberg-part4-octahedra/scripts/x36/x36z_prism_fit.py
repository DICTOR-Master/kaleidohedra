"""8-XXXVI, DICTO's reading "a diagonal bottom to top slice of a sloping hexagonal prism, with a top and a bottom hexagon"
(27 Dec 2026). Goldberg's row 2024-28 forces its two hexagons to share an edge, so this reading implies a misprinted row; the
test is the drawing (1981, p. 335, scanned at 200 dpi). Candidates: every plane through two or more corners of a hexagonal
prism (as x36z_prism_slices.py: each critical plane of each corner-pair pencil and one between neighbours, both sides; exact
Fractions), keeping the 8-faced pieces with two hexagonal faces (ALL8=1: every 8-faced piece); duplicates under the prism's
symmetries removed (code + sorted squared edge lengths in the regular frame). Each candidate is fitted to the drawing with Part
V's search (any parallel view of any affine image, i.e. any slope and height; NDIR directions x 24 turns), and the best TOP get
the affine refinement and an overlay. Usage: x36z_prism_fit.py PAGE.png x0:y0:x1:y1 OUTDIR. With Claude (Anthropic)."""
import sys, os, io, contextlib, itertools, math
from fractions import Fraction as R
from collections import Counter
PAGE, BOX, OUTD = sys.argv[1:4]
HERE = os.path.dirname(os.path.abspath(__file__))
STUD = os.path.join(HERE, '..', '..', '..')
sys.path.insert(0, os.path.join(STUD, '2026-12-23-goldberg-part6-decahedra', 'scripts'))
from exact_cuts import hullH, piece, signature
import numpy as np
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def dot(a, b): return sum(x * y for x, y in zip(a, b))
BASES = {'reg': [(1, 0), (1, 1), (0, 1), (-1, 0), (-1, -1), (0, -1)],
         'cs1': [(3, 0), (2, 2), (-1, 2), (-3, 0), (-2, -2), (1, -2)],
         'cs2': [(2, 0), (1, 3), (-2, 1), (-2, 0), (-1, -3), (2, -1)],
         'ns1': [(0, 0), (4, 0), (5, 2), (3, 4), (0, 4), (-1, 2)]}
ALL8 = bool(os.environ.get('ALL8'))
def flt(p, base): return np.array([float(p[0]) - float(p[1]) / 2, float(p[1]) * 3 ** .5 / 2, float(p[2])]) if base == 'reg' else np.array([float(x) for x in p])
PIECES = {}; keys = set(); codes = Counter()
for bname, HEX in BASES.items():
    C = [(R(x), R(y), R(0)) for x, y in HEX] + [(R(x), R(y), R(1)) for x, y in HEX]; PR = hullH(C)
    for P, Q in itertools.combinations(C, 2):
        w = sub(Q, P); a = (R(1), R(0), R(0)) if (w[1] or w[2]) else (R(0), R(1), R(0)); e1 = cr(w, a); e2 = cr(w, e1); crit = []
        for Vx in C:
            r = sub(Vx, P); al, be = dot(e2, r), -dot(e1, r)
            if al == 0 and be == 0: continue
            for s in (1, -1): crit.append((math.atan2(float(s * be), float(s * al)), (s * al, s * be)))
        crit.sort(); cand = []
        for k, (th, ab) in enumerate(crit):
            cand.append(ab); th2 = crit[(k + 1) % len(crit)][0] + (2 * math.pi if k + 1 == len(crit) else 0); m = (th + th2) / 2
            if th2 - th > 1e-9: cand.append((R(math.cos(m)).limit_denominator(10 ** 6), R(math.sin(m)).limit_denominator(10 ** 6)))
        for al, be in cand:
            n = tuple(al * x + be * y for x, y in zip(e1, e2)); d = dot(n, P)
            try:
                V, F = piece(PR + [(n, d)]); nf, ne, fv = signature(V, F)
            except Exception: continue
            if nf != 8: continue
            H = hullH(V); nhex = sum(1 for nn, c in H if sum(1 for v in V if dot(nn, v) == c) == 6)
            if not ALL8 and nhex < 2: continue
            Pf = [flt(v, bname) for v in V]
            E = [(i, j) for i in range(len(V)) for j in range(i + 1, len(V)) if sum(1 for nn, c in H if dot(nn, V[i]) == c and dot(nn, V[j]) == c) >= 2]
            key = (bname, fv, tuple(sorted(round(float(((Pf[i] - Pf[j]) ** 2).sum()), 6) for i, j in E)))
            if key in keys: continue
            keys.add(key); codes[fv] += 1
            PIECES[f'{bname}~{fv}~{len(PIECES)}'] = (V, H, Pf, (bname, str(n), str(d)))
print('candidates (distinct up to symmetry):', len(PIECES), dict(codes), flush=True)
def coords(sym):
    V, H, Pf, _ = PIECES[sym]; return np.array(Pf), V, H
def edges(V, H):
    return [(i, j, None) for i in range(len(V)) for j in range(i + 1, len(V)) if sum(1 for nn, c in H if dot(nn, V[i]) == c and dot(nn, V[j]) == c) >= 2]
allok = len(PIECES) > 0
CROPS = ','.join(f'{s}:{BOX}' for s in PIECES)
fsrc = open(os.path.join(STUD, '2026-12-23-goldberg-part5-enneahedra', 'scripts', 'p5_drawfit.py')).read()
fsrc = fsrc[fsrc.index('import numpy as np'):]
fsrc = fsrc.replace("coords, edges, PIECES, allok = G['coords'], G['edges'], G['PIECES'], G['allok']\n", '')
fsrc = fsrc.replace("GG = G['G']; GC = GG['G']; hullH, polyF = G['hullH'], G['polyF']\n", '')
fsrc = fsrc.replace("PARENTS = {s: _par(s) for s in PIECES} if os.environ.get('WITHPARENT') else {}", 'PARENTS = {}')
# rank all candidates by the plain fit first; refine and draw only the best TOP
main = fsrc.index('os.makedirs(OUTD, exist_ok=True)')
head, tail = fsrc[:main], fsrc[main:]
assert 'PARENTS = {}' in head and "GG = G['G']" not in head
exec(compile(head, 'p5_drawfit.py', 'exec'))
os.makedirs(OUTD, exist_ok=True)
crop = crops[next(iter(crops))]; res = []
for k, sym in enumerate(PIECES):
    sc_, prm = fit(sym, crop); res.append((sc_, sym, prm))
    if k % 20 == 0: print(f'PROGRESS {k}/{len(PIECES)}', flush=True)
res.sort(key=lambda r: r[0])
TOP = int(os.environ.get('TOP', 8))
for sc_, sym, prm in res[:TOP]:
    AFFINE = True; CAND.clear(); fit(sym, crop); sa, pa = refine(sym, crop)
    render(sym, crop, prm, os.path.join(OUTD, f'fit-{sym.replace("~", "_")}.png'))
    if pa is not None: render_aff(sym, crop, pa, os.path.join(OUTD, f'fitaff-{sym.replace("~", "_")}.png'))
    print(f'{sym}: plain {sc_:.2f}, affine {sa:.2f}; plane {PIECES[sym][3]}', flush=True)
print('rest (plain score):', [(s, round(c, 2)) for c, s, p in res[TOP:TOP + 12]])
print('FINAL ok' if allok and len(res) == len(PIECES) else 'FINAL FAIL')
