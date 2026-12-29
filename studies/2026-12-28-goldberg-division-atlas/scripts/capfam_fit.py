"""Cap-height family, drawing test (29 Dec 2026). Purpose: fit ONE cap parameter c (cap height : long lateral edge, an affine
invariant) to Goldberg's drawings of the halves of the double bee-cell, using parallel-projection invariants only, and compare
with our member c = 1/4 and with the wrong sibling pieces at the same treatment.
Models: capfam_theory.cell(c) (Voronoi cell of hcp stretched along its axis, Part IV frame; exact), and the halves:
  10-XV  = the half by the plane through the 2-fold axis (-2,1,1) and a short-edge corner (type 1072-48 at every c < 1/2),
  10-XVII = the half by the plane through that axis and a long-edge corner (1153-48), 10-XVI = the half by the horizontal mirror.
The drawn corner set = piece corners + parent corners (his parent is dashed). Fit: a general parallel projection of a general
affine image (x -> [x 1] M, M 4x2, 8 numbers) of the model corners onto the hand corners (dsweep_readpose_rows.json, page px);
residuals after this fit are exactly the failures of the parallel-projection invariants, so the axial scale and the hexagon's
proportions (which an affine map changes) play no part: only c does. Labels (hand corner -> model corner) found by search over
4-corner assignments (every 4 model corners for 4 of the first five hand corners), refined by nearest-corner pairing; then
continued along c by the same pairing from the neighbouring c. Per c: rms px over the hand corners paired within TOL, the
number paired, and the symmetric chamfer (px) of all model edges against the ink at that projection.
Usage (compute host, from ~/scratch/dsweep): capfam_fit.py ROW MODEL [c0 ...]  (MODEL = 10-XV | 10-XVII | 10-XVI);
prints the c scan; env CF_GRID='lo:hi:step', CF_BOOT=n (corner-noise and leave-one-out spread of the best c), CF_OVL=c1,c2
(overlays to ~/scratch/capfam/). With Claude (Anthropic)."""
import sys, os, json, itertools
import numpy as np
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from capfam_theory import cell, halves, piece, signature
from exact_cuts import edges
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt
TOL = float(os.environ.get('CF_TOL', 6))
ROWS = json.load(open(os.path.join(HERE, 'dsweep_readpose_rows.json')))
GOLD = {'10-XV': '20 1072-48', '10-XVII': '20 1153-48', '10-XVI': '21 1090-3(10)'}

def model(c, sym):
    c = Fr(c).limit_denominator(100000)
    V, F, H, Gm = cell(c)
    if sym == '10-XVI': n = (1, 1, 1)
    else:
        n = next(n for kind, n, v, sg, vh in halves(V, F, H, (-2, 1, 1)) if f'{sg[1]} {sg[2]}' == GOLD[sym])
    Vp, Fp = piece(H + [(n, Fr(0))]); sg = signature(Vp, Fp); assert f'{sg[1]} {sg[2]}' == GOLD[sym], (sym, c, sg)
    pts = sorted(set(V) | set(Vp)); idx = {p: i for i, p in enumerate(pts)}
    E = sorted({tuple(sorted(idx[p] for p in e)) for e in list(edges(F)) + list(edges(Fp))})
    return np.array([[float(x) for x in p] for p in pts]), E

def afit(V, H, pairs, w=None):
    Vh = np.c_[V, np.ones(len(V))]; i, j = zip(*pairs)
    return np.linalg.lstsq(Vh[list(j)], H[list(i)], rcond=None)[0]

def proj(V, M): return np.c_[V, np.ones(len(V))] @ M

def icp(V, H, M, rounds=8):
    for _ in range(rounds):
        X = proj(V, M); d = np.linalg.norm(H[:, None] - X[None], axis=2); j = d.argmin(1); ok = d.min(1) < 2 * TOL
        if ok.sum() < 6: return M, None
        M = afit(V, H, [(i, j[i]) for i in range(len(H)) if ok[i]])
    X = proj(V, M); d = np.linalg.norm(H[:, None] - X[None], axis=2)
    return M, d

def score(V, H, M):
    d = np.linalg.norm(H[:, None] - proj(V, M)[None], axis=2).min(1); ok = d < TOL
    return int(ok.sum()), float(np.sqrt((d[ok] ** 2).mean())) if ok.any() else 99.0, d

