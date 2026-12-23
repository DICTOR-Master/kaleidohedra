"""Trap study, addition (23 Dec 2026; DICTO decided). DICTO's note: "I made exactly that order of error recently, 3113-1331; it may
hint at his ability to mentally turn things inside out." This script tests 8-XXXVI (printed F105, 16 edges, 2024-28, "1/4 of the
16-faced space-filler, 1/2 of the 11-faced space-filler") through the same inside-out picture, exactly:
  A. readings of the printed formula by the complement on side counts (k <-> 9 - k, triangles with hexagons, quadrilaterals with
     pentagons; and k <-> 3 + kmax - k), the complement on vertex degrees (3 <-> 4), and the dual (face and vertex formulas
     exchanged); each tested by the counts every octahedron obeys (and the same maps on 3113-(12), the seed);
  B. the parents' duals (polar about the centre): 16-I (stretched along (1,1,1) by 1, 1/2, 2), the regular hexagonal prism (as a
     hexagonal bipyramid, heights 2, 4/3, 1, 2/3 = the reciprocals of the prism heights of Part IV), the truncated octahedron
     (tetrakis hexahedron), the rhombic dodecahedron (cuboctahedron), the elongated dodecahedron (L = 1, 2); each searched with
     the Part IV machinery unchanged: one plane and two planes through the centre with primitive integer normals of entries at
     most NMAX (every one of the four cells of each pair), and the Dirichlet cells of every subgroup of order 2, 3, 4, 6, 8 of the
     dual's symmetry group (points of entries at most MDIR); a part counts only when congruent copies fill the dual
     (exact_xxx_xxxvi_hypotheses.py, functions work, dwork, record); for every 2024-28 part found, Federico's data;
     control: the dual of the cube (regular octahedron) must give its eighth (a tetrahedron, 4-4) by Dirichlet cells of order 8;
  C. the cut taken from the other side: (C1) for every single central plane of every Part IV parent, BOTH sides (Part IV recorded
     one side unless the halves were congruent; for two planes it already took all four cells); (C2) for each eleven-faced half of
     16-I (Part IV, exact_16i.py: the half x >= 0), every plane through three non-collinear points among its corners, edge
     midpoints and face centres, BOTH sides, whatever their volumes; every 2024-28 piece reported with its volume against the
     half and whether the other side is congruent to it (exact isometry test). Control: 8-XXXIII (224-36) and 8-XXXIV (125-44)
     must appear as pieces in C2.
Uses the Part IV scripts (directory given as argv[1]). Exact rational arithmetic throughout. With Claude (Anthropic)."""
import sys, os, itertools, re
from fractions import Fraction as R
from collections import Counter
import multiprocessing as mp
P4 = sys.argv[1]; sys.path.insert(0, P4)
import exact_xxx_xxxvi_search as S
import exact_xxx_xxxvi_hypotheses as Hy
from p4fed import federico
NMAX = int(os.environ.get('NMAX', '4')); MDIR = int(os.environ.get('MDIR', '3')); PROCS = int(os.environ.get('PROCS', '6'))
dot, cross, solve = S.dot, S.cross, S.solve
out = []
def P(s=''): out.append(s); print(s, flush=True)

# ------------------------------------------------------------------ A. counting readings
def toks(s): return [int(t.strip('()')) for t in re.findall(r'\(\d+\)|\d', s)]
def fmt(C): return ''.join(str(C.get(k, 0)) if C.get(k, 0) < 10 else f'({C[k]})' for k in range(max(k for k in C if C[k]), 2, -1)) if any(C.values()) else '-'
def counts(s): return {k + 3: n for k, n in enumerate(reversed(toks(s)))}
def passes(ff, vf, nf):
    f, v = counts(ff), counts(vf); Ef = sum(k * n for k, n in f.items()); Ev = sum(k * n for k, n in v.items())
    if Ef % 2 or Ef != Ev: return False, None
    E = Ef // 2; return (sum(f.values()) == nf and sum(v.values()) == E - nf + 2), E
