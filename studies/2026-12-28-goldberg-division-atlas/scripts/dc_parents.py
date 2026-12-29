"""Division completeness for every atlas parent (29 Dec 2026). DICTO: "have we done every cut of Goldberg in every combination".

Purpose: the complete list of STRICT divisions (k convex congruent parts, permuted transitively by a subgroup K of the parent's
symmetry group G; cuts are central planes by Lemma 1 of the README) for ANY parent whose symmetries are signed permutation
matrices about its centre: the eight atlas parents beside the truncated octahedron and 16-I, and those two again as a
regression control (163 and 73 pairs must come out).

One exact member of each family is treated: the member the atlas used (scripts/dc_parents.json, written from the Part V engine;
the full isometry group of each was computed there independently and equals the signed-permutation group).

Classes, as in the README theorem:
  H    half-spaces whose normal a symmetry reverses (with the inversion in G: every direction; the cells of the arrangement of
       the great circles v-perp, v a parent corner, by sphere_cells.py);
  L-A  k >= 3 equal wedges about an axis on which a symmetry acts as a rotation of order k, any turn;
  L-B  wedges with both walls reflective (machine list, every subgroup);
  L-C  quarters {n.x >= 0, m.x >= 0}, n a 2-fold axis that a symmetry reverses, m any direction at right angles to n;
       (H and L rest on Lemma 3, a hand lemma; every listed cone is nevertheless certified by the exact tiling test)
  D    cones whose corners are rotation-axis points of K (exhaustive machine search, every subgroup class);
  F    one free corner orbit: the machine enumeration of dc_symbols.py + dc_cells.py (symbols, realisation cells by
       sphere_cells.py, refinement by the parent), run here for every subgroup class of G.
Every listed part: exactly 1/k of the parent's volume; a subgroup that permutes its k images is named (exact tiling test).
Every part is also given its combinatorial TYPE (canonical code of the edge graph with its embedding, mirror images identified),
its number of graph automorphisms and of spanning trees (Federico's "symmetry" and "complexity").

Controls: (1) each subgroup class left out in turn: the count must drop for at least one class (printed table);
(2) every pair of atlas run 1 is in the list; (3) the hand families F1-F3 of dc_families.py give nothing outside the list;
(4) brute force over polygons on sample orbits (dc_random.search) finds nothing outside the list; (5) one example of every
type rebuilt by the Part IV/V engine (own vertex enumeration, formula and volume code) when its walls are rational;
(6) for 14-I and 16-I the list must be the recorded one (163, 73 pairs).
Usage: dc_parents.py "<parent name>" outdir [path/to/fractions9.py]. Exact arithmetic; floats only in the area prefilter of
class D and wedge angles (every kept candidate is tested exactly). With Claude (Anthropic)."""
import sys, os, json, time, math, itertools, re, hashlib
from collections import Counter
from dc_lib import *
from dc_families import *
import dc_classify as CL
import dc_symbols as SY
import dc_cells as DC
import dc_random as RN
import sphere_cells as sc

HERE = os.path.dirname(os.path.abspath(__file__))
INV = ((0, 1, 2), (-1, -1, -1))
RECORDED = {'14-I': 163, '16-I': 73}
ATLAS_ROWS = {'pencil cube': ['pencil cube'], 'symmetric hexagonal prism': ['symmetric hexagonal prism', 'hexagonal prism'],
              'ten-of-diamonds': ['ten-of-diamonds'], '12-II': ['rectangular cell 12-II'], '12-II-0': ['12-II-0'],
              '12-V': ['trapezoidal cell 12-V'], '12-V-0': ['12-V-0'], '11-faced half of 16-I': [],
              '14-I': ['truncated octahedron'], '16-I': ['16-I']}
EXTRA_ROWS = {'11-faced half of 16-I': {'9-XX': ('1/2', '1125-127'), '8-XXXVI': ('1/2', '2024-28')}}

