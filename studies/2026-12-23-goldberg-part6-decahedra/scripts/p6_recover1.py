"""Part VI (29 Dec 2026): SINGLE-VIEW RECOVERY TEST, the one-view twin of Part VII's p7_recover.py. Four Part VI drawings were left
"not matched" by p6_drawfit.py's view search (10-XIV, 10-XV, 10-XVII with parents dashed, PARENT=1; 10-XX opaque, VISIBLE=1). A
"not matched" means something only if the search can find a drawing whose answer is known. So: draw a p6_final.py piece ourselves,
the way p6_drawfit draws it (parallel view along a direction d, in-plane turn, all edges or the seen edges, parent's edges with
PARENT=1, 2 px lines, cropped to the ink), at a RANDOM direction (uniform on the sphere) and turn, drawing size 200-320 px (his
crops at 200 dpi are 134-330 px); then recover it twice on the same drawing:
  search  = p6_drawfit's own fit() (NDIR directions x 24 turns, scaled to the bounding box; its code, unchanged),
  corners = p7_cornerpose.single_view_fit (pose from drawn corners paired with the model's, then Powell on the chamfer).
Both answers are scored the same way: mean symmetric distance in px between the drawing and the answer's 2 px edges.
Recovered = below 1.5 px (as in p7_recover). Trial 0 is the control: its truth is one of the search's own grid views (and is added
to the corner starts); it must be recovered by both. DRAWN:FITTED (e.g. 10-XVII:10-XIV) draws with one piece and fits another:
every such trial must stay at or above 1.5 px (REJECTED). p6_final's FINAL gates the run (allok).
Use: [PARENT=1|VISIBLE=1] p6_recover1.py SYM[,SYM] NTRIALS SEED. Honours JOB_DEADLINE (BEST/PROGRESS lines, PARTIAL).
Refit of real drawings (only after the recovery run passes): [PARENT=1|VISIBLE=1] p6_recover1.py real PAGE.png CROPS OUTDIR, CROPS
as for p6_drawfit; prints each drawing's corner fit in px and in p6_drawfit's percent, and writes overlays corner-SYM.png (to be read
one by one; the corners are found on the ink closed by CP_CLOSE px so that dashed lines join; the score uses the ink as drawn).
With Claude (Anthropic)."""
import sys, os, time
REAL = sys.argv[1] == 'real'
if REAL: RPAGE, RCROPS, ROUT = sys.argv[2:5]; syms, ntr, seed = [], 0, 0
else: syms = sys.argv[1].split(','); ntr = int(sys.argv[2]); seed = int(sys.argv[3])
HERE = os.path.dirname(os.path.abspath(__file__))
SCR = os.environ.get('TMPDIR', '/tmp'); DUMMY = os.path.join(SCR, f'p6rec_dummy_{os.getpid()}.png')
from PIL import Image
import numpy as np
im = np.full((20, 20), 255, np.uint8); im[5:15, 10] = 0
if sys.argv[1] != 'real': Image.fromarray(im).save(DUMMY)
sys.argv = [sys.argv[0], RPAGE, RCROPS, ROUT] if REAL else [sys.argv[0], DUMMY, 'X:0:0:20:20', os.path.join(SCR, 'p6rec_out')]
# p6_drawfit as it is, but stopped before its loop over the page's crops (its fit, render geometry and pieces are what we test)
psrc = open(os.path.join(HERE, 'p6_drawfit.py')).read()
tail = "exec(compile(fsrc, 'p5_drawfit.py', 'exec'))"; assert psrc.rstrip().endswith(tail)
psrc = psrc.rstrip()[:-len(tail)] + "fsrc = fsrc[:fsrc.index('os.makedirs(OUTD')]\n" + tail + '\n'
exec(compile(psrc, 'p6_drawfit.py', 'exec'))
if not REAL: os.remove(DUMMY)
os.environ['CP_SINGLE'] = '1'
_fit_search = fit
exec(open(os.path.join(HERE, '..', '..', '2026-12-27-goldberg-part7-dodecahedra', 'scripts', 'p7_cornerpose.py')).read())
fit = _fit_search
from scipy.ndimage import distance_transform_edt as edt
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None
rng = np.random.default_rng(seed)

