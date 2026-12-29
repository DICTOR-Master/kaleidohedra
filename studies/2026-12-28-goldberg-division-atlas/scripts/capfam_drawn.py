"""Cap-height family, the drawn invariants (29 Dec 2026). Purpose: for Goldberg's drawings of 10-XV and 10-XVII (parent the
double bee-cell, dashed) and the bee-cell parents drawn with 10-XIV and 10-XXIII, read every parallel-projection invariant that
the one-parameter family DB(c) fixes, give the c each one implies, and fit one c per drawing and one shared c by a labelled
affine least-squares fit of all read corners (8 affine numbers + c per drawing). Corners read by hand on 4x gridded enlargements
(grid every 10 page px; page px of g10m-PAGE-PAGE.png, 200 dpi), labels from the drawn edges (apex joined to the three long-edge
tops L, M, R; the far corners S_LM, S_MR of the two front cap rhombi joined to L, M and to M, R).
Model (exact, Fractions): an affine frame of DB(c): long-edge feet L = (1,0), M = (0,1), R = (-1,-1) (any affine image of a
regular hexagon), short-edge feet -R, -L, -M (S_LM, S_MR, S_RL), heights: long +-1, short +-(1 - 2c), apexes +-(1 + 2c) on the axis.
Checked here against the exact Voronoi construction (capfam_theory.cell) at several c: one affine map carries all 14 corners and
the cut corners of 10-XV and 10-XVII exactly. Invariants of DB(c) in every parallel view of every affine image:
  P: each cap face is a parallelogram: A + S - P - Q = 0 for the face (apex A, sides P, Q, far corner S)  [no c]
  K: cap height (apex to the mean of L, M, R) : long lateral edge = c
  H: short lateral edge : long lateral edge = 1 - 2c
  10-XV  (plane through the 2-fold axis along M and S_LM bottom, S_MR top): it meets edge R at t = c from the top, edge L at 1 - c
  10-XVII (plane through that axis and L bottom, R top): it meets the cap edge M -> S_MR (top) and M -> S_LM (bottom) at
          p = 1 / (1 + 2c) from M.
Prints each invariant drawn and the c it implies, the labelled fit (per drawing and shared) with 1.5 px corner noise and
leave-one-out spread, and the rms at c = 1/4. FINAL ok = construction check passed and every line printed.
Run on the compute host: python3 (geometry env) capfam_drawn.py. With Claude (Anthropic)."""
import sys, os
import numpy as np
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from capfam_theory import cell, halves, piece, signature

def frame(c):
    """labelled corners of DB(c) and of the two cut pieces' cut corners, affine frame, exact"""
    c = Fr(c); h = 1 - 2 * c; a = 1 + 2 * c
    L, M, R = (Fr(1), Fr(0)), (Fr(0), Fr(1)), (Fr(-1), Fr(-1))
    neg = lambda p: (-p[0], -p[1])
    P = {'A_t': (0, 0, a), 'A_b': (0, 0, -a)}
    for nm, f in (('L', L), ('M', M), ('R', R)):
        P[nm + '_t'] = (f[0], f[1], Fr(1)); P[nm + '_b'] = (f[0], f[1], Fr(-1))
    for nm, f in (('SLM', neg(R)), ('SMR', neg(L)), ('SRL', neg(M))):
        P[nm + '_t'] = (f[0], f[1], h); P[nm + '_b'] = (f[0], f[1], -h)
    P = {k: tuple(Fr(x) for x in v) for k, v in P.items()}
    lerp = lambda p, q, t: tuple(p[i] + t * (q[i] - p[i]) for i in range(3))
    XV = {'cutR': lerp(P['R_t'], P['R_b'], c), 'cutL': lerp(P['L_t'], P['L_b'], 1 - c)}
    pp = 1 / (1 + 2 * c)
    XVII = {'cutMS_t': lerp(P['M_t'], P['SMR_t'], pp), 'cutMS_b': lerp(P['M_b'], P['SLM_b'], pp)}
    return P, XV, XVII

