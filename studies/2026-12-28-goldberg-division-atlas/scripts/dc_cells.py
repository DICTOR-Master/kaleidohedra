"""Division completeness, machine enumeration of the families with one free corner orbit (sphere cells, 29 Dec 2026).
Step 2: where on the sphere each symbol of dc_symbols.py is realised by convex tiles that fill the sphere, and the Goldberg
formulas of the parts of the parent there. Together with step 1 this replaces the hand list of the classes F1, F2, F3.

For a subgroup K and a symbol c = (v_1 .. v_n) the corner points v_i(p) are fixed axis points or images g.p of the free point.
 (a) VALID: the points form a convex spherical polygon in this cyclic order (straight corners allowed), with at least three
     true corners. This depends only on the signs of the determinants D_ijk(p) = det(v_i, v_j, v_k) (the oriented matroid of
     the corner rays).
 (b) TILES: the K-images of the cone over the polygon fill space with disjoint interiors (exact test, dc_lib.tiling).
     Lemma (covering). On a connected set of positions p of one kind on which the symbol stays valid, (b) holds everywhere
     or nowhere: the abstract complex of the tiles maps to the sphere by a branched covering whose degree is a continuous
     integer. So one exact test per cell decides the cell.
 The cells: the arrangement (sphere_cells.py) of the mirror circles of K, the great circles that are linear factors of the
 D_ijk (every D_ijk is factored over Q by sympy), and two circles through every special point (rotation-axis points of K,
 the zeros of semidefinite quadratic factors, rational zeros on a mirror). On each cell every D_ijk whose factors are linear or
 semidefinite has one sign. Factors that are indefinite conics (or have irrational zeros on a mirror) are certified to have
 one sign on the cell by an exact sufficient test (all values B(w_i, w_j) of the bilinear form on the cell's corners of one
 sign); a cell where a needed sign is not certified is reported as OPEN, never guessed.
 (c) FORMULAS: inside every cell where a symbol tiles, the arrangement is refined by the forms that govern the part of the
     parent (cone walls against parent corners, cone edges against parent edges); one exact sample in every refined cell.
Usage: dc_cells.py Oh|Td symbols.json list.json discrete.json out.json [first_class last_class [class_to_drop]]; the last argument is the
control that must fail (one class left out). With Claude (Anthropic)."""
import sys, json, itertools, time
from functools import cmp_to_key
from fractions import Fraction as Fr
import sympy as sp
from dc_lib import *
from dc_families import rot_axes, axis_of, perp, families, cone_at, samples as fam_samples
from dc_symbols import Stratum, comp, reflections, INV
import sphere_cells as sc

X3 = sp.symbols('x y z'); ST = sp.symbols('s t')
def el(j): return (tuple(j[0]), tuple(j[1]))

def valid_cone(pts):
    """inward wall normals of the cone over the cyclic points if they form a convex polygon with >= 3 true corners, else None"""
    q = list(pts); ch = True
    while ch and len(q) > 3:
        ch = False
        for i in range(len(q)):
            a, b, c = q[i - 1], q[i], q[(i + 1) % len(q)]
            if sgn(det3(a, b, c)) == 0:
                ca, cb, cc = cross(a, b), cross(b, c), cross(a, c)
                nz = lambda v: any(sgn(x) != 0 for x in v)
                if nz(ca) and nz(cb) and nz(cc) and sgn(dot(ca, cb)) > 0 and sgn(dot(ca, cc)) > 0: del q[i]; ch = True; break
                return None
    if len(q) < 3: return None
    try: N, q2 = cone_normals(q)
    except ValueError: return None
    if len(q2) != len(q): return None
    return N, q

