"""Division completeness (29 Dec 2026), classification step. For G = Oh (truncated octahedron) or Td (16-I):
(1) the subgroups of G up to conjugacy; (2) class D: for every subgroup K, every strictly convex spherical polygon whose corners are
rotation-axis points of K and whose interior holds at most one further axis point of K, tested exactly for 'the K-images fill
space with disjoint interiors'; (3) the wedges with both walls reflective (lemma L-B), tested the same way under every subgroup;
(4) every parameter family of dc_families.py tested exactly at interior, edge and end members. Output: the list of discrete cones
(json) and a PASS line per family. Usage: dc_classify.py Oh|Td out.json. With Claude (Anthropic)."""
import sys, json
from dc_lib import *
from dc_families import *
def farea(q):
    import math
    def ang(a, b, c):
        n1, n2 = cross(b, a), cross(b, c); d = dot(n1, n2) / math.sqrt(dot(n1, n1) * dot(n2, n2)); return math.acos(max(-1.0, min(1.0, d)))
    m = len(q); return sum(ang(q[i - 1], q[i], q[(i + 1) % m]) for i in range(m)) - (m - 2) * math.pi
def convex_cycle(S):
    if len(S) == 3: return list(S) if det3(*S) != 0 else None
    nb = {a: [] for a in S}
    for a, b in itertools.combinations(S, 2):
        s = [det3(a, b, x) for x in S if x != a and x != b]
        if all(x > 0 for x in s) or all(x < 0 for x in s): nb[a].append(b); nb[b].append(a)
    if any(len(v) != 2 for v in nb.values()): return None
    cyc = [S[0], nb[S[0]][0]]
    while len(cyc) < len(S):
        n = [x for x in nb[cyc[-1]] if x != cyc[-2]][0]
        if n in cyc: return None
        cyc.append(n)
    return cyc
def polygons(pts):
    out = []
    def rec(S, start):
        for j in range(start, len(pts)):
            S2 = S + [pts[j]]
            if len(S2) >= 3:
                cyc = convex_cycle(S2)
                if cyc is None: continue
                N, _ = cone_normals(cyc)
                if sum(1 for x in pts if x not in S2 and all(dot(n, x) > 0 for n in N)) > 1: continue
                out.append((cyc, N))
            rec(S2, j + 1)
    rec([], 0); return out
