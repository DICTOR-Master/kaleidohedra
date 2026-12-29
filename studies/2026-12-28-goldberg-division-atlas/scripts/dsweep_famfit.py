"""Drawing-first family fits (29 Dec 2026): 8-XXVII (which reading did Goldberg draw?), 10-XXIII and 8-XXXIX (halves of 74-74).
Purpose (coordinator, 29 Dec): overlay our exact solids on Goldberg's figures, each against a wrong-model control, with no
freedom beyond the family's own parameters (atlas README, margin rule). The pose machinery is dsweep_readpose.py's, unchanged
(closed-form three-corner views from corners read by hand off a gridded enlargement, nearest-corner robust least squares, then
Powell on the sweep's symmetric chamfer, px; rigid model: rotation, one scale, offset). New here: the member is a grid over the
family's own parameters, every grid member exact (Fractions) and its row checked, and the control gets the same grid.

Rows.
- x27: Goldberg 1981 (Geom. Dedicata 11) p. 333, 8-XXVII, PDF page 11 rendered at 400 dpi, ink taken 2x2 (200 dpi, the scale of
  the Part VI pages). Models: (b) Part V's V27 (gen_p5_tri.py: Part III's 7-XXIX in the triangular prism, cut by the regular
  hexagonal prism of the trisection points), family parameters pinwheel f and prism height (stretch a along the axis); drawn
  parent = the triangular prism and the hexagonal prism; (a) Part IV's Lean goldberg8XXVII (gen_lean_to.py: the regular
  truncated octahedron |x|,|y|,|z| <= 2, |x|+|y|+|z| <= 3 cut by the planes (-3,-1,-2), (-2,-3,1), (1,-2,3), first sign region),
  rigid (no parameter in its Lean definition), drawn parent = the truncated octahedron; control (c): 7-XXIX itself (same parent,
  same f and a grid as (b)). Two scores: FULL = chamfer over the whole figure with each model's own drawn parent; WIN = chamfer
  of the piece edges alone against the ink inside the hull of the eleven hand-read piece corners (dilated 6 px), the same
  window for every model, so that (a) is not charged for not drawing his triangular prism.
- x23: Goldberg 1982 (Structural Topology 7) p. 44 (page g10m-6-6), 10-XXIII; box and 15 hand corners as dsweep_readpose_rows.json
  row 10-XXIII. Models: the half of 74-74 (x23_halves.py: Part III's pinwheel eighth pin f of the cube with its mirror images in
  x = 1, z = -1 and both) by the plane (a, 0, b).(x, y, z) = a - b through the 2-fold axis {x = 1, z = -1}; drawn parent = 74-74.
  10-XXIII: 0 < |a| < |b| (row 10144-48 checked per member); controls: 9-XXII's half, |a| > |b| (row 153-46 checked), and
  8-XXXIX's half, |a| = |b|; same f grid for all. Pose read on the parent's corners (one per f), refined per member.
Usage (compute host, cwd ~/scratch/dsweep): dsweep_famfit.py ROW FAMILY [FGRID] ; overlays and json to $OUT (default out_ff).
Each call prints one line per member and BEST per family. No verdict is printed. With Claude (Anthropic)."""
import sys, os, json, itertools, time
ARGV = sys.argv[1:]
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = open(os.path.join(HERE, 'dsweep_readpose.py')).read()
exec(SRC[:SRC.index("os.makedirs('out_rp', exist_ok=True)")])   # closed3, proj, icp_rigid, read_pose, refine, on_ink, hull_edges, sv_render, chamfer, edt
from fractions import Fraction as Fr
from scipy.ndimage import binary_dilation
from matplotlib.path import Path as MPath
OUT = os.environ.get('OUT', 'out_ff'); os.makedirs(OUT, exist_ok=True)
NREF = int(os.environ.get('FF_NREF', 2))
ST = os.path.join(HERE, '..', '..')

def ns_exec(path, stop, extra=None):
    G = {'__file__': path, '__name__': 'ns'}; G.update(extra or {})
    s = open(path).read(); exec(s[:s.index(stop)] if stop else s, G); return G

def edges_of(Vs):
    """Stack corner arrays; edges = union of each array's convex-hull edges."""
    P = np.zeros((0, 3)); E = []
    for V in Vs:
        V = np.asarray(V, float); e, _ = hull_edges(V, len(P)); P = np.vstack([P, V]); E += e
    return P, E

