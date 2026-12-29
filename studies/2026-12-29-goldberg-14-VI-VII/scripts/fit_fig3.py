"""Goldberg 1979 Fig. 3, "Views of 14-VI" (p. 494), against the rebuilt cell (29 Dec 2026).
Purpose: drawing first. The pose is READ from the page, not searched: four plain views on one centre line: plan from above (7-face
end up, one corner of the triangle up the page), front elevation under it (same widths), side elevation right of it (same heights,
the lateral face seen edge-on at the left), plan from below under the front view (corner down the page). Read by hand on the 3x
gridded crop (results/crops/grid_fig3.png).
Shape quantities: only the family's own two, both named by Goldberg ("varying the height of the original prisms"; "all the
inclinations are the same"): G (squared layer distance of the regular honeycomb, fixes the size of the small hexagon) and nu (the
stretch of the height). D = 3/4 (regular honeycomb) is not fitted. Placement: one scale, the centre line, three heights, one side
offset. Score: mean distance in px (300 dpi) from drawn ink to the nearest model line and from model line to the nearest ink,
averaged (visible edges only; Goldberg's views show no hidden lines); the centre line and the projection dashes are removed from
both. Controls: (a) wrong model, Part IV's 13-III cell (G > 1) with the same freedoms; (b) the 14-VI family with G held at wrong
values (profile over G); (c) the wrong sense of the plan (corner down) and of the side view.
Usage: fit_fig3.py own, then fit_fig3.py controls (two runs, each under 5 minutes) -> out/fig3_*.png; FINAL ok = the own model beats every control."""
import sys, numpy as np, itertools
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt
from scipy.optimize import minimize
from g14model import F6, F13, normals, edges
im = np.array(Image.open('out/crop_fig3.png').convert('L')) < 128
CX = 135.2
VIEWS = {'top': (15, 15, 255, 228), 'front': (15, 350, 255, 500), 'side': (352, 350, 565, 500), 'bottom': (15, 565, 255, 775)}
ink = im.copy()
ink[:, int(CX) - 3:int(CX) + 5] = False                    # centre line
ink[484:500, 234:352] = False                              # projection dashes between front and side views
INK = {}; DT = {}; PAD = 12                                # each view scored inside its own box (padded), for speed
for k, (x0, y0, x1, y1) in VIEWS.items():
    m = np.zeros((y1 - y0 + 2 * PAD, x1 - x0 + 2 * PAD), bool); m[PAD:-PAD, PAD:-PAD] = ink[y0:y1, x0:x1]; INK[k] = m; DT[k] = edt(~m)
def segs(P, faces, x, sig, tau):
    """visible edges of the four views as page segments. x = (s, ty, fy, sx, by)"""
    s, ty, fy, sx, by = x; N = normals(P, faces); E = edges(faces); out = {k: [] for k in VIEWS}
    vis = {'top': N[:, 2] > 1e-9, 'bottom': N[:, 2] < -1e-9, 'front': -sig * N[:, 0] > 1e-9, 'side': N[:, 1] > 1e-9}
    pr = {'top': np.c_[CX + s * P[:, 1], ty - s * sig * P[:, 0]], 'bottom': np.c_[CX + s * P[:, 1], by + s * sig * P[:, 0]],
          'front': np.c_[CX + s * P[:, 1], fy - s * P[:, 2]], 'side': np.c_[sx + tau * s * sig * P[:, 0], fy - s * P[:, 2]]}
    for (a, b), fs in E.items():
        for k in VIEWS:
            if any(vis[k][f] for f in fs): out[k].append((pr[k][a], pr[k][b]))
    return out, pr
def raster(sg, k):
    x0, y0, x1, y1 = VIEWS[k]; shape = INK[k].shape; m = np.zeros(shape, bool); off = np.array([x0 - PAD, y0 - PAD])
    for a, b in sg:
        n = int(max(abs(b - a).max() * 2, 2)); t = np.linspace(0, 1, n)[:, None]; q = np.rint(a + t * (b - a) - off).astype(int)
        q[:, 0] = np.clip(q[:, 0], 0, shape[1] - 1); q[:, 1] = np.clip(q[:, 1], 0, shape[0] - 1); m[q[:, 1], q[:, 0]] = True   # lines leaving the box pile up on its rim and are scored there
    c = int(CX) - (x0 - PAD)
    if 0 <= c < shape[1]: m[:, max(c - 3, 0):c + 5] = False
    return m
def score(P, faces, x, sig, tau, per=False):
    sg, _ = segs(P, faces, x, sig, tau); tot = []; 
    for k in VIEWS:
        m = raster(sg[k], k)
        if not m.any(): return 1e3
        d1 = DT[k][m].mean(); d2 = edt(~m)[INK[k]].mean(); tot.append(0.5 * (d1 + d2))
    return tot if per else float(np.mean(tot))
def start(P, sig, tau):
    """placement from the drawn boxes of the views (read off the page)"""
    s = (247 - 21) / np.ptp(P[:, 1]); x = [s, 0, 0, 0, 0]
    x[1] = 25.5 + s * (sig * P[:, 0]).max(); x[2] = 357.5 + s * P[:, 2].max(); x[4] = 574 - s * (sig * P[:, 0]).min()
    x[3] = 361 - (tau * s * sig * P[:, 0]).min(); return np.array(x)
