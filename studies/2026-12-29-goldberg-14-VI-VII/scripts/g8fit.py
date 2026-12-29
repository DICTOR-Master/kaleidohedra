"""Goldberg 1979 Fig. 5 ("Two layers of 14-VIII", p. 496) against the region-3 cells of the 13-I family: drawing fit.
Purpose: decide whether 14-VIII is a member of region 3; the invariants (t4.py, t5.py) gave one member, this fits the whole drawing.
Drawn object: plan (orthographic, from above) of six cells of one layer, three 'down' (class 0) and three 'up' (class 2) as read from
the page (kites, shared vertical faces seen edge-on), with the layer below hatched in the gaps. Scored: the six upper cells only
(their top-visible edges; nothing lies above them); ink scored only inside their plan outlines (3 px margin), so the hatching of the
lower layer is not scored. Score = (mean distance model line -> ink + mean distance ink -> model line) / 2, px at 300 dpi.
Freedoms: shape (a, D) of the model family, placement = one scale, one rotation, two shifts (a similarity), plus the discrete sense.
Controls, same scoring: region-3 cells fixed at the two earlier candidates M14a (1/4, 1/20) and M14b (5/24, 1/10); the region-5 cell
(D > 1/4 + t^2) with (a, D) free; the earlier rebuild (Part V attempt13.py, offset (1/4, -1/4)) on a grid of its 14-faced members.
usage: g8fit.py own | m14 | r5 | att A0 A1 (grid slice) | profile. With Claude (Anthropic)."""
import sys, json, time
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt, binary_dilation
from scipy.optimize import minimize
from scipy.spatial import ConvexHull
from fractions import Fraction as Fr
from g8lib import *
from g8plan import placed, cell_float, rot2

IM = np.array(Image.open('out/crop_fig5.png').convert('L')) < 128
SH = IM.shape; DT_INK = edt(~IM)
MIR = np.array([1, -1]) / np.sqrt(2)
L8 = [np.array(v, float) for v in [(1, 0), (0, 1), (-1, 0), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)]]


def frame(sgn, refl):
    ey = sgn * MIR; ex = np.array([ey[1], -ey[0]]) * (-1 if refl else 1); return ex, ey


def trans(p, ex, ey):
    hor = max(L8, key=lambda v: v @ ex - abs(v @ ey))
    dr = max([v for v in L8 if abs(v @ v - 1) < 1e-9], key=lambda v: v @ ex + v @ ey)
    up = min(L8[:4] + [np.zeros(2)], key=lambda T: abs((T - 2 * p) @ ex) + (0 if (T - 2 * p) @ ey > 0 else 9))
    downs = [np.zeros(2), hor, dr]
    return downs, up


def to_page(W2, x, ex, ey):
    s, phi, X0, Y0 = x; u = W2 @ ex; v = W2 @ ey; c, sn = np.cos(phi), np.sin(phi)
    return np.c_[s * (c * u - sn * v) + X0, s * (sn * u + c * v) + Y0]


def score(cells, x, ex, ey, per=False, ret=False):
    """cells: list of (W2 (n x 2 plan coords), edges)"""
    if not 330 < x[0] < 460: return 1e3                  # scale read from the page: lattice unit 390.7 px (two kites); no collapse
    lm = Image.new("1", (SH[1], SH[0]), 0); rg = Image.new('1', (SH[1], SH[0]), 0)
    dl = ImageDraw.Draw(lm); dr = ImageDraw.Draw(rg)
    for W2, E in cells:
        Pg = to_page(W2, x, ex, ey)
        if not np.all(np.isfinite(Pg)) or np.abs(Pg).max() > 1e5: return 1e3
        hull = ConvexHull(Pg); dr.polygon([tuple(Pg[i]) for i in hull.vertices], fill=1)
        for i, j in E: dl.line([tuple(Pg[i]), tuple(Pg[j])], fill=1, width=1)
    M = np.array(lm, bool); R = binary_dilation(np.array(rg, bool), iterations=3)
    if M.sum() < 50: return 1e3
    d1 = DT_INK[M].mean(); ink = IM & R
    if ink.sum() < 50: return 1e3
    d2 = edt(~M)[ink].mean()
    if ret: return 0.5 * (d1 + d2), d1, d2, M, R
    return 0.5 * (d1 + d2)