# ---------------- combinatorial type ----------------
def ctype(faces):
    """canonical code of a convex polytope's edge graph with its embedding (mirror images identified), and the number of
    automorphisms. Exact: every flag with the smallest local invariant is tried as a start of a breadth-first numbering."""
    ids = {}
    for f in faces:
        for v in f: ids.setdefault(v, len(ids))
    Fl = [tuple(ids[v] for v in f) for f in faces]; ef = {}; nbf = {}
    for i, f in enumerate(Fl):
        m = len(f)
        for j in range(m):
            ef.setdefault(frozenset((f[j], f[(j + 1) % m])), []).append(i); nbf[(i, f[j])] = (f[j - 1], f[(j + 1) % m])
    assert all(len(x) == 2 for x in ef.values())
    def other(a, b, f): x, y = ef[frozenset((a, b))]; return y if x == f else x
    def rot(v, u, f):
        out = []; w, g = u, f
        while True:
            out.append((w, g)); p, n = nbf[(g, v)]; w2 = n if p == w else p; g = other(v, w2, g); w = w2
            if w == u: break
        return out
    deg = Counter(x for e in ef for x in e)
    flags = [(a, b, f) for e, fs in ef.items() for a, b in (tuple(e), tuple(e)[::-1]) for f in fs]
    key0 = lambda fl: (deg[fl[0]], deg[fl[1]], len(Fl[fl[2]]), len(Fl[other(fl[0], fl[1], fl[2])]))
    m0 = min(key0(fl) for fl in flags); best = None; cnt = 0
    for fl in flags:
        if key0(fl) != m0: continue
        v0, v1, f = fl; num = {v0: 0}; ref = {v0: (v1, f)}; order = [v0]; code = []; i = 0
        while i < len(order):
            v = order[i]; i += 1; u, g = ref[v]; row = []
            for w, gl in rot(v, u, g):
                if w not in num: num[w] = len(num); order.append(w); ref[w] = (v, other(v, w, gl))
                row.append(num[w])
            code.append(tuple(row))
        code = tuple(code)
        if best is None or code < best: best, cnt = code, 1
        elif code == best: cnt += 1
    return best, cnt
def spanning_trees(code):
    n = len(code); L = [[Fr(0)] * n for _ in range(n)]
    for a, row in enumerate(code):
        for b in row: L[a][b] -= 1; L[a][a] += 1
    M = [r[1:] for r in L[1:]]; m = len(M); det = Fr(1)
    for c in range(m):
        p = next(r for r in range(c, m) if M[r][c] != 0)
        if p != c: M[c], M[p] = M[p], M[c]; det = -det
        det *= M[c][c]
        for r in range(c + 1, m):
            f = M[r][c] / M[c][c]
            if f: M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return int(det)
def code_id(code): return hashlib.sha1(repr(code).encode()).hexdigest()[:12]

# ---------------- registry of parts ----------------
class Reg:
    def __init__(s): s.T = {}; s.last = None; s.lastN = None; s.n = 0
    def note(s, k, sig, P, N, fam, classes, ex):
        s.n += 1; code, aut = ctype(P); key = (k, sig, code)
        if key not in s.T: s.T[key] = dict(aut=aut, fam=set(), classes=set(), ex=ex, N=[tuple(str(x) for x in n) for n in N], faces=[[tuple(str(x) for x in v) for v in f] for f in P])
        s.T[key]['fam'].add(fam); s.T[key]['classes'] |= set(classes)
REG = Reg()
_sig, _part = signature, part
def _sig_hook(P): s = _sig(P); REG.last = (s, P); return s
def _part_hook(F, N): REG.lastN = N; return _part(F, N)
DC.signature = _sig_hook; DC.part = _part_hook
class Found(dict):
    """the dict that dc_cells.level2 fills; every sample passes through 'key in found', where its type is registered"""
    def __init__(s, ci): super().__init__(); s.ci = ci
    def __contains__(s, key):
        sg, P = REG.last; assert sg == key[1]
        REG.note(key[0], sg, P, REG.lastN, 'F', {s.ci}, None); return dict.__contains__(s, key)

def load_parent(name):
    d = json.load(open(os.path.join(HERE, 'dc_parents.json')))[name]; pts = [tuple(Fr(x) for x in p) for p in d['points']]
    F = hull_faces(pts); V = sorted({v for f in F for v in f}); assert set(V) == set(pts) and signature(F) == d['formula']
    E = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))})
    G = frozenset(g for g in OH if {act(g, v) for v in V} == set(V)); assert len(G) == d['order'], 'symmetry group is not the recorded full group'
    return F, V, E, G, tuple(Fr(x) for x in d['centre'])