def model(sym, d=None):
    """Corners (drawn frame), edges, and for VISIBLE the face normals of each edge (drawn frame)."""
    P0, V, H = coords(sym); E = edges(V, H)
    EN = None
    if VIS:
        Vv, Hh, Vp, Hp, fr = PIECES[sym]
        Nf = np.array([[float(x) for x in n] for n, c in Hh]); Nf = Nf @ np.linalg.inv(M74) if fr else Nf
        EN = [(Nf[f[0]], Nf[f[1]]) for i, j, f in E]
    return P0, [(i, j) for i, j, f in E], EN

def draw_truth(sym, d, a, size):
    """p6_drawfit's render geometry (basis(d), y down, turn a), scaled so the larger side is `size`, then cropped to the ink."""
    P0, E, EN = model(sym); bx, by = basis(d); R2 = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    q = np.stack([P0 @ bx, -(P0 @ by)], 1) @ R2.T; lo, hi = q.min(0), q.max(0); sc = size / (hi - lo).max()
    X = (q - lo) * sc + 4; shape = (int((hi - lo)[1] * sc) + 9, int((hi - lo)[0] * sc) + 9)
    Q3 = np.array([bx, -by, -d])     # the view's rows in p7_cornerpose's convention (viewer along +row 3 = -d: p6's n.d > 0 seen)
    D = edge_raster(shape, X, seen_edges(E, EN, Q3))
    ys, xs = np.nonzero(D); D = D[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return D, (P0, E, EN)

def score_search(D, sym, prm):
    """Re-draw p6_drawfit's answer (d, turn, scale, offset) with 2 px lines and score it like the corner answer."""
    d, a, sc, off = prm; bx, by = basis(d); R2 = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    P0, E, EN = model(sym); X = np.stack([P0 @ bx, -(P0 @ by)], 1) @ R2.T * sc + off
    return chamfer(D, edt(~D), edge_raster(D.shape, X, seen_edges(E, EN, np.array([bx, -by, -d]))))

if REAL:
    from scipy.ndimage import binary_closing
    os.makedirs(ROUT, exist_ok=True); nfit = 0
    for sym, (ink, dt_, pts_) in crops.items():
        V, E, EN = model(sym); k_ = int(os.environ.get('CP_CLOSE', 2))
        C, L = extract_corners(binary_closing(np.pad(ink, k_ + 1), iterations=k_)[k_ + 1:-k_ - 1, k_ + 1:-k_ - 1] if k_ else ink)
        st = single_view_starts(ink, V, E, EN, C=C, L=L)
        px, y = single_view_fit(ink, V, E, EN, starts=st, keep=int(os.environ.get('KEEP', 4)))
        if y is None: print(f'{sym}: no corner start ({len(C)} corners found)', flush=True); continue
        nfit += 1; Rr = sv_render(ink.shape, V, E, EN, y)
        im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
        Image.fromarray(im).save(os.path.join(ROUT, f'corner-{sym}.png'))
        print(f'{sym}: corner fit {px:.2f} px = {px / max(ink.shape) * 100:.2f} % of the drawing ({ink.shape[1]}x{ink.shape[0]} px, {len(C)} corners); '
              f'view direction {np.round(-Rot.from_rotvec(y[:3]).as_matrix()[2], 3)}', flush=True)
    print('FINAL ok' if allok and nfit == len(crops) else 'FINAL FAIL')
    sys.exit(0)
res = []; partial = False; slow = 0.0
for name in syms:
    dsym, fsym = (name.split(':') + [name])[:2]; wrong = dsym != fsym
    for k in range(max(1 if wrong else 0, int(os.environ.get('FIRST', 0))), ntr + 1):   # FIRST=1 (pilots only) skips the control
        if DEADLINE and time.time() + slow > DEADLINE: partial = True; break
        ctl = k == 0; t0 = time.time()
        if ctl: d = DIRS[int(rng.integers(len(DIRS)))]; a = TURNS[int(rng.integers(len(TURNS)))]
        else:
            d = rng.normal(size=3); d /= np.linalg.norm(d); a = rng.uniform(0, 2 * np.pi)
        size = rng.uniform(200, 320); D, _ = draw_truth(dsym, d, a, size)
        ys, xs = np.nonzero(D); crop = (D, edt(~D), np.stack([xs, ys], 1).astype(float))
        s_own, prm = fit(fsym, crop); px_search = score_search(D, fsym, prm)
        print(f'PROGRESS {name} trial {k}: search done, {px_search:.2f} px ({time.time() - t0:.0f} s)', flush=True)
        V, E, EN = model(fsym); st = single_view_starts(D, V, E, EN)
        if ctl:                   # the truth as a start: the drawn frame maps by basis(d), turn a, and the crop's scale and offset
            bx, by = basis(d); Q3 = np.array([bx, -by, -d]); R2 = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])
            Qt = R2 @ Q3; q = V @ Qt[:2].T; sc = (np.array(D.shape[::-1]) - 2) / np.maximum(np.ptp(q, 0), 1e-9)
            y0 = np.r_[Rot.from_matrix(Qt).as_rotvec(), np.log(sc.min()), 1 - q.min(0) * sc.min()]
            st = [(chamfer(D, edt(~D), sv_render(D.shape, V, E, EN, y0)), y0)] + st
        alone = st[0][0] if st and not ctl else (st[1][0] if len(st) > 1 else 1e3)
        px_corner, y = single_view_fit(D, V, E, EN, starts=st, keep=int(os.environ.get('KEEP', 4)))
        slow = max(slow, time.time() - t0)
        okS, okC = px_search < 1.5, px_corner < 1.5
        res.append((name, wrong, ctl, okS, okC))
        lab = (lambda o: ('WRONG MODEL FITS' if o else 'REJECTED') if wrong else ('OK' if o else 'MISS'))
        print(f'TRIAL {name} {"control" if ctl else k}: size {D.shape[1]}x{D.shape[0]} px; search {px_search:.2f} px (its own score {s_own:.2f}%) '
              f'{lab(okS)}; corners {px_corner:.2f} px {lab(okC)} [corner starts alone: {alone:.2f} px] ({time.time() - t0:.0f} s)', flush=True)
        print(f'BEST {name} trial {k}: search {px_search:.2f} px, corners {px_corner:.2f} px', flush=True)
print('SUMMARY')
for name in syms:
    r = [z for z in res if z[0] == name and not z[2]]; c = [z for z in res if z[0] == name and z[2]]
    if r and r[0][1]: print(f'  {name}: wrong model, rejected by search {sum(not z[3] for z in r)} of {len(r)}, by corners {sum(not z[4] for z in r)} of {len(r)}'); continue
    print(f'  {name}: control search {"OK" if c and c[0][3] else "FAIL" if c else "-"}, corners {"OK" if c and c[0][4] else "FAIL" if c else "-"}; '
          f'random views recovered: search {sum(z[3] for z in r)} of {len(r)}, corners {sum(z[4] for z in r)} of {len(r)}')
ctl_ok = any(z[2] for z in res) and all(z[3] and z[4] for z in res if z[2])
wrong_ok = not any(z[3] or z[4] for z in res if z[1])
print('PARTIAL deadline reached' if partial else '', flush=True)
print('FINAL ok' if ctl_ok and wrong_ok and allok and not partial else 'FINAL FAIL' + (' (PARTIAL)' if partial else ' (p6_final failed)' if not allok
      else ' (a wrong model came under 1.5 px)' if not wrong_ok else ' (a control trial was not recovered)'))