class Factors:
    """factor types of a determinant polynomial: circles (normals), special points, conics (3x3 matrices), irrational binary forms"""
    cache = {}
    @staticmethod
    def of(D, mirror):
        key = (sp.srepr(D), mirror is not None)
        if key in Factors.cache: return Factors.cache[key]
        out = dict(zero=False, lin=[], pts=[], conic=[], irr=[], cubic=[])
        if D == 0: out['zero'] = True
        else:
            V = X3 if mirror is None else ST
            for f, mult in sp.factor_list(D, *V)[1]:
                Pf = sp.Poly(f, *V); d = Pf.total_degree()
                if mirror is None:
                    if d == 1: out['lin'].append(tuple(int(Pf.coeff_monomial(v)) for v in V))
                    elif d == 2:
                        M = [[Fr(0)] * 3 for _ in range(3)]
                        for i in range(3):
                            for j in range(3):
                                cf = Pf.coeff_monomial(V[i] * V[j]); cf = Fr(int(sp.numer(cf)), int(sp.denom(cf))); M[i][j] = cf if i == j else cf / 2
                        c1 = M[0][0] + M[1][1] + M[2][2]; c3 = det3(M[0], M[1], M[2])
                        c2 = sum(M[i][i] * M[j][j] - M[i][j] ** 2 for i, j in ((0, 1), (0, 2), (1, 2)))
                        if (c1 >= 0 and c2 >= 0 and c3 >= 0) or (c1 <= 0 and c2 >= 0 and c3 <= 0):
                            if c3 == 0:                                   # semidefinite of rank 2: one line of zeros
                                for a, b in itertools.combinations(M, 2):
                                    v = cross(a, b)
                                    if any(v): out['pts'].append(prim(v)); break
                        else: out['conic'].append(tuple(tuple(r) for r in M))
                    else: out['cubic'].append(str(f))
                else:
                    if d == 1: out['pts'].append((-int(Pf.coeff_monomial(ST[1])), int(Pf.coeff_monomial(ST[0]))))   # (s, t) with a s + b t = 0
                    elif d == 2:
                        A, B, C = [Fr(int(Pf.coeff_monomial(mn))) for mn in (ST[0] ** 2, ST[0] * ST[1], ST[1] ** 2)]
                        if B * B - 4 * A * C > 0: out['irr'].append((A, B, C))
                    else: out['cubic'].append(str(f))
        Factors.cache[key] = out; return out

def two_circles(pt):
    """normals of two different great circles through the point"""
    out = []
    for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1)):
        n = cross(pt, e)
        if any(n): out.append(pline(n))
    return out[:2]