def main(name, outdir, f9=None):
    t0 = time.time(); F, V, E, G, centre = load_parent(name); vol = volume6(F); slug = name.replace(' ', '_')
    subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H))); cls = classes(subs, G); cls_of = {}
    for ci, (K, n) in enumerate(cls):
        for g in G: cls_of[frozenset(mul(mul(g, h), ginv(g)) for h in K)] = ci
    print(f'== parent {name}: {signature(F)}, one exact member (dc_parents.json), 6 x volume {vol}; symmetry group {gname(G)} of order {len(G)} (all isometries; signed permutations about the centre {tuple(str(x) for x in centre)})')
    print(f'== {len(subs)} subgroups in {len(cls)} classes')
    for ci, (K, n) in enumerate(cls): print(f'   class {ci:2d} {gname(K):44s} {n} conjugate(s), {len(rot_axes(K))} axis points, {len(SY.reflections(K))} mirrors, inversion {"yes" if INV in K else "no"}')
    def realisers(N, k):
        Np = [prim(n) for n in N]; out = set()
        for K in subs:
            ci = cls_of[K]
            if ci in out or len(K) % k: continue
            if len({cone_key([act(g, n) for n in Np]) for g in K}) != k: continue
            if tiling(Np, K) == (True, k): out.add(ci)
        return out
    cnt = Counter()
    def rec(k, N, fam, ex, R=None):
        P = _part(F, N); assert P is not None, ('empty part', fam, ex)
        s = _sig(P); assert volume6(P) * k == vol, ('volume of the part is not 1/k of the parent', fam, ex)
        if R is None: R = realisers(N, k)
        assert R, ('no subgroup permutes the images of this cone', fam, ex)
        REG.note(k, s, P, N, fam, R, ex); cnt[fam] += 1; return s
    # ---- class D
    Dc = {}
    for ci, (K, n) in enumerate(cls):
        AK = sorted(rot_axes(K))
        if len(AK) < 3: continue
        seen = set()
        for cyc, N in CL.polygons(AK):
            key = min(tuple(sorted(act(g, v) for v in cyc)) for g in K)
            if key in seen: continue
            seen.add(key); st = sum(1 for g in K if {act(g, v) for v in cyc} == set(cyc)); k = len(K) // st
            if abs(CL.farea(cyc) * k - 4 * math.pi) > 1e-7: continue
            ok, nt = tiling(N, K)
            if ok and nt == k: Dc.setdefault((canon(cyc, G), k), dict(cyc=cyc, N=N, R=set()))['R'].add(ci)
    for (ck, k), d in sorted(Dc.items(), key=lambda kv: (kv[0][1], kv[0][0])): rec(k, d['N'], 'D', f'corner rays {d["cyc"]}', d['R'])
    print(f'== class D: {len(Dc)} cones (up to G, by fraction): ' + ', '.join(f'1/{k} {d["cyc"]}' for (ck, k), d in sorted(Dc.items(), key=lambda kv: (kv[0][1], kv[0][0]))))
    # ---- wedges with reflective walls (L-B)
    mirrors = sorted({axis_of(g) for g in G if gdet(g) == -1 and order(g) == 2 and g != INV})
    twof = sorted({pline(a) for a, o in rot_axes(G).items() if o in (2, 4)}); pairs = set()
    for a, b in itertools.combinations(mirrors, 2): pairs.add((a, b))
    for nu in mirrors:
        for l in twof:
            a = cross(nu, l)
            if any(a): pairs.add((nu, pline(cross(a, l))))
    for l1, l2 in itertools.combinations(twof, 2):
        a = cross(l1, l2)
        if any(a): pairs.add((pline(cross(a, l1)), pline(cross(a, l2))))
    Wd = {}
    for w1, w2 in sorted(pairs):
        if not any(cross(w1, w2)): continue
        for s1 in (1, -1):
            for s2 in (1, -1):
                N = [tuple(s1 * x for x in w1), tuple(s2 * x for x in w2)]
                al = math.pi - math.acos(dot(N[0], N[1]) / math.sqrt(dot(N[0], N[0]) * dot(N[1], N[1]))); k = 2 * math.pi / al
                if abs(k - round(k)) > 1e-9: continue
                k = round(k); R = realisers(N, k)
                if R: Wd.setdefault((canon(N, G), k), dict(N=N, R=set()))['R'] |= R
    for (ck, k), d in sorted(Wd.items(), key=lambda kv: (kv[0][1], kv[0][0])): rec(k, d['N'], 'L-B', f'walls normal to {d["N"]}', d['R'])
    print(f'== L-B wedges with reflective walls: {len(mirrors)} mirrors, {len(twof)} two-fold axes, {len(pairs)} wall pairs, {len(Wd)} cones up to G: ' + ', '.join(f'1/{k} {d["N"]}' for (ck, k), d in sorted(Wd.items(), key=lambda kv: (kv[0][1], kv[0][0]))))
    # ---- H, L-A, L-C
    if INV in G:
        circ = sorted({pline(v) for v in V}); cells = sc.arrangement(circ)
        for d, c in cells.all(): n = prim(c['sample']); rec(2, [n], 'H', f'normal {n}')
        print(f'== H (inversion in G: every central plane): {len(circ)} great circles (corners of the parent), cells (v, a, f) {cells.counts()}, one sample each')
    for fam in families(G):
        nm = fam['name']
        if nm.startswith('F') or (nm.startswith('H') and INV in G): continue
        tag = 'H' if nm.startswith('H') else nm[:3]; S, info = samples(fam, V, E); n0 = cnt[tag]; deg = 0
        for p in S:
            N = cone_at(fam, p)
            if N is None: deg += 1; continue
            rec(fam['k'], N, tag, f'{nm}; p = (' + ', '.join(str(x) for x in p) + ')')
        print(f'== 1/{fam["k"]} {nm}: {info} forms, {len(S)} strata samples, {deg} degenerate, every other member certified by the tiling test')
    nonF = len({(k, s) for (k, s, c) in REG.T})
    # ---- F: machine enumeration, every subgroup class
    nsym = nreal = nopen = 0; Fp = {}
    for ci, (K, n) in enumerate(cls):
        syms = []
        for m in [None] + SY.reflections(K):
            st = SY.Stratum(K, m); sy, tried, stats = SY.symbols(st)
            for c, (npl, sS) in sorted(sy.items()):
                syms.append(dict(cls=ci, mirror=None if m is None else SY.gkey(m), S=sS, k=len(K) // sS,
                                 symbol=[[st.labels[l][0], list(st.labels[l][1]) if st.labels[l][0] == 'a' else SY.gkey(st.labels[l][1])] for l in c],
                                 text='(' + ', '.join(st.name(l) for l in c) + ')'))
        nsym += len(syms)
        if not syms: continue
        S, normals, cells, recs, stat, opens = DC.analyse_class(G, K, syms, t0)
        found = Found(ci); st2 = dict(samples=0, arc_points=0, irrational=0, subcells=0, conic_samples=0)
        DC.level2(G, name, K, S, normals, cells, recs, found, f'{ci} {gname(K)}', vol, F, V, E, st2)
        real = {r['sym'] for r in recs}; nreal += len(real); nopen += stat['open']; Fp[ci] = found
        print(f'== F class {ci} {gname(K)}: {len(syms)} symbols, realised {len(real)}, cells (v, a, f) {stat["cells"]}, OPEN {stat["open"]}, parent samples {st2["samples"]} ({st2["irrational"]} in a quadratic field), pairs {len(found)} [{time.time() - t0:.0f}s]', flush=True)
        for si in sorted(real): print(f'      {"generic p" if S[si]["m"] is None else "p on mirror " + str(axis_of(S[si]["m"]))} {S[si]["r"]["text"]}: parts {sorted({r["k"] for r in recs if r["sym"] == si})}')
        for (k, s), inf in found.items():
            for (k2, s2, c2), t in REG.T.items():
                if (k2, s2) == (k, s) and t['ex'] is None: t['ex'] = f'class {inf["cls"]} {inf["symbol"]}, {inf["kind"]}'
    print(f'== F (one free corner orbit): {nsym} candidate symbols, {nreal} realised, cells left open {nopen}')
    # ---- the list
    T = REG.T; pairs_ = {}
    for (k, s, c), t in T.items():
        d = pairs_.setdefault((k, s), dict(fam=set(), classes=set(), types=0)); d['fam'] |= t['fam']; d['classes'] |= t['classes']; d['types'] += 1
    tg = json.load(open(os.path.join(HERE, 'dc_targets.json'))); byf = {}
    for sym, (e, f) in tg['targets'].items(): byf.setdefault(f, []).append(sym)
    byk = Counter(k for k, s in pairs_)
    print(f'== COMPLETE LIST for {name}: {len(pairs_)} (fraction, formula) pairs, {len(T)} combinatorial types with their fraction; by fraction: ' + ', '.join(f'1/{k}: {v}' for k, v in sorted(byk.items())))
    for (k, s), d in sorted(pairs_.items()):
        hits = byf.get(s.split()[-1], [])
        print(f'   1/{k:<3d} {s:30s} {("= " + ", ".join(hits)) if hits else "(no printed row)":44s} [{", ".join(sorted(d["fam"]))}] subgroup classes {sorted(d["classes"])}' + (f' ({d["types"]} combinatorial types)' if d['types'] > 1 else ''))
    ok = nopen == 0
    # ---- control 1: a class left out
    print('== control 1 (must fail): pairs left when one subgroup class is not allowed to carry a division')
    drops = []
    for ci, (K, n) in enumerate(cls):
        left = sum(1 for d in pairs_.values() if d['classes'] - {ci}); drops.append(len(pairs_) - left)
        if left != len(pairs_): print(f'   without class {ci} {gname(K)}: {left} pairs, not {len(pairs_)}')
    c1 = any(drops); ok &= c1; print(f'   control 1 {"can fail, as it must" if c1 else "NEVER FAILS: not a control"}: {sum(1 for x in drops if x)} of {len(cls)} classes change the count')
    # ---- control 2: atlas run 1
    af = os.path.join(HERE, '..', 'results', 'atlas', slug + '.out'); A = set()
    for l in open(af):
        m = re.match(r'\s+1/(\d+)\s+(F\d+ E\d+ \S+)', l)
        if m: A.add((int(m.group(1)), m.group(2)))
    miss = sorted(A - set(pairs_)); ok &= not miss
    print(f'== control 2: atlas run 1 has {len(A)} pairs; in the complete list {len(A & set(pairs_))}; atlas pairs NOT in the list: {miss}; in the list and not in the atlas run: {len(set(pairs_) - A)}')
    # ---- control 3: hand families
    HF, HFax = DC.hand_F_pairs(G, name, F, V, E); Mf = {key for f in Fp.values() for key in f}
    c3 = HF <= Mf and HFax <= set(pairs_); ok &= c3
    print(f'== control 3: hand families F1-F3 of dc_families.py that exist in G in the fixed frame: {len(HF)} pairs with a free corner, not found by the machine: {sorted(HF - Mf)}; {len(HFax)} with the corner on an axis, not in the list: {sorted(HFax - set(pairs_))}')
    # ---- control 4: brute force
    if name not in RECORDED:
        import random
        rnd = random.Random(29122026); base = [(11, 5, 2), (9, 7, 6), (13, 4, 3), (5, 5, 2), (2, 2, 7), (3, 3, -4), (7, 2, 0), (5, 4, 0), (0, 3, 8), (6, 0, 1)]
        base += [tuple(rnd.randint(-40, 40) for _ in range(3)) for _ in range(int(os.environ.get('DC_EXTRA', '30')))]
        total = 0; missing = set(); npts = 0
        for ci, (K, n) in enumerate(cls):
            if len(K) < 3: continue
            AK = sorted(rot_axes(K)); seenp = set()
            for b in base:
                for g in sorted(G):
                    p = act(g, b); key = min(act(h, p) for h in K)
                    if key in seenp: continue
                    seenp.add(key); npts += 1; orb = sorted({act(h, p) for h in K}); X = sorted(set(orb) | set(AK)); seen = set()
                    for cyc, N in RN.search(X, orb, AK, p):
                        st = sum(1 for h in K if {act(h, v) for v in cyc} == set(cyc)); k = len(K) // st
                        if abs(CL.farea(cyc) * k - 4 * math.pi) > 1e-7 or frozenset(cyc) in seen: continue
                        seen.add(frozenset(cyc)); good, nt = tiling(N, K)
                        if good and nt == k:
                            total += 1; s = _sig(_part(F, N))
                            if (k, s) not in pairs_: missing.add((k, s, tuple(cyc)))
        ok &= not missing
        print(f'== control 4: brute force over convex polygons with 3 to 5 corners on {npts} sample orbits (all classes of order >= 3): {total} tilings, pairs not in the list: {sorted(missing) if missing else "none"} [{time.time() - t0:.0f}s]')
    # ---- control 5: the Part IV/V engine
    if f9:
        src = open(f9).read(); src = src[:src.index('for name in which:')]; g9 = {'__file__': f9, '__name__': 'f9'}; exec(src, g9)
        H9 = g9['PAR'][name](); V9 = g9['polyF'](H9); vol9 = g9['volume'](V9, g9['faces'](V9, H9)); good = bad = skip = 0
        for (k, s, c), t in T.items():
            if any('sqrt' in x for n in t['N'] for x in n): skip += 1; continue
            Hp = H9 + [(tuple(-Fr(x) for x in n), -sum(Fr(x) * cc for x, cc in zip(n, centre))) for n in t['N']]; Vp = g9['polyF'](Hp)
            g_ = g9['sig'](Vp, Hp) == s and g9['volume'](Vp, g9['faces'](Vp, Hp)) * k == vol9; good += g_; bad += not g_
            if not g_: print('   DIFFERS:', k, s, 'engine', g9['sig'](Vp, Hp))
        ok &= bad == 0
        print(f'== control 5: Part IV/V engine (parent {g9["sig"](V9, H9)}): {good} type examples agree in formula and volume, {bad} differ, {skip} with walls in a quadratic field not rebuilt')
    # ---- control 6: regression
    if name in RECORDED:
        ok &= len(pairs_) == RECORDED[name]; old = {(d['k'], d['formula']) for d in json.load(open(os.path.join(HERE, '..', 'results', 'division-completeness', f'dc_list_{"TO" if name == "14-I" else "P16"}.json')))}
        ok &= old == set(pairs_); print(f'== control 6 (regression): recorded list {len(old)} pairs; this run {len(pairs_)}; equal: {old == set(pairs_)}')
    # ---- printed rows of this parent
    conc = json.load(open(os.path.join(HERE, '..', 'goldberg-concordance.json'))); rows = {}
    for sym, r in conc.items():
        if r['parent'] in ATLAS_ROWS[name] and r['fraction'] and r['fraction'].startswith('1/') and r['printed']: rows[sym] = (r['fraction'], r['printed'][1])
    rows.update(EXTRA_ROWS.get(name, {})); fk = {}
    for (k, s) in pairs_: fk.setdefault(s.split()[-1], set()).add(k)
    print('== Goldberg rows with this parent and a printed formula (the formula at the fraction, for THIS member of the parent):')
    for sym, (fr, f) in sorted(rows.items()):
        k = int(fr[2:]); print(f'   {sym}: {fr}, {f}: ' + ('FOUND at its fraction' if k in fk.get(f, ()) else (f'formula occurs only at 1/{sorted(fk[f])}' if f in fk else 'formula at no fraction of this member')))
    out = dict(parent=name, formula=signature(F), group=gname(G), order=len(G), classes=[dict(i=ci, group=gname(K), conjugates=n) for ci, (K, n) in enumerate(cls)],
               pairs=[dict(k=k, formula=s, families=sorted(d['fam']), classes=sorted(d['classes']), types=d['types']) for (k, s), d in sorted(pairs_.items())],
               types=[dict(k=k, formula=s, type=code_id(c), code=[list(r) for r in c], automorphisms=t['aut'], spanning_trees=spanning_trees(c), families=sorted(t['fam']),
                           classes=sorted(t['classes']), example=t['ex'], normals=t['N'], faces=t['faces']) for (k, s, c), t in sorted(T.items())], ok=bool(ok))
    json.dump(out, open(os.path.join(outdir, f'dcp_{slug}.json'), 'w'))
    print(f'== every listed part has exactly 1/k of the parent volume (exact) and a subgroup that permutes its k images (exact tiling test): {len(T)} of {len(T)} types; samples {REG.n}')
    print(('FINAL ok' if ok else 'FINAL FAIL (see above)') + f' ({time.time() - t0:.0f}s)')
if __name__ == '__main__': main(*sys.argv[1:])
