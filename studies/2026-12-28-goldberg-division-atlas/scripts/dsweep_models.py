"""Drawing sweep (29 Dec 2026): one file of exact models for the single-view drawing fits of every Part, so that one fitter
(dsweep_fit.py) serves all Parts. Nothing is rebuilt here: each model is read from the place that already holds it.
  Parts II-IV (and the Part III/IV rows the app shows): ~/goldberg-world-gen/goldberg-builds.json, entry 'example' (exact
    rationals at Goldberg's example member, frame turned Cartesian by the Cholesky factor of the entry's metric G); parent =
    union of the copies listed in the entry's first container (the container Goldberg names), when there is one.
  Part V: p5_drawfit.py's loader (pieces of p5_drawcheck.py, parents as p5_drawfit's WITHPARENT hook).
  Part VI: p6_drawfit.py's loader (pieces of p6_final.py, parents as its PARENT hook).
Output JSON: sym -> {"P": piece corners (floats, Cartesian), "Q": parent corners or null, "src": where from}. Edges are taken
later from the convex hull of P (and of Q), so the file holds corners only. Float output is for drawing fits only (pixels);
no claim rests on these floats. FINAL ok = every model has a 3-dimensional hull with at least 4 faces.
Usage (compute host): dsweep_models.py OUT.json BUILDS.json STUDIES_DIR [P5LEAN_DIR]. With Claude (Anthropic)."""
import sys, os, io, json, contextlib
import numpy as np
import sympy as sp
from scipy.spatial import ConvexHull
OUT, BUILDS, STUD = sys.argv[1:4]
P5LEAN = sys.argv[4] if len(sys.argv) > 4 else None
M = {}

def cart(pts, G):
    P = np.array([[float(sp.Rational(x)) for x in p] for p in pts])
    if G is None: return P
    Gm = np.array([[float(sp.Rational(x)) for x in r] for r in G]).reshape(3, 3)
    # G = L L^T (Cholesky); Cartesian x = L^T p, so the row form is P @ L; lengths: |L^T p|^2 = p^T G p
    return P @ np.linalg.cholesky(Gm)

# --- Parts II-IV from the shared build file
B = json.load(open(BUILDS))['symbols']
for s, v in B.items():
    e = v.get('exact')
    if not e: continue
    ex = e['example']; G = ex.get('G')
    P = cart(ex['corners'], G); Q = None
    if e.get('container'):
        idx = e['container'][0]['idx']; Q = cart([p for i in idx for p in ex['pieces'][i]], G)
    M[s] = dict(P=P.tolist(), Q=None if Q is None else Q.tolist(), src='goldberg-builds.json example (%s)' % v['mode'])

# --- Part VI: p6_drawfit's loader, stopped before its fit
os.environ['PARENT'] = '1'
here6 = os.path.join(STUD, '2026-12-23-goldberg-part6-decahedra', 'scripts')
src = open(os.path.join(here6, 'p6_drawfit.py')).read()
src = src[:src.index("WITHPAR = bool(")]
g6 = {'__name__': 'p6dsweep', '__file__': os.path.join(here6, 'p6_drawfit.py')}
argv0 = sys.argv; sys.argv = [argv0[0], 'none', 'none', 'none']
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'p6_drawfit.py', 'exec'), g6)
sys.argv = argv0
assert g6['G']['allok'], 'p6_final FINAL failed'
def f6(V, fr):
    P = np.array([[float(x) for x in p] for p in V]); return P @ g6['M74'].T if fr else P
for s, (V, H, Vp, Hp, fr) in g6['PIECES'].items():
    M[s] = dict(P=f6(V, fr).tolist(), Q=f6(Vp, fr).tolist(), src='p6_final.py via p6_drawfit loader')

# --- Part V: p5_drawfit's loader (needs the Part V Lean folder for the joins), stopped before it reads a page
if P5LEAN:
    os.environ['WITHPARENT'] = '1'
    here5 = os.path.join(STUD, '2026-12-23-goldberg-part5-enneahedra', 'scripts')
    src = open(os.path.join(here5, 'p5_drawfit.py')).read()
    src = src[:src.index('page = np.array(')]
    tail = open(os.path.join(here5, 'p5_drawfit.py')).read()
    tail = tail[tail.index('# parents drawn with the piece'):tail.index('_edges0 = edges')]
    g5 = {'__name__': 'p5dsweep', '__file__': os.path.join(here5, 'p5_drawfit.py')}
    sys.argv = [argv0[0], 'none', 'none', P5LEAN, os.path.join(P5LEAN, 'Challenge.lean'), os.path.join(os.environ.get('TMPDIR', '/tmp'), 'dsweep_p5out')]
    os.makedirs(sys.argv[-1], exist_ok=True)
    with contextlib.redirect_stdout(io.StringIO()):
        exec(compile(src, 'p5_drawfit.py', 'exec'), g5)
        exec(compile(tail, 'p5_drawfit.py (parents)', 'exec'), g5)
    sys.argv = argv0
    assert g5['allok'], 'p5_drawcheck FINAL failed'
    for s in g5['PIECES']:
        P, V, H = g5['_coords0'](s); Pall, _, _ = g5['coords'](s)
        Q = Pall[len(P):] if len(Pall) > len(P) else None
        M[s] = dict(P=np.asarray(P).tolist(), Q=None if Q is None else np.asarray(Q).tolist(), src='p5_drawcheck.py via p5_drawfit loader')

ok = True
for s, m in M.items():
    try:
        h = ConvexHull(np.array(m['P'])); nf = len({tuple(np.round(q, 6)) for q in h.equations})
        ok &= nf >= 4
    except Exception as ex:
        print('BAD', s, ex); ok = False
json.dump(M, open(OUT, 'w'))
print('models', len(M), ':', ' '.join(sorted(M)))
print('FINAL ok' if ok and M else 'FINAL FAIL')