def search(V, H, na=5):
    n = len(V); T = np.array(list(itertools.permutations(range(n), 4))); Vh = np.c_[V, np.ones(n)]; keep = []
    for a in itertools.combinations(range(min(na, len(H))), 4):
        h4 = H[list(a)]
        for c0 in range(0, len(T), 20000):
            t = T[c0:c0 + 20000]; A = Vh[t]; ok = np.abs(np.linalg.det(A)) > 1e-6
            if not ok.any(): continue
            Mx = np.linalg.solve(A[ok], np.broadcast_to(h4, (ok.sum(), 4, 2)))
            X = np.einsum('nk,mkd->mnd', Vh, Mx)
            d = np.sqrt(((H[None, :, None, :] - X[:, None, :, :]) ** 2).sum(-1)).min(2)
            cnt = (d < 2 * TOL).sum(1); top = np.argsort(-cnt)[:20]; keep += [(int(cnt[i]), Mx[i]) for i in top]
    keep.sort(key=lambda z: -z[0]); best = []
    for _, Mx in keep[:300]:
        M, d = icp(V, H, Mx)
        if d is None: continue
        m, r, _ = score(V, H, M); best.append((-m, r, M))
    best.sort(key=lambda z: (z[0], z[1])); return [(-m, r, M) for m, r, M in best[:5]]

def render(shape, X, E):
    R = np.zeros(shape, bool)
    for a, b in E:
        k = int(np.linalg.norm(X[b] - X[a])) + 2
        for t in np.linspace(0, 1, k):
            x, y = (1 - t) * X[a] + t * X[b]; xi, yi = int(round(x)), int(round(y))
            if 0 <= yi < shape[0] and 0 <= xi < shape[1]: R[yi, xi] = True
    return R

def chamfer(ink, X, E):
    R = render(ink.shape, X, E)
    if not R.any(): return 99.0
    return float((edt(~ink)[R].mean() + edt(~R)[ink].mean()) / 2)