def ink_window(shape, H, grow=6):
    from scipy.spatial import ConvexHull as CH
    h = CH(H); poly = MPath(H[h.vertices]); yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    m = poly.contains_points(np.c_[xx.ravel(), yy.ravel()]).reshape(shape)
    return binary_dilation(m, iterations=grow)

def overlay2(ink, V, E, y, path, H=None):
    Rr = sv_render(ink.shape, V, E, None, y)
    im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
    if H is not None:
        for x_, y_ in H.astype(int): im[max(0, y_ - 2):y_ + 3, max(0, x_ - 2):x_ + 3] = [0, 120, 255]
    Image.fromarray(im).resize((ink.shape[1] * 3, ink.shape[0] * 3), Image.NEAREST).save(path)

def refine_on(ink, V, E, y0):
    dtD = edt(~ink); f = lambda y: chamfer(ink, dtD, sv_render(ink.shape, V, E, None, y))
    o = minimize(f, y0, method='Powell', options=dict(maxiter=3000, xtol=1e-3, ftol=1e-4)); return o.fun, o.x

def auto_fit(inkk, V, E):
    """dsweep_fit's automatic-start fit (Part VII corner pose solver), on a centred model: (px, y, centred V)."""
    Vc = V - V.mean(0); k_ = int(os.environ.get('CP_CLOSE', 2))
    D2 = binary_closing(np.pad(inkk, k_ + 1), iterations=k_)[k_ + 1:-k_ - 1, k_ + 1:-k_ - 1]
    C, L = extract_corners(D2); st = single_view_starts(inkk, Vc, E, None, C=C, L=L)
    px, y = single_view_fit(inkk, Vc, E, None, starts=st, keep=int(os.environ.get('KEEP', 4)))
    return px, y, Vc
row, fam = ARGV[0], ARGV[1]
fgrid = [Fr(s) for s in ARGV[2].split(',')] if len(ARGV) > 2 else None
t0 = time.time(); results = []

