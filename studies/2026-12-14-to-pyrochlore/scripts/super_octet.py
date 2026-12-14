"""DICTO 14 Dec 2026, reading 2: on the octet grid (one octet node, one strut), the truncated-octahedron (TO) frame and the pyrochlore
frame laid together: what is the union? Exact integers (with Claude (Anthropic)). Grid: points with odd coordinate sum (the TO corners
perms(0,+-1,+-2) lie on it); struts: differences perms(+-1,+-1,0). TO honeycomb: TOs centred on (4Z)^3 U (4Z+2)^3; its frame = TO edges.
TO-pyrochlore network (to_pyrochlore.py, scaled x2): TOs of one diamond net only. Pyrochlores tried: every pyrochlore of unit struts
on the grid that is a translate/orientation of the standard one (points = half the grid), and the pyrochlore of the hexagon centres
(edges of two struts, as straight lines through a middle node). For each union: node degrees in the interior, whether the union is the
whole octet truss, and whether its nodes of degree >= some value form an fcc of larger spacing joined in octet fashion. Prints facts."""
import itertools
N = 8
P = {p for p in itertools.product(range(-N, N + 1), repeat=3) if sum(p) % 2 != 0}
S = sorted({tuple(s * v for s, v in zip(sg, perm)) for perm in set(itertools.permutations((1, 1, 0))) for sg in itertools.product((1, -1), repeat=3)})
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
TOC = [tuple(s * v for s, v in zip(sg, perm)) for perm in set(itertools.permutations((0, 1, 2))) for sg in itertools.product((1, -1), repeat=3)]
TOC = sorted(set(TOC))
TOE = [frozenset((a, b)) for a, b in itertools.combinations(TOC, 2) if sub(a, b) in S]
assert len(TOC) == 24 and len(TOE) == 36
centres = [c for c in itertools.product(range(-N, N + 1, 2), repeat=3) if (all(x % 4 == 0 for x in c) or all(x % 4 == 2 for x in c))]
def cls(c):                                         # diamond classes of the TO honeycomb (centre difference (+-2,+-2,+-2) = hexagon)
    h = tuple(x // 2 for x in c)
    if all(x % 2 == 0 for x in h): return 'A' if sum(h) % 4 == 0 else 'C'
    return 'B' if (sum(h) - 3) % 4 == 0 else 'D'
def frame_TO(which):
    E = set()
    for c in centres:
        if cls(c) in which:
            for e in TOE: E.add(frozenset(add(c, p) for p in e))
    return E
def pyro_unit(shift, flip):
    """standard pyrochlore on the fcc grid: points p with p in fcc and (p - shift) in a fixed half; tetrahedra of 4 mutually adjacent"""
    pts = {p for p in P if ((sum(((x - s) // 1) for x, s in zip(p, shift))) % 4 in ((1,) if not flip else (3,)))}
    return {frozenset((a, add(a, s))) for a in pts for s in S if add(a, s) in pts}
def degrees(E, box):
    d = {}
    for e in E:
        for p in e:
            if max(map(abs, p)) <= box: d[p] = d.get(p, 0) + 1
    return d
octet = {frozenset((a, add(a, s))) for a in P for s in S if add(a, s) in P}
box = N - 4
def report(name, E):
    d = degrees(E, box); hist = {}
    for v in d.values(): hist[v] = hist.get(v, 0) + 1
    whole = all(e in E for e in octet if all(max(map(abs, p)) <= box for p in e))
    print(f"{name}: interior node degrees {dict(sorted(hist.items()))}; whole octet truss: {whole}")
F_all = frame_TO('ABCD'); F_net = frame_TO('AB')
report('TO honeycomb frame alone', F_all)
report('TO-pyrochlore network (one diamond net of TOs) frame alone', F_net)
seen = set()
for shift in itertools.product(range(4), repeat=3):
    for flip in (False, True):
        Py = pyro_unit(shift, flip)
        if not Py: continue
        k = frozenset(e for e in Py if all(max(map(abs, p)) <= 3 for p in e))
        if k in seen: continue
        seen.add(k)
        dd = degrees(Py, box)
        if not dd or set(dd.values()) - {6, 0}: continue          # keep true pyrochlores (6 struts per node)
        for nm, F in (('TO honeycomb', F_all), ('TO-pyrochlore network', F_net)):
            report(f'{nm} + unit pyrochlore {shift},{int(flip)}', F | Py)
# the hexagon-centre pyrochlore (edges of two struts through a middle node)
HP = set()
for c in centres:
    if cls(c) in 'AB':
        D = [d for d in itertools.product((1, -1), repeat=3) if d.count(-1) % 2 == (0 if cls(c) == 'A' else 1)]
        hs = [add(c, d) for d in D]
        for a, b in itertools.combinations(hs, 2):
            m = tuple((x + y) // 2 for x, y in zip(a, b)); HP |= {frozenset((a, m)), frozenset((m, b))}
report('hexagon-centre pyrochlore (two-strut edges) alone', HP)
report('TO-pyrochlore network + hexagon-centre pyrochlore', F_net | HP)
report('TO honeycomb + hexagon-centre pyrochlore', F_all | HP)
