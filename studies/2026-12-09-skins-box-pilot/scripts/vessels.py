# DICTO · dictospheres.com — one-course octet skins round an empty core: exact closure, units and kinds for the alternatives
# A (cells cut into #126 heptahedra + node pieces), B (frame: nodes, struts, panels), C (hubs = node pieces, middle-third struts, panels
# cut at the hubs). Vessels: cube box (inner side n = 2..8 cube periods), regular truncated octahedron (face edge t = 4..8 struts),
# cuboctahedron (face edge t = 2..10). Plus negative controls. With Claude (Anthropic).
import json, os, sys, time, itertools
from fractions import Fraction as Fr
from octet import *

T0 = time.time()
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
ONLY = sys.argv[1:]                                   # optional case-name filter (pilot)


class Registry:
    """Global kinds across all vessels, so kinds can be compared between sizes. key -> canonical O_h key; cong -> exact test."""
    def __init__(self, cong, extra=None):
        self.cong, self.byk, self.reps, self.extra = cong, {}, [], extra
    def id(self, key, item):
        if key in self.byk: return self.byk[key]
        for j, r in enumerate(self.reps):
            if self.cong(item, r): self.byk[key] = j; return j
        self.reps.append(item); self.byk[key] = len(self.reps) - 1; return len(self.reps) - 1


def tkey(P):
    m = min(P); return tuple(sorted(sub(x, m) for x in P))


_ck = {}
def cached(tag, local, fn):
    k = (tag, local)
    if k not in _ck: _ck[k] = fn()
    return _ck[k]


RH = Registry(lambda a, b: congruent(a, b))
RN = Registry(lambda a, b: congruent([v for t in a for v in t], [v for t in b for v in t], a, b))
RC = Registry(lambda a, b: congruent([v for t in a for v in t], [v for t in b for v in t], a, b))
RS = Registry(lambda a, b: congruent(a, b, origin_fixed=True))
RP = {}  # panels: exact polygon key is already a complete congruence invariant


def poly_key(pts, n):
    """Convex hull (exact) of coplanar integer points and a complete congruence key: cyclic (edge length^2, dot of consecutive edges),
    least over rotations and reversal. Returns (key, number of corners)."""
    drop = max(range(3), key=lambda i: abs(n[i])); ix = [i for i in range(3) if i != drop]
    P = sorted(set(pts), key=lambda x: (x[ix[0]], x[ix[1]]))
    cr = lambda o, a, b: (a[ix[0]] - o[ix[0]]) * (b[ix[1]] - o[ix[1]]) - (a[ix[1]] - o[ix[1]]) * (b[ix[0]] - o[ix[0]])
    lo, hi = [], []
    for p in P:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(P):
        while len(hi) >= 2 and cr(hi[-2], hi[-1], p) <= 0: hi.pop()
        hi.append(p)
    H = lo[:-1] + hi[:-1]; k = len(H)
    def seq(H):
        E = [sub(H[(i + 1) % k], H[i]) for i in range(k)]
        return [(dot(E[i], E[i]), dot(E[i], E[(i + 1) % k])) for i in range(k)]
    best = None
    for HH in (H, H[::-1]):
        s = seq(HH)
        for r in range(k):
            c = tuple(s[r:] + s[:r]); best = c if best is None or c < best else best
    return best, k


def P_volume(p, q):
    """Exact volume of P(c,p,q) by inclusion-exclusion (unscaled): cube minus 8 corner tetrahedra plus 12 edge overlaps."""
    if q is None or q >= 3 * p: return 8 * Fr(p) ** 3
    l = 3 * p - q; m = max(0, 2 * p - q); assert q >= p
    return 8 * Fr(p) ** 3 - Fr(4, 3) * l ** 3 + 4 * Fr(m) ** 3