if row == 'x27':
    a8 = np.array(Image.open(os.path.expanduser('~/scratch/dx29/g8o-11.png')).convert('L')) < 128
    X0, Y0, X1, Y1 = 1390, 1650, 1970, 2340
    big = a8[Y0:Y1, X0:X1]; ink = big[:big.shape[0] // 2 * 2, :big.shape[1] // 2 * 2].reshape(big.shape[0] // 2, 2, big.shape[1] // 2, 2).any((1, 3))
    # hand corners (page px at 400 dpi, read off 3x and 2x gridded enlargements): piece first (A apex, J, E, I, B, D, G, F, H, K,
    # L hidden), then the dashed parent (triangular prism TL, TR, BL, BR, front bottom; hexagonal prism top-left, top-right, the two
    # on the back top edge, bottom-right)
    HPc = np.array([[1577, 1787], [1531, 2186], [1788, 1988], [1665, 2157], [1632, 1809],
                    [1657, 1960], [1769, 2027], [1793, 2057], [1773, 2074], [1530, 2121], [1638, 2027]], float)
    HPp = np.array([[1407, 1732], [1952, 1661], [1404, 2122], [1957, 2067], [1747, 2330],
                    [1530, 1818], [1868, 1797], [1602, 1705], [1750, 1685], [1876, 2165]], float)
    H = (HPc - [X0, Y0]) / 2; Hp = (HPp - [X0, Y0]) / 2; Hall = np.vstack([H, Hp]); wh = (ink.shape[1], ink.shape[0])
    WIN = ink_window(ink.shape, H); inkW = ink & WIN
    tri = [(1, 0), (-1, 1), (0, -1)]
    cart = lambda v, a: (float(v[0]) + float(v[1]) / 2, 3 ** .5 / 2 * float(v[1]), a * float(v[2]))
    def tri_parents(a):
        C = [np.array(cart((u, v, 0), 1))[:2] for u, v in tri]
        T = [list(c) + [s * a] for c in C for s in (1, -1)]
        Hx = [list(C[i] + k * (C[(i + 1) % 3] - C[i]) / 3) + [s * a] for i in range(3) for k in (1, 2) for s in (1, -1)]
        return [T, Hx]
    mode = os.environ.get('FF_MODE', 'fit'); agrid = [float(x) for x in os.environ.get('FF_A', '0.5,0.65,0.8,1.0,1.2,1.4,1.7,2.0,2.4').split(',')]
    members = []
    if fam in ('b', 'c'):
        G = ns_exec(os.path.join(ST, '2026-12-23-goldberg-part5-enneahedra', 'scripts', 'pinunions9.py'), 'allok = True\ndef target')
        hexH = [((Fr(1), Fr(1, 2), Fr(0)), Fr(1, 2)), ((Fr(-1, 2), Fr(1, 2), Fr(0)), Fr(1, 2)), ((Fr(-1, 2), Fr(-1), Fr(0)), Fr(1, 2))]
        posesA = {}
        # the parent depends on a only: its pose is read once per a on the five triangular-prism hand corners alone (the piece is
        # then placed by each of the twelve symmetries of the prism, D3h, which carry the parent onto itself)
        Hp5 = Hp[:5]; c3, s3 = -0.5, 3 ** .5 / 2
        Rz = np.array([[c3, -s3, 0], [s3, c3, 0], [0, 0, 1]]); My = np.diag([1, -1, 1.]); Mz = np.diag([1, 1, -1.])
        SYM = [np.linalg.matrix_power(Rz, k) @ m1 @ m2 for k in range(3) for m1 in (np.eye(3), My) for m2 in (np.eye(3), Mz)]
        for a in agrid:
            T = np.array(tri_parents(a)[0]); ps = read_pose(T, Hp5, wh)
            out = []
            for m, md, y in ps[:3]:
                y = icp_rigid(T, Hp5, y); Vpar = np.unique(np.round(np.vstack(tri_parents(a)), 9), axis=0)
                d5 = np.linalg.norm(Hp5[:, None] - proj(T, y)[None], axis=2).min(1); d10 = np.linalg.norm(Hp[:, None] - proj(Vpar, y)[None], axis=2).min(1)
                out.append((m, md, y)); print(f'  parent a = {a}: prism pose, the 5 prism hand corners max {d5.max():.1f} px; all 10 parent hand corners '
                                              f'(with the hexagonal prism) max {d10.max():.1f}, mean {d10.mean():.1f} px', flush=True)
            posesA[a] = out
        for f in (fgrid or [Fr(1, 10), Fr(3, 20), Fr(1, 5), Fr(1, 4), Fr(3, 10), Fr(7, 20), Fr(2, 5)]):
            pcs, _ = G['tri_cluster'](f, Fr(0)); P = pcs[0]; HPh = G['hullH'](sorted(set(P)))
            Hm = HPh + hexH if fam == 'b' else HPh; Vm = G['polyF'](Hm); s = G['sig'](Vm, Hm)
            if fam == 'b' and str(s).split()[-1] != '341-1(10)': print(f"  f = {f}: {s} (not 8-XXVII; skipped)"); continue
            if fam == 'c' and str(s).split()[0] != 'F7': print(f"  f = {f}: {s} (not 7-XXIX; skipped)"); continue
            for a in agrid: members.append((f'f={f} a={a}', s, np.array([cart(v, a) for v in Vm]), tri_parents(a), posesA[a]))
    elif fam == 'a':
        G = ns_exec(os.path.join(ST, '2026-12-14-goldberg-part4-octahedra', 'scripts', 'exact_parts.py'), 'h = Fr(1, 2)')
        TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
        cone_H = lambda forms: [(tuple(-x for x in f), 0) for f in forms]
        planes = [(-3, -1, -2), (-2, -3, 1), (1, -2, 3)]
        for sg in itertools.product((1, -1), repeat=3):
            C = [tuple(s * x for x in n) for s, n in zip(sg, planes)]; Hh = TO + cone_H(C); V = G['polytope'](Hh)
            if len(V) >= 4 and G['volume'](V, G['faces'](V, Hh)) > 0:
                s = G['signature'](V, G['faces'](V, Hh)); break
        TOV = sorted({tuple(sg_[i] * pp[i] for i in range(3)) for pp in itertools.permutations((0, 1, 2)) for sg_ in itertools.product((1, -1), repeat=3)})
        print(f'  (a) vol {G["volume"](V, G["faces"](V, Hh))}, {s}')
        Vp = np.array([[float(x) for x in v] for v in V])
        # (a) cannot draw his triangular prism: its pose is read on the piece's own eleven hand corners (all eleven as anchors)
        os.environ['RP_NANCH'] = os.environ.get('RP_NANCH', '8')
        members.append(('rigid', s, Vp, [TOV], read_pose(np.unique(np.round(Vp, 9), axis=0), H, wh)))
    for lab, s, Vp0, pars, poses in members:
        cand = []
        for m, md, y in poses:
            for g in (SYM if fam != 'a' else [np.eye(3)]):
                Vg = Vp0 @ g.T; y2 = y if fam != 'a' else icp_rigid(np.unique(np.round(Vp0, 9), axis=0), H, y)
                d = np.linalg.norm(H[:, None] - proj(Vg, y2)[None], axis=2).min(1)
                cand.append(((d < TOL).sum(), float(np.sqrt((d ** 2).mean())), y2, d, Vg))
        if not cand: print(f'  {fam} {lab}: no read pose'); continue
        cand.sort(key=lambda c: (c[1], -c[0])); c0 = cand[0]; Vp = c0[4]
        Vfull, Efull = edges_of([Vp] + pars); Vpc, Epc = edges_of([Vp])
        nH = len(H)
        line = f'  {fam} {lab} {s}: best placement puts {c0[0]}/{nH} piece hand corners within {TOL:.0f} px, rms {c0[1]:.1f} px'
        if mode == 'screen': print(line, flush=True); results.append(dict(lab=lab, n=int(c0[0]), rms=c0[1])); continue
        bestF = bestW = None
        for n_, r_, y, _, Vg_ in cand[:NREF]:
            VF_, EF_ = edges_of([Vg_] + pars); VP_, EP_ = edges_of([Vg_])
            sF, yF = refine_on(ink, VF_, EF_, y); sW, yW = refine_on(inkW, VP_, EP_, y)
            if bestF is None or sF < bestF[0]: bestF = (sF, yF, Vg_)
            if bestW is None or sW < bestW[0]: bestW = (sW, yW, VP_)
        aW, yA, VcA = auto_fit(inkW, Vpc, Epc)
        if aW < bestW[0]: bestW = (aW, yA, VcA)
        dH = np.linalg.norm(H[:, None] - proj(bestW[2], bestW[1])[None], axis=2).min(1)
        print(line + f'; FULL {bestF[0]:.2f} px; WIN {bestW[0]:.2f} px (automatic starts {aW:.2f}); piece hand corners at the WIN pose: '
              f'max {dH.max():.1f}, mean {dH.mean():.1f} px', flush=True)
        results.append(dict(lab=lab, full=bestF[0], win=bestW[0], yF=bestF[1].tolist(), yW=bestW[1].tolist(), VW=bestW[2].tolist(), VF=bestF[2].tolist(),
                            Vp=Vp.tolist(), pars=[np.asarray(p, float).tolist() for p in pars], dH=dH.tolist()))
    if results and mode != 'screen':
        tag = os.environ.get('FF_TAG', '')
        b = min(results, key=lambda r: r['full']); V_, E_ = edges_of([np.array(b['VF'])] + [np.array(p) for p in b['pars']])
        overlay2(ink, V_, E_, np.array(b['yF']), f'{OUT}/x27-{fam}{tag}-full.png', Hall)
        print(f'BEST x27 {fam} full: {b["full"]:.2f} px at {b["lab"]} (its WIN {b["win"]:.2f})', flush=True)
        b = min(results, key=lambda r: r['win']); V_, E_ = edges_of([np.array(b['VW'])])
        overlay2(ink, V_, E_, np.array(b['yW']), f'{OUT}/x27-{fam}{tag}-win.png', H)
        print(f'BEST x27 {fam} win: {b["win"]:.2f} px at {b["lab"]} (its FULL {b["full"]:.2f})', flush=True)

elif row == 'x23':
    R = json.load(open(os.path.join(HERE, 'dsweep_readpose_rows.json')))['10-XXIII']
    x0, y0_, x1, y1 = R['box']; ink = PAGES[R['page']][y0_:y1, x0:x1].copy(); H = np.array(R['hand'], float) - [x0, y0_]
    sys.path.insert(0, os.path.join(ST, '2026-12-23-goldberg-part6-decahedra', 'scripts'))
    from exact_cuts import hullH as hH, piece as pc, signature as sgn
    def P0(f): return sorted({tuple(Fr(x) for x in p) for p in [(1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2*f, 1), (1, 1, -1), (0, 0, -1)]})
    sx = lambda p: (2 - p[0], p[1], p[2]); sz = lambda p: (p[0], p[1], -2 - p[2]); ht = lambda p: sx(sz(p))
    ts = [Fr(k, 8) for k in range(1, 8)]
    if fam == '10-XXIII': planes = [(s * t, 1) for t in ts for s in (1, -1)]; want = '10144-48'
    elif fam == '9-XXII': planes = [(1, s * t) for t in ts for s in (1, -1)]; want = '153-46'
    elif fam == '8-XXXIX': planes = [(1, 1), (1, -1)]; want = None
    for f in (fgrid or [Fr(1, 8), Fr(1, 6), Fr(1, 5), Fr(1, 4), Fr(3, 10), Fr(1, 3), Fr(3, 8), Fr(2, 5), Fr(9, 20)]):
        P = P0(f); U = sorted(set(P) | {sx(p) for p in P} | {sz(p) for p in P} | {ht(p) for p in P})
        V, F = pc(hH(U)); sU = sgn(V, F)
        if sU[2] != '74-74': print(f'  f = {f}: cluster {sU} (not 74-74; skipped)'); continue
        Vc = np.array([[float(x) for x in v] for v in V])
        poses = read_pose(np.unique(np.round(Vc, 9), axis=0), H, (ink.shape[1], ink.shape[0]))
        if poses: print(f'  f = {f}: parent 74-74 alone, best read pose places {poses[0][0]}/{len(H)} hand corners within {TOL:.0f} px (mean {poses[0][1]:.1f})', flush=True)
        for a, b in planes:
            Vh, Fh = pc(hH(V) + [((Fr(a), 0, Fr(b)), Fr(a) - Fr(b))]); s = sgn(Vh, Fh)
            if want and s[2] != want: print(f'  {fam} f={f} plane ({a},0,{b}): {s[2]} (row not {want}; skipped)'); continue
            Vp = np.array([[float(x) for x in v] for v in Vh]); Vf, Ef = edges_of([Vp, Vc]); best = None
            for m, md, y in poses[:NREF]:
                sc, yy = refine_on(ink, Vf, Ef, y)
                if best is None or sc < best[0]: best = (sc, yy, Vf)
            aut = ''
            if os.environ.get('FF_AUTO', '1') == '1':   # dsweep_fit's automatic starts as well (the better is kept), for every model alike
                a_, ya, Va = auto_fit(ink, Vf, Ef); aut = f' (automatic starts {a_:.2f})'
                if a_ < best[0]: best = (a_, ya, Va)
            dH = np.linalg.norm(H[:, None] - proj(best[2], best[1])[None], axis=2).min(1)
            print(f'  {fam} f={f} plane ({a},0,{b}) {s[2]} F{s[0]} E{s[1]}: chamfer {best[0]:.2f} px{aut}; hand->model corners max {dH.max():.1f} '
                  f'mean {dH.mean():.1f}; piece-on-ink {on_ink(ink, best[2], [e for e in Ef if e[0] < len(Vp)], best[1]):.2f}', flush=True)
            results.append(dict(lab=f'f={f} ({a},0,{b})', sc=best[0], y=best[1].tolist(), V=best[2].tolist(), E=[list(map(int, e)) for e in Ef], dH=dH.tolist()))
    if results:
        b = min(results, key=lambda r: r['sc'])
        tag = os.environ.get('FF_TAG', '')
        overlay2(ink, np.array(b['V']), [tuple(e) for e in b['E']], np.array(b['y']), f'{OUT}/x23-{fam}{tag}.png', H)
        print(f'BEST x23 {fam}: {b["sc"]:.2f} px at {b["lab"]}', flush=True)
json.dump(results, open(f'{OUT}/{row}-{fam}{os.environ.get("FF_TAG", "")}.json', 'w'))
print(f'FINAL ok ({time.time() - t0:.0f} s)')