def analyse_class(G, K, syms, t0):
    """level 1 for one subgroup K: returns (strata, records) with records = list of dict(sym, cell dim, p, normals, k)"""
    Ks = sorted(K); AX = rot_axes(K); axpts = set(AX)
    refl = reflections(K); strata = {None: Stratum(K, None)}
    for m in refl: strata[m] = Stratum(K, m)
    circles = {}
    def addc(n):
        n = pline(n)
        if n not in circles: circles[n] = len(circles)
    for m in refl: addc(axis_of(m))
    for a in sorted(axpts):
        for n in two_circles(a): addc(n)
    S = []
    for r in syms:
        m = None if r['mirror'] is None else el(r['mirror']); st = strata[m]
        labs = [('a', tuple(x)) if t == 'a' else ('o', el(x)) for t, x in r['symbol']]
        if m is None: Pv = X3; frame = None
        else:
            nu = axis_of(m); u, w = perp(nu); Pv = tuple(ST[0] * u[k] + ST[1] * w[k] for k in range(3)); frame = (nu, u, w)
        vec = [tuple(sp.Integer(c) for c in x) if t == 'a' else act(x, Pv) for t, x in labs]
        n = len(labs); trip = {}
        for i, j, k in itertools.combinations(range(n), 3):
            F = Factors.of(sp.expand(det3(vec[i], vec[j], vec[k])), m); trip[(i, j, k)] = F
            assert not F['cubic'], ('cubic factor', r['text'], F['cubic'])
            for nv in F['lin']: addc(nv)
            for pt in F['pts']:
                if m is not None: pt = tuple(pt[0] * frame[1][k_] + pt[1] * frame[2][k_] for k_ in range(3)); addc(cross(pt, frame[0]))
                else:
                    for nv in two_circles(pt): addc(nv)
        # coincident or opposite corner points (needed for the order of collinear corners)
        for i, j in itertools.combinations(range(n), 2):
            if labs[i][0] != 'o' or labs[j][0] != 'o': continue
            for sg_ in (1, -1):
                eqs = [sp.expand(vec[i][k_] - sg_ * vec[j][k_]) for k_ in range(3)]
                V = X3 if m is None else ST
                Mx = sp.Matrix([[sp.Poly(e, *V).coeff_monomial(v) if e != 0 else 0 for v in V] for e in eqs])
                ns = Mx.nullspace()
                if m is None:
                    if len(ns) == 2: addc(prim([Fr(int(sp.numer(x)), int(sp.denom(x))) for x in ns[0].cross(ns[1])]))
                    elif len(ns) == 1:
                        for nv in two_circles(prim([Fr(int(sp.numer(x)), int(sp.denom(x))) for x in ns[0]])): addc(nv)
                else:
                    if len(ns) == 1:
                        s_, t_ = [Fr(int(sp.numer(x)), int(sp.denom(x))) for x in ns[0]]
                        addc(cross(tuple(s_ * frame[1][k_] + t_ * frame[2][k_] for k_ in range(3)), frame[0]))
        S.append(dict(r=r, m=m, labs=labs, trip=trip, frame=frame, n=n))
    for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1)):
        if len(circles) < 3 or all(det3(a, b, c) == 0 for a, b, c in itertools.combinations(list(circles), 3)): addc(e)
    normals = sorted(circles, key=circles.get); cells = sc.arrangement(normals)
    recs = []; stat = dict(cells=cells.counts(), circles=len(normals), tested=0, valid=0, tiles=0, open=0)
    opens = []
    for dim, c in cells.all():
        p = prim(c['sample'])
        if p in axpts: continue
        stab = [g for g in Ks if act(g, p) == p]
        if len(stab) == 1: m = None
        elif len(stab) == 2: m = next(g for g in stab if g != ID); assert m in strata, 'stabiliser of a non-axis point is not a reflection'
        else: raise AssertionError('non-axis point with a large stabiliser')
        corners = [prim(v) for v in c['corners']] if dim == 2 else ([prim(v) for v in c['ends']] if dim == 1 else [p])
        for si, s in enumerate(S):
            if s['m'] != m: continue
            stat['tested'] += 1
            pts = [x if t == 'a' else act(x, p) for t, x in s['labs']]
            # certification of the signs on the cell
            certified = True; signs = {}
            for (i, j, k), F in s['trip'].items():
                sg_ = sgn(det3(pts[i], pts[j], pts[k])); ok = True
                if not F['zero'] and dim > 0:
                    for M in F['conic']:
                        B = [dot(a, tuple(dot(row, b) for row in M)) for a in corners for b in corners]
                        if not ((all(x >= 0 for x in B) or all(x <= 0 for x in B)) and any(B)): ok = False
                    for (A, Bq, C) in F['irr']:
                        nu, u, w = s['frame']; co = [(Fr(dot(v, u), dot(u, u)), Fr(dot(v, w), dot(w, w))) for v in corners]
                        B = [A * a[0] * b[0] + Bq * (a[0] * b[1] + a[1] * b[0]) / 2 + C * a[1] * b[1] for a in co for b in co]
                        if not ((all(x >= 0 for x in B) or all(x <= 0 for x in B)) and any(B)): ok = False
                signs[(i, j, k)] = (sg_, ok); certified &= ok
            res = valid_cone(pts)
            if not certified:
                cs = {sg_ for sg_, ok in signs.values() if ok}
                if res is None and 1 in cs and -1 in cs: pass                        # invalid on the whole cell: two certified signs disagree
                else:
                    stat['open'] += 1; opens.append((si, dim, p, res is not None)); continue
            if res is None: continue
            stat['valid'] += 1; N = [prim(nv) for nv in res[0]]; ok, cnt = tiling(N, K)
            if ok:
                stat['tiles'] += 1
                recs.append(dict(sym=si, dim=dim, p=p, N=N, k=cnt, sign=c['sign'], corners=corners, true=len(res[1])))
    return S, normals, cells, recs, stat, opens