def construction_check(c):
    """one affine map frame -> exact cell(c) carries all 14 corners onto the cell's corners, and the cut corners onto corners of
    the exact pieces 10-XV, 10-XVII (planes through the 2-fold axis as in capfam_theory)"""
    P, XV, XVII = frame(c)
    V, F, H, Gm = cell(Fr(c)); S = set(V)
    s = lambda p: sum(p)
    apex_t = max(V, key=s); apex_b = min(V, key=s)
    # long tops: the three corners joined to the top apex; choose L, M, R and find the map; try all orders
    tops = sorted([v for v in V if s(v) == 1])
    import itertools
    def solve(src, dst):
        A = [[*src[i], Fr(1)] for i in range(4)]
        # 4x4 exact solve for each output coordinate
        def gauss(A, b):
            n = 4; M_ = [row[:] + [b[i]] for i, row in enumerate(A)]
            for col in range(n):
                piv = next((r for r in range(col, n) if M_[r][col] != 0), None)
                if piv is None: return None
                M_[col], M_[piv] = M_[piv], M_[col]
                for r in range(n):
                    if r != col and M_[r][col] != 0:
                        f = M_[r][col] / M_[col][col]; M_[r] = [x - f * y for x, y in zip(M_[r], M_[col])]
            return [M_[i][n] / M_[i][i] for i in range(n)]
        cols = [gauss(A, [dst[i][k] for i in range(4)]) for k in range(3)]
        if any(x is None for x in cols): return None
        return lambda p: tuple(sum(cols[k][j] * q for j, q in enumerate([*p, Fr(1)])) for k in range(3))
    for Lx, Mx, Rx in itertools.permutations(tops):
        f = solve([P['A_t'], P['L_t'], P['M_t'], P['R_t']], [apex_t, Lx, Mx, Rx])
        if f is None: continue
        if {f(p) for p in P.values()} != S: continue
        ok = {}
        for sym, cuts, gold in (('10-XV', XV, '20 1072-48'), ('10-XVII', XVII, '20 1153-48')):
            found = False
            for kind, n, v, sg, vh in halves(V, F, H, (-2, 1, 1)):
                if f'{sg[1]} {sg[2]}' != gold: continue
                Vp, Fp = piece(H + [(n, Fr(0))]); Vq, Fq = piece(H + [(tuple(-x for x in n), Fr(0))])
                if all(f(q) in set(Vp) or f(q) in set(Vq) for q in cuts.values()): found = True
            ok[sym] = found
        if all(ok.values()): return True
    return False

D = {  # hand readings, page px (4x grid); see the docstring for the labels
 '10-XV': dict(A_t=(1391, 516), L_t=(1309.75, 577), M_t=(1396, 572), R_t=(1478.5, 576), SLM_t=(1339.75, 630.75), SMR_t=(1445, 638),
               A_b=(1392.25, 813.25), L_b=(1307.25, 770.75), M_b=(1393, 752), R_b=(1471.5, 760.75), SLM_b=(1334.75, 695.75), SMR_b=(1443.5, 690),
               cutR=(1476, 624), cutL=(1307, 710)),
 '10-XVII': dict(A_t=(402, 1021.5), L_t=(327.75, 1084.5), M_t=(405.25, 1077), R_t=(495.25, 1083.25), SLM_t=(353.25, 1147), SMR_t=(462, 1148.25),
                 A_b=(409, 1320.75), L_b=(326.5, 1275.75), M_b=(409.5, 1260.75), R_b=(490.25, 1262), SLM_b=(352, 1207), SMR_b=(459.5, 1207),
                 cutMS_t=(451.5, 1135.75), cutMS_b=(372.75, 1225.75)),
 '10-XIV (parent 12-VI-0, c = 1/2 forced)': dict(A_t=(861.25, 511.5), L_t=(782, 569), M_t=(862.5, 556.5), R_t=(947.5, 572), SLM_t=(809, 633.2),
                 L_b=(775, 700.25), R_b=(946.25, 699)),
 '10-XXIII (drawn parent)': dict(A_t=(1257.75, 5), L_t=(1177, 56.25), M_t=(1259.5, 47.5), R_t=(1337, 68.75), SLM_t=(1204.7, 111.2),
                 SMR_t=(1309.3, 122.4), L_b=(1174, 191.25), R_b=(1336, 190.5)),
}
def v(p): return np.array(p, float)
def L2(a, b): return float(np.linalg.norm(v(b) - v(a)))