# ---------------- models ----------------
class Own:
    """region-n cell of the 13-I family (fixed combinatorics of the sample's region)"""
    def __init__(self, a0, D0, region):
        self.fa = Fast(a0, D0); self.region = region
    def D_of(self, a, q):
        t = abs(.5 - 2 * a); U = .25 + t * t
        return t + q * (U - t) if self.region == 3 else U + q
    def ok(self, a, q):
        return 0.005 < a < 0.25 and ((0 < q < 1) if self.region == 3 else (0 < q < 2))
    def cells(self, a, D, sgn, refl):
        V = self.fa.verts(a, D); p = np.array([a, .5 - a]); ex, ey = frame(sgn, refl); downs, up = trans(p, ex, ey)
        out = [(placed(V, 0, T, 0)[:, :2], self.fa.edges) for T in downs] + [(placed(V, 2, T + up, 0)[:, :2], self.fa.edges) for T in downs]
        return out, ex, ey, p


def plan_edges_float(verts, faces, P):
    return plan_edges(verts, faces, P)


def att_cells(a, D, sgn, refl, t=Fr(1, 4)):
    """earlier rebuild: down cell = cell of (a, b) in layer 0, up cell = cell of (-a, -b) in layer 0 (computed, not assumed)"""
    v0, f0, P0 = att_cell(a, D, t, 0); v2, f2, P2 = att_cell(a, D, t, 1)
    V0 = np.array([[float(x) for x in v] for v in v0]); V2 = np.array([[float(x) for x in v] for v in v2])
    E0 = plan_edges(v0, f0, P0); E2 = plan_edges(v2, f2, P2)
    p = np.array([float(a), .5 - float(a)]); ex, ey = frame(sgn, refl); downs, up = trans(p, ex, ey)
    out = [(V0[:, :2] + T, E0) for T in downs] + [(V2[:, :2] + T + up, E2) for T in downs]
    return out, ex, ey, p, row(v0, f0)


def init_place(p, ex, ey, s=390.7, anchor=(289.0, 196.5), off=None):
    """site p of the upper-left down cell placed at the page point of the own model's site (read from the own fit or the kite)"""
    X, Y = anchor if off is None else off
    return np.array([s, 0.0, X - s * (p @ ex), Y - s * (p @ ey)])


def fit_place(cellsf, x0, ex, ey, iters=2):
    f = lambda x: score(cellsf, x, ex, ey)
    o = None; x = x0
    for _ in range(iters):
        o = minimize(f, x, method='Powell', options=dict(xtol=1e-3, ftol=1e-5, maxiter=3000)); x = o.x
    return o


def fit_shape(model, a0, q0, sgn, refl, xp0, iters=2):
    def f(y):
        a, q = y[0], y[1]
        if not model.ok(a, q): return 1e3
        cl, ex, ey, p = model.cells(a, model.D_of(a, q), sgn, refl)
        return score(cl, y[2:], ex, ey)
    y = np.r_[a0, q0, xp0]; o = None
    for _ in range(iters):
        o = minimize(f, y, method='Powell', options=dict(xtol=1e-4, ftol=1e-6, maxiter=6000)); y = o.x
    return o


def overlay(cells, x, ex, ey, name, lower=None):
    rgb = np.full(SH + (3,), 255, np.uint8); rgb[IM] = [165, 165, 165]
    big = Image.fromarray(rgb).resize((SH[1] * 2, SH[0] * 2), Image.NEAREST); d = ImageDraw.Draw(big)
    if lower is not None:
        for i, j in zip(*np.where(lower)): pass
    for W2, E in cells:
        Pg = to_page(W2, x, ex, ey)
        for i, j in E: d.line([tuple(2 * Pg[i]), tuple(2 * Pg[j])], fill=(225, 20, 20), width=2)
    big.save(name)


def site_page(p, x, ex, ey):
    return to_page(p[None, :], x, ex, ey)[0]