# ---------------- level 2: the parts of the parent ----------------
from dc_quad import quad_samples, cmpn, rat_between, fl, sqrt_rat
def is_rat(x): return not isinstance(x, QF)
def forms_of(s, V, E):
    """the forms whose signs fix the combinatorial type of parent-and-cone for the symbol: (degree, function of p)"""
    labs = s['labs']; n = len(labs); out = []
    pos = lambda lab, p: lab[1] if lab[0] == 'a' else act(lab[1], p)
    for i in range(n):
        a, b = labs[i], labs[(i + 1) % n]; d = (a[0] == 'o') + (b[0] == 'o')
        if d:
            for v in V: out.append((d, lambda p, a=a, b=b, v=v: det3(pos(a, p), pos(b, p), v)))
        if a[0] == 'o':
            for (v, w) in E: out.append((1, lambda p, a=a, v=v, w=w: det3(pos(a, p), v, w)))
    return out
B3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
def circles_of_forms(forms):
    """great circles (normals) on which a form vanishes; quad = True if some quadratic form is an irreducible indefinite conic"""
    C = set(); quad = False
    for d, f in forms:
        if d == 1:
            l = tuple(Fr(f(b)) for b in B3)
            if any(l): C.add(pline(l))
            continue
        M = [[Fr(0)] * 3 for _ in range(3)]
        for i in range(3):
            M[i][i] = Fr(f(B3[i]))
        for i, j in ((0, 1), (0, 2), (1, 2)):
            M[i][j] = M[j][i] = (Fr(f(tuple(x + y for x, y in zip(B3[i], B3[j])))) - M[i][i] - M[j][j]) / 2
        if not any(any(r) for r in M): continue
        c1 = M[0][0] + M[1][1] + M[2][2]; c3 = det3(M[0], M[1], M[2]); c2 = sum(M[i][i] * M[j][j] - M[i][j] ** 2 for i, j in ((0, 1), (0, 2), (1, 2)))
        if c3 != 0:
            if not ((c1 > 0 and c2 > 0 and c3 > 0) or (c1 < 0 and c2 > 0 and c3 < 0)): quad = True
            continue
        if c2 == 0:                                                   # rank 1: a squared linear form
            C.add(pline(next(r for r in M if any(r)))); continue
        k = next(v for v in (cross(M[0], M[1]), cross(M[0], M[2]), cross(M[1], M[2])) if any(v))
        if c2 > 0:                                                    # semidefinite: zero only on the line k
            for nv in two_circles(prim(k)): C.add(nv)
            continue
        u1, u2 = perp(prim(k)); A, Cq = Fr(f(u1)), Fr(f(u2)); Bq = Fr(f(tuple(x + y for x, y in zip(u1, u2)))) - A - Cq
        disc = Bq * Bq - 4 * A * Cq; assert disc > 0
        r, dd = sqrt_rat(disc); assert dd is None, 'a pair of planes with irrational normals'
        for sg_ in (1, -1):
            st_ = (-Bq + sg_ * r, 2 * A) if A != 0 else ((1, 0) if sg_ == 1 else (-Cq, Bq))
            C.add(pline(cross(k, tuple(st_[0] * u1[i] + st_[1] * u2[i] for i in range(3)))))
    return C, quad
def arc_points(forms, n0, a, b):
    """the points strictly inside the arc from a to b (on the circle with normal n0) where a form vanishes without vanishing on
    the whole arc; rational or in a quadratic field. Returned with their position tau in (0, 1): direction (1 - tau) a + tau b."""
    u, w = perp(n0); ref = sgn(det3(n0, a, b)); den = det3(n0, a, b); P = []
    def add(st_):
        x = tuple(st_[0] * u[i] + st_[1] * w[i] for i in range(3))
        for y in (x, tuple(-c for c in x)):
            if sgn(det3(n0, a, y)) == ref and sgn(det3(n0, y, b)) == ref:
                al, be = det3(n0, y, b) / den, det3(n0, a, y) / den; P.append((be / (al + be), y))
    for d, f in forms:
        if d == 1:
            A, Bq = Fr(f(u)), Fr(f(w))
            if A or Bq: add((-Bq, A))
            continue
        A, Cq = Fr(f(u)), Fr(f(w)); Bq = Fr(f(tuple(x + y for x, y in zip(u, w)))) - A - Cq
        if not (A or Bq or Cq): continue
        if A == 0:
            add((1, 0))
            if Bq: add((-Cq, Bq))
            continue
        disc = Bq * Bq - 4 * A * Cq
        if disc < 0: continue
        if disc == 0: add((-Bq, 2 * A)); continue
        r, dd = sqrt_rat(disc)
        for sg_ in (1, -1): add((-Bq + sg_ * r, 2 * A) if dd is None else (QF(-Bq, sg_ * r, dd), 2 * A))
    P.sort(key=cmp_to_key(lambda x, y: cmpn(x[0], y[0]))); out = []
    for t, y in P:
        if not out or cmpn(out[-1][0], t) != 0: out.append((t, y))
    return out
