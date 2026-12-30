"""T1 tie (30 Dec 2026), part (b): machine enumeration of the divisions whose part-cone has fewer than three corners
(half-spaces and wedges: the hand classes H, L-A, L-B, L-C), replacing the hand Lemma 3 step; and the RUNNER reading for
these cones at every k (part of (a)).

Setting (README 'Division completeness'): a STRICT division of the parent is the parent cut by the K-images of one convex
cone C at the centre (K a subgroup of the parent's group G, transitive on the parts). A convex spherical polygon with fewer
than three corners is a hemisphere (no corner) or a lune (two antipodal corners, angle 2 pi / k).
Lemma 3' (corrected form of Lemma 3; proof in the README): a tiling of the sphere by k >= 3 congruent lunes is a PENCIL
(all lunes have the same poles +-a) or TWISTED (two complementary hemispheres, each tiled by a pencil of k/2 lunes whose
poles lie on the common boundary circle, the two pencils different; k even). Under STRICT the stabiliser of one
hemisphere acts on its half-circle of directions by a subgroup of {1, reflection}, so a twisted tiling has k = 4.

The machine part, exhaustive over G, with exact arithmetic (integers and rationals only):
 (H)  hemispheres: K-isohedral with 2 tiles iff some h in K reverses the normal n and K keeps the line n. Region of
      normals = union over h in G of the (-1)-eigenspace E_-(h) (K = <h> suffices). Computed from the 48 or 24 matrices.
 (P)  pencils: the lines a are cut into strata on which Stab_G(line a) is constant: the special subspaces E_+(g), E_-(g)
      (g not +-1) give circles and points; every circle is cut at every special point and every crossing. On a stratum
      the image Gamma of Stab_G(line a) in O(a-perp) is a finite subgroup of O(2), C_r or D_r. Isohedral partitions of the
      circle into k >= 3 equal arcs (lemma checked by the abstract model below): walls free (Gamma' = C_k, rotations) or
      every wall a fixed direction of a reflection of Gamma'. The free case needs a rotation of order k on a-perp
      (isolated lines a); the reflective case gives wedges whose walls are planes span(a, u), u fixed by a reflection of
      Gamma; each candidate is tested by the exact tiling test (dc_lib.tiling) under every subgroup of Stab_G(line a).
 (T)  twisted quarters Q = {n.x >= 0, m.x >= 0}, m perpendicular to n: an element r of K keeps the upper hemisphere and
      swaps its two quarters, so r n = n, r m = -m: r is the half-turn about n (n a 2-fold axis, m free) or the mirror
      with normal m (n in the mirror; then an element h with h n = -n and h m != +-m exists only at isolated n). Every
      candidate tested exactly under K = <r, h>, h any element with h n = -n.
Every sampled member is re-tested by the exact tiling test before its part is recorded; families are cut at every
special direction so that on each open piece the group data are constant.
 (R)  RUNNER, abstract model: Gamma = C_r or D_r (r = 1, 2, 3, 4, 6; angles as rationals of a full turn), an arc I of
      length 1/k; a runner pencil = k equal arcs, each an image of I under Gamma; a runner half-pencil (twisted, half a
      circle) = j arcs of length 1/(2j) on a half circle, each an image of I. For every solution the script checks that
      some subgroup Gamma' of Gamma has orbit of I equal to the full partition (so C is a STRICT cone: K = the preimage
      of Gamma' in Stab_G(line a)). Also checks the isohedral-arc lemma used in (P).
Output: the (fraction, formula) pairs of all cones with fewer than three corners, compared with the list (dc_list_*.json):
machine pairs not in the list (must be none), list pairs of hand classes H/L not found (must be none), and the list rebuilt
from machine parts only: these pairs + the machine F pairs (dc_cells_*.json) + class D polygons (dc_discrete_*.json).
Usage: dc_lunes.py TO|P16 list.json discrete.json cells.json out.json [control], control = 'noP' (drop pencil arcs),
'noT' (drop twisted), 'noPT' (both), 'noA' (drop free-turn wedges), 'cyc' (model: only cyclic Gamma'); a control must FAIL. With Claude (Anthropic)."""
import sys, json, itertools, time
from fractions import Fraction as Fr
from functools import cmp_to_key
from dc_lib import *
from dc_families import samples, cone_at, induced_order, perp