if __name__ == '__main__':
    st = sys.argv[1]; t0 = time.time()
    if st == 'own':
        mod = Own(Fr(5, 24), Fr(1, 10), 3); res = []
        a0 = 0.1545; t = .5 - 2 * a0; U = .25 + t * t; q0 = (0.2185 - t) / (U - t)
        for sgn in (1, -1):
            for refl in (0, 1):
                cl, ex, ey, p = mod.cells(a0, mod.D_of(a0, q0), sgn, refl)
                # anchor: the short corner of the upper-left down kite at the page point read (289, 196.5)
                inv_short = None
                xp = init_place(p, ex, ey)
                # put the site where the own kite puts it: shift so that the kite's short corner lands at the reading
                from g8inv import Inv
                iv = Inv(); V = mod.fa.verts(a0, mod.D_of(a0, q0)); ks = V[iv.short, :2]
                xp[2] = 289.0 - 390.7 * (ks @ ex); xp[3] = 196.5 - 390.7 * (ks @ ey)
                op = fit_place(cl, xp, ex, ey, iters=1)
                res.append((op.fun, sgn, refl, op.x)); print(f'ROW sense ey = {sgn:+d} mir, refl {refl}: placement only at the invariant member {op.fun:.2f} px', flush=True)
        res.sort(key=lambda r: r[0]); f0, sgn, refl, xp = res[0]
        o = fit_shape(mod, a0, q0, sgn, refl, xp)
        a, q = o.x[0], o.x[1]; D = mod.D_of(a, q); t = abs(.5 - 2 * a); U = .25 + t * t
        cl, ex, ey, p = mod.cells(a, D, sgn, refl); sc, d1, d2, M, R = score(cl, o.x[2:], ex, ey, ret=True)
        print(f'OWN region 3 free: {o.fun:.3f} px (model->ink {d1:.2f}, ink->model {d2:.2f}); a = {a:.4f}, D = {D:.4f} (t {t:.4f}, U {U:.4f}); '
              f'scale {o.x[2]:.1f} px/unit, rotation {np.degrees(o.x[3]):.2f} deg; other senses {res[1][0]:.2f} .. {res[-1][0]:.2f} px', flush=True)
        json.dump(dict(a=a, D=D, sgn=sgn, refl=refl, x=list(o.x[2:]), score=o.fun, site=list(site_page(p, o.x[2:], ex, ey)),
                       senses=[r[0] for r in res]), open('out/fit_own.json', 'w'))
        overlay(cl, o.x[2:], ex, ey, 'out/fit_own_free.png'); print(f'{time.time() - t0:.0f} s')
    if st == 'exact':
        # the rational member nearest the free fit, exact cell (cell_exact), placement refit
        a, D = Fr(sys.argv[2]), Fr(sys.argv[3]); J = json.load(open('out/fit_own.json')); sgn, refl = J['sgn'], J['refl']
        v, f, P = own_cell(a, D); V = np.array([[float(x) for x in w] for w in v]); E = plan_edges(v, f, P)
        print('exact member', a, D, row(v, f), 'region 3:', tvals(a)[0] < D < tvals(a)[1])
        p = np.array([float(a), .5 - float(a)]); ex, ey = frame(sgn, refl); downs, up = trans(p, ex, ey)
        cl = [(placed(V, 0, T, 0)[:, :2], E) for T in downs] + [(placed(V, 2, T + up, 0)[:, :2], E) for T in downs]
        o = fit_place(cl, np.array(J['x']), ex, ey); sc, d1, d2, M, R = score(cl, o.x, ex, ey, ret=True)
        print(f'EXACT MEMBER a = {a}, D = {D}: {o.fun:.3f} px (model->ink {d1:.2f}, ink->model {d2:.2f}); scale {o.x[0]:.1f}, rot {np.degrees(o.x[1]):.2f} deg')
        json.dump(dict(a=str(a), D=str(D), x=list(o.x), score=o.fun, sgn=sgn, refl=refl), open('out/fit_exact.json', 'w'))
        overlay(cl, o.x, ex, ey, 'out/fit_own_exact.png')
    if st == 'm14':
        J = json.load(open('out/fit_own.json'))
        for nm, a, D in (('M14a', Fr(1, 4), Fr(1, 20)), ('M14b', Fr(5, 24), Fr(1, 10)), ('far', Fr(1, 5), Fr(3, 10))):
            v, f, P = own_cell(a, D); V = np.array([[float(x) for x in w] for w in v]); E = plan_edges(v, f, P); best = None
            for sgn in (1, -1):
                for refl in (0, 1):
                    p = np.array([float(a), .5 - float(a)]); ex, ey = frame(sgn, refl); downs, up = trans(p, ex, ey)
                    cl = [(placed(V, 0, T, 0)[:, :2], E) for T in downs] + [(placed(V, 2, T + up, 0)[:, :2], E) for T in downs]
                    xp = init_place(p, ex, ey, off=J['site'])
                    o = fit_place(cl, xp, ex, ey)
                    if best is None or o.fun < best[0]: best = (o.fun, cl, o.x, ex, ey, sgn, refl)
            print(f'CONTROL region 3 at {nm} (a = {a}, D = {D}, {row(v, f)}): {best[0]:.3f} px (sense {best[5]:+d}, refl {best[6]})', flush=True)
            overlay(best[1], best[2], best[3], best[4], f'out/fit_ctrl_{nm}.png')
    if st == 'r5':
        mod = Own(Fr(1, 6), Fr(1, 2), 5); J = json.load(open('out/fit_own.json')); best = None
        for sgn in (1, -1):
            for refl in (0, 1):
                for a0, q0 in [((J["a"], 0.02), (0.2, 0.1))[int(sys.argv[2])]]:
                    if (sgn, refl) != (J["sgn"], J["refl"]) and len(sys.argv) < 4: continue
                    cl, ex, ey, p = mod.cells(a0, mod.D_of(a0, q0), sgn, refl)
                    xp = fit_place(cl, init_place(p, ex, ey, off=J['site']), ex, ey, iters=1).x
                    o = fit_shape(mod, a0, q0, sgn, refl, xp, iters=1)
                    print(f'  r5 start a {a0:.3f} q {q0}: sense {sgn:+d} refl {refl}: {o.fun:.3f} px at a = {o.x[0]:.4f}, D = {mod.D_of(o.x[0], o.x[1]):.4f}', flush=True)
                    if best is None or o.fun < best[0]: best = (o.fun, o.x, sgn, refl)
        o_x = best[1]; cl, ex, ey, p = mod.cells(o_x[0], mod.D_of(o_x[0], o_x[1]), best[2], best[3])
        print(f'CONTROL region 5 free: {best[0]:.3f} px at a = {o_x[0]:.4f}, D = {mod.D_of(o_x[0], o_x[1]):.4f}')
        overlay(cl, o_x[2:], ex, ey, 'out/fit_ctrl_r5.png')
    if st == 'att':
        J = json.load(open('out/fit_own.json')); As = [Fr(x) for x in sys.argv[2].split(',')]; Ds = [Fr(x) for x in sys.argv[3].split(',')]
        for a in As:
            for D in Ds:
                best = None
                for sgn in (1, -1):
                    for refl in (0, 1):
                        cl, ex, ey, p, rw = att_cells(a, D, sgn, refl)
                        o = fit_place(cl, init_place(p, ex, ey, off=J['site']), ex, ey, iters=1)
                        if best is None or o.fun < best[0]: best = (o.fun, cl, o.x, ex, ey, sgn, refl, rw)
                print(f'CONTROL earlier rebuild a = {a}, h^2 = {D}, t = 1/4 ({best[7]}): {best[0]:.3f} px (sense {best[5]:+d}, refl {best[6]}) [{time.time() - t0:.0f} s]', flush=True)
                np.save(f'out/att_{a.numerator}-{a.denominator}_{D.numerator}-{D.denominator}.npy', np.r_[best[0], best[2], best[5], best[6]])
                overlay(best[1], best[2], best[3], best[4], f'out/fit_ctrl_att_{a.numerator}-{a.denominator}_{D.numerator}-{D.denominator}.png')