def level2(G, pname, K, S, normals, cells, recs, found, tag, vol, F, V, E, stat):
    def rec(k, p, s, where):
        pts = [x if t == 'a' else act(x, p) for t, x in s['labs']]; res = valid_cone(pts)
        assert res is not None, ('a refined sample of a tiling cell is not valid', s['r']['text'], p)
        P = part(F, res[0]); assert P is not None
        sig = signature(P); key = (k, sig); stat['samples'] += 1
        if key not in found:
            assert volume6(P) * k == vol, ('volume of the part is not 1/k of the parent', s['r']['text'], p)
            found[key] = dict(cls=tag, symbol=s['r']['text'], kind='generic p' if s['m'] is None else 'p on a mirror', where=where, p=[str(x) for x in p])
    fcache = {}
    def FM(si):
        if si not in fcache:
            fm = forms_of(S[si], V, E); C, quad = circles_of_forms([x for x in fm if S[si]['m'] is None]) if S[si]['m'] is None else (set(), False)
            fcache[si] = (fm, C, quad)
        return fcache[si]
    idx = {nv: i for i, nv in enumerate(normals)}; quads = {}
    AXK = sorted(rot_axes(K))
    for r in recs:
        s = S[r['sym']]; fm, C, quad = FM(r['sym'])
        if r['dim'] == 0: rec(r['k'], r['p'], s, 'vertex'); continue
        if r['dim'] == 1:
            n0 = normals[r['sign'].index(0)]; a, b = r['corners']; pts_ = arc_points(fm, n0, a, b); stat['arc_points'] += len(pts_)
            taus = [Fr(0)] + [t for t, _ in pts_] + [Fr(1)]
            for t, y in pts_:
                if all(is_rat(c) for c in y): y = prim(y)
                else: stat['irrational'] += 1
                rec(r['k'], y, s, 'point of an arc')
            for i in range(len(taus) - 1):
                tt = rat_between(taus[i], taus[i + 1]); rec(r['k'], prim(tuple((1 - tt) * a[j] + tt * b[j] for j in range(3))), s, 'arc')
            continue
        if quad:
            quads.setdefault(r['sym'], []).append(r); continue
        extra = sorted(c for c in C if c not in idx); sub = sc.arrangement(normals + extra, keep={i: sg_ for i, sg_ in enumerate(r['sign'])})
        m1 = len(normals); stat['subcells'] += sum(sub.counts())
        for d, c in sub.all():
            if c['sign'][:m1] != r['sign']: continue
            rec(r['k'], prim(c['sample']), s, 'open cell' if d == 2 else ('arc inside an open cell' if d == 1 else 'vertex inside an open cell'))
    # symbols with conic walls: the chart about the axis of K (dc_quad), one hemisphere at a time
    for si, L in quads.items():
        s = S[si]; assert len(AXK) == 2, 'conic walls for a group with more than one axis'
        tiles_at = {r['sign'] for r in recs if r['sym'] == si}
        for Nax in AXK:
            hemi = [(d, c) for d, c in cells.all() if dot(Nax, c['sample']) > 0 and prim(c['sample']) not in AXK]
            got = [c['sign'] in tiles_at for d, c in hemi]
            if not any(got): continue
            assert all(got), ('the symbol tiles on part of a hemisphere only: chart not applicable', s['r']['text'])
            e1, e2 = perp(Nax); pos = lambda lab: ((lambda p, x=lab[1]: x) if lab[0] == 'a' else (lambda p, x=lab[1]: act(x, p)))
            fam = dict(N=Nax, e1=e1, e2=e2, cornermaps=[pos(lab) for lab in s['labs']])
            smp, info = quad_samples(fam, V, E); stat['conic_samples'] += len(smp)
            for p in smp:
                if all(sgn(c) == 0 for c in cross(p, Nax)): continue
                if any(not is_rat(c) for c in p): stat['irrational'] += 1
                rec(L[0]['k'], p, s, 'chart of the hemisphere (lines and conics)')

