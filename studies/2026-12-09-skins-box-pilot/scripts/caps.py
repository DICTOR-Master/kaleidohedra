# DICTO · dictospheres.com — the 12-cap node (DICTO 9 Dec 2026: "the hub has 12 holes for the octet"; "the struts are PET bottles joined
# by caps, which constitute the nodes"; "I always use 12 cap nodes however few meet"). Every node is one full 12-cap node on the 12
# nearest-neighbour (cuboctahedral) directions. Per vessel: caps used (a bottle unit's neck in it) and free; each free cap classed by
# where it points: OUTWARD (its neighbour point lies outside the outer envelope), INWARD (inside the open inner envelope = the empty core),
# or ALONG (its neighbour point lies in the skin but no skin cell has that edge). Assumption stated: the bottle units carry no caps of
# their own; each neck screws into one cap of a node, so caps = 12 x nodes and used caps = 2 x bottle units. Exact (integers).
# With Claude (Anthropic).
import json, os, itertools
from octet import *
from vessels import CASES
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
NN = [(6 * x, 6 * y, 6 * z) for x, y, z in itertools.product((-1, 0, 1), repeat=3) if x * x + y * y + z * z == 2]
out = {}
for name, c, p, q in CASES:
    outer, inner = vessel(c, p, q); skin, ncut = classify(pyramids(c, p), outer, inner); assert ncut == 0
    struts = set()
    for pyr in skin:
        for a, b in itertools.combinations(pyr[2], 2): struts.add((min(a, b), max(a, b)))
    nodes = {v for s in struts for v in s}
    used = {}
    for a, b in struts: used.setdefault(a, set()).add(sub(b, a)); used.setdefault(b, set()).add(sub(a, b))
    cls = {'outward': 0, 'inward': 0, 'along': 0}; byuse = {}
    for X in nodes:
        k = len(used[X]); byuse[k] = byuse.get(k, 0) + 1
        for v in NN:
            if v in used[X]: continue
            Y = add(X, v)
            if any(dot(n, Y) > S * b for n, b in outer): cls['outward'] += 1
            elif all(dot(n, Y) < S * b for n, b in inner): cls['inward'] += 1
            else: cls['along'] += 1
    caps = 12 * len(nodes); usedc = sum(len(s) for s in used.values())
    assert usedc == 2 * len(struts)
    out[name] = {'nodes': len(nodes), 'caps': caps, 'used': usedc, 'free': caps - usedc, 'free by direction': cls,
                 'nodes by caps used': dict(sorted(byuse.items(), reverse=True)), 'bottle units': len(struts)}
    print(name, out[name])
json.dump(out, open(os.path.join(LOG, 'caps.json'), 'w'), indent=1)
# controls: positive — free = outward + inward + along and caps = used + free for every vessel; negative — a node deep in the octet
# (all 12 used) must have no free cap: test the full-space node (0,0,0) with the 24 pyramids round it.
pos = all(v['free'] == sum(v['free by direction'].values()) for v in out.values())
P0 = pyramids((0, 0, 0), 1); st = set()
for pyr in P0:
    for a, b in itertools.combinations(pyr[2], 2):
        if (0, 0, 0) in (a, b): st.add(b if a == (0, 0, 0) else a)
neg = len(st) == 12 and set(st) == set(NN)
print('FINAL ok' if pos and neg else 'FINAL FAIL')
