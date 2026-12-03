# Closed walks along the bonds (pentagon contacts) of each skin = closed walks of an atom in the carbon cage (same network).
# With Claude (Anthropic). Counts per piece up to length 12; how many different walk profiles ("what a piece hears") per skin.
import sys, collections
sys.argv = ["x"]; exec(open("/tmp/skin_cages.py").read().split("ok = True")[0])
import numpy as np
all_ok = True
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
print("FINAL ok" if all_ok else "FINAL FAIL (walk profile check)")
