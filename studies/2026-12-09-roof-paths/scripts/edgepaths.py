# DICTO · dictospheres.com — closed edge paths of Euclid's roofs by the most-straight rule (DICTO 9 Dec 2026: cube edges = long,
# ridges and slants (the dodecahedron's edges) = short; "add long edges to short and short to long"). At each corner the path leaves
# along the edge (long or short) whose surface direction is nearest to straight ahead (half the total angle on both sides); ties branch.
# All simple cycles of the directed-edge graph, up to the 24 symmetries of the roofs (T_h) and reversal. With Claude (Anthropic).
import sys, itertools, json
sys.path.insert(0, '.')
import networkx as nx
from geom import *

def symmetries():
    G = []
    for p in itertools.permutations(range(3)):
        if p not in [(0, 1, 2), (1, 2, 0), (2, 0, 1)]: continue      # cyclic only: T_h keeps the roof ridge directions
        for s in itertools.product((1, -1), repeat=3): G.append((p, s))
    return G
def act(g, x):
    p, s = g; return [s[k] * x[p[k]] for k in range(3)]

def rays(S, v):
    V = S['V']; out = []
    L = [e for e in S['cube'] if v in e]; Sh = []
    for f in S['F']:
        n = len(f)
        for a, b in zip(f, f[1:] + f[:1]):
            if v in (a, b): Sh.append((a, b))
    seen = set()
    for kind, E in (('L', L), ('S', Sh)):
        for a, b in E:
            w = b if a == v else a
            if (kind, w) in seen: continue
            seen.add((kind, w)); out.append((kind, w))
    return out

def graph(S, tol=mp.mpf(10) ** -25):
    V = S['V']; D = nx.DiGraph(); info = {}
    for v in range(len(V)):
        ch, tot = fan(S, v); R = rays(S, v)
        pos = {w: position(S, v, ch, unit(sub(V[w], V[v]))) for _, w in R}
        for kin, u in R:                         # arriving u -> v
            straight = (pos[u] + tot / 2) % tot
            dev = {}
            for k2, w in R:
                if w == u: continue
                d = abs(pos[w] - straight); d = min(d, tot - d); dev[(k2, w)] = d
            m = min(dev.values())
            for (k2, w), d in dev.items():
                if d - m < tol:
                    D.add_edge((u, v), (v, w)); info[((u, v), (v, w))] = (deg(d), deg(tot))
    return D, info

def kind_of(S, a, b):
    return 'L' if (a, b) in S['cube'] or (b, a) in S['cube'] else ('R' if (a, b) in S['ridges'] or (b, a) in S['ridges'] else 's')

def run(h, label):
    S = solid(h); V = S['V']; D, info = graph(S)
    Vkey = {tuple(mp.nstr(c, 15) for c in v): i for i, v in enumerate(V)}
    def img(g, i): return Vkey[tuple(mp.nstr(c, 15) for c in act(g, V[i]))]
    G = symmetries(); classes = {}
    n = 0
    for cyc in nx.simple_cycles(D, length_bound=24):
        n += 1
        vs = [e[0] for e in cyc]
        cands = []
        for g in G:
            w = [img(g, i) for i in vs]
            for seq in (w, w[::-1]):
                for r in range(len(seq)): cands.append(tuple(seq[r:] + seq[:r]))
        key = min(cands)
        if key not in classes: classes[key] = {'cycle': vs, 'count': 0, 'devs': [info[(cyc[i], cyc[(i + 1) % len(cyc)])][0] for i in range(len(cyc))]}
        classes[key]['count'] += 1
    out = []
    for key, c in sorted(classes.items(), key=lambda kv: len(kv[0])):
        vs = c['cycle']; ks = ''.join(kind_of(S, vs[i], vs[(i + 1) % len(vs)]) for i in range(len(vs)))
        lens = [norm(sub(V[vs[(i + 1) % len(vs)]], V[vs[i]])) for i in range(len(vs))]
        out.append({'n': len(vs), 'pattern': ks, 'corners': vs, 'directed_copies': c['count'],
                    'turn_dev_deg': [float(x) for x in c['devs']], 'sides': [float(x) for x in lens]})
    print(f'h = {label}: directed-edge graph {D.number_of_nodes()} nodes {D.number_of_edges()} arcs; {n} simple cycles (≤ 24), {len(classes)} up to symmetry')
    for o in out:
        print(f"  {o['n']:2d} sides {o['pattern']:24s} copies {o['directed_copies']:4d}  dev {[round(x, 3) for x in o['turn_dev_deg']]}")
    return out

if __name__ == '__main__':
    res = {}
    for h, lab in [(1 / PHI, '1/phi'), (mp.mpf(1) / 2, '1/2'), (mp.mpf(3) / 4, '3/4'), (mp.mpf(1) / 4, '1/4')]:
        res[lab] = run(h, lab)
    json.dump(res, open('../logs/edgepaths.json', 'w'), indent=1)
    # checks: at 1/φ the shortest cycle is the six-sided long-short-short path round one roof (cube edge, two slants over a gable);
    # control: its six corners are not coplanar (a skew hexagon, not a plane section)
    import numpy as np
    S = solid(1 / PHI); c6 = res['1/phi'][0]; P = np.array([[float(x) for x in S['V'][i]] for i in c6['corners']])
    sv = np.linalg.svd(P - P.mean(0))[1]
    ok = c6['n'] == 6 and c6['pattern'] == 'LssLss' and sv[2] > 0.1
    print(f"shortest cycle at 1/φ: {c6['pattern']}, out-of-plane singular value {sv[2]:.6f} (skew)")
    print('FINAL ok' if ok else 'FINAL FAIL')