def invariants(name, d):
    print(f'== {name}')
    for cap in ('t', 'b'):
        if f'A_{cap}' not in d: continue
        A = v(d[f'A_{cap}'])
        for S, P_, Q in (('SLM', 'L', 'M'), ('SMR', 'M', 'R')):
            if f'{S}_{cap}' in d and f'{P_}_{cap}' in d and f'{Q}_{cap}' in d:
                e = A + v(d[f'{S}_{cap}']) - v(d[f'{P_}_{cap}']) - v(d[f'{Q}_{cap}'])
                print(f'   P  cap {cap} face (A, {P_}, {S}, {Q}): A + S - P - Q = ({e[0]:+.1f}, {e[1]:+.1f}) px, |.| {np.linalg.norm(e):.1f} '
                      f'(every member, every parallel view: 0)')
    longs = [L2(d[f'{k}_t'], d[f'{k}_b']) for k in 'LMR' if f'{k}_t' in d and f'{k}_b' in d and k != 'M']
    le = float(np.mean(longs))
    for cap in ('t', 'b'):
        if f'A_{cap}' in d and all(f'{k}_{cap}' in d for k in 'LMR'):
            k = L2(d[f'A_{cap}'], np.mean([v(d[f'{q}_{cap}']) for q in 'LMR'], 0)) / le
            print(f'   K  cap {cap}: cap height : long lateral edge = {k:.3f}  -> c = {k:.3f}   (long edges {", ".join(f"{x:.0f}" for x in longs)} px)')
    for S, side in (('SLM', 'L'), ('SMR', 'R')):
        if f'{S}_t' in d and f'{S}_b' in d:
            r = L2(d[f'{S}_t'], d[f'{S}_b']) / L2(d[f'{side}_t'], d[f'{side}_b'])
            print(f'   H  short edge {S} : long edge {side} = {r:.3f}  -> c = {(1 - r) / 2:.3f}')
    if 'cutR' in d:
        tR = L2(d['R_t'], d['cutR']) / L2(d['R_t'], d['R_b']); tL = L2(d['L_t'], d['cutL']) / L2(d['L_t'], d['L_b'])
        print(f'   X  10-XV cut on edge R at t = {tR:.3f} from the top -> c = {tR:.3f}; on edge L at {tL:.3f} -> c = {1 - tL:.3f}')
    if 'cutMS_t' in d:
        for cap, S in (('t', 'SMR'), ('b', 'SLM')):
            p = L2(d[f'M_{cap}'], d[f'cutMS_{cap}']) / L2(d[f'M_{cap}'], d[f'{S}_{cap}'])
            print(f'   X  10-XVII cut on cap edge M -> {S} ({cap}) at p = {p:.3f} from M -> c = {(1 / p - 1) / 2:.3f}')

def model_pts(c, name, keys):
    P, XV, XVII = frame(Fr(c).limit_denominator(10 ** 6)); allp = {**P, **XV, **XVII}
    return np.array([[float(x) for x in allp[k]] for k in keys])

def fit_rms(cs, sets):
    """sets: list of (name, keys, H); one affine map per drawing, c shared; returns rms px per c"""
    out = []
    for c in cs:
        se, n = 0.0, 0
        for name, keys, H in sets:
            X = np.c_[model_pts(c, name, keys), np.ones(len(keys))]; Mx = np.linalg.lstsq(X, H, rcond=None)[0]
            se += float(((X @ Mx - H) ** 2).sum()); n += len(keys)
        out.append(np.sqrt(se / n))
    return np.array(out)

