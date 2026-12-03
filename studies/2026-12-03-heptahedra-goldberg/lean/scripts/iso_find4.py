# Class-set certificates: search only (the Lean kernel checks them). Input: Dump4.lean output. With Claude (Anthropic).
import sys, ast, networkx as nx
from networkx.algorithms.isomorphism import GraphMatcher
L = {}
for line in open(sys.argv[1]):
    if ' ' in line and line.split(' ', 1)[0].split('_')[0] in ('NET', 'TRIS', 'GP'):
        k, v = line.split(' ', 1); L[k] = v.strip()
def G(nb):
    g = nx.Graph(); g.add_nodes_from(range(len(nb)))
    for a, l in enumerate(nb):
        for b in l: g.add_edge(a, b)
    return g
def faces(g):
    ok, emb = nx.check_planarity(g); seen = set(); sz = []
    for u, v in emb.edges():
        if (u, v) in seen: continue
        sz.append(len(emb.traverse_face(u, v, mark_half_edges=seen)))
    return sorted(sz)
src = ["module", "", "public import Mathlib", "public import DictoHeptahedra.ZPhi", "", "@[expose] public section", "",
       "/-! Net tables of the class-(h, k) geodesic triangulations (printed by Lean from `netTris`, `nbrsOf`; checked by the",
       "kernel) and isomorphism certificates (found by search; checked by the kernel in `ClassBuilds.lean`). -/", "",
       "namespace DictoHeptahedraProof", "", "set_option maxRecDepth 100000", "set_option maxHeartbeats 4000000", ""]
ok = True
for (h, k) in ((1, 1), (2, 0), (2, 1), (3, 1), (3, 2)):
    p = f"c{h}{k}"; T = h * h + h * k + k * k
    net = ast.literal_eval(L['NET_' + p]); gp = ast.literal_eval(L['GP_' + p])
    gn, gg = G(net), G(gp)
    m = GraphMatcher(gn, gg); iso = m.is_isomorphic()
    fs = faces(gg)
    print(p, "T", T, "net", gn.number_of_nodes(), gn.number_of_edges(), "GP", gg.number_of_nodes(), gg.number_of_edges(),
          "GP degrees", sorted(set(len(l) for l in gp)), "GP faces", {s: fs.count(s) for s in set(fs)}, "isomorphic", iso)
    ok = ok and iso and len(gp) == 20 * T and set(len(l) for l in gp) == {3} and fs.count(5) == 12
    pi = [m.mapping[a] for a in range(len(net))] if iso else []
    inv = [0] * len(pi)
    for a, b in enumerate(pi): inv[b] = a
    tris = ast.literal_eval(L['TRIS_' + p])
    def fl(x): return [x] if isinstance(x, int) else [y for z in x for y in fl(z)]
    flat = [y for t in tris for pt in t for y in fl(pt)]
    assert len(flat) == 18 * len(tris)
    assert all(abs(x) < 1000 for x in flat)
    src.append(f"def net{h}{k}Flat : List ℕ := {[x + 1000 for x in flat]}")
    src.append(f"def net{h}{k}Nbrs : List (List ℕ) := {L['GP_' + p]}")
    src.append(f"def pi{p} : List ℕ := {pi}")
    src.append(f"def piInv{p} : List ℕ := {inv}")
src += ["", "end DictoHeptahedraProof", ""]
open(sys.argv[2], 'w').write("\n".join(src))
print("FINAL ok" if ok else "FINAL FAIL")