def cmap(C, m): return {m(k): n for k, n in C.items() if n}
P('# 8-XXXVI through the inside-out picture (23 Dec 2026)\n')
P('## A. Readings of the printed formulas by inside-out maps\n')
for name, ff, vf in (('8-XXXVI', '2024', '28'), ('8-XXX (seed)', '3113', '(12)')):
    f, v = counts(ff), counts(vf); kmax = max(k for k in f if f[k]); dmax = max(k for k in v if v[k])
    reads = {'side counts k <-> 9 - k': (fmt(cmap(f, lambda k: 9 - k)), vf),
             f'side counts k <-> {3 + kmax} - k': (fmt(cmap(f, lambda k: 3 + kmax - k)), vf),
             f'vertex degrees d <-> {3 + dmax} - d': (ff, fmt(cmap(v, lambda d: 3 + dmax - d))),
             'both complements': (fmt(cmap(f, lambda k: 3 + kmax - k)), fmt(cmap(v, lambda d: 3 + dmax - d))),
             'dual (face and vertex formulas exchanged)': (vf, ff)}
    for r, (a, b) in reads.items():
        ok, E = passes(a, b, 8)
        P(f'- {name} {ff}-{vf}, {r}: {a}-{b}: ' + ('passes the counts of an octahedron' + f' ({E} edges)' if ok else
          'fails the counts of an octahedron' + (f' (it has {sum(counts(a).values())} faces)' if sum(counts(a).values()) != 8 else '')))
P('- the seed: k <-> 9 - k leaves 3113 unchanged (three triangles and three hexagons, one quadrilateral and one pentagon); '
  '3113 -> 1331 exchanges triangles with quadrilaterals and pentagons with hexagons (k <-> k + 1 in the pairs 3,4 and 5,6), '
  'equivalently the counts 3 <-> 1, equivalently the two halves of the formula exchanged.')

# ------------------------------------------------------------------ B. duals of the parents
def dual_pts(H):
    return [tuple(x / d for x in n) for n, d in H]
def bipyr(c):   # dual of the regular hexagonal prism, in the prism's triangular frame (x = u + v/2, y = (sqrt3/2) v)
    eq = [(1, 1), (-1, 2), (-2, 1), (-1, -1), (1, -2), (2, -1)]
    return [(R(a), R(b), R(0)) for a, b in eq] + [(R(0), R(0), c), (R(0), R(0), -c)]
def dual_parents():
    base = ORIG_PARENTS(); D = {}
    hexgens = [((0, -1, 0), (1, 1, 0), (0, 0, 1)), ((0, 1, 0), (1, 0, 0), (0, 0, 1)), ((1, 0, 0), (0, 1, 0), (0, 0, -1))]
    G_hex = ((1, R(1, 2), 0), (R(1, 2), 1, 0), (0, 0, 1))
    for c in (R(2), R(4, 3), R(1), R(2, 3)):
        D[f'dual of hexprism: bipyramid c={c}'] = (Hy.hull_H(bipyr(c)), S.frame_to_real_sq, G_hex, S.closure(hexgens)[0])
    for nm in ('truncated octahedron', 'rhombic dodecahedron', 'elongated dodecahedron L=1', 'elongated dodecahedron L=2',
               '16-I stretched 1', '16-I stretched 1/2', '16-I stretched 2', 'cube (control)'):
        H, dist, G3, Gs = base[nm]; Hd = Hy.hull_H(dual_pts(H))
        Vd, _ = S.parent(Hd); Vs = set(Vd)
        Gd = [g for g in Gs if {Hy.apply(g, v) for v in Vd} == Vs]
        D[f'dual of {nm}'] = (Hd, dist, G3, Gd)
    return D
ORIG_PARENTS = Hy.parents
Hy.parents = dual_parents          # the Part IV workers read their parents through this function

def search_parent(name, with_cuts=True):
    Hy.init(name, NMAX); found = []; seen = Counter()
    if with_cuts:
        with mp.Pool(PROCS, initializer=Hy.init, initargs=(name, NMAX)) as pool:
            for s_, f_ in pool.imap_unordered(Hy.work, range(len(Hy.GW['NS'])), chunksize=4): seen.update(s_); found += f_
    sd, fd, nsub = Hy.dirichlet(name, MDIR, PROCS); found += fd
    return seen, sd, found, nsub

