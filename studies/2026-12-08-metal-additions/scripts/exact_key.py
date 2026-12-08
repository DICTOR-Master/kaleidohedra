# DICTO · dictospheres.com — Steps 1-2, exact: every placement of one close-packed cell on another, which of them tilt the layers,
# which are real, and what each key keeps (DICTO 8 Dec 2026, metal additions points 1, 2, 6). With Claude (Anthropic).
# A PLACEMENT puts a congruent copy of cell B (RD or TRD) on a face f of cell A (at the origin) so that a face g of B covers f exactly,
# B on the far side: for every pair (f, g) with the same number of corners and every matching of their corners (rotations and
# reversals), the unique isometry with B on the far side, if it exists (proper or improper; both cells are achiral). Exact in Q:
# L(g1 - g0) = f1 - f0, L(g2 - g0) = f2 - f0, L(n_g) = ±n_f with n = G^-1(e1 x e2); L orthogonal for G (L^T G L = G) and every corner
# carried onto its partner are checked exactly.
# TILTED: B's layer planes not parallel to A's (L e_z ≠ ±e_z; e_z is G-orthogonal to the layers).
# REAL: there is a close-packed stacking (layers -2..2, A's own neighbours fixed) in which the placed copy of B is exactly the cell of
# its site WITH the stacking's axis (each cell carries its layer axis e_z; for the RD, whose corners have four three-fold axes, the axis
# is not visible in the corners, so a tilted RD can have the corners of a true cell: reported as 'same corners only'). Completeness: every true contact of every such stacking is a placement.
# Keys (marks on the faces; a placement is kept when the marks fit):
#   E  equator colour: the RD's six in-plane rhombi are marked; marked faces meet only marked faces;
#   D  pole dot: every between-layer rhombus (RD and TRD) carries a dot at its pole corner (the corner farthest from the cell's
#      equatorial plane; an obtuse corner); a dotted face meets only a dotted face, and B's dot must land on the corner of f opposite
#      f's dot (dot to undotted corner);
#   Dp the same dot, permissive: a dotted face may meet an undotted one (the rule applies only when both carry dots);
#   A  arrow: on every face the cell's axis projected into the face, pointing up the axis; a placement is kept when the two arrows
#      point the same way (it rejects every real placement that reverses the axis; FAITHFUL below asks only that no tilted placement
#      is kept and every real contact is still realised, the condition Theorem 6 uses);
#   P  edge pair: on each in-plane rhombus of the RD, the two opposite edges with the larger axial component (the edges a stretch along
#      the axis lengthens) are marked; marked faces meet only marked faces, marked edges onto marked edges.
# FAITHFUL key: keeps no tilted placement and still realises every real contact.
# Controls (must PASS): every true contact is a placement; untilted <=> real; the key P+D is faithful (ideal ratio); the dot alone is
# faithful in a tuned lattice (t ≠ 1, argument). Controls (must FAIL): rule (a) "dot meets dot" keeps a real between-layer contact (it
# keeps none); the key E+D (the earlier claim, which checked only unmarked faces) is faithful (it is not: in-plane RD placements tilt).
# Run: python3 exact_key.py [t]   (t = s^2, default 1)
import itertools, sys
from fractions import Fraction as Fr
from cpx import *

T_ARG = Fr(sys.argv[1]) if len(sys.argv) > 1 else Fr(1)


def faces_of(kind, g):
    c = prototype(kind); out = []
    for w, f in c['faces']:
        d = {'cell': kind, 'w': w, 'f': f, 'cls': ('RDin' if kind == 'RD' else 'TRDin') if is_inplane(w) else 'btw'}
        if d['cls'] == 'btw':
            ks = [abs(x[2]) for x in f]; d['dot'] = ks.index(max(ks))
        if d['cls'] == 'RDin':
            dk = [abs(f[(i + 1) % 4][2] - f[i][2]) for i in range(4)]; m = max(dk)
            d['edges'] = {frozenset((i, (i + 1) % 4)) for i in range(4) if dk[i] == m}
        # arrow: the cell's axis e_z projected into the face plane (G-orthogonal projection), pointing up the axis
        n = norm_cov(sub(f[1], f[0]), sub(f[2], f[0]), g); d['arrow'] = sub(EZ, mul(dot(EZ, n, g) / dot(n, n, g), n))
        out.append(d)
    return c, out