if __name__ == '__main__':
    row, sym = sys.argv[1], sys.argv[2]; c0s = [float(Fr(x)) for x in sys.argv[3:]] or [0.25]
    R = ROWS[row]; x0, y0, x1, y1 = R['box']
    page = np.array(Image.open(os.path.expanduser(f'~/scratch/p6draw/g10m-{R["page"]}-{R["page"]}.png')).convert('L')) < 128
    ink = page[y0:y1, x0:x1].copy(); H = np.array(R['hand'], float) - [x0, y0]
    lo, hi, st = map(float, os.environ.get('CF_GRID', '0.15:0.50:0.01').split(':'))
    grid = [round(x, 6) for x in np.arange(lo, hi + 1e-9, st) if x < 0.5 or sym == 'never']
    cache = {}
    def M_of(c):
        if c not in cache: cache[c] = model(c, sym)
        return cache[c]
    starts = {}
    for c0 in c0s:
        V, E = M_of(c0); b = search(V, H)
        print(f'{row} {sym}: label search at c = {c0}: ' + '; '.join(f'{m}/{len(H)} paired rms {r:.2f}' for m, r, M in b[:3]), flush=True)
        starts[c0] = b[0][2]
    res = {}
    for c0, M0 in starts.items():
        # continue along the grid in both directions from c0
        order = sorted(grid, key=lambda c: abs(c - c0)); Ms = {}
        for c in order:
            near = min(Ms, key=lambda k: abs(k - c)) if Ms else None
            V, E = M_of(c); M, d = icp(V, H, Ms[near] if near is not None else M0)
            if d is None: continue
            Ms[c] = M; m, r, dd = score(V, H, M)
            ch = chamfer(ink, proj(V, M), E)
            if c not in res or (m, -r) > (res[c][0], -res[c][1]): res[c] = (m, r, ch, M, dd.argmin() if False else None)
    print(f'{row} {sym}: c scan (paired within {TOL:.0f} px / {len(H)}, rms px of the paired, chamfer px of all edges vs ink)')
    for c in sorted(res):
        m, r, ch, M, _ = res[c]; print(f'   c = {c:.3f}: {m}/{len(H)}  rms {r:.2f}  chamfer {ch:.2f}')
    full = [c for c in res if res[c][0] == max(v[0] for v in res.values())]
    cb = min(full, key=lambda c: res[c][1]); print(f'{row} {sym}: BEST c = {cb:.3f} ({res[cb][0]}/{len(H)}, rms {res[cb][1]:.2f}, chamfer {res[cb][2]:.2f})'
                                                 f'; at c = 0.25: {res.get(0.25, (0, 99, 99))[0]}/{len(H)} rms {res.get(0.25, (0, 99, 99))[1]:.2f} '
                                                 f'chamfer {res.get(0.25, (0, 99, 99))[2]:.2f}', flush=True)
    # pairing at the best c (hand corner -> model corner index), for the record
    V, E = M_of(cb); M = res[cb][3]; d = np.linalg.norm(H[:, None] - proj(V, M)[None], axis=2)
    print(f'{row} {sym}: pairing at best c: ' + ', '.join(f'h{i + 1}->m{d[i].argmin()} ({d[i].min():.1f})' for i in range(len(H))))
    np.save(os.path.expanduser(f'~/scratch/capfam/scan-{row}-{sym}.npy'), np.array([(c, *res[c][:3]) for c in sorted(res)]))
    nb = int(os.environ.get('CF_BOOT', 0))
    if nb:
        # fixed pairing at the best c; c re-fitted (fine grid) under (a) 1.5 px corner noise, (b) leaving one corner out
        pair = [(i, int(d[i].argmin())) for i in range(len(H)) if d[i].min() < TOL]
        fine = [round(x, 4) for x in np.arange(max(0.02, cb - 0.12), min(0.4999, cb + 0.12), 0.0025)]
        mods = {c: M_of(c)[0] for c in fine}
        # model corners must be followed by identity along c: pair by nearest model corner to the best-c corner after an affine
        # alignment (corners move continuously with c)
        Vb = V
        def ident(c):
            Vc = mods[c]; dd = np.linalg.norm(Vb[:, None] - Vc[None], axis=2); return dd.argmin(1)
        ids = {c: ident(c) for c in fine}
        def bestc(Hs, prs):
            out = []
            for c in fine:
                Vc = mods[c]; pp = [(i, ids[c][j]) for i, j in prs]; Mx = afit(Vc, Hs, pp)
                X = proj(Vc, Mx); out.append((np.sqrt(np.mean([np.sum((X[j] - Hs[i]) ** 2) for i, j in pp])), c))
            return min(out)[1]
        rng = np.random.default_rng(1)
        noise = [bestc(H + rng.normal(0, 1.5, H.shape), pair) for _ in range(nb)]
        loo = [bestc(H, [p for p in pair if p != q]) for q in pair]
        c_fixed = bestc(H, pair)
        print(f'{row} {sym}: fixed-pairing c = {c_fixed:.4f}; corner noise 1.5 px ({nb} draws): mean {np.mean(noise):.4f} sd {np.std(noise):.4f}; '
              f'leave-one-out: range {min(loo):.4f} to {max(loo):.4f}, jackknife se {np.sqrt((len(loo) - 1) / len(loo) * np.sum((np.array(loo) - np.mean(loo)) ** 2)):.4f}', flush=True)
    for cs in [x for x in os.environ.get('CF_OVL', '').split(',') if x]:
        c = float(Fr(cs)); V, E = model(c, sym); M = res[min(res, key=lambda k: abs(k - c))][3]
        M, _ = icp(V, H, M); X = proj(V, M)
        Rr = render(ink.shape, X, E); im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
        for xx, yy in H.astype(int): im[max(0, yy - 2):yy + 3, max(0, xx - 2):xx + 3] = [0, 120, 255]
        p = os.path.expanduser(f'~/scratch/capfam/ovl-{row}-{sym}-c{cs.replace("/", "_")}.png')
        Image.fromarray(im).resize((ink.shape[1] * 3, ink.shape[0] * 3), Image.NEAREST).save(p); print('   overlay', p)
    print('FINAL ok' if res and res[cb][0] >= 6 else 'FINAL FAIL (no c with at least 6 hand corners paired)')