def analyse(name, c, p, q):
    outer, inner = vessel(c, p, q)
    pyrs = pyramids(c, p)
    skin, ncut = classify(pyrs, outer, inner)
    res = {'name': name, 'centre': 'node' if sum(c) % 2 == 0 else 'octahedron centre', 'c': c, 'p': p, 'q': q, 'cut_pyramids': ncut}
    if ncut:
        return res
    vol = sum(pyr_vol(t) for t, _, _ in skin)
    Hout = [(n, Fr(b)) for n, b in outer]; Hin = [(n, Fr(b)) for n, b in inner]
    vo, vi = hvolume(Hout), hvolume(Hin)
    assert vo == P_volume(p, q) and vi == P_volume(p - 1, None if q is None else q - 2), (name, vo, vi)
    res.update(vol_skin=str(vol), vol_outer=str(vo), vol_inner=str(vi), closure=(vol == vo - vi))
    # empty core: no skin pyramid has its centroid in the closed inner polytope (by construction) and the inner polytope is a union
    # of whole pyramids: count of pyramids inside it times volume = vi (exact check)
    nrm = [n for n, _ in outer]
    def touched(Vs):
        s = set()
        for j, (n, b) in enumerate(outer):
            bi = inner[j][1]
            if any(dot(n, X) in (S * b, S * bi) for X in Vs): s.add(j)
        return s
    def sector(Vs):
        k = len(touched(Vs)); return 'face' if k <= 1 else ('edge' if k == 2 else 'corner')
    # ---- A: heptahedra
    H = {'T': 0, 'O': 0}; hk = {}
    SF = []; hkind = {}; bsides = {}
    for pyr in skin:
        V = heptahedron(pyr); loc = tkey(V)
        kid = cached('H', loc, lambda: RH.id(oh_key(V), V))
        sec = sector([pyr[1]] + list(pyr[2])); hk.setdefault(sec, {}); hk[sec][kid] = hk[sec].get(kid, 0) + 1; H[pyr[0]] += 1
        # Scutoid-Frustum test: faces (>= 3 non-collinear vertices) on an outer plane AND on an inner plane
        hkind[pyr] = (kid, sec)
    # ---- node pieces (A) = hubs (C)
    corners = {}
    for pyr in skin:
        for X in pyr[2]: corners.setdefault(X, []).append(corner(pyr, X))
    nk = {}; nkind_of = {}
    for X, tets in corners.items():
        loc = tuple(sorted(tuple(sorted(sub(v, X) for v in t)) for t in tets))
        kid = cached('N', loc, lambda: RN.id(oh_key(None, tets), [tuple(sorted(sub(v, X) for v in t)) for t in tets]))
        nkind_of[X] = kid
        sec = sector([X]); nk.setdefault(sec, {}); nk[sec][kid] = nk[sec].get(kid, 0) + 1
    # ---- cells (A, whole closed solid units)
    cells = {}
    for pyr in skin: cells.setdefault((pyr[0], pyr[1]), []).append(tuple(sorted([pyr[1]] + list(pyr[2]))))
    ck = {}; frac = {}
    for (t, cc), tets in cells.items():
        f = f'{len(tets)}/{4 if t == "T" else 8} {"tetrahedron" if t == "T" else "octahedron"}'; frac[f] = frac.get(f, 0) + 1
        loc = tuple(sorted(tuple(sorted(sub(v, cc) for v in tt)) for tt in tets))
        kid = cached('C', loc, lambda: RC.id(oh_key(None, tets), [tuple(sorted(sub(v, cc) for v in tt)) for tt in tets]))
        sec = sector({v for tt in tets for v in tt}); ck.setdefault(sec, {}); ck[sec][kid] = ck[sec].get(kid, 0) + 1
    # ---- B: struts, node stars, panels
    struts = set()
    for pyr in skin:
        for a, b in itertools.combinations(pyr[2], 2): struts.add((a, b) if a < b else (b, a))
    lens = sorted({dot(sub(a, b), sub(a, b)) for a, b in struts})
    star = {}
    for a, b in struts: star.setdefault(a, []).append(sub(b, a)); star.setdefault(b, []).append(sub(a, b))
    sk = {}; star_info = {}
    for X, vs in star.items():
        loc = tuple(sorted(vs))
        kid = cached('S', loc, lambda: RS.id(min(tuple(sorted(gmap(g, v) for v in vs)) for g in SIGNED_PERMS), list(vs)))
        mind = max(dot(u, w) for u, w in itertools.combinations(vs, 2)) if len(vs) > 1 else None
        star_info[kid] = {'valence': len(vs), 'max_cos': str(Fr(mind, 72)) if mind is not None else None,
                          'node_piece_kind': nkind_of[X]}
        sec = sector([X]); sk.setdefault(sec, {}); sk[sec][kid] = sk[sec].get(kid, 0) + 1
    # panels: pyramid faces on the boundary, grouped by (cell, plane)
    faces = {}
    area_half, area_r3 = Fr(0), Fr(0)          # outer area = area_half * 1 + area_r3 * sqrt3 (unscaled)
    for pyr in skin:
        V4 = [pyr[1]] + list(pyr[2])
        for tri in itertools.combinations(V4, 3):
            hit = None
            for j, (n, b) in enumerate(outer):
                if all(dot(n, X) == S * b for X in tri): hit = ('out', j)
            for j, (n, b) in enumerate(inner):
                if all(dot(n, X) == S * b for X in tri):
                    F3 = add(add(tri[0], tri[1]), tri[2]); ok = True
                    for jj, (n2, b2) in enumerate(inner):
                        if jj == j: continue
                        v = dot(n2, F3) - 3 * S * b2
                        if v > 0 or (v == 0 and dot(n2, n) <= 0): ok = False; break
                    if ok: hit = ('in', j)
            if hit is None: continue
            faces.setdefault((pyr[0], pyr[1], hit), []).append(tri)
            bsides.setdefault(pyr, []).append((hit, 'pentagon' if pyr[1] in tri else 'hexagon'))
            if hit[0] == 'out':
                cr = cross(sub(tri[1], tri[0]), sub(tri[2], tri[0])); a2 = Fr(dot(cr, cr), 4 * 36 * 36)   # area^2 unscaled
                if a2 == Fr(1, 4): area_half += Fr(1, 2)
                elif a2 == Fr(3, 4): area_r3 += Fr(1, 2)
                else: raise AssertionError(('face area', a2))
    for pyr, hs in bsides.items():                 # Scutoid-Frustum test: a heptahedron with a face on the outer surface AND on the inner
        for (ho, po), (hi, pi) in itertools.product(hs, hs):
            if ho[0] == 'out' and hi[0] == 'in':
                SF.append(hkind[pyr] + (po, pi, 'same face' if ho[1] == hi[1] else 'different faces'))
    pk = {}; pinfo = {}
    for (t, cc, (side, j)), tris in faces.items():
        n = outer[j][0] if side == 'out' else inner[j][0]
        key, ncorn = poly_key([v for tr in tris for v in tr], n)
        if key not in RP: RP[key] = len(RP)
        kid = RP[key]; pinfo[kid] = {'corners': ncorn, 'edges_sq_scaled': [e for e, _ in key]}
        sec = sector({v for tr in tris for v in tr}); pk.setdefault(sec, {}); pk[sec].setdefault(side, {})
        pk[sec][side][kid] = pk[sec][side].get(kid, 0) + 1
    res.update(heptahedra=H, n_heptahedra=len(skin), hepta_kinds=hk, node_kinds=nk, n_nodes=len(corners), cells=frac,
               n_cells=len(cells), cell_kinds=ck, n_struts=len(struts), strut_len_sq=[Fr(x, 36).__str__() for x in lens],
               star_kinds=sk, star_info=star_info, n_panels=len(faces), panel_kinds=pk, panel_info=pinfo,
               outer_area=[str(area_half), str(area_r3)], scutoid_frusta=len(SF), scutoid_frusta_detail={str(k): SF.count(k) for k in set(SF)})
    return res