if __name__ == '__main__':
    chk = all(construction_check(Fr(x)) for x in ('1/10', '1/4', '3/10', '2/5'))
    print(f'construction check (frame = exact Voronoi cell and exact 10-XV, 10-XVII cut corners, c = 1/10, 1/4, 3/10, 2/5): {chk}')
    for name, d in D.items(): invariants(name, d)
    cs = np.round(np.arange(0.02, 0.4901, 0.0025), 4)
    rng = np.random.default_rng(7)
    sets = {nm: (nm, list(D[nm]), np.array([D[nm][k] for k in D[nm]], float)) for nm in ('10-XV', '10-XVII')}
    def best(sl): r = fit_rms(cs, sl); i = int(r.argmin()); return cs[i], r[i], r
    res = {}
    for label, sl in (('10-XV', [sets['10-XV']]), ('10-XVII', [sets['10-XVII']]), ('shared (10-XV + 10-XVII)', list(sets.values()))):
        cb, rb, r = best(sl); r25 = r[int(np.argmin(abs(cs - 0.25)))]
        noise = []
        for _ in range(40):
            sl2 = [(n_, k_, H_ + rng.normal(0, 1.5, H_.shape)) for n_, k_, H_ in sl]; noise.append(best(sl2)[0])
        loo = []
        for j, (n_, k_, H_) in enumerate(sl):
            for i in range(len(k_)):
                sl2 = list(sl); sl2[j] = (n_, k_[:i] + k_[i + 1:], np.delete(H_, i, 0)); loo.append(best(sl2)[0])
        print(f'== labelled affine fit, {label}: best c = {cb:.4f}, rms {rb:.2f} px; at c = 1/4 rms {r25:.2f} px; '
              f'1.5 px corner noise: sd {np.std(noise):.4f}; leave-one-corner-out: {min(loo):.4f} to {max(loo):.4f}')
        res[label] = (cb, rb, r25)
        # residual per corner at the best c (drawing by drawing)
        for n_, k_, H_ in sl:
            X = np.c_[model_pts(cb, n_, k_), np.ones(len(k_))]; Mx = np.linalg.lstsq(X, H_, rcond=None)[0]
            e = np.linalg.norm(X @ Mx - H_, axis=1)
            print(f'   {n_} residual px at c = {cb:.4f}: ' + ', '.join(f'{k} {x:.1f}' for k, x in zip(k_, e)))
    print('FINAL ok' if chk else 'FINAL FAIL (construction check)')

# overlays (env CD_OVL=1): the labelled affine fit of each drawing at the shared best c and at c = 1/4, all edges of the parent
# and of the piece drawn in red over the page crop, hand corners in blue; files ~/scratch/capfam/cd-ROW-cC.png
if os.environ.get('CD_OVL') == '1':
    from PIL import Image
    from exact_cuts import hullH, edges as fedges
    BOX = {'10-XV': (5, (1291, 502, 1494, 829)), '10-XVII': (5, (309, 1007, 512, 1338))}
    def frame_edges(c, sym):
        P, XV, XVII = frame(c); h = 1 - 2 * Fr(c)
        H0 = hullH(list(P.values())); V0, F0 = piece(H0)
        n = (h, Fr(0), Fr(1)) if sym == '10-XV' else (Fr(1), Fr(0), Fr(1))
        Vp, Fp = piece(H0 + [(n, Fr(0))])
        E = [tuple(e) for e in fedges(F0)] + [tuple(e) for e in fedges(Fp)]
        return [(np.array([float(x) for x in a]), np.array([float(x) for x in b])) for a, b in E], signature(Vp, Fp)
    for sym in ('10-XV', '10-XVII'):
        pg, (x0, y0, x1, y1) = BOX[sym]
        ink = np.array(Image.open(os.path.expanduser(f'~/scratch/p6draw/g10m-{pg}-{pg}.png')).convert('L'))[y0:y1, x0:x1] < 128
        keys = list(D[sym]); Hh = np.array([D[sym][k] for k in keys], float)
        for c in (res['shared (10-XV + 10-XVII)'][0], 0.25):
            cF = Fr(c).limit_denominator(10 ** 4)
            X = np.c_[model_pts(cF, sym, keys), np.ones(len(keys))]; Mx = np.linalg.lstsq(X, Hh, rcond=None)[0]
            E, sg = frame_edges(cF, sym)
            im = np.stack([np.where(ink, 150, 255)] * 3, -1).astype(np.uint8)
            for a, b in E:
                pa, pb = np.r_[a, 1] @ Mx - [x0, y0], np.r_[b, 1] @ Mx - [x0, y0]
                for t in np.linspace(0, 1, int(np.linalg.norm(pb - pa)) * 2 + 2):
                    x, y = (1 - t) * pa + t * pb; xi, yi = int(round(x)), int(round(y))
                    if 0 <= yi < im.shape[0] and 0 <= xi < im.shape[1]: im[yi, xi] = [210, 0, 0]
            for x, y in (Hh - [x0, y0]).astype(int): im[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = [0, 110, 255]
            p = os.path.expanduser(f'~/scratch/capfam/cd-{sym}-c{float(c):.4f}.png')
            Image.fromarray(im).resize((im.shape[1] * 3, im.shape[0] * 3), Image.NEAREST).save(p)
            print(f'   overlay {p} (piece F{sg[0]} E{sg[1]} {sg[2]})')
