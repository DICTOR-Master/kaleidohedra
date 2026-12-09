# DICTO · dictospheres.com — frame of alternative B (bottle units as bars, 12-cap nodes as joints) as an exact bar framework:
# nodes, struts and square panels of one octet course round an empty core, taken from vessels.py's exact skin. With Claude (Anthropic).
# Coordinates are integers (fcc nodes = integer points with even coordinate sum, strut length sqrt2); rigidity is invariant
# under scaling, so the built 0.31 m scale is not needed here.
import itertools
from octet import vessel, pyramids, classify, S, dot, sub


def frame(c, p, q):
    """Return (nodes, struts, squares, sector, layer, on): nodes = sorted list of integer points; struts = list of index pairs;
    squares = list of 4-tuples of node indices (boundary square panels, cyclic order) with their side ('out'/'in');
    sector(i) = 'face' / 'edge' / 'corner' by how many of the vessel's face directions the node touches; layer(i) = 'outer' /
    'inner' surface or 'between'; on(i) = the vessel planes through node i."""
    outer, inner = vessel(c, p, q)
    skin, ncut = classify(pyramids(c, p), outer, inner)
    assert ncut == 0
    E = set()
    for _, _, o in skin:
        for a, b in itertools.combinations(o, 2): E.add((a, b) if a < b else (b, a))
    pts = sorted({v for e in E for v in e})
    idx = {v: i for i, v in enumerate(pts)}
    nodes = [tuple(t // S for t in v) for v in pts]
    struts = sorted((idx[a], idx[b]) for a, b in E)
    # square panels: the base of every half-octahedron (an octahedron with exactly 4 of its 8 centre pyramids in the skin) is a square
    # of 4 struts lying in a vessel plane, with the skin on one side only; it is braced by nothing but its apex.
    cell = {}
    for t, cc, o in skin:
        if t == 'O': cell.setdefault(cc, []).append(o)
    squares = []
    for cc, os_ in cell.items():
        if len(os_) != 4: continue
        V = {X for o in os_ for X in o}
        assert len(V) == 5
        side = None
        for sd, PL in (('out', outer), ('in', inner)):
            for n, b in PL:
                if dot(n, cc) == S * b and sum(dot(n, X) == S * b for X in V) == 4:
                    side = sd; Q = [X for X in V if dot(n, X) == S * b]
        assert side is not None
        v0 = Q[0]; far = max(Q[1:], key=lambda v: dot(sub(v, v0), sub(v, v0))); mid = [v for v in Q[1:] if v != far]
        cyc = (v0, mid[0], far, mid[1])
        assert all(((a, b) if a < b else (b, a)) in E for a, b in zip(cyc, cyc[1:] + cyc[:1]))
        squares.append((tuple(idx[v] for v in cyc), side))
    def on(i):
        """the vessel planes through node i, as ('outer', j) / ('inner', j)"""
        X = pts[i]; s = set()
        for j, (n, b) in enumerate(outer):
            if dot(n, X) == S * b: s.add(('outer', j))
            if dot(n, X) == S * inner[j][1] and all(dot(m, X) <= S * c for m, c in inner): s.add(('inner', j))
        return s
    def sector(i):
        k = len({j for _, j in on(i)}); return 'face' if k <= 1 else ('edge' if k == 2 else 'corner')
    def layer(i):
        lay = {w for w, _ in on(i)}
        return 'outer+inner' if len(lay) == 2 else (next(iter(lay)) if lay else 'between')
    return nodes, struts, squares, sector, layer, on