def placements(FA, FB, g):
    gi = inv3(g); out = []
    for fa in FA:
        for fb in FB:
            f, h = fa['f'], fb['f']; k = len(f)
            if len(h) != k: continue
            for r in range(k):
                for rev in (True, False):
                    pi = [((r - i) % k) if rev else ((r + i) % k) for i in range(k)]
                    # distance test first (congruence of the corner sets under this matching)
                    if any(dot(sub(h[i], h[j]), sub(h[i], h[j]), g) != dot(sub(f[pi[i]], f[pi[j]]), sub(f[pi[i]], f[pi[j]]), g)
                           for i in range(k) for j in range(i + 1, k)): continue
                    e1g, e2g = sub(h[1], h[0]), sub(h[2], h[0]); e1f, e2f = sub(f[pi[1]], f[pi[0]]), sub(f[pi[2]], f[pi[0]])
                    ng, nf = mat_vec(gi, cross(e1g, e2g)), mat_vec(gi, cross(e1f, e2f))
                    for eps in (1, -1):
                        L = mat_mul(from_cols(e1f, e2f, mul(eps, nf)), inv3(from_cols(e1g, e2g, ng)))
                        T = sub(f[pi[0]], mat_vec(L, h[0]))
                        # far side: B's site T and A's site 0 on opposite sides of f's plane
                        sideA = dot(mul(-1, f[0]), nf, g)
                        sideB = dot(sub(T, f[0]), nf, g)
                        if not (sideA * sideB < 0): continue
                        if mat_mul(transpose(L), mat_mul(g, L)) != g: continue
                        assert all(add(mat_vec(L, h[i]), T) == f[pi[i]] for i in range(k))
                        out.append({'fa': fa, 'fb': fb, 'pi': pi, 'L': L, 'T': T, 'g': g})
    return out


def tilted(p): return mat_vec(p['L'], EZ) not in (EZ, mul(-1, EZ))


def window_cells(A, kindB, T):
    """All true cells (corner sets) of the site T in stackings of layers -2..2 around A's site (A's neighbours fixed)."""
    pos = {-1: A['prev'], 0: 'A', 1: A['nxt']}; out = []
    for p2, n2 in itertools.product('ABC', repeat=2):
        if p2 == pos[-1] or n2 == pos[1]: continue
        L = dict(pos); L[-2] = p2; L[2] = n2; k = int(T[2])
        if abs(k) > 1: continue
        own = L[k]; prev, nxt = L[k - 1], L[k + 1]
        # T must be a site of layer k (position own)
        d = sub(T[:2] + (Fr(0),), POS[own] + (Fr(0),))
        if d[0].denominator != 1 or d[1].denominator != 1: continue
        C, _ = cell(neighbours(prev, own, nxt))
        out.append((frozenset(add(T, x) for x in C), letter(prev, nxt)))
    return out


def run(t):
    g = G(t)
    PR = {}; FS = {}
    for kd in ('RD', 'TRD'): PR[kd], FS[kd] = faces_of(kd, g)
    allp = []
    for ka, kb in itertools.product(('RD', 'TRD'), repeat=2):
        for p in placements(FS[ka], FS[kb], g): p['ka'], p['kb'] = ka, kb; allp.append(p)
    # real test (coordinates of the true tiling do not depend on t)
    real_sets = {}
    for p in allp:
        A = PR[p['ka']]; B = PR[p['kb']]
        placed = frozenset(add(mat_vec(p['L'], x), p['T']) for x in B['corners'])
        cand = window_cells(A, p['kb'], p['T'])
        p['geo'] = any(placed == s for s, _ in cand)        # same corner set as a true cell (an RD's axis is invisible in its corners)
        p['real'] = p['geo'] and not tilted(p)               # real: the true cell with the stacking's axis
        p['placed'] = placed
    # completeness: every true neighbour cell of A in every window is some placement
    complete = True; ntrue = 0
    for ka in ('RD', 'TRD'):
        A = PR[ka]
        for w in A['nb']:
            for s, lt in window_cells(A, None, w):
                ntrue += 1
                if not any(p['ka'] == ka and p['placed'] == s and p['real'] for p in allp): complete = False
    return PR, FS, allp, complete, ntrue


def fits(p, key):
    fa, fb, pi = p['fa'], p['fb'], p['pi']
    if 'E' in key and ((fa['cls'] == 'RDin') != (fb['cls'] == 'RDin')): return False
    if 'P' in key:
        if (fa['cls'] == 'RDin') != (fb['cls'] == 'RDin'): return False
        if fa['cls'] == 'RDin':
            img = {frozenset(pi[i] for i in e) for e in fb['edges']}
            if img != fa['edges']: return False
    if 'A' in key:          # arrow: B's arrow, carried by L, must point the same way as A's arrow
        a, b = p['fa']['arrow'], mat_vec(p['L'], p['fb']['arrow']); g = p['g']
        if dot(a, b, g) <= 0 or dot(a, b, g) ** 2 != dot(a, a, g) * dot(b, b, g): return False
    for D in ('D', 'Dp', 'Da'):
        if D in key:
            da, db = 'dot' in fa, 'dot' in fb
            if da != db:
                if D == 'Dp': continue
                return False
            if da and db:
                target = fa['dot'] if D == 'Da' else (fa['dot'] + 2) % 4
                if pi[fb['dot']] != target: return False
    return True


