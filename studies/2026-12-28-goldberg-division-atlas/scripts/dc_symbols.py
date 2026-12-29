"""Division completeness, machine enumeration of the families with one free corner orbit (sphere cells, 29 Dec 2026).
Step 1: the symbols. Replaces the hand derivation of the classes F1, F2, F3 (README, 'Division completeness', obstacle 3).

Setting. K a subgroup of G (Oh or Td), a tiling of the sphere by convex tiles with at least three corners, permuted
transitively by K, tile stabiliser S. Its map: vertices = points where three or more tiles meet (a vertex can be a straight
point of a tile's side), edges = the pieces of sides between vertices. By the Euler count (Lemma 2) the vertices are rotation-
axis points of K and at most one further K-orbit, K.p, where p has stabiliser P in K, P trivial or one reflection.

A SYMBOL is the cyclic sequence c = (v_1 .. v_n) of all vertices on the boundary of one tile, written as labels: an axis point
of K, or a coset gP (the point g.p). Necessary conditions, all read from the labels alone, for every position of p of that
kind (labels of different cosets are different points as long as p keeps the stabiliser P):
  (n)  3 <= n <= 5                 (Euler: n F = 2 E, 3 V <= 2 E, V - E + F = 2 give n < 6);
  (S)  S = the elements of K that carry the cyclic sequence to itself;
  (d)  the number of tiles at a vertex of the orbit O is d_O = s_O n_O / |S|, an integer >= 3 (s_O the order of the
       stabiliser of the vertex in K, n_O the number of places of c in O);
  (E)  Euler: sum over the orbits of (d_O / 2 - 1) / s_O = 1 / |S| - 2 / |K|;
  (g)  every edge (v_i, v_i+1) is shared with a second tile g.T, g in K but not in S: g carries some edge (v_j, v_j+1) of c
       onto it, reversed if g is a rotation, in the same sense if g is improper.
The script enumerates every sequence that meets (n), (d), (E) for its kind, then tests (S) and (g). What survives is the
complete list of candidate symbols; whether and where a symbol is realised by convex tiles is step 2 (dc_cells.py).
Usage: dc_symbols.py Oh|Td out.json. With Claude (Anthropic)."""
import sys, json, itertools, time
from fractions import Fraction as Fr
from dc_lib import *
from dc_families import rot_axes, axis_of

IMG = {act(g, (1, 2, 3)): g for g in OH}
def comp(g, h): return IMG[act(g, act(h, (1, 2, 3)))]          # act(comp(g, h), v) = act(g, act(h, v))
INV = ((0, 1, 2), (-1, -1, -1))
def gkey(g): return [list(g[0]), list(g[1])]

def reflections(K): return sorted(g for g in K if gdet(g) == -1 and g != INV and comp(g, g) == ID)

class Stratum:
    """labels for one kind of free point: P = None (trivial stabiliser) or a reflection m of K (p on its mirror)"""
    def __init__(s, K, m):
        s.K = sorted(K); s.m = m; s.P = [ID] if m is None else [ID, m]
        s.ax = sorted(rot_axes(K)); s.na = len(s.ax)
        reps = sorted({min(comp(g, h) for h in s.P) for g in s.K}); s.reps = reps
        s.labels = [('a', a) for a in s.ax] + [('o', g) for g in reps]; s.L = len(s.labels)
        ia = {a: i for i, a in enumerate(s.ax)}; io = {g: s.na + i for i, g in enumerate(reps)}
        s.p0 = io[min(s.P)]
        s.T = [[ia[act(g, x)] if t == 'a' else io[min(comp(comp(g, x), h) for h in s.P)] for t, x in s.labels] for g in s.K]
        s.stab = [sum(1 for row in s.T if row[l] == l) for l in range(s.L)]
        s.orb = [min(row[l] for row in s.T) for l in range(s.L)]
        s.proper = [gdet(g) == 1 for g in s.K]
    def pos(s, l, p):
        t, x = s.labels[l]; return x if t == 'a' else act(x, p)
    def name(s, l):
        t, x = s.labels[l]; return str(x) if t == 'a' else ('p' if l == s.p0 else f'g{s.K.index(x)}.p')

def euler_ok(K_order, sS, classes):
    """classes: list of (s_O, n_O) over the vertex orbits of the symbol"""
    tot = Fr(0)
    for sO, nO in classes:
        d = Fr(sO * nO, sS)
        if d.denominator != 1 or d < 3: return False
        tot += (d / 2 - 1) / sO
    return tot == Fr(1, sS) - Fr(2, K_order)

