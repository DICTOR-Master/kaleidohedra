# Find the isomorphism certificates (network of skin d <-> Goldberg graph) from the lists printed by Dump.lean (Lean #eval).
# The certificates are checked by the Lean kernel (isoOk); this script only searches. With Claude (Anthropic).
import sys, ast, networkx as nx
from networkx.algorithms.isomorphism import GraphMatcher
L = {}
for line in open(sys.argv[1]):
    if ' ' in line and line.split(' ', 1)[0] in ('FACES_D', 'FACES_T', 'GP_I0', 'GP_I1', 'GP_D0', 'GP_D1', 'NET_I0', 'NET_I1', 'NET_D0', 'NET_D1'):
        k, v = line.split(' ', 1); L[k] = ast.literal_eval(v.strip())
def G(nb):
    g = nx.Graph(); g.add_nodes_from(range(len(nb)))
    for a, l in enumerate(nb):
        for b in l: g.add_edge(a, b)
    return g
out = []
ok = True
print("faces D sizes", sorted(len(f) for f in L['FACES_D']), "faces T sizes", sorted(len(f) for f in L['FACES_T']))
for case in ('I0', 'I1', 'D0', 'D1'):
    net, gp = L['NET_' + case], L['GP_' + case]
    gn, gg = G(net), G(gp)
    sym = all(a in gp[b] for a in range(len(gp)) for b in gp[a])
    deg = set(len(l) for l in gp) | set(len(l) for l in net)
    m = GraphMatcher(gn, gg)
    iso = m.is_isomorphic()
    print(case, len(net), len(gp), gn.number_of_edges(), gg.number_of_edges(), "gp symmetric", sym, "degrees", deg, "isomorphic", iso)
    ok = ok and iso and sym and deg == {3}
    pi = [m.mapping[a] for a in range(len(net))]
    inv = [0] * len(pi)
    for a, b in enumerate(pi): inv[b] = a
    out.append((case, pi, inv))
src = ["module", "", "public import Mathlib", "", "@[expose] public section", "",
       "/-! Isomorphism certificates (found by search; checked by the kernel in `Iso.lean`) and face tables. -/", "",
       "namespace DictoHeptahedraProof", ""]
src.append("def dodFaces : List (List ℕ) := " + str(L['FACES_D']))
src.append("def tiFaces : List (List ℕ) := " + str(L['FACES_T']))
for case, pi, inv in out:
    src.append(f"def pi{case} : List ℕ := {pi}")
    src.append(f"def piInv{case} : List ℕ := {inv}")
src += ["", "end DictoHeptahedraProof", ""]
open(sys.argv[2], 'w').write("\n".join(src))
print("FINAL ok" if ok else "FINAL FAIL")
