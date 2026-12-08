#!/usr/bin/env python3
# DICTO · dictospheres.com — Gap B (Concordance G12 / R9; DICTO 8 Dec 2026, "1 and 3 go ahead"): RT centre pyramids, exact edge-to-edge
# search over several RT frames. With Claude (Anthropic). Exact arithmetic in Z[phi] (integer pairs, geom.py of study 2026-11-21-rt-pyramids-sat).
# Question: is there a tiling of space by congruent copies of the centre pyramid of the rhombic triacontahedron (apex at the RT centre,
# base a golden rhombus face), the pieces meeting edge to edge, every piece in one of a given set of FRAMES (a frame = the 30 pyramids
# of one RT orientation, translated anywhere)?
# FRAMES: 'O' = the 30 pyramids of one RT (class O of the 21 Nov study); '17' = class O plus the 16 frames one swapped-end move away:
# a neighbour holding a shared lateral edge the other way round turns the frame by 36 degrees about a 5-fold axis or by 60 degrees about a
# 3-fold axis (21 Nov study, fact 2). Modulo the RT's own symmetry group I_h these turns are the HALF-TURNS about the 6 five-fold and
# the 10 three-fold axes (36 = 180 - 144, 60 = 180 - 120, and the 144- and 120-degree turns lie in I_h); a half-turn about v is
# x -> 2 (v.x)/(v.v) v - x, exact in Q(phi). 1 + 6 + 10 = 17 frames, 510 pieces up to translation.
# Search (exact): a tiling is edge to edge and, by the angles (72, 72, 120 degrees; 360 = 5 x 72 = 3 x 120, 180 is no sum of them), no
# edge lies inside a face, so for every face f of a piece p and every edge e of f, the wedge just beyond f at e is filled by one piece q
# that has e as an edge (same end points) and a face in the half-plane of f at e, q on the far side of f. Depth-first search on these
# requirements, always branching on the requirement with fewest candidates; candidates: every piece of the frames with that edge, that face
# half-plane, on the far side, overlapping no placed piece (exact separating-axis test, geom.overlap_many). If every branch dies, no such
# tiling contains the seed piece. Reaching MAXP pieces = search alive (no verdict). MAXNODES caps the search (verdict 'capped').
# Usage: rt_e2e.py KIND FRAMES SEED MAXP MAXNODES   (KIND RT | C6 | RD; FRAMES O | 17 (RT) or O | 5 (C6: plus half-turns about the four
# 3-fold axes); SEED = template index in the frame list, or 'all0' etc. handled by the driver)
import sys, os, json, time, itertools
import numpy as np
from fractions import Fraction as Fr
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-21-rt-pyramids-sat/scripts'))
from geom import kind_data, to3, zf, zdot, zcross, zsign, zmul, pair_axes, overlap_many
sys.setrecursionlimit(100000)

# ---------- exact Q(phi) for the frame set-up ----------
def qmul(x, y): a, b = x; c, d = y; return (a * c + b * d, a * d + b * c + b * d)
def qadd(x, y): return (x[0] + y[0], x[1] + y[1])
def qinv(x):
    a, b = x; n = a * a + a * b - b * b; assert n != 0; return (Fr(a + b) / n, Fr(-b) / n)
def qdot(u, v):
    s = (Fr(0), Fr(0))
    for k in range(3): s = qadd(s, qmul(u[k], v[k]))
    return s
def halfturn(v, x):
    c = qmul((Fr(2), Fr(0)), qmul(qdot(v, x), qinv(qdot(v, v))))
    return tuple(qadd(qmul(c, v[k]), (-x[k][0], -x[k][1])) for k in range(3))

def build(kind, frames):
    E, T = kind_data(kind)
    base = []
    for t in T:
        X = to3(t, E)                                         # (5, 3, 2) ints, row 0 = apex
        base.append([tuple((Fr(int(X[r, k, 0])), Fr(int(X[r, k, 1]))) for k in range(3)) for r in range(len(X))])
    axes = []
    if frames != 'O':
        corners = {}
        for t in base:
            for p in t[1:]:
                n2 = qdot(p, p); corners.setdefault(n2, set()).add(p)
        if kind == 'RT':
            groups = sorted(corners.values(), key=len); assert sorted(map(len, groups)) == [12, 20], sorted(map(len, groups))
            five, three = groups
            def axes_of(S):
                out = []
                for p in sorted(S):
                    neg = tuple((-a, -b) for a, b in p)
                    if neg not in out: out.append(p)
                return out
            axes = axes_of(five) + axes_of(three); assert len(axes) == 16
        elif kind == 'C6':
            axes = [tuple((Fr(s), Fr(0)) for s in v) for v in ((1, 1, 1), (1, 1, -1), (1, -1, 1), (-1, 1, 1))]
    tmpl = [t for t in base]
    fkeys = {frozenset(tuple(p) for t in base for p in t)}
    layer = [base]
    for depth in range(2 if frames == 'd2' else (1 if axes else 0)):          # 'd2': frames within two swapped-end moves (h_a h_b F0)
        nxt = []
        for Fr_ in layer:
            for v in axes:
                F2 = [[halfturn(v, p) for p in t] for t in Fr_]
                key = frozenset(tuple(p) for t in F2 for p in t)
                if key in fkeys: continue
                fkeys.add(key); nxt.append(F2); tmpl += F2
        layer = nxt
    D = 1
    for t in tmpl:
        for p in t:
            for a, b in p: D = np.lcm(D, a.denominator); D = np.lcm(D, b.denominator)
    D = int(D)
    out = [np.array([[[int(a * D), int(b * D)] for a, b in p] for p in t], dtype=np.int64) for t in tmpl]
    for t, o in zip(tmpl, out): assert all(Fr(o[r, k, 0]) == t[r][k][0] * D and Fr(o[r, k, 1]) == t[r][k][1] * D for r in range(len(t)) for k in range(3))
    return out, D, len(fkeys)

