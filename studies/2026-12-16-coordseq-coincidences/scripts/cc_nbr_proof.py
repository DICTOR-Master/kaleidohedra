"""THE NEIGHBOUR RULE, proved by an exact finite computation (Fable for DICTO, 16 Dec 2026). Purpose: prove that in EVERY c/h stacking
(any word, periodic or not) two atoms' Voronoi cells share a face exactly when the atoms are joined in the layered network of
cc_network.py (6 in the layer, the 4 bonds, the c-steps, the h-step).

The argument. Frame of atomcell_exact.py: p = (u, v sqrt3, w sqrt6), u, v, w rational; all dot products rational (Fractions).
(1) Window. Atoms of bilayers outside k-3 .. k+3 are at height difference >= (3/4) sqrt6, distance^2 >= 27/8 > 9/4, from an atom of
    bilayer k. In bilayers k-3 .. k+3, the atoms outside the range |i|, |j| <= 3 of the site lattice are at distance >= 3/2
    (|j| >= 4: v differs by >= 5/3, 3 v^2 >= 25/3; |j| <= 3, |i| >= 4: u differs by >= 3/2). So every atom at distance < 3/2 is among the
    candidates of the computation, and the candidates depend only on the sites of bilayers k-3 .. k+3, that is on the site of
    bilayer k-3 (3 choices), the first Haegg sign (2 choices) and the letters k-2 .. k+2 (32 choices): 192 cases, x 2 atoms = 384 cells.
(2) Each cell is computed exactly from the candidates at distance^2 <= 9/4. Its corners all lie at distance^2 < 9/16 from the atom
    (checked, exact). An atom at distance D >= 3/2 has its bisecting plane at distance D/2 >= 3/4, outside the cell: the computed
    cell is the Voronoi cell in the whole stacking.
(3) For each of the 384 cells: the atoms whose bisecting plane carries a face (>= 3 corners; corners of a convex solid are never three
    on a line, so this is a two-dimensional face) are compared with the network of cc_network.py, mapped to the frame by
    (m, n) -> m (1/2, 1/6) + n (-1/2, 1/6) and the layer heights. They must be equal as sets of exact points.
No symmetry of the stackings is used. With Claude (Anthropic). Usage: cc_nbr_proof.py   (384 exact cells; run where compute is allowed)"""
import sys, os, itertools
from fractions import Fraction as Fr
from collections import Counter, defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.argv = [sys.argv[0], '1']
exec(open(os.path.join(HERE, 'atomcell_exact.py')).read().split('words = words_upto')[0])
import cc_network as N
def phi(z): return (Fr(z[0] - z[1], 2), Fr(z[0] + z[1], 6))
def height(t): k, r = divmod(t, 2); return Fr(k, 3) + (Fr(1, 4) if r else 0)
def case(args):
    site0, s0, letters = args                      # bilayers -3 .. 3; letters[i] = letter of bilayer i - 2 (i = 0 .. 4)
    p = {-3: site0}; s = s0; e = {}
    p[-2] = (p[-3] + s) % 3; e[-3] = s == 1
    for k in range(-2, 3):
        if letters[k + 2] == 'h': s = -s
        p[k + 1] = (p[k] + s) % 3; e[k] = s == 1
    def pos(k, i, j, up):
        x0, y0 = SITE[p[k]]; return (x0 + i + Fr(j, 2), y0 + Fr(j, 2), Fr(k, 3) + (Fr(1, 4) if up else 0))
    out = []
    for upper in (False, True):
        a = pos(0, 0, 0, upper); cand = []
        for kk in range(-3, 4):
            for i in range(-3, 4):
                for j in range(-3, 4):
                    for uu in (False, True):
                        q = pos(kk, i, j, uu)
                        if q != a and dot(sub(q, a), sub(q, a)) <= Fr(9, 4): cand.append(q)
        V, F, H = cell(a, cand)
        rmax2 = max(dot(x, x) for x in V)
        got = {H[idx][0] for idx in F}
        t = 1 if upper else 0; want = set(); kinds = Counter()
        for z in N.HX:
            if z != (0, 0): u, v = phi(z); want.add((u, v, Fr(0))); kinds['in the layer'] += 1
        for t2, a_, b_, name in N.bonds(lambda k: e[k], t):
            for z in N.S(a_, b_): u, v = phi(z); want.add((u, v, height(t2) - height(t))); kinds[name] += 1
        # the sign convention: the slanted bonds going up from bilayer 0 are phi(TRI) exactly when e[0] is +
        conv = {sub(q, a)[:2] for q in cand if sub(q, a)[2] == (Fr(1, 12) if upper else Fr(1, 3)) and dot(sub(q, a)[:2] + (0,), sub(q, a)[:2] + (0,)) == Fr(1, 3)} \
               == {phi(z) for z in (N.TRI if e[0] else N.NEG)}
        out.append((letters, upper, got == want, rmax2, conv, len(got), tuple(sorted(kinds.items())), len(cand)))
    return out
if __name__ == '__main__':
    import multiprocessing as mp
    cases = [(s0, sg, ''.join(l)) for s0 in range(3) for sg in (1, -1) for l in itertools.product('ch', repeat=5)]
    with mp.get_context('fork').Pool(min(24, os.cpu_count() or 1)) as pool: R = [x for r in pool.map(case, cases, chunksize=2) for x in r]
    ok = all(x[2] for x in R); rad = max(x[3] for x in R); conv = all(x[4] for x in R)
    table = defaultdict(set)
    for letters, upper, good, r2, cv, n, kinds, nc in R: table[(letters[1:4], 'upper' if upper else 'lower')].add((n, kinds))
    print(f'{len(cases)} cases (site of bilayer k-3, first sign, letters k-2..k+2), {len(R)} exact cells; candidates per cell {min(x[7] for x in R)}..{max(x[7] for x in R)}')
    print(f'largest corner distance^2 over all cells: {rad} (must be < 9/16): {rad < Fr(9, 16)}')
    print(f'sign convention (slanted bonds going up = TRI exactly for sign +): {conv}')
    print(f'cell neighbours = the layered network, as exact point sets, in all cells: {ok}')
    print('neighbours by the letters k-1, k, k+1 and the atom (the same for every case with these letters):')
    for key in sorted(table):
        for n, kinds in table[key]: print(f'   {key[0]} {key[1]}: {n} = ' + ', '.join(f'{c} {nm}' for nm, c in kinds))
    one = all(len(v) == 1 for v in table.values())
    print('FINAL ok (neighbour rule: exact, all 384 cells)' if ok and conv and one and rad < Fr(9, 16) else 'FINAL FAIL')