def hand_F_pairs(G, pname, F, V, E):
    """the pairs produced by the hand families F1, F2, F3 of dc_families.py (as dc_formulas.py computes them), split by whether
    the free corner really is free (off the rotation axes of the family's group) or sits on an axis (then the cone is of class D
    or a wedge: no free orbit)"""
    free, onax = set(), set()
    for fam in families(G):
        if not fam['name'].startswith('F'): continue
        AXK = set(rot_axes(fam['K']))
        Sm = quad_samples(fam, V, E)[0] if fam['kind'] == 'quad' else fam_samples(fam, V, E)[0]
        for p in Sm:
            N = cone_at(fam, p)
            if N is None: continue
            moving = [x(p) for t, x in fam['corners'] if t == 'lin'] if 'corners' in fam else [f(p) for f in fam['cornermaps'] if f(p) != f(tuple(2 * c for c in p))]
            ax = any(all(is_rat(c) for c in q) and prim(q) in AXK for q in moving)
            (onax if ax else free).add((fam['k'], signature(part(F, N))))
    return free, onax
def discrete_pairs(discfile, F):
    D = json.load(open(discfile)); out = set()
    for d in D['polygons']:
        N, _ = cone_normals([tuple(c) for c in d['corners']])
        for k in d['k']: out.add((k, signature(part(F, N))))
    for d in D['wedges']: out.add((d['k'], signature(part(F, [tuple(nv) for nv in d['normals']]))))
    return out