NEG = lambda v: tuple(-x for x in v)
def mat(g):
    p, s = g; M = [[0] * 3 for _ in range(3)]
    for i in range(3): M[i][p[i]] = s[i]
    return M
def nullspace(rows):
    """basis of {x : r.x = 0 for r in rows}, exact (rows rational 3-vectors), primitive integer vectors"""
    A = [[Fr(x) for x in r] for r in rows]; piv = []; R = []
    for r in A:
        r = r[:]
        for (c, pr) in zip(piv, R):
            if r[c] != 0:
                f = r[c] / pr[c]; r = [x - f * y for x, y in zip(r, pr)]
        nz = [i for i in range(3) if r[i] != 0]
        if nz:
            c = nz[0]; piv.append(c); R.append(r)
            for idx in range(len(R) - 1):
                pr = R[idx]
                if pr[c] != 0:
                    f = pr[c] / r[c]; R[idx] = [x - f * y for x, y in zip(pr, r)]
    free = [i for i in range(3) if i not in piv]; B = []
    for fcol in free:
        v = [Fr(0)] * 3; v[fcol] = Fr(1)
        for c, r in zip(piv, R): v[c] = -r[fcol] / r[c]
        B.append(prim(v))
    return B
def eig(g, e):
    M = mat(g); return nullspace([[M[i][j] - (e if i == j else 0) for j in range(3)] for i in range(3)])
MINUS = ((0, 1, 2), (-1, -1, -1))
def stab_line(G, a): return [g for g in G if act(g, a) in (a, NEG(a))]
def gamma_info(St, a):
    """image of the stabiliser of line a in O(a-perp): ('C' or 'D', r), the rotation elements with their action order,
    and the reflections (elements acting on a-perp with determinant -1)"""
    rot, ref = [], []
    for g in St:
        eps = 1 if act(g, a) == a else -1
        if gdet(g) * eps == 1: rot.append((g, induced_order(g, a)))
        else: ref.append(g)
    r = max(o for _, o in rot); return ('D' if ref else 'C', r), rot, ref
def fixed_dir(g, a):
    """the line in a-perp fixed by g (g acts there as a reflection)"""
    M = mat(g); B = nullspace([[M[i][j] - (1 if i == j else 0) for j in range(3)] for i in range(3)] + [list(a)])
    assert len(B) == 1, ('fixed direction', g, a); return B[0]
def cos2(u, w):
    d = dot(u, w); return (1 if d > 0 else (-1 if d < 0 else 0)), Fr(d * d, dot(u, u) * dot(w, w))
ANG = {(-1, Fr(1, 4)): 3, (0, Fr(0)): 4, (1, Fr(1, 4)): 6, (1, Fr(1, 2)): 8, (1, Fr(3, 4)): 12}
def wedge(a, u1, u2):
    """inward normals of the wedge with axis a between the half-planes {a, u1} and {a, u2} (angle < pi)"""
    c = tuple(x + y for x, y in zip(u1, u2)); N = []
    for u in (u1, u2):
        n = cross(a, u); s = sgn(dot(n, c)); assert s != 0; N.append(prim(n if s > 0 else NEG(n)))
    return N
def circle_order(c, pts):
    """the points (primitive vectors on the great circle c-perp) in cyclic order"""
    ref = pts[0]
    def half(r):
        x = dot(c, cross(ref, r)); y = dot(ref, r); return 0 if (x > 0 or (x == 0 and y > 0)) else 1
    def cmp(r1, r2):
        h1, h2 = half(r1), half(r2)
        if h1 != h2: return h1 - h2
        x = dot(c, cross(r1, r2)); return -1 if x > 0 else (1 if x < 0 else 0)
    return sorted(set(pts), key=cmp_to_key(cmp))

