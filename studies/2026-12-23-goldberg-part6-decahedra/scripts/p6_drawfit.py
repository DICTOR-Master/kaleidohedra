"""Part VI drawing recheck (27 Dec 2026): fit each rebuilt decahedron to Goldberg's drawing (Structural Topology 7, 1982,
pp. 42-44, scanned at 200 dpi) by searching the viewing direction, with the same search, score and affine refinement as Part V's
p5_drawfit.py (parallel views along N directions x 24 turns, symmetric chamfer distance in percent of the drawing's size; AFFINE=1
adds the refinement). Pieces: p6_final.py (exact, every printed row checked there; its FINAL line gates this one). PARENT=1 adds
the parent's edges (same frame) for the drawings in which he shows the parent dashed. Usage: p6_drawfit.py PAGE.png CROPS OUTDIR
with CROPS = sym:x0:y0:x1:y1,... in the page's pixels. With Claude (Anthropic)."""
import sys, os, io, contextlib
PAGE, CROPS, OUTD = sys.argv[1:4]
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'p6_final.py')).read(); src = src[:src.index('if OUT:')]
# MEMBER='old=>new;...': another member of a family, by replacing its parameter in p6_final's catalogue (e.g. the 10-XIX wedge
# 'XIXcone(R(1, 3))=>XIXcone(R(1, 2))'); p6_final's row check still runs on it, and its FINAL gates this run
for _r in filter(None, os.environ.get('MEMBER', '').split(';')):
    _o, _n = _r.split('=>'); assert src.count(_o) == 1, _o; src = src.replace(_o, _n)
G = {'__name__': 'p6', '__file__': os.path.join(HERE, 'p6_final.py')}
sys.argv = sys.argv[:1]
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'p6_final.py', 'exec'), G)
import numpy as np
hullH, piece = G['hullH'], G['piece']
M74 = np.linalg.cholesky(np.array([[float(x) for x in r] for r in G['G74']])).T    # frame of 74-74 to Cartesian (as figs_part2_common.Mof)
PAR = {sym: (H0 if H0 is not None else hullH(G['cluster74']()[0])) for sym, pname, H0, cuts, share, member, thm in G['CAT']}
PIECES = {}
for sym, V, fp, inframe in G['drawn']:
    Vp, _ = piece(list(PAR[sym]))
    PIECES[sym] = (V, hullH(V), Vp, hullH(Vp), inframe)
WITHPAR = bool(os.environ.get('PARENT'))
def _f(V, inframe):
    P = np.array([[float(x) for x in p] for p in V]); return P @ M74.T if inframe else P
def coords(sym):
    V, H, Vp, Hp, fr = PIECES[sym]
    if not WITHPAR: return _f(V, fr), V, H
    return np.vstack([_f(V, fr), _f(Vp, fr)]), (V, Vp), (H, Hp)
def _edges(V, H):
    E = []
    for i in range(len(V)):
        for j in range(i + 1, len(V)):
            fs = [k for k, (n, d) in enumerate(H) if sum(a * b for a, b in zip(n, V[i])) == d and sum(a * b for a, b in zip(n, V[j])) == d]
            if len(fs) >= 2: E.append((i, j, fs[:2]))
    return E
def edges(V, H):
    if isinstance(V, tuple):
        n = len(V[0]); return _edges(V[0], H[0]) + [(i + n, j + n, f) for i, j, f in _edges(V[1], H[1])]
    return _edges(V, H)
allok = G['allok']
# the search, score, refinement and drawing: Part V's code from its first numpy import on, with its piece hooks replaced by ours
fsrc = open(os.path.join(HERE, '..', '..', '2026-12-23-goldberg-part5-enneahedra', 'scripts', 'p5_drawfit.py')).read()
fsrc = fsrc[fsrc.index('import numpy as np'):]
fsrc = fsrc.replace("coords, edges, PIECES, allok = G['coords'], G['edges'], G['PIECES'], G['allok']\n", '')
fsrc = fsrc.replace("PARENTS = {s: _par(s) for s in PIECES} if os.environ.get('WITHPARENT') else {}", 'PARENTS = {}')
fsrc = fsrc.replace("GG = G['G']; GC = GG['G']; hullH, polyF = G['hullH'], G['polyF']\n", '')    # Part V's parent library: not used
# targeted views: DIRPLANE=a,b,c searches 720 directions in the plane normal to (a,b,c) (a plane seen edge-on);
# DIRSET=x,y,z;x,y,z;... searches only the given directions (both senses)
fsrc = fsrc.replace("DIRS = fib(int(os.environ.get('NDIR', 1000)))", '''DIRS = fib(int(os.environ.get('NDIR', 1000)))
if os.environ.get('DIRPLANE'):
    _n = np.array([float(x) for x in os.environ['DIRPLANE'].split(',')]); _n /= np.linalg.norm(_n)
    _u = np.cross(_n, [1.0, 0, 0] if abs(_n[0]) < 0.9 else [0, 1.0, 0]); _u /= np.linalg.norm(_u); _w = np.cross(_n, _u)
    DIRS = np.array([np.cos(t) * _u + np.sin(t) * _w for t in np.radians(np.arange(0, 360, 0.5))])
if os.environ.get('DIRSET'):
    DIRS = np.array([[float(x) for x in v.split(',')] for v in os.environ['DIRSET'].split(';')]); DIRS = DIRS / np.linalg.norm(DIRS, axis=1)[:, None]
    DIRS = np.vstack([DIRS, -DIRS])''')
assert 'DIRPLANE' in fsrc
# VISIBLE=1: for drawings of an opaque solid (no dashed lines) only the edges seen from the viewer (at +d) are fitted and drawn:
# an edge is seen when one of its two faces (outward normal n, n.x <= c) has n.d > 0
VIS = bool(os.environ.get('VISIBLE'))
def _seen(sym, d):
    V, H, Vp, Hp, fr = PIECES[sym]; E = _edges(V, H); P = _f(V, fr)
    Nf = np.array([[float(x) for x in n] for n, c in H]); Nf = Nf @ np.linalg.inv(M74) if fr else Nf    # normals in the drawn frame
    return P, [e for e in E if max(Nf[e[2][0]] @ d, Nf[e[2][1]] @ d) > 1e-9]
def samples_vis(sym, d, k=24):
    P, E = _seen(sym, d); t = np.linspace(0, 1, k)[:, None]
    return np.concatenate([P[i] * (1 - t) + P[j] * t for i, j, f in E]), P
fsrc = fsrc.replace("    for d in DIRS:\n", "    for d in DIRS:\n        if VIS: S, P = samples_vis(sym, d)\n", 1)
fsrc = fsrc.replace("        bx, by = basis(d); R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])\n",
                    "        bx, by = basis(d); R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])\n        if VIS: S, P = samples_vis(sym, d)\n", 1)
fsrc = fsrc.replace("P0, V, H = coords(sym); E = edges(V, H); q", "P0, V, H = coords(sym); E = _seen(sym, d)[1] if VIS else edges(V, H); q")
fsrc = fsrc.replace("P0, V, H = coords(sym); P0 = P0 * np.array([1, 1, STRETCH]); E = edges(V, H)", "P0, V, H = coords(sym); P0 = P0 * np.array([1, 1, STRETCH]); E = _seen(sym, d)[1] if VIS else edges(V, H)")
assert fsrc.count('if VIS: S, P') == 2 and fsrc.count('_seen(sym, d)[1] if VIS') == 2
assert 'PARENTS = {}' in fsrc and "GG = G['G']" not in fsrc and "G['coords']" not in fsrc
exec(compile(fsrc, 'p5_drawfit.py', 'exec'))