def kinds_summary(d):
    """kinds per sector and in all, for a per-sector dict {sector: {kind: count}} (panels: {sector: {side: {kind: count}}})."""
    out = {}; allk = set()
    for sec, v in d.items():
        if v and isinstance(next(iter(v.values())), dict):
            ks = {(side, k) for side, kk in v.items() for k in kk}
        else: ks = set(v)
        out[sec] = len(ks); allk |= ks
    out['all'] = len(allk); return out


CASES = []
for n in range(2, 9): CASES.append((f'box-node-n{n}', (0, 0, 0), n + 1, None))
for n in range(2, 9): CASES.append((f'box-oct-n{n}', (1, 0, 0), n + 1, None))
for t in range(4, 9): CASES.append((f'TO-t{t}', (0, 0, 0) if t % 2 == 0 else (1, 0, 0), 2 * t, 3 * t))
for t in range(2, 11): CASES.append((f'CO-t{t}', (0, 0, 0), t, 2 * t))
NEG = [('NEG-TO-t5-node-centred', (0, 0, 0), 10, 15), ('NEG-CO-t3-oct-centred', (1, 0, 0), 3, 6),
       ('NEG-box-half-shift', (0, 0, 0), Fr(5, 2), None)]

if __name__ == '__main__':
    # ---------- controls ----------
    ctrl = {}
    P0 = pyramids((1, 1, 1), 1)                                   # cubes [-1,3)^3 : 64 unit cubes
    ctrl['period_volume'] = sum(pyr_vol(t) for t, _, _ in P0) == 64
    full = [pp for pp in P0 if (0, 0, 0) in pp[2]]; full = [corner(pp, (0, 0, 0)) for pp in full]
    cv = Fr(0)
    for tt in full: cv += Fr(abs(det3(*[sub(v, tt[0]) for v in tt[1:]])), 6 * 216)
    ctrl['full_node_48_corners_vol_2/9'] = (len(full) == 48 and cv == Fr(2, 9))
    tp = next(pp for pp in P0 if pp[0] == 'T'); op = next(pp for pp in P0 if pp[0] == 'O')
    hT, hO = heptahedron(tp), heptahedron(op)
    ctrl['T_vs_O_heptahedra_distinct (negative)'] = not congruent(hT, hO)
    ctrl['T_heptahedron_achiral'] = achiral(hT); ctrl['O_heptahedron_achiral'] = achiral(hO)
    scal = [(0, 0, 0), (6, 0, 0), (0, 12, 0), (0, 0, 18)]
    ctrl['scalene_tetrahedron_chiral (negative)'] = not achiral(scal)
    mirror = [(-x, y, z) for x, y, z in scal]
    ctrl['scalene_congruent_to_mirror_as_kind'] = congruent(scal, mirror)
    print('controls', ctrl, flush=True)

    results = {}
    for name, c, p, q in (CASES + NEG):
        if ONLY and not any(o in name for o in ONLY): continue
        r = analyse(name, c, p, q); results[name] = r
        if r['cut_pyramids']:
            print(name, 'cut pyramids', r['cut_pyramids'], flush=True); continue
        r['summary'] = {k: kinds_summary(r[k]) for k in ('hepta_kinds', 'node_kinds', 'cell_kinds', 'star_kinds', 'panel_kinds')}
        print(name, 'closure', r['closure'], 'hepta', r['n_heptahedra'], 'nodes', r['n_nodes'], 'struts', r['n_struts'],
              'len^2', r['strut_len_sq'], 'panels', r['n_panels'], 'SF', r['scutoid_frusta_detail'],
              {k: v['all'] for k, v in r['summary'].items()}, f'{time.time() - T0:.0f}s', flush=True)
    reg = {'hepta_reps': [[list(x) for x in V] for V in RH.reps], 'hepta_achiral': [achiral(V) for V in RH.reps],
           'node_reps_ncorners': [len(t) for t in RN.reps],
           'node_achiral': [achiral([v for t in T for v in t], T) for T in RN.reps],
           'cell_reps_npyr': [len(t) for t in RC.reps], 'star_reps': [[list(v) for v in s] for s in RS.reps],
           'n_panel_kinds': len(RP)}
    out = {'controls': ctrl, 'results': results, 'registry': reg}
    os.makedirs(LOG, exist_ok=True)
    json.dump(out, open(os.path.join(LOG, 'vessels.json' if not ONLY else 'vessels-pilot.json'), 'w'), default=str, indent=1)
    pos = all(v for k, v in ctrl.items()) and all(r.get('closure') for k, r in results.items() if not k.startswith('NEG'))
    neg = all(r['cut_pyramids'] > 0 for k, r in results.items() if k.startswith('NEG'))
    print('registry: heptahedron kinds', len(RH.reps), 'achiral', reg['hepta_achiral'], '| node-piece kinds', len(RN.reps),
          'achiral', reg['node_achiral'], '| cell kinds', len(RC.reps), '| star kinds', len(RS.reps), '| panel kinds', len(RP))
    print(f'time {time.time() - T0:.0f}s')
    print('FINAL ok' if pos and neg else 'FINAL FAIL', '(positive: controls + closure of every vessel; negative: every NEG case has cut pyramids)')