if __name__ == '__main__':
    t = T_ARG; PR, FS, allp, complete, ntrue = run(t); ok = True
    print(f'stretch t = s^2 = {t}: placements {len(allp)}; tilted {sum(tilted(p) for p in allp)}; untilted {sum(not tilted(p) for p in allp)}; '
          f'real {sum(p["real"] for p in allp)}; same corners as a true cell but tilted {sum(p["geo"] and tilted(p) for p in allp)}; true contacts checked {ntrue}; every true contact a placement: {complete}')
    unt_real = all(p['real'] == (not tilted(p)) for p in allp)
    print(f'untilted <=> real: {unt_real}')
    # by face-class pair
    tab = {}
    for p in allp:
        key = (p['fa']['cls'], p['fb']['cls']); a = tab.setdefault(key, [0, 0, 0]); a[0] += 1; a[1] += tilted(p); a[2] += p['real']
    print('face classes (A, B): placements / tilted / real')
    for k, v in sorted(tab.items()): print(f'   {k}: {v[0]} / {v[1]} / {v[2]}')
    # structure: per face pair, the tilted matchings are the real ones composed with the face's half-turn (between) or a diagonal mirror (RD in-plane)
    from collections import defaultdict
    per = defaultdict(list)
    for p in allp: per[(id(p['fa']), id(p['fb']))].append(p)
    half_ok = mirror_ok = True; nb_pairs = nr_pairs = 0; ntl = set()
    for lst in per.values():
        ca, cb = lst[0]['fa']['cls'], lst[0]['fb']['cls']
        R = [tuple(p['pi']) for p in lst if not tilted(p)]; Tt = [tuple(p['pi']) for p in lst if tilted(p)]
        if ca == cb == 'btw':
            nb_pairs += 1
            half_ok &= len(R) == 2 and all(tuple((x + 2) % 4 for x in r) in Tt for r in R); ntl.add(len(Tt))
        if ca == cb == 'RDin':
            nr_pairs += 1
            # the diagonal mirrors of f: corners i -> -i (fixing 0, 2) and i -> 2 - i (fixing 1, 3) mod 4
            mir = lambda r, m: tuple(((m - x) % 4) for x in r)
            half = lambda r: tuple((x + 2) % 4 for x in r)
            mirror_ok &= len(R) == 2 and sorted(half(r) for r in R) == sorted(R) and sorted(Tt) == sorted({mir(r, m) for r in R for m in (0, 2)})
    fb0 = next(f for f in FS['RD'] if f['cls'] == 'btw')['f']; g = G(t)
    print(f'between|between: {nb_pairs} face pairs, each with 2 real matchings whose half-turns are tilted: {half_ok}; tilted matchings per pair {sorted(ntl)}; '
          f'between face squared sides/diagonals at this t: {sorted(str(dot(sub(a, b), sub(a, b), g)) for a, b in itertools.combinations(fb0, 2))}')
    if t == 1: print(f'RD in-plane|RD in-plane: {nr_pairs} face pairs, real = a matching and its half-turn, tilted = the two diagonal mirrors: {mirror_ok}')
    ok &= complete and unt_real and half_ok and (mirror_ok or t != 1)
    # keys
    res = {}
    for key in ((), ('E',), ('E', 'D'), ('P', 'D'), ('D',), ('Dp',), ('E', 'Da'), ('P',), ('A',), ('A', 'D')):
        kept = [p for p in allp if fits(p, key)]
        tl = sum(tilted(p) for p in kept); rl = [p for p in kept if p['real']]
        # every real configuration still realised by some kept placement?
        allreal = {(p['ka'], p['placed']) for p in allp if p['real']}; keptreal = {(p['ka'], p['placed']) for p in rl}
        bypair = {}
        for p in rl: bypair[(p['ka'], p['kb'])] = bypair.get((p['ka'], p['kb']), 0) + 1
        faithful = tl == 0 and keptreal == allreal
        res[key] = (tl, len(rl), faithful)
        if key == ('A',):
            rev = sum(1 for p in allp if p['real'] and mat_vec(p['L'], EZ) == mul(-1, EZ)); rej = sum(1 for p in allp if p['real'] and not fits(p, key))
            print(f'arrow key: real placements reversing the axis {rev}; real placements rejected {rej} (each reversing: {rev == rej})')
        print(f'key {"+".join(key) or "none"}: kept {len(kept)}; tilted kept {tl}; real kept {len(rl)} {bypair}; every real contact still realised: {keptreal == allreal}; FAITHFUL: {faithful}')
    if t == 1:
        ok &= res[('P', 'D')][2] and res[()][0] == 936 and res[('E',)][0] == 360   # 360 = 288 between (half-turns) + 72 in-plane RD (diagonal mirrors); the earlier study counted only the 288
        ctrl_a = any(fits(p, ('E', 'Da')) and p['real'] and p['fa']['cls'] == p['fb']['cls'] == 'btw' for p in allp); ctrl_ED = res[('E', 'D')][2]
        print(f'control rule (a) dot meets dot keeps a real between-layer contact: {ctrl_a} (must be False); control E+D faithful: {ctrl_ED} (must be False)')
        ok &= not ctrl_a and not ctrl_ED
        ok &= res[('A',)][0] == 144 and res[('A', 'D')][2]   # arrow alone keeps 144 tilted between-layer placements; arrow + dot faithful
    else:
        ok &= res[('D',)][2] and not res[()][2]
        print(f'stretched lattice: the dot alone is faithful: {res[("D",)][2]}; no mark (must not be faithful): {res[()][2]}')
    print('FINAL ok' if ok else 'FINAL FAIL')