class Pc:
    """pyramid: V (5,3,2) row 0 apex, rows 1..4 base; faces, outward normals N, offsets, edges with their faces, edge directions."""
    def __init__(self, V):
        self.V = V; Vf = zf(V); b = Vf[1:] - Vf[1:].mean(0)
        nrm = np.cross(b[0], b[1]); u = b[0] / np.linalg.norm(b[0]); w = np.cross(nrm / np.linalg.norm(nrm), u)
        order = [1 + i for i in np.argsort(np.arctan2(b @ w, b @ u))]       # base corners in cyclic order
        self.faces = [[0, order[k], order[(k + 1) % 4]] for k in range(4)] + [order]
        S = V.sum(0)                                                          # 5 x centroid
        N = []
        for f in self.faces:
            n = zcross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
            if zsign(zdot(n, 5 * V[f[0]] - S)) < 0: n = -n
            N.append(n)
        self.N = np.array(N); self.S = S
        self.off = np.array([zdot(self.N[i], V[f[0]]) for i, f in enumerate(self.faces)])
        for i, f in enumerate(self.faces):                                    # convexity check: every vertex inside every face plane
            assert all(zsign(self.off[i] - zdot(self.N[i], V[r])) >= 0 for r in range(5))
        self.fedges = [[(f[k], f[(k + 1) % len(f)]) for k in range(len(f))] for f in self.faces]
        E = {}
        for fi, es in enumerate(self.fedges):
            for i, j in es: E.setdefault(frozenset((i, j)), []).append(fi)
        assert len(E) == 8 and all(len(v) == 2 for v in E.values())
        self.edges = [tuple(sorted(e)) for e in E]; self.Edir = np.array([V[j] - V[i] for i, j in self.edges])
        self.R = max(np.linalg.norm(Vf[r] - Vf[0]) for r in range(5))