def symbols(st):
    K = st.K; nK = len(K); T = st.T; na = st.na; L = st.L; p0 = st.p0; sp = len(st.P)
    others = [l for l in range(na, L) if l != p0]
    axcls = {}
    for l in range(na): axcls.setdefault(st.orb[l], []).append(l)
    # edge tables
    pair_orb = {}; selfglue = set()
    for a in range(L):
        for b in range(a + 1, L):
            pair_orb[(a, b)] = min(tuple(sorted((row[a], row[b]))) for row in T)
            for gi, row in enumerate(T):
                if ((st.proper[gi] and row[a] == b and row[b] == a) or (not st.proper[gi] and row[a] == a and row[b] == b)): selfglue.add((a, b)); break
    def eo(a, b): return (a, b) if a < b else (b, a)
    kinds = [(3, 1)] if sp == 1 else [(2, 1), (3, 2)]          # (places of the free orbit in c, |S|): the three kinds of Lemma 2
    out = {}; tried = 0; stats = []
    for npl, sS in kinds:
        for n in range(3, 6):
            k = n - npl
            if k < 0: continue
            for combo in itertools.combinations_with_replacement(sorted(axcls), k):
                cl = [(sp, npl)] + [(st.stab[o], combo.count(o)) for o in sorted(set(combo))]
                if not euler_ok(nK, sS, cl): continue
                stats.append((npl, sS, n, [(st.stab[o], combo.count(o)) for o in sorted(set(combo))]))
                for slots in itertools.combinations(range(1, n), npl - 1):
                    axslots = [i for i in range(1, n) if i not in slots]
                    for corder in set(itertools.permutations(combo)):
                        for axl in itertools.product(*[axcls[o] for o in corder]):
                            if len(set(axl)) < len(axl): continue
                            for ol in itertools.permutations(others, npl - 1):
                                c = [p0] * n
                                for i, l in zip(slots, ol): c[i] = l
                                for i, l in zip(axslots, axl): c[i] = l
                                if c[1:] > c[:0:-1]: continue
                                tried += 1
                                E = [eo(c[i], c[(i + 1) % n]) for i in range(n)]; eo_ = [pair_orb[e] for e in E]
                                if any(e not in selfglue and eo_.count(o) < 2 for e, o in zip(E, eo_)): continue
                                c = tuple(c)
                                var = {c[i:] + c[:i] for i in range(n)} | {tuple(reversed(c[i:] + c[:i])) for i in range(n)}
                                S = [gi for gi, row in enumerate(T) if tuple(row[x] for x in c) in var]
                                if len(S) != sS: continue
                                Sset = set(S); ok = True
                                for i in range(n):
                                    a, b = c[i], c[(i + 1) % n]; hit = False
                                    for gi, row in enumerate(T):
                                        if gi in Sset: continue
                                        for j in range(n):
                                            x, y = row[c[j]], row[c[(j + 1) % n]]
                                            if (st.proper[gi] and x == b and y == a) or (not st.proper[gi] and x == a and y == b): hit = True; break
                                        if hit: break
                                    if not hit: ok = False; break
                                if not ok: continue
                                # canonical form under K (any place of the free orbit moved to p0), rotation and reversal
                                best = None
                                for i in range(n):
                                    if c[i] < na: continue
                                    for row in T:
                                        if row[c[i]] != p0: continue
                                        d = tuple(row[x] for x in c)
                                        for v in [d[j:] + d[:j] for j in range(n)] + [tuple(reversed(d[j:] + d[:j])) for j in range(n)]:
                                            if v[0] == p0 and (best is None or v < best): best = v
                                out.setdefault(best, (npl, sS))
    return out, tried, stats

def main(Gname, outfile):
    t0 = time.time(); G = TD if Gname == 'Td' else frozenset(OH)
    subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H))); cls = classes(subs, G); res = []; tot = 0; totsym = 0
    print(f'== {Gname}: {len(subs)} subgroups in {len(cls)} conjugacy classes; kinds of free orbit (Lemma 2): trivial stabiliser: 3 places, S trivial; '
          f'on a mirror: 2 places, S trivial, or 3 places, |S| = 2')
    # the three kinds, by machine: every (stabiliser order s_p, |S|, places) with d_p >= 3 integer and contribution below 1/|S|
    kinds = [(sp, sS, npl) for sp in (1, 2) for sS in range(1, 49) for npl in range(1, 6)
             if Fr(sp * npl, sS).denominator == 1 and Fr(sp * npl, sS) >= 3 and (Fr(sp * npl, sS) / 2 - 1) / sp < Fr(1, sS)]
    assert kinds == [(1, 1, 3), (2, 1, 2), (2, 2, 3)], kinds
    print(f'   kinds allowed by the Euler count for n <= 5, |S| <= 48 (stabiliser of p, |S|, places): {kinds}')
    for ci, (K, nconj) in enumerate(cls):
        refl = reflections(K)
        for m in [None] + refl:
            st = Stratum(K, m); sy, tried, stats = symbols(st); tot += tried; totsym += len(sy)
            nm = 'generic p' if m is None else f'p on the mirror with normal {axis_of(m)}'
            print(f'   class {ci:2d} {gname(K):44s} {nm:38s} Euler-admissible corner patterns {len(stats):2d}, sequences tried {tried:8d}, symbols {len(sy)} [{time.time() - t0:.0f}s]', flush=True)
            for c, (npl, sS) in sorted(sy.items()):
                print(f'        ({", ".join(st.name(l) for l in c)})  |S| = {sS}, parts {len(K) // sS}')
                res.append(dict(cls=ci, K=[gkey(g) for g in sorted(K)], mirror=None if m is None else gkey(m), S=sS, k=len(K) // sS,
                                symbol=[[st.labels[l][0], list(st.labels[l][1]) if st.labels[l][0] == 'a' else gkey(st.labels[l][1])] for l in c],
                                text='(' + ', '.join(st.name(l) for l in c) + ')'))
    json.dump(res, open(outfile, 'w'))
    print(f'== {Gname}: {tot} sequences tried, {totsym} candidate symbols (up to K, rotation and reversal; every mirror of K taken separately) [{time.time() - t0:.0f}s]')
    expected = {'Td': (74073, 34), 'Oh': (1740580, 281)}       # recorded 29 Dec 2026: a change in the enumeration shows here
    ok = kinds == [(1, 1, 3), (2, 1, 2), (2, 2, 3)] and totsym == len(res) and all(r['k'] >= 2 and 3 <= len(r['symbol']) <= 5 for r in res) \
        and (tot, totsym) == expected.get(Gname, (tot, totsym))
    print('FINAL ok' if ok else f'FINAL FAIL: counts {(tot, totsym)} against the recorded {expected.get(Gname)}, or a symbol outside 3 to 5 places')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2])
