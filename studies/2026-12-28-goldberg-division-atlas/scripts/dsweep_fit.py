"""Drawing sweep (29 Dec 2026): single-view drawing fit of an exact model AND a wrong model on the same crop of Goldberg's page.
Method, not new: the corner pose solver of Part VII (p7_cornerpose.single_view_starts / single_view_fit, Powell on the symmetric
chamfer in px), exactly as Part VI's p6_recover1.py `real` mode uses it (corners found on the ink closed by CP_CLOSE px so dashed
lines join; the score uses the ink as drawn). That solver recovered 24 of 24 known single views (p6rec1v, p6rec1o) and rejected
every wrong model; p6_drawfit's grid search did not, so it is not used. The model is rigid (rotation, one scale, offset): no
affine freedom, no shape freedom, so a fit cannot be bought with free parameters (no margin stacking).
Rows: DRAW:x0:y0:x1:y1:OWN:WRONG[:flags], comma-separated; flags 'p' = add the parent's hull edges (drawings that show the parent
dashed) to both models, 'v' = visible edges only (opaque drawings). The wrong model is fitted to the same crop with the same
settings. Output per row: own px, wrong px, margin, overlays OUT/own-DRAW.png and OUT/wrong-DRAW-WRONG.png (grey = Goldberg's
ink, red = model). No verdict is printed: a MATCH needs own < wrong by a clear margin AND the overlay read line for line.
Usage (compute host): dsweep_fit.py MODELS.json PAGE.png ROWS OUTDIR. Env CP_* as p7_cornerpose, KEEP (default 4),
JOB_DEADLINE (unix time; rows not started are reported as PARTIAL). FINAL ok = every row ran. With Claude (Anthropic)."""
import sys, os, json, time
import numpy as np
from PIL import Image
from scipy.spatial import ConvexHull
from scipy.ndimage import binary_closing
MODELS, PAGE, ROWS, OUT = sys.argv[1:5]
HERE = os.path.dirname(os.path.abspath(__file__))
P7 = os.path.join(HERE, '..', '..', '2026-12-27-goldberg-part7-dodecahedra', 'scripts', 'p7_cornerpose.py')
os.environ['CP_SINGLE'] = '1'
exec(open(P7).read())
M = json.load(open(MODELS)); os.makedirs(OUT, exist_ok=True)
page = np.array(Image.open(PAGE).convert('L')) < 128
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None

def hull_edges(P, off=0):
    """Edges of the convex hull of P (indices + off) and, per edge, the outward normals of its two faces."""
    h = ConvexHull(P); planes = {}
    for eq in h.equations:
        k = tuple(np.round(eq / np.linalg.norm(eq[:3]), 6)); planes[k] = eq[:3] / np.linalg.norm(eq[:3])
    pl = list(planes.items()); scale = np.ptp(P, 0).max()
    on = [[i for i in h.vertices if abs(P[i] @ n + k[3]) < 1e-6 * scale + 1e-9] for k, n in pl]
    E, EN = [], []
    vs = sorted(h.vertices)
    for a in range(len(vs)):
        for b in range(a + 1, len(vs)):
            i, j = vs[a], vs[b]; fs = [f for f in range(len(pl)) if i in on[f] and j in on[f]]
            if len(fs) < 2: continue
            # skip a pair spanning a third corner on the same line (keep the short edges only)
            if any(k_ not in (i, j) and np.linalg.norm(np.cross(P[j] - P[i], P[k_] - P[i])) < 1e-6 * scale ** 2
                   and 0 < (P[k_] - P[i]) @ (P[j] - P[i]) < (P[j] - P[i]) @ (P[j] - P[i]) for k_ in vs): continue
            E.append((i + off, j + off)); EN.append((pl[fs[0]][1], pl[fs[1]][1]))
    return E, EN

def model(sym, parent, visible):
    P = np.array(M[sym]['P'], float); E, EN = hull_edges(P)
    if parent:
        Q = M[sym].get('Q')
        assert Q, f'{sym}: no parent in the model file'
        Q = np.array(Q, float); E2, EN2 = hull_edges(Q, len(P)); P = np.vstack([P, Q]); E += E2; EN += EN2
    P = P - P.mean(0)
    return P, E, (EN if visible else None)

def fit(ink, sym, parent, visible):
    V, E, EN = model(sym, parent, visible); k_ = int(os.environ.get('CP_CLOSE', 2))
    D2 = binary_closing(np.pad(ink, k_ + 1), iterations=k_)[k_ + 1:-k_ - 1, k_ + 1:-k_ - 1] if k_ else ink
    C, L = extract_corners(D2)
    st = single_view_starts(ink, V, E, EN, C=C, L=L)
    px, y = single_view_fit(ink, V, E, EN, starts=st, keep=int(os.environ.get('KEEP', 4)))
    return px, y, (V, E, EN), len(C)

def overlay(ink, mdl, y, path):
    V, E, EN = mdl; Rr = sv_render(ink.shape, V, E, EN, y)
    im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
    Image.fromarray(im).resize((ink.shape[1] * 2, ink.shape[0] * 2), Image.NEAREST).save(path)

nrow = 0; nok = 0; partial = False
for row in ROWS.split(','):
    f = row.split(':'); draw, (x0, y0, x1, y1), own, wrong = f[0], map(int, f[1:5]), f[5], f[6]; fl = f[7] if len(f) > 7 else ''
    nrow += 1
    if DEADLINE and time.time() > DEADLINE: partial = True; print(f'SKIP {draw}: deadline'); continue
    ink = page[y0:y1, x0:x1]; ys, xs = np.nonzero(ink)
    if len(ys) < 50: print(f'ROW {draw}: crop holds no drawing ({len(ys)} ink px)'); continue
    ink = ink[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    t0 = time.time(); res = {}
    for tag, sym in (('own', own), ('wrong', wrong)):
        px, y, mdl, nc = fit(ink, sym, 'p' in fl, 'v' in fl)
        res[tag] = px
        if y is not None:
            overlay(ink, mdl, y, os.path.join(OUT, f'own-{draw}.png' if tag == 'own' else f'wrong-{draw}-{wrong}.png'))
    print(f'ROW {draw} ({ink.shape[1]}x{ink.shape[0]} px, {nc} corners, flags "{fl}"): own {own} {res["own"]:.2f} px; '
          f'wrong {wrong} {res["wrong"]:.2f} px; margin {res["wrong"] - res["own"]:+.2f} px ({time.time() - t0:.0f} s)', flush=True)
    print(f'BEST {draw}: own {res["own"]:.2f} wrong {res["wrong"]:.2f}', flush=True)
    nok += res['own'] < 1e3
if partial: print('PARTIAL deadline reached')
print('FINAL ok' if nok == nrow and not partial else 'FINAL FAIL' + (' (PARTIAL)' if partial else ' (a row did not fit)'))
