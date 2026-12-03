# Swap-graph certificates (search only; the Lean kernel checks them). With Claude (Anthropic).
import sys, ast, networkx as nx
from networkx.algorithms.isomorphism import GraphMatcher
L = {}
for line in open(sys.argv[1]):
    if ' ' in line and (line.startswith('NET_') or line.startswith('GP_')):
        k, v = line.split(' ', 1); L[k] = ast.literal_eval(v.strip())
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
ok = True
for k in ('NET_O1', 'NET_C1'):
    f = faces(G(L[k])); print(k, len(L[k]), "faces", {s: f.count(s) for s in set(f)})
src = ["module", "", "public import Mathlib", "", "@[expose] public section", "",
       "/-! Swap-graph certificates (found by search; checked by the kernel in `OcBuilds.lean`). -/", "",
       "namespace DictoHeptahedraProof", ""]
for case in ('O0', 'C0'):
    gn, gg = G(L['NET_' + case]), G(L['GP_' + case])
    m = GraphMatcher(gn, gg); iso = m.is_isomorphic()
    deg = set(len(l) for l in L['GP_' + case])
    print(case, gn.number_of_nodes(), gn.number_of_edges(), gg.number_of_edges(), "degrees", deg, "isomorphic", iso)
    ok = ok and iso and deg == {3}
    if iso:
        pi = [m.mapping[a] for a in range(gn.number_of_nodes())]
        inv = [0] * len(pi)
        for a, b in enumerate(pi): inv[b] = a
        src.append(f"def pi{case} : List ℕ := {pi}"); src.append(f"def piInv{case} : List ℕ := {inv}")
src += ["", "end DictoHeptahedraProof", ""]
open(sys.argv[2], 'w').write("\n".join(src))
print("FINAL ok" if ok else "FINAL FAIL")
