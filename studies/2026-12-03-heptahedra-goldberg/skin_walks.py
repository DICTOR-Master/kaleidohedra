# Closed walks along the bonds (pentagon contacts) of each skin correspond to closed walks along the bonds of the cage (same network).
# With Claude (Anthropic). Counts per piece up to length 12; how many different walk profiles ("what a piece hears") per skin.
import sys, collections
import os
sys.argv = ["x"]; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "skin_cages.py")).read().split("ok = True")[0])
import numpy as np
all_ok = True
# graphene: closed walks from one atom of the honeycomb, counted independently on a large patch (the atom 6 or more bonds from the edge)
Hc = nx.hexagonal_lattice_graph(30, 30); c0 = min(Hc, key=lambda v: (v[0] - 15) ** 2 + (v[1] - 30) ** 2)
far = min(nx.single_source_shortest_path_length(Hc, c0)[v] for v in Hc if Hc.degree(v) < 3)
hn = list(Hc); Ah = nx.to_scipy_sparse_array(Hc, nodelist=hn, dtype=np.int64); vec = np.zeros(len(hn), dtype=np.int64); vec[hn.index(c0)] = 1
GRAPHENE = []
for L in range(1, 13): vec = Ah @ vec; GRAPHENE.append(int(vec[hn.index(c0)]))
LIT = [0, 3, 0, 15, 0, 93, 0, 639, 0, 4653, 0, 35169]
print(f"graphene (honeycomb patch, centre atom {far} bonds from the edge): closed walks 1-12 {GRAPHENE}; equal to {LIT}: {GRAPHENE == LIT}")
all_ok = all_ok and far >= 6 and GRAPHENE == LIT
for name in ("D", "I"):
    for d in range(4):
        G, nt, _ = skin_graph(name, d)
        nodes = list(G.nodes()); A = nx.to_numpy_array(G, nodelist=nodes, dtype=np.int64)
        P = np.eye(len(nodes), dtype=object); A = A.astype(object); prof = [[] for _ in nodes]
        for L in range(1, 13):
            P = P.dot(A)
            for i in range(len(nodes)): prof[i].append(int(P[i, i]))
        groups = collections.Counter(tuple(p) for p in prof)
        all_ok = all_ok and all(p[0] == 0 and p[1] == 3 for p in prof) and (d > 0 or len(groups) == 1)   # cubic network; the body hears the same
        kinds = collections.Counter((nodes[i][0], tuple(prof[i])) for i in range(len(nodes)))
        print(f"{name} skin {d}: {len(nodes)} pieces, {len(groups)} different closed-walk profiles (lengths 1-12); sizes {sorted(groups.values(), reverse=True)}")
        first = min(L for L in range(12) if len({p[L] for p in prof}) > 1) + 1 if len(groups) > 1 else None
        print(f"   first length at which pieces differ: {first}; pieces vs windows share a profile: {any(k[1] == k2[1] and k[0] != k2[0] for k in kinds for k2 in kinds)}")
        big, nbig = groups.most_common(1)[0]
        ok_e, emb = nx.check_planarity(G); seen, pent = set(), set()
        for u, v in emb.edges():
            if (u, v) in seen: continue
            f = emb.traverse_face(u, v, mark_half_edges=seen)
            if len(f) == 5: pent |= set(f)
        dist = nx.multi_source_dijkstra_path_length(G, pent)
        gi = [i for i in range(len(nodes)) if tuple(prof[i]) == tuple(GRAPHENE)]
        print(f"   pieces with the closed walks of graphene (1-12): {len(gi)}" + (f"; bonds from the nearest pentagon: {min(dist[nodes[i]] for i in gi)} to {max(dist[nodes[i]] for i in gi)}; others: at most {max(dist[nodes[i]] for i in range(len(nodes)) if i not in set(gi))}" if gi else "")
              + f"; largest profile ({nbig} pieces) is graphene's: {list(big) == GRAPHENE}")
        if (name, d) == ("D", 3): all_ok = all_ok and nbig == 600 and list(big) == GRAPHENE and len(gi) == 600
print("FINAL ok" if all_ok else "FINAL FAIL (walk profile check)")
