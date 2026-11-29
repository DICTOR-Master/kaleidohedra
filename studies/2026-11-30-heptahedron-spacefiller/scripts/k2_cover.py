# k = 2 lead (30 Nov 2026, with Claude (Anthropic)): a regular tetrahedron of edge 2 with two corners cut at half the edge is the
# central octahedron plus two corner tetrahedra on two octahedron faces that meet at one vertex. Does it fill space? Search: group
# the cells of the octahedron-tetrahedron honeycomb (octahedra centred at integer points with odd coordinate sum, tetrahedra at
# half-integer points; octahedron c touches the tetrahedra c + s/2, s in {+-1}^3) into pieces {octahedron c, tetrahedra c + s/2,
# c + t/2} with s, t differing in exactly two signs (two faces meeting at one vertex = the cut shape, all such pairs congruent by
# the octahedron's symmetry), every cell used once, periodic box of side 2L. An exact cover = a tiling by congruent copies.
# For comparison (not a control: it also succeeds): pairs differing in ONE sign (faces sharing an edge, a different shape).
# Box side 2 is too small to trust (pieces can wrap); the result rests on box side 4.
import itertools, sys
sys.setrecursionlimit(100000)
def search(L, diff):
    M = 2 * L
    octs = [c for c in itertools.product(range(M), repeat=3) if sum(c) % 2 == 1]
    S = list(itertools.product((1, -1), repeat=3))
    def tet(c, s): return tuple((2 * c[i] + s[i]) % (2 * M) for i in range(3))     # doubled coordinates mod box
    tets = sorted({tet(c, s) for c in octs for s in S})
    opts = {}   # tetrahedron -> list of (octahedron, other tetrahedron)
    for c in octs:
        for s, t in itertools.combinations(S, 2):
            if sum(a != b for a, b in zip(s, t)) == diff:
                a, b = tet(c, s), tet(c, t)
                opts.setdefault(a, []).append((c, b)); opts.setdefault(b, []).append((c, a))
    usedO, usedT, sol = set(), set(), []
    def rec():
        free = [x for x in tets if x not in usedT]
        if not free: return len(usedO) == len(octs)
        x = min(free, key=lambda y: sum(1 for c, b in opts.get(y, []) if c not in usedO and b not in usedT))
        for c, b in opts.get(x, []):
            if c in usedO or b in usedT: continue
            usedO.add(c); usedT.update((x, b)); sol.append((c, x, b))
            if rec(): return True
            usedO.discard(c); usedT.difference_update((x, b)); sol.pop()
        return False
    ok = rec()
    return ok, len(octs), len(tets), sol
res = {}
for L in (1, 2):
    ok, no, nt, sol = search(L, 2); res[L] = ok
    print(f"k=2 shape (faces meeting at a vertex), box side {2*L}: {no} octahedra, {nt} tetrahedra, exact cover: {ok}")
    if ok: print("  pieces:", sol[:6], "...")
    okc, _, _, _ = search(L, 1)
    print(f"comparison (faces sharing an edge, another shape), box side {2*L}: exact cover: {okc}")
print("FINAL ok" if res[2] else "FINAL FAIL (no exact cover on the side-4 block)")