def main(Gname, symfile, listfile, discfile, outfile, lo=0, hi=999, drop=-1):
    t0 = time.time(); G = TD if Gname == 'Td' else frozenset(OH); pname = 'TO' if Gname == 'Oh' else 'P16'
    F, V, E = parent(pname); vol = volume6(F)
    R = json.load(open(symfile)); bycls = {}
    for r in R: bycls.setdefault(r['cls'], []).append(r)
    found = {}; tot = dict(symbols=len(R), realised=0, opens=0); table = []
    for ci in sorted(bycls):
        if not (lo <= ci <= hi) or ci == drop: continue
        syms = bycls[ci]; K = frozenset(el(g) for g in syms[0]['K'])
        S, normals, cells, recs, stat, opens = analyse_class(G, K, syms, t0)
        st2 = dict(samples=0, arc_points=0, irrational=0, subcells=0, conic_samples=0); n0 = len(found)
        level2(G, pname, K, S, normals, cells, recs, found, f'{ci} {gname(K)}', vol, F, V, E, st2)
        per = {}
        for r in recs: per.setdefault(r['sym'], []).append(r)
        tot['realised'] += len(per); tot['opens'] += stat['open']
        print(f'== class {ci} {gname(K)}: {len(syms)} symbols, {stat["circles"]} circles, cells (v, a, f) {stat["cells"]}; symbol-cell pairs tested {stat["tested"]}, valid {stat["valid"]}, '
              f'tiling {stat["tiles"]}, OPEN {stat["open"]}; symbols realised {len(per)}; parent samples {st2["samples"]} ({st2["irrational"]} in a quadratic field, {st2["conic_samples"]} from conic charts), new pairs {len(found) - n0} [{time.time() - t0:.0f}s]', flush=True)
        for si, s in enumerate(S):
            L = per.get(si, [])
            if L: print(f'      {"generic p" if s["m"] is None else "p on mirror " + str(axis_of(s["m"]))} {s["r"]["text"]}: tiles on {sum(1 for x in L if x["dim"] == 2)} open cells, {sum(1 for x in L if x["dim"] == 1)} arcs, {sum(1 for x in L if x["dim"] == 0)} vertices; parts {sorted({x["k"] for x in L})}; true corners {sorted({x["true"] for x in L})}')
        for si, dim, p, v in opens[:8]: print(f'      OPEN: {S[si]["r"]["text"]} dim {dim} at {p} valid at sample: {v}')
        table.append(dict(cls=ci, group=gname(K), order=len(K), symbols=len(syms), realised=len(per), tiling_cells=stat['tiles'], open=stat['open'], samples=st2['samples']))
    M = set(found); Lst = json.load(open(listfile)); L = {(d['k'], d['formula']) for d in Lst}; tagF = {(d['k'], d['formula']) for d in Lst if d['family'].startswith('F')}
    HF, HFax = hand_F_pairs(G, pname, F, V, E); DL = discrete_pairs(discfile, F)
    byk = {}
    for k, sg_ in M: byk[k] = byk.get(k, 0) + 1
    print(f'== {pname}: machine enumeration: {tot["symbols"]} candidate symbols, {tot["realised"]} realised by convex tiles that fill the sphere, cells left open {tot["opens"]}')
    print(f'== machine pairs (fraction, formula) from the families with a free corner orbit: {len(M)}; by fraction: ' + ', '.join(f'1/{k}: {v}' for k, v in sorted(byk.items())))
    print(f'== complete list of dc_formulas.py: {len(L)} pairs. Machine pairs NOT in the list: {sorted(M - L)}')
    print(f'== pairs produced by the hand families F1, F2, F3 with the free corner off the axes: {len(HF)}. Hand pairs NOT found by the machine: {sorted(HF - M)}')
    print(f'== hand family members with the free corner ON a rotation axis (no free orbit; class D or a wedge): {len(HFax)} pairs; not of class D / reflective wedge and not found by the machine: {sorted(HFax - DL - M)}')
    print(f'== machine pairs that no hand F family produces: {len(M - HF - HFax)}')
    for k, sg_ in sorted(M - HF - HFax):
        d = next((d for d in Lst if (d['k'], d['formula']) == (k, sg_)), None); f_ = found[(k, sg_)]
        print(f'      1/{k} {sg_}: machine class {f_["cls"]} {f_["symbol"]} ({f_["where"]}, p = {f_["p"]}); in the list as [{d["family"] if d else "ABSENT"}]')
    for k, sg_ in sorted(M - HF):
        f_ = found[(k, sg_)]; print(f'      found by the machine with a free corner, by the hand families only with the corner on an axis: 1/{k} {sg_}: class {f_["cls"]} {f_["symbol"]} ({f_["where"]}, p = {f_["p"]})')
    print(f'== list entries tagged F1/F2/F3 ({len(tagF)}): found by the machine or of class D / wedge: {tagF <= (M | DL)}; tagged F and not found by the machine: {sorted(tagF - M)}')
    nonF = {(d['k'], d['formula']) for d in Lst if not d['family'].startswith('F')}
    print(f'== the list rebuilt with the machine families in place of the hand families: {len(nonF | M | (tagF & DL))} pairs; equal to the list: {(nonF | M | (tagF & DL)) == L}')
    ok = tot['opens'] == 0 and M <= L and HF <= M and HFax <= (DL | M) and (nonF | M | (tagF & DL)) == L
    json.dump(dict(parent=pname, group=Gname, classes=table, pairs=[dict(k=k, formula=sg_, **found[(k, sg_)]) for k, sg_ in sorted(M)],
                   machine_not_in_list=sorted(M - L), hand_not_in_machine=sorted(HF - M), ok=ok), open(outfile, 'w'), indent=0)
    print(('FINAL ok' if ok else 'FINAL: the machine enumeration and the hand list differ (above)') + f' ({time.time() - t0:.0f}s)')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], *map(int, sys.argv[6:]))