# ------------------------------------------------------------ (R) abstract O(2) model
def model_elems(t, r):
    """elements of C_r / D_r acting on the circle R/Z: ('rot', i/r) and ('ref', i/r) meaning theta -> i/r - theta"""
    E = [('rot', Fr(i, r)) for i in range(r)]
    if t == 'D': E += [('ref', Fr(i, r)) for i in range(r)]
    return E
def m_img(e, phi, l):
    kind, x = e; return (phi + x) % 1 if kind == 'rot' else (x - phi - l) % 1
def m_mul(e, f):
    """e after f"""
    (k1, x1), (k2, x2) = e, f
    if k1 == 'rot' and k2 == 'rot': return ('rot', (x1 + x2) % 1)
    if k1 == 'rot': return ('ref', (x1 + x2) % 1)
    if k2 == 'rot': return ('ref', (x1 - x2) % 1)
    return ('rot', (x1 - x2) % 1)
def m_subgroups(E):
    S = set()
    for a, b in itertools.combinations_with_replacement(E, 2):
        H = {('rot', Fr(0)), a, b}; ch = True
        while ch:
            ch = False
            for x in list(H):
                for y in list(H):
                    z = m_mul(x, y)
                    if z not in H: H.add(z); ch = True
        S.add(frozenset(H))
    return S