def main(Gname, outfile):
    import math, random
    G = TD if Gname == 'Td' else frozenset(OH); subs = sorted(subgroups(G), key=lambda H: (len(H), sorted(H))); cls = classes(subs, G)
    print(f'== {Gname}: {len(subs)} subgroups in {len(cls)} conjugacy classes')
    for K, n in cls: print(f'   {gname(K):60s} {n} conjugate(s), {len(rot_axes(K))} axis points')
    polys = {}
    for K, n in cls:
        AK = sorted(rot_axes(K))
        if len(AK) < 3: continue
        cand = polygons(AK); seen = set(); tested = 0
        for cyc, N in cand:
            key = min(tuple(sorted(act(g, v) for v in cyc)) for g in K)
            if key in seen: continue
            seen.add(key); st = sum(1 for g in K if {act(g, v) for v in cyc} == set(cyc)); k = len(K) // st
            if abs(farea(cyc) * k - 4 * math.pi) > 1e-7: continue
            tested += 1; ok, nt = tiling(N, K)
            if ok and nt == k:
                ck = canon(cyc, G)
                if ck not in polys: polys[ck] = dict(corners=cyc, k=set(), groups=set())
                polys[ck]['k'].add(k); polys[ck]['groups'].add(gname(K))
        print(f'   class D under {gname(K)}: {len(cand)} candidate polygons, {len(seen)} up to K, {tested} of the right area tested exactly', flush=True)
    print(f'== class D: {len(polys)} cones up to {Gname}')
    for ck, d in sorted(polys.items(), key=lambda kv: (min(kv[1]["k"]), kv[0])): print(f'   1/{sorted(d["k"])}  corners {d["corners"]}  under {sorted(d["groups"])}')
    # ---- wedges with reflective walls
    mirrors = sorted({axis_of(g) for g in G if gdet(g) == -1 and order(g) == 2 and g != ((0, 1, 2), (-1, -1, -1))})
    twof = sorted({pline(a) for a, o in rot_axes(G).items() if o in (2, 4)})
    pairs = set()
    for a, b in itertools.combinations(mirrors, 2): pairs.add((a, b))
    for nu in mirrors:
        for l in twof:
            a = cross(nu, l)
            if any(a): pairs.add((nu, pline(cross(a, l))))
    for l1, l2 in itertools.combinations(twof, 2):
        a = cross(l1, l2)
        if any(a): pairs.add((pline(cross(a, l1)), pline(cross(a, l2))))
    wed = {}
    for w1, w2 in sorted(pairs):
        if not any(cross(w1, w2)): continue
        for s1 in (1, -1):
            for s2 in (1, -1):
                N = [tuple(s1 * x for x in w1), tuple(s2 * x for x in w2)]
                al = math.pi - math.acos(dot(N[0], N[1]) / math.sqrt(dot(N[0], N[0]) * dot(N[1], N[1]))); k = 2 * math.pi / al
                if abs(k - round(k)) > 1e-9: continue
                k = round(k)
                for K in subs:
                    if len(K) % k: continue
                    ok, nt = tiling(N, K)
                    if ok and nt == k:
                        ck = canon(N, G)
                        if ck not in wed: wed[ck] = dict(normals=N, k=k, groups=set())
                        wed[ck]['groups'].add(gname(K))
    print(f'== wedges with reflective walls: {len(pairs)} wall pairs, {len(wed)} cones up to {Gname}')
    for ck, d in sorted(wed.items(), key=lambda kv: (kv[1]['k'], kv[0])): print(f'   1/{d["k"]}  walls {d["normals"]}  under {sorted(d["groups"])[:3]}')
    json.dump(dict(polygons=[dict(corners=d['corners'], k=sorted(d['k'])) for d in polys.values()], wedges=[dict(normals=d['normals'], k=d['k']) for d in wed.values()]), open(outfile, 'w'))
    # ---- families
    random.seed(29); allok = True
    for f in families(G):
        tests = []
        if f['kind'] == 'quad':
            for (x, y) in [(Fr(1), Fr(0)), (Fr(1), Fr(1)), (Fr(1, 7), Fr(-3)), (Fr(-50), Fr(1, 9)), (Fr(2, 3), Fr(5, 4)), (Fr(-1, 100), Fr(1, 90)), (Fr(40), Fr(41))]:
                tests.append(tuple(f['N'][k] + x * f['e1'][k] + y * f['e2'][k] for k in range(3)))
        else:
            dom = f['dom']; n = len(dom); W = []
            if n == 1: W = [[1]]
            if n == 2: W = [[1, 0], [1, 1], [1, 5], [7, 2]] + ([] if f.get('open_end') == 1 else [[0, 1]])
            if n == 3: W = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 1, 0], [0, 1, 1], [1, 0, 1], [1, 1, 1], [5, 2, 9], [1, 30, 2]]
            for w in W: tests.append(tuple(sum(Fr(w[i]) * dom[i][k] for i in range(n)) for k in range(3)))
        res = []
        for p in tests:
            N = cone_at(f, p)
            if N is None: res.append('degenerate'); continue
            N = [prim(n) for n in N]; Ks = [f['K']] if 'K' in f else [K for K in subs if len(K) % f['k'] == 0]
            res.append(any(tiling(N, K) == (True, f['k']) for K in Ks))
        good = all(r is True or r == 'degenerate' for r in res) and any(r is True for r in res); allok &= good; nd = res.count('degenerate')
        print(f'   {"PASS" if good else "CHECK"} 1/{f["k"]} {f["name"]}: {len(res) - nd} members tile' + (f'; {nd} boundary members are degenerate (two walls coincide: they are wedges, class L)' if nd else '') + ('' if good else f' {res}'), flush=True)
    print('FINAL ok' if allok else 'FINAL: some family members need a look (above)')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2])