def fit(fam, shape0, bounds, sig, tau, fixG=None, flip=1):
    def model(y):
        G, nu = (fixG, y[0]) if fixG is not None else (y[0], y[1]); return fam.true(0.75, G, nu, flip)
    nsh = 1 if fixG is not None else 2
    def f(y):
        if any(not lo < v < hi for v, (lo, hi) in zip(y[:nsh], bounds[-nsh:] if fixG is not None else bounds)): return 1e3
        return score(model(y), fam.faces, y[nsh:], sig, tau)
    best = None
    for sh in shape0:
        sh = sh[-nsh:] if fixG is not None else sh
        y0 = np.r_[sh, start(model(np.r_[sh, 0, 0, 0, 0, 0]), sig, tau)]
        o = minimize(f, y0, method='Powell', options=dict(xtol=1e-3, ftol=1e-5, maxiter=4000))
        o = minimize(f, o.x, method='Powell', options=dict(xtol=1e-3, ftol=1e-5, maxiter=4000))
        if best is None or o.fun < best.fun: best = o
    return best, model(best.x), best.x[nsh:]
def overlay(P, faces, x, sig, tau, name):
    sg, _ = segs(P, faces, x, sig, tau); rgb = np.full(im.shape + (3,), 255, np.uint8); rgb[im] = [150, 150, 150]
    big = Image.fromarray(rgb).resize((im.shape[1] * 3, im.shape[0] * 3), Image.NEAREST)
    from PIL import ImageDraw
    d = ImageDraw.Draw(big)
    for k in VIEWS:
        for a, b in sg[k]: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(220, 30, 30), width=2)
    big.save(name)
if __name__ == '__main__':
    import json, os
    stage = sys.argv[1]; f6 = F6(); f13 = F13()
    S6 = [(0.5, 1.0), (0.3, 1.0), (0.7, 1.0), (0.5, 0.6), (0.3, 0.6)]; B6 = [(0.02, 0.98), (0.2, 4.0)]
    if stage == 'own':
        res = {}
        for flip in (1, -1):
            for sig in (1, -1):
                for tau in (1, -1):
                    o, P, x = fit(f6, S6[:2], B6, sig, tau, flip=flip); res[(flip, sig, tau)] = o.fun
                    print(f'ROW 14-VI end {flip:+d} plan sense {sig:+d} side sense {tau:+d}: {o.fun:.2f} px, G {o.x[0]:.4f}, nu {o.x[1]:.4f}', flush=True)
        kb = min(res, key=res.get); flip, sig, tau = kb
        o, P, x = fit(f6, S6, B6, sig, tau, flip=flip); G0, nu0 = o.x[0], o.x[1]
        per = score(P, f6.faces, x, sig, tau, per=True); others = sorted(v for k, v in res.items() if k != kb)
        print(f'OWN 14-VI (end {flip:+d}, plan {sig:+d}, side {tau:+d}): {o.fun:.2f} px; G = {G0:.4f}, nu = {nu0:.4f}, scale {x[0]:.2f} px per unit; per view '
              + ', '.join(f'{k} {v:.2f}' for k, v in zip(VIEWS, per)) + f'; wrong senses {others[0]:.2f} to {others[-1]:.2f} px', flush=True)
        overlay(P, f6.faces, x, sig, tau, 'out/fig3_own.png'); np.save('out/fig3_member.npy', np.array([G0, nu0, flip, sig, tau, o.fun, others[0]]))
        np.save('out/fig3_place.npy', x); print('FINAL ok' if o.fun < others[0] else 'FINAL FAIL')
    if stage == 'controls':
        G0, nu0, flip, sig, tau, own, oth = np.load('out/fig3_member.npy'); flip, sig, tau = int(flip), int(sig), int(tau); prof = []
        for Gf in (0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9):
            oo, PP, xx = fit(f6, S6[:1], B6, sig, tau, fixG=Gf, flip=flip); prof.append((Gf, oo.fun)); print(f'PROFILE G = {Gf:.1f}: {oo.fun:.2f} px (nu {oo.x[0]:.3f})', flush=True)
        wr = []
        for fl in (1, -1):
            for sg_ in (1, -1):
                for ta in (1, -1):
                    oo, PP, xx = fit(f13, [(2.0, 1.0), (1.3, 0.6)], [(1.0001, 6.0), (0.1, 4.0)], sg_, ta, flip=fl); wr.append((oo.fun, fl, sg_, ta, oo.x[0], oo.x[1], PP, xx))
                    print(f'ROW 13-III end {fl:+d} plan {sg_:+d} side {ta:+d}: {oo.fun:.2f} px', flush=True)
        wr.sort(key=lambda t: t[0]); w = wr[0]
        print(f'WRONG MODEL 13-III (best of 8 senses): {w[0]:.2f} px (G {w[4]:.3f}, nu {w[5]:.3f})', flush=True); overlay(w[6], f13.faces, w[7], w[2], w[3], 'out/fig3_wrong13III.png')
        print(f'SUMMARY own {own:.2f} px; wrong senses from {oth:.2f} px; wrong model 13-III {w[0]:.2f} px; G profile lowest at {min(prof, key=lambda t: t[1])[0]}')
        print('FINAL ok' if own < w[0] and own < oth else 'FINAL FAIL')