# ------------------------------------------------------------------ C. the other side of every cut
def both_sides_planes(H, V, E, NS, want):
    hits = []; vol = S.volume(V, S.faces_of(V, H)); nfound = Counter()
    for n in NS:
        sides = []
        for m in (n, tuple(-x for x in n)):
            Vc = S.cell(H, V, E, [m])
            if len(Vc) < 4: sides.append(None); continue
            F = S.faces_of(Vc, H + [(m, 0)]); s, _ = S.formula(F); sides.append((Vc, F, s)); nfound[s.split(' ', 2)[2]] += 1
        for i, c in enumerate(sides):
            if c and c[2].endswith(' ' + want):
                o = sides[1 - i]; hits.append((n, i, S.volume(c[0], c[1]) / vol, bool(o) and S.congruent(c[0], o[0], S.real_sq16)))
    return hits, nfound

if __name__ == '__main__':
    mp.set_start_method('fork', force=True)
    P('\n## B. Parts of the duals of the parents\n')
    P(f'Search space as in Part IV: planes with primitive integer normals, entries at most {NMAX}; Dirichlet points with entries at most {MDIR}.\n')
    names = list(dual_parents())
    ctrl = None; allB = []
    for name in names:
        isctrl = name.endswith('(control)')
        seen, sd, found, nsub = search_parent(name, with_cuts=not isctrl)
        V, _ = S.parent(Hy.GW['H']); F = S.faces_of(V, Hy.GW['H'])
        sig = S.formula(F)[0]
        if isctrl:
            ctrl = any(n == 8 and s.startswith('F4 ') for (n, s) in sd)
            P(f'- CONTROL {name} ({sig}): an eighth tetrahedron by Dirichlet cells of order 8 found: {ctrl}'); continue
        oct8 = sorted({k[1].split(' ', 2)[2] for k in list(seen) + list(sd) if k[1].startswith('F8 ')})
        hits = [f for f in found if f[1] == '2024-28']
        allB += hits
        P(f'- {name} ({sig}; symmetry group order {len(Hy.GW["Gs"])}): cells {sum(seen.values())} by planes, {sum(sd.values())} Dirichlet '
          f'(subgroups {nsub}); 2024-28 among the cells met: {"2024-28" in oct8}; 2024-28 parts that fill the dual: '
          + (', '.join(f"1/{h[2]} sym {h[4]} trees {h[5]} Federico {h[6]} ({h[3]})" for h in hits[:6]) if hits else 'none'))
    P(f'\nB result: 2024-28 parts of a dual: {len(allB)}' + (f'; with Federico F105 (symmetry 2, 2562 spanning trees): {sum(1 for h in allB if 105 in h[6])}' if allB else ''))

    P('\n## C. The cut taken from the other side\n')
    base = S  # Part IV parents (original, not duals)
    Hy.parents = ORIG_PARENTS   # restore Part IV parents()
    PAR = ORIG_PARENTS(); NS = S.normals(NMAX); allC = []
    for nm in [k for k in PAR if not k.startswith('cube')]:
        H, dist, G3, Gs = PAR[nm]; V, E = S.parent(H)
        if not nm.startswith(('16-I', 'truncated', 'rhombic', 'elongated')): continue   # prism frame distances differ; see below
        hits, nf = both_sides_planes(H, V, E, NS, '2024-28'); allC += [(nm,) + h for h in hits]
        P(f'- C1 {nm}: {len(NS)} planes, both sides: 2024-28 pieces {len(hits)}' + (f': {hits[:4]}' if hits else ''))
    for nm in [k for k in PAR if k.startswith('hexprism')]:
        H, dist, G3, Gs = PAR[nm]; V, E = S.parent(H); vol = S.volume(V, S.faces_of(V, H)); h_ = []
        for n in NS:
            for m in (n, tuple(-x for x in n)):
                Vc = S.cell(H, V, E, [m])
                if len(Vc) >= 4:
                    F = S.faces_of(Vc, H + [(m, 0)]); s, _ = S.formula(F)
                    if s.endswith(' 2024-28'): h_.append((m, S.volume(Vc, F) / vol))
        allC += [(nm,) + h for h in h_]
        P(f'- C1 {nm}: {len(NS)} planes, both sides: 2024-28 pieces {len(h_)}' + (f': {h_[:4]}' if h_ else ''))
    # C2: the eleven-faced half of 16-I, every plane through three of its special points, both sides
    from exact_parts import polytope, faces as faces_p, volume as volume_p, signature
    H16 = S.cell16(R(1)); H11 = H16 + [((R(-1), R(0), R(0)), R(0))]
    V11 = polytope(H11); F11 = faces_p(V11, H11); vol11 = volume_p(V11, F11)
    Ed = {frozenset((p, q)) for f in F11 for p, q in itertools.combinations(f, 2) if sum(1 for g in F11 if {p, q} <= g) == 2}
    pts = list(V11) + [tuple((p[i] + q[i]) / 2 for i in range(3)) for p, q in (tuple(e) for e in Ed)] + \
          [tuple(sum(v[i] for v in f) / len(f) for i in range(3)) for f in F11]
    planes = set()
    for a, b, c in itertools.combinations(pts, 3):
        n = cross(tuple(b[i] - a[i] for i in range(3)), tuple(c[i] - a[i] for i in range(3)))
        if not any(n): continue
        g = next(x for x in n if x != 0); n = tuple(x / g for x in n); planes.add((n, dot(n, a)))
    sigs = Counter(); hitsC2 = []
    for n, d in sorted(planes):
        Ha = H11 + [(n, d)]; Hb = H11 + [(tuple(-x for x in n), -d)]
        Va, Vb = polytope(Ha), polytope(Hb)
        if len(Va) < 4 or len(Vb) < 4: continue
        Fa, Fb = faces_p(Va, Ha), faces_p(Vb, Hb)
        if len(Fa) < 4 or len(Fb) < 4: continue
        sa, sb = signature(Va, Fa), signature(Vb, Fb); sigs[sa] += 1; sigs[sb] += 1
        for (Vx, Fx, sx), (Vy, Fy, sy) in (((Va, Fa, sa), (Vb, Fb, sb)), ((Vb, Fb, sb), (Va, Fa, sa))):
            if sx.endswith(' 2024-28'):
                hitsC2.append((n, d, volume_p(Vx, Fx) / vol11, S.congruent(list(Vx), list(Vy), S.real_sq16), federico(Fx)[2:]))
    c2ctrl = any(s.endswith(' 224-36') for s in sigs) and any(s.endswith(' 125-44') for s in sigs)
    P(f'- C2 eleven-faced half of 16-I ({signature(V11, F11)}): {len(planes)} planes through three of {len(pts)} special points, '
      f'both sides; octahedral pieces met: {sorted(s.split(" ", 2)[2] for s in sigs if s.startswith("F8 "))}')
    P(f'- C2 control (224-36 and 125-44 among the pieces): {c2ctrl}')
    P(f'- C2 2024-28 pieces: {len(hitsC2)}' + ''.join(f'\n    - plane {tuple(str(x) for x in h[0])} . x = {h[1]}: volume {h[2]} of the half, other side congruent: {h[3]}, symmetry and spanning trees {h[4]}' for h in hitsC2[:12]))
    real = [h for h in hitsC2 if h[2] == R(1, 2) and h[3]]
    P(f'- C2 2024-28 pieces that are halves of the eleven-faced half with the other side congruent (a quarter of 16-I): {len(real)}')
    P(f'\nC result: 2024-28 pieces on either side of a central plane of a Part IV parent: {len(allC)}; '
      f'as a half of the eleven-faced half with a congruent partner: {len(real)}')
    ok = bool(ctrl) and c2ctrl
    P('\nFINAL ok' if ok else '\nFINAL FAIL (a control failed)')
    open(sys.argv[2] if len(sys.argv) > 2 else 'inside_out_xxxvi.md', 'w').write('\n'.join(out) + '\n')