def run(kind, frames, seed, MAXP, MAXNODES, log=print):
    TV, D, nfr = build(kind, frames); P = [Pc(v) for v in TV]; nT = len(P)
    log(f'{kind} frames {frames}: {nfr} frame(s), {nT} pieces up to translation, common denominator {D}')
    EIDX = {}
    for t, p in enumerate(P):
        for i, j in p.edges:
            for a, b in ((i, j), (j, i)): EIDX.setdefault((p.V[b] - p.V[a]).tobytes(), []).append((t, a, b))
    AX = {}
    def overlap(t1, a1, t2, a2):
        if (t1, t2) not in AX: AX[(t1, t2)] = pair_axes(P[t1], P[t2])
        U, hi, lo = AX[(t1, t2)]
        return overlap_many(U, hi, lo, (a2 - a1)[None])[0]
    Rm = max(p.R for p in P)
    def fits(item, t2, a2, i2, j2, pieces):
        """does piece (t2, a2), with its corners i2, j2 on the edge (X, Y) of item, fill the wedge beyond the item's face?"""
        k, fi, (i, j) = item; t, a = pieces[k]; p, q = P[t], P[t2]
        X = p.V[i] + a; Nf = p.N[fi]; w = [r for r in p.faces[fi] if r not in (i, j)][0]
        s = zsign(zdot(zcross(p.V[j] - p.V[i], p.V[w] - p.V[i]), Nf))
        for gi, g in enumerate(q.faces):
            if i2 not in g or j2 not in g: continue
            if np.any(zcross(Nf, q.N[gi]) != 0): continue
            w2 = [r for r in g if r not in (i2, j2)][0]
            if zsign(zdot(zcross(p.V[j] - p.V[i], q.V[w2] + a2 - X), Nf)) != s: continue
            if zsign(zdot(Nf, q.S + 5 * a2 - 5 * X)) > 0: return True
        return False
    def match_existing(item, pieces):
        k, fi, (i, j) = item; t, a = pieces[k]; X, Y = P[t].V[i] + a, P[t].V[j] + a
        for k2, (t2, a2) in enumerate(pieces):
            if k2 == k: continue
            V2 = P[t2].V + a2
            ii = [r for r in range(5) if np.array_equal(V2[r], X)]; jj = [r for r in range(5) if np.array_equal(V2[r], Y)]
            if ii and jj and frozenset((ii[0], jj[0])) in {frozenset(e) for e in P[t2].edges} and fits(item, t2, a2, ii[0], jj[0], pieces):
                return True
        return False
    def cands(item, pieces):
        k, fi, (i, j) = item; t, a = pieces[k]; X, Y = P[t].V[i] + a, P[t].V[j] + a
        out = []
        for (t2, i2, j2) in EIDX.get((Y - X).tobytes(), []):
            a2 = X - P[t2].V[i2]
            if not fits(item, t2, a2, i2, j2, pieces): continue
            af = zf(a2)
            if any(np.linalg.norm(af - zf(ua)) < 2 * Rm + 1e-9 and overlap(ut, ua, t2, a2) for ut, ua in pieces): continue
            out.append((t2, a2))
        return out
    def items_of(k, t): return [(k, fi, e) for fi in range(5) for e in P[t].fedges[fi]]
    st = {'nodes': 0, 'best': 0, 't0': time.time(), 'capped': False}
    def search(pieces, open_):
        st['nodes'] += 1
        if len(pieces) > st['best']: st['best'] = len(pieces); st['best_tiles'] = [(int(t), a.tolist()) for t, a in pieces]
        if st['nodes'] % 500 == 0:
            log(f"PROGRESS {min(st['nodes'] / MAXNODES, 0.99):.3f} nodes {st['nodes']} deepest {st['best']} now {len(pieces)} ({time.time() - st['t0']:.0f} s)")
        if len(pieces) >= MAXP: return True
        if st['nodes'] >= MAXNODES: st['capped'] = True; return True
        # refresh: drop satisfied requirements, filter candidates by the newest piece
        new = {}; tn, an = pieces[-1]
        for it, cs in open_.items():
            if match_existing(it, pieces): continue
            cs = [c for c in cs if not (np.linalg.norm(zf(c[1]) - zf(an)) < 2 * Rm + 1e-9 and overlap(tn, an, c[0], c[1]))
                  and not (c[0] == tn and np.array_equal(c[1], an))]
            new[it] = cs
        for it in items_of(len(pieces) - 1, tn):
            if match_existing(it, pieces): continue
            new[it] = cands(it, pieces)
        if not new: return True                          # nothing open: cannot happen for a bounded patch
        it = min(new, key=lambda x: len(new[x]))
        if os.environ.get('RT_TREE'):
            k_, fi_, (i_, j_) = it; t_ = pieces[k_][0]
            ek = ('lat' if 0 in (i_, j_) else 'base') + f'{int(round(float(np.linalg.norm(zf(P[t_].V[j_] - P[t_].V[i_])))*100/D))}'
            log(f"TREE depth {len(pieces)} piece {k_} (frame {t_ // 30}) face {'base' if fi_ == 4 else 'side'} edge {ek} "
                f"candidates {len(new[it])} frames {[int(c[0]) // 30 for c in new[it]]} open {len(new)}")
        for c in new[it]:
            rest = {k: v for k, v in new.items() if k != it}
            if search(pieces + [c], rest): return True
            if st['capped']: return True
        return False
    seedp = (seed, np.zeros((3, 2), dtype=np.int64))
    nb = len(TV) // nfr                                   # pieces per frame
    seed_frames = sorted({int(c[0]) // nb for it in items_of(0, seed) for c in cands(it, [seedp])})   # frames offered next to the seed
    alive = search([seedp], {})
    verdict = 'capped' if st['capped'] else ('alive' if alive else 'dies')
    res = {'kind': kind, 'frames': frames, 'nframes': nfr, 'npieces': nT, 'seed': seed, 'max_pieces': MAXP, 'max_nodes': MAXNODES,
           'verdict': verdict, 'nodes': st['nodes'], 'deepest_patch': st['best'], 'seconds': round(time.time() - st['t0'], 1),
           'denominator': D, 'seed_neighbour_frames': seed_frames, 'deepest_tiles_template_apex_scaled': st.get('best_tiles')}
    log(f"RESULT {kind} frames {frames} seed {seed}: {verdict}; nodes {st['nodes']}, deepest patch {st['best']}, {res['seconds']} s")
    return res

if __name__ == '__main__':
    kind, frames, seed, MAXP, MAXN = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    r = run(kind, frames, seed, MAXP, MAXN, log=lambda s: print(s, flush=True))
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data'); os.makedirs(d, exist_ok=True)
    json.dump(r, open(os.path.join(d, f'e2e-{kind}-{frames}-s{seed}-{MAXP}.json'), 'w'))