def model_check(cyclic_only=False):
    """returns (ok, lines): runner pencils and half-pencils are strict; the isohedral-arc lemma holds"""
    out = []; ok = True; nsol = 0
    for t in ('C', 'D'):
        for r in (1, 2, 3, 4, 6):
            E = model_elems(t, r); subs = m_subgroups(E)
            if cyclic_only: subs = {H for H in subs if all(k == 'rot' for k, _ in H)}
            for half in (False, True):
                for k in range(3 if not half else 6, 2 * len(E) + 1):
                    if half and k % 2: continue
                    l = Fr(1, k); need = range(k // 2 if half else k)
                    # candidate positions phi: all phi if every needed arc is a rotation image, else from one reflection equation
                    rotonly = all(any(kind == 'rot' and x == Fr(j, k) % 1 for kind, x in E) for j in need)
                    if rotonly: cands = [None]
                    else:
                        j0 = next(j for j in need if not any(kind == 'rot' and x == Fr(j, k) % 1 for kind, x in E))
                        cands = sorted({((x - Fr(j0 + 1, k)) / 2 + Fr(tt, 2)) % 1 for kind, x in E if kind == 'ref' for tt in (0, 1)})
                    for phi in cands:
                        ph = Fr(0) if phi is None else phi
                        arcs = {(ph + Fr(j, k)) % 1 for j in range(k)}
                        if not all(any(m_img(e, ph, l) == (ph + Fr(j, k)) % 1 for e in E) for j in need): continue
                        if phi is None:   # every phi: rotations C_k must be in Gamma
                            strict = all(any(kind == 'rot' and x == Fr(j, k) for kind, x in E) for j in range(k)) and (not cyclic_only or True)
                            gp = 'C_k' if strict else None
                        else:
                            gp = None
                            for H in sorted(subs, key=len):
                                O = {m_img(e, ph, l) for e in H}
                                if O == arcs: gp = H; break
                            strict = gp is not None
                        nsol += 1
                        if not strict: ok = False; out.append(f'   NOT STRICT: Gamma = {t}{r}, {"half-pencil" if half else "pencil"} k = {k}, phi = {phi}')
    out.append(f'   runner solutions (Gamma, k, position) examined: {nsol}; all strict: {ok}')
    # isohedral-arc lemma: every Gamma'-isohedral partition is free (Gamma' = C_k) or has every wall at a reflection-fixed direction of Gamma'
    lem = True; cnt = 0
    for t in ('C', 'D'):
        for r in (1, 2, 3, 4, 6):
            for H in m_subgroups(model_elems(t, r)):
                refl = [x for kind, x in H if kind == 'ref']; rots = [x for kind, x in H if kind == 'rot']
                for k in range(3, 2 * len(H) + 1):
                    l = Fr(1, k)
                    if not refl:
                        if len(rots) % k == 0 and len(rots) == k: cnt += 1   # free: C_k, any phi
                        continue
                    cands = sorted({((x - Fr(j + 1, k)) / 2 + Fr(tt, 2)) % 1 for x in refl for j in range(k) for tt in (0, 1)})
                    for ph in cands:
                        arcs = {(ph + Fr(j, k)) % 1 for j in range(k)}
                        if {m_img(e, ph, l) for e in H} != arcs: continue
                        cnt += 1
                        fixed = {(x / 2) % 1 for x in refl} | {(x / 2 + Fr(1, 2)) % 1 for x in refl}
                        if not arcs <= fixed:
                            # walls not all reflection-fixed: then every arc must be bisected by a reflection axis (stabiliser = reflection)
                            mids = {(a + l / 2) % 1 for a in arcs}
                            if not (mids <= fixed and len(H) == 2 * k): lem = False; out.append(f'   LEMMA FAILS: {t}{r} subgroup {sorted(H)} k = {k} phi = {ph}')
    out.append(f'   isohedral arc partitions examined: {cnt}; each is free (C_k) or has walls at reflection-fixed directions or arcs bisected by them (stabiliser a reflection, |Gamma\'| = 2k): {lem}')
    return ok and lem, out

# ------------------------------------------------------------ enumeration
def main(pname, listfile, discfile, cellsfile, outfile, control=''):
    t0 = time.time(); F, V, E = parent(pname); G = frozenset(OH) if pname == 'TO' else TD; vol = volume6(F)
    subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H)))
    print(f'== parent {pname}: {signature(F)}; group of order {len(G)}, {len(subs)} subgroups; control: {control or "none"}')
    fams = []      # dict(name, k, kind, dom, normals, rays?, inside?, Ks)
    idm = lambda p: p
    # ---- (H)
    Em = {}
    for h in G:
        B = eig(h, -1)
        if B: Em.setdefault(len(B), set()).add(tuple(B) if len(B) != 2 else (pline(cross(B[0], B[1])),))
    whole = 3 in Em; planes = sorted(Em.get(2, set())); lines = sorted(Em.get(1, set()))
    if whole:
        for sx, sy, sz in itertools.product((1, -1), repeat=3):
            fams.append(dict(name='H any plane (inversion)', k=2, kind='tri', dom=[(sx, 0, 0), (0, sy, 0), (0, 0, sz)], normals=[('lin', idm)], Ks=None))
        hreg = 'every normal (the inversion is in G)'
    else:
        lines = [L for L in lines if not any(dot(L[0], c[0]) == 0 for c in planes)]
        for (c,) in planes:
            u, _ = perp(c); w = cross(c, u)
            for x, y in ((u, w), (w, NEG(u)), (NEG(u), NEG(w)), (NEG(w), u)):
                fams.append(dict(name=f'H normal in the plane perpendicular to {c}', k=2, kind='arc', dom=[prim(x), prim(y)], normals=[('lin', idm)], Ks=None))
        for (v,) in lines:
            for s in (v, NEG(v)): fams.append(dict(name=f'H normal {v}', k=2, kind='pt', dom=[s], normals=[('fix', s)], Ks=None))
        hreg = f'normals in {len(planes)} planes {[c[0] for c in planes]} and {len(lines)} further lines'
    print(f'(H) union of the (-1)-eigenspaces: {hreg}')
    # ---- strata of lines
    special = [g for g in G if g != ID and g != MINUS]
    circ, pts = set(), set()
    for g in special:
        for e in (1, -1):
            B = eig(g, e)
            if len(B) == 2: circ.add(pline(cross(B[0], B[1])))
            if len(B) == 1: pts.add(pline(B[0]))
    circ = sorted(circ)
    for c1, c2 in itertools.combinations(circ, 2): pts.add(pline(cross(c1, c2)))
    pts = sorted(pts); strata = []; seenS = set()
    def skey(*vs): return min(tuple(sorted(act(g, v) for v in vs)) for g in G)
    for p in pts:
        for s in (p, NEG(p)):
            if skey(s) not in seenS: seenS.add(skey(s)); strata.append(('pt', s, None, None))
    for c in circ:
        on = [q for p in pts if dot(p, c) == 0 for q in (p, NEG(p))]
        if len(on) < 4:
            u, _ = perp(c); on = on + [prim(u), NEG(prim(u)), prim(cross(c, u)), NEG(prim(cross(c, u)))]
        cyc = circle_order(c, on)
        for i in range(len(cyc)):
            u, w = cyc[i], cyc[(i + 1) % len(cyc)]
            if skey(u, w) in seenS: continue
            seenS.add(skey(u, w)); strata.append(('arc', prim(tuple(x + y for x, y in zip(u, w))), c, (u, w)))
    print(f'(P) strata of lines: {len(circ)} special circles, {len(pts)} special lines (x2 ends), {sum(1 for s in strata if s[0] == "arc")} open arcs')
    gtypes = {}; nA = nR = nRarc = 0
    for kind, a, c, ends in strata:
        St = stab_line(G, a); (gt, rot, ref) = gamma_info(St, a); gtypes[gt] = gtypes.get(gt, 0) + 1
        Ksub = [K for K in subs if K <= frozenset(St)]
        if kind == 'pt':
            r = gt[1]
            for k in (3, 4, 6):
                if r % k or control == 'noA': continue
                rho = next(g for g, o in rot if o == k)
                d0, _ = perp(a); d0 = prim(d0)
                assert sgn(dot(cross(d0, act(rho, d0)), cross(d0, act(rho, d0)))) > 0
                fams.append(dict(name=f'L-A {k} wedges about {a}, any turn', k=k, kind='arc', dom=[d0, prim(act(rho, d0))], Ks=[closure([rho])],
                                 normals=[('lin', lambda d, a=a: cross(a, d)), ('lin', lambda d, a=a, rho=rho: cross(act(rho, d), a))],
                                 inside=lambda d, rho=rho: tuple(x + y for x, y in zip(d, act(rho, d)))))
                nA += 1
            rays = sorted({q for g in ref for u in [fixed_dir(g, a)] for q in (u, NEG(u))})
            for u1, u2 in itertools.permutations(rays, 2):
                if sgn(dot(a, cross(u1, u2))) <= 0: continue
                k = ANG.get(cos2(u1, u2))
                if k is None: continue
                N = wedge(a, u1, u2); good = [K for K in Ksub if len(K) % k == 0 and tiling(N, K) == (True, k)]
                if good: fams.append(dict(name=f'L-B wedge about {a}, walls fixed by reflections', k=k, kind='pt', dom=[a], normals=[('fix', N[0]), ('fix', N[1])], Ks=good)); nR += 1
        elif control not in ('noP', 'noPT'):
            # on an open arc of the circle c-perp the reflective walls are the plane c-perp and span(a, c)
            if not ref: continue
            u, w = ends
            for s1, s2 in itertools.product((1, -1), repeat=2):
                fam = dict(name=f'L-B/L-C quarter about a on the circle perpendicular to {c}', k=4, kind='arc', dom=[u, w], open_end=None,
                           normals=[('fix', tuple(s1 * x for x in c)), ('lin', lambda p, c=c, s2=s2: tuple(s2 * x for x in cross(p, c)))], rays=[('lin', idm)])
                N = cone_at(fam, a)
                if N is None: continue
                good = [K for K in Ksub if len(K) % 4 == 0 and tiling([prim(n) for n in N], K) == (True, 4)]
                if good: fam['Ks'] = good; fam['ends_open'] = True; fams.append(fam); nRarc += 1
    print(f'(P) image groups on a-perp over the strata: ' + ', '.join(f'{t}{r}: {n}' for (t, r), n in sorted(gtypes.items())))
    print(f'(P) free-turn wedge families (L-A): {nA}; reflective wedges at special lines: {nR}; reflective quarter families on open arcs: {nRarc}')
    # ---- (T) twisted quarters
    nT = 0
    rfail = []; rcount = [0]
    if control not in ('noT', 'noPT'):
        seenT = set()
        for r_ in G:
            if not (gdet(r_) == 1 and r_ != ID and mul(r_, r_) == ID): continue
            n = eig(r_, 1)[0]
            for nn in (n, NEG(n)):
                if skey(nn) in seenT: continue
                seenT.add(skey(nn))
                hs = [h for h in G if act(h, nn) == NEG(nn)]
                if not hs: continue
                # cut the circle nn-perp at every special direction
                on = set()
                for g in G:
                    for e in (1, -1):
                        for b in eig(g, e):
                            if dot(b, nn) == 0: on.add(b); on.add(NEG(b))
                        B = eig(g, e)
                        if len(B) == 2:
                            v = cross(nn, cross(B[0], B[1]))
                            if any(v): on.add(prim(v)); on.add(NEG(prim(v)))
                u0, _ = perp(nn); on |= {prim(u0), NEG(prim(u0)), prim(cross(nn, u0)), NEG(prim(cross(nn, u0)))}
                cyc = circle_order(nn, sorted(on))
                for m0 in cyc:
                    if any(act(h, m0) not in (m0, NEG(m0)) for h in hs):
                        rcount[0] += 1
                        if not any(tiling([nn, m0], K) == (True, 4) for K in subs): rfail.append(f'runner twisted quarter n = {nn}, m = {m0}: no subgroup with four tiles')
                Kset = sorted({closure([r_, h]) for h in hs}, key=lambda H: (len(H), sorted(H)))
                for i in range(len(cyc)):
                    u, w = cyc[i], cyc[(i + 1) % len(cyc)]; mid = prim(tuple(x + y for x, y in zip(u, w)))
                    good = [K for K in Kset if tiling([nn, mid], K) == (True, 4)]
                    rcount[0] += 1
                    if not good: rfail.append(f'runner twisted quarter n = {nn}, m on the open arc ({u}, {w}): no subgroup with four tiles')
                    if good:
                            fams.append(dict(name=f'L-C twisted quarter: half n = {nn} (2-fold axis), any m', k=4, kind='arc', dom=[u, w], Ks=good,
                                             normals=[('fix', nn), ('lin', idm)], rays=[('lin', lambda m, nn=nn: cross(nn, m))])); nT += 1
        for sm in G:
            if not (gdet(sm) == -1 and sm != MINUS and mul(sm, sm) == ID): continue
            m = eig(sm, -1)[0]
            for h in G:
                B = eig(h, -1)
                if not B or len(B) == 3: continue
                cand = [b for b in B if dot(b, m) == 0] if len(B) == 1 else [prim(cross(m, cross(B[0], B[1])))] if any(cross(m, cross(B[0], B[1]))) else []
                for nn in cand:
                    if not any(nn): continue
                    for n2, mm in itertools.product((nn, NEG(nn)), (m, NEG(m))):
                        if act(h, mm) not in (mm, NEG(mm)):
                            rcount[0] += 1
                            if not any(tiling([n2, mm], K2) == (True, 4) for K2 in subs): rfail.append(f'runner twisted quarter n = {n2}, mirror m = {mm}: no subgroup with four tiles')
                        if skey(n2, mm) in seenT: continue
                        K = closure([sm, h])
                        if tiling([n2, mm], K) == (True, 4):
                            seenT.add(skey(n2, mm))
                            fams.append(dict(name=f'L-B twisted quarter: half n = {n2}, mirror m = {mm}', k=4, kind='pt', dom=[n2], normals=[('fix', n2), ('fix', mm)], Ks=[K])); nT += 1
    print(f'(T) twisted quarter families/cones: {nT}')
    print(f'(R) RUNNER, twisted quarters (k = 4) in G itself: {rcount[0]} configurations where a runner twisted tiling exists; not a STRICT cone: {len(rfail)}')
    for x in rfail[:20]: print('   ' + x)
    # ---- parts
    found = {}; nsamp = 0; nfail = 0
    def ktest(N, fam):
        Ks = fam['Ks']
        if Ks is None: return True     # hemispheres: two tiles, carried by the reversing element
        return any(tiling([prim(n) for n in N], K) == (True, fam['k']) for K in Ks)
    for fam in fams:
        S, _ = samples(fam, V, E)
        for p in S:
            N = cone_at(fam, p)
            if N is None: continue
            nsamp += 1
            if not ktest(N, fam): nfail += 1; continue
            P = part(F, N); s = signature(P); key = (fam['k'], s)
            if key not in found:
                assert volume6(P) * fam['k'] == vol, ('volume', fam['name'], p)
                found[key] = (fam['name'], [str(x) for x in p])
    print(f'== sampled members {nsamp}; members that do not tile under the family group (boundary members, skipped): {nfail}')
    byk = {}
    for k, s in found: byk[k] = byk.get(k, 0) + 1
    print(f'== machine pairs from cones with fewer than three corners: {len(found)}; by fraction: ' + ', '.join(f'1/{k}: {v}' for k, v in sorted(byk.items())))
    for (k, s), (nm, p) in sorted(found.items()): print(f'   1/{k:<3d} {s:28s} [{nm}] p = ({", ".join(p)})')
    # ---- comparison
    Lst = json.load(open(listfile)); L = {(d['k'], d['formula']) for d in Lst}
    HLtag = {(d['k'], d['formula']) for d in Lst if d['family'].startswith('H') or d['family'].startswith('L')}
    M = set(found)
    D = json.load(open(discfile)); DP = set()
    for d in D['polygons']:
        N, _ = cone_normals([tuple(c) for c in d['corners']])
        for k in d['k']: DP.add((k, signature(part(F, N))))
    DW = {(d['k'], signature(part(F, [tuple(n) for n in d['normals']]))) for d in D['wedges']}
    C = json.load(open(cellsfile)); MF = {(d['k'], d['formula']) for d in C['pairs']}
    print(f'== list: {len(L)} pairs; tagged H/L in the list: {len(HLtag)}; reflective wedges of dc_classify: {len(DW)}')
    print(f'== machine pairs NOT in the list: {sorted(M - L)}')
    print(f'== list pairs tagged H/L NOT found by the machine: {sorted(HLtag - M)}')
    print(f'== reflective wedges of dc_classify NOT found by the machine: {sorted(DW - M)}')
    R = M | MF | DP
    print(f'== list rebuilt from machine parts only (this script + machine F of dc_cells + class D polygons): {len(R)} pairs; equal to the list: {R == L}; missing {sorted(L - R)}; extra {sorted(R - L)}')
    mok, mlines = model_check(cyclic_only=(control == 'cyc'))
    print('(R) RUNNER for cones with fewer than three corners (abstract model of Stab(line a) acting on a-perp):'); print('\n'.join(mlines))
    ok = (M <= L) and HLtag <= M and DW <= M and R == L and mok and not rfail
    json.dump(dict(parent=pname, pairs=[dict(k=k, formula=s, family=v[0], p=v[1]) for (k, s), v in sorted(found.items())], machine_not_in_list=sorted(M - L),
                   hl_not_found=sorted(HLtag - M), rebuilt_equal=(R == L), model_ok=mok, ok=ok), open(outfile, 'w'), indent=0)
    print(('FINAL ok' if ok else 'FINAL: differs (above)') + f' ({time.time() - t0:.0f}s)')
if __name__ == '__main__': main(*sys.argv[1:])
