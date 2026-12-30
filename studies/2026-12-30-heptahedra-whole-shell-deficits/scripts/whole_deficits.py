# Shell deficits of the DICTO Heptahedra on WHOLE shells (30 Dec 2026; with Claude (Anthropic)).
# PURPOSE: redo the 20 Dec 3D pilot (studies/2026-12-20-heptahedra-shell-deficits, superseded 21 Dec by DICTO's decision 1a) on the
# whole shells of #126 (Theorems 7(b), 8: "skin d ... the filled shell"), as built in studies/2026-12-21-heptahedra-whole-shells:
#   whole shell n = build pieces H(T) + (2/3)(a T1 + b T2 + c T3), a + b + c = n,
#                 + window pieces H'(T) + (2/3)(a T1 + b T2 + c T3), a + b + c = n - 1,
#   H'(T) = point reflection of H(T) in the centre (1/3)(T1 + T2 + T3) of its parallelepiped = H(-T) + (2/3)(T1 + T2 + T3).
#   Whole shell 0 = the body; (n + 1)^2 N pieces in whole shell n (N = 60, 20, 24, 4, 8).
# For D, I, C, O, -T is again a body tetrahedron, so a window piece is a moved body piece; for T the shape H(-T) is the turned piece.
# The outer surface, corners, deficits, shapes and both readings are computed by the pilot's code, copied unchanged as
# shell_deficits_20dec.py (everything before its main()).
# Usage: python3 whole_deficits.py MODE SOLID N [N ...]   MODE = whole (this study) or build (control: the 20 Dec shells, no window pieces)
#        -> results/ring_<MODE>_<SOLID>_<N>.json (one ring = body + shells 1..N); mesh for N <= 2 (page).
import sys, json, time, math
src = open('shell_deficits_20dec.py').read().split('def main():')[0]
exec(src)

def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
EXPECT = {'dodecahedron': 60, 'icosahedron': 20, 'cube': 24, 'tetrahedron': 4, 'octahedron': 8}
TWO3 = Q5(Fr(2, 3))

def setup(nm):
    tets = solids()[nm]; assert len(tets) == EXPECT[nm]
    shapes = [list(T) for T in tets]; sidx = {tuple(vkey(v) for v in T): i for i, T in enumerate(shapes)}
    def neg_shape(T):
        nT = [ZERO] + [vmul(Q5(-1), T[i]) for i in (1, 2, 3)]
        k = tuple(vkey(v) for v in nT)
        # same tetrahedron with corners 1..3 in another order is the same piece: look up by corner set
        for i, S in enumerate(shapes):
            if S[0] == ZERO and {vkey(v) for v in S[1:]} == {vkey(v) for v in nT[1:]}: return i, False
        shapes.append(nT); return len(shapes) - 1, True
    turned = [neg_shape(T) for T in tets]
    # check: the window piece at m = 0 (shape turned[ti], moved by (2/3)(T1 + T2 + T3)) is the point reflection of H(T) in the
    # centre (1/3)(T1 + T2 + T3), corner set compared exactly (#126 Proposition 3; 21 Dec: corner 2m + (2,2,2) - o)
    def corner_set(S, t): return {vkey(vadd(p, t)) for f in piece_faces(S) for p in f}
    for ti, T in enumerate(tets):
        c2 = tuple(sum((TWO3 * T[i][k] for i in (1, 2, 3)), Q5()) for k in range(3))
        refl = {vkey(vsub(c2, p)) for f in piece_faces(T) for p in f}
        assert len(refl) == 10 and corner_set(shapes[turned[ti][0]], c2) == refl, ('window piece is not the turned piece', nm, ti)
    base = []
    for T in shapes:
        inside = vmul(Q5(Fr(1, 4)), tuple(sum((T[i][k] for i in range(4)), Q5()) for k in range(3)))
        bf = []
        for pts in piece_faces(T):
            n, d, o = plane_of(pts, inside); bf.append((order_ccw(pts, vmul(Q5(o), n)), n, d, o))
        base.append(bf)
    return tets, shapes, turned, base

def shell(tets, turned, n, mode):
    L = []
    for ti, T in enumerate(tets):
        for a in comps(n):
            t = tuple(sum((TWO3 * a[i] * T[i + 1][k] for i in range(3)), Q5()) for k in range(3)); L.append((ti, t))
        if mode == 'whole' and n >= 1:
            ws = turned[ti][0]
            for m in comps(n - 1):
                t = tuple(sum((TWO3 * (m[i] + 1) * T[i + 1][k] for i in range(3)), Q5()) for k in range(3)); L.append((ws, t))
    return L

def main():
    mode, nm = sys.argv[1], sys.argv[2]; ns = [int(x) for x in sys.argv[3:]]; t0 = time.time()
    tets, shapes, turned, base = setup(nm); N = len(tets)
    new_shapes = sum(1 for _, nw in turned if nw)
    core = []
    for T in tets:
        a, b, c = [vf(T[i]) for i in (1, 2, 3)]; na, nb, nc = map(np.linalg.norm, (a, b, c))
        core.append(2 * math.atan2(abs(np.dot(a, np.cross(b, c))), na * nb * nc + np.dot(a, b) * nc + np.dot(a, c) * nb + np.dot(b, c) * na))
    for nmax in ns:
        pieces, seen, per = [], set(), []
        for n in range(nmax + 1):
            L = shell(tets, turned, n, mode); per.append(len(L))
            for s, t in L:
                k = (s, vkey(t)); assert k not in seen, ('duplicate piece', nm, n); seen.add(k)
            pieces += L
        want = [N * (n + 1) ** 2 if mode == 'whole' else N * (n + 1) * (n + 2) // 2 for n in range(nmax + 1)]
        assert per == want, (per, want)
        polys, nclip = boundary(pieces, base)
        ring = {'solid': nm, 'mode': mode, 'n': nmax, 'pieces_per_shell': per, 'pieces': len(pieces), 'turned_shapes_new': new_shapes,
                'boundary_polys': len(polys), 'clips': nclip, 'core_solid_angles_sr': sorted(set(round(x, 12) for x in core)), 'core_sum_sr': sum(core)}
        for rd in ('closed', 'open'):
            A = analyse(polys, 'solid' if rd == 'closed' else 'air')
            sm = summarise(A, keep_corners=nmax <= 2)
            # exact integer Descartes: deficits of all vertex copies (flat ones are exactly 0) add to 360 nV - 180 sum(k_f - 2)
            sm['descartes_integer'] = 360 * A['nV'] - 180 * sum(len(f) - 2 for f in A['F'])
            sm['descartes_integer_ok'] = sm['descartes_integer'] == 360 * sm['chi']
            ring[rd] = sm
            if rd == 'closed' and nmax <= 2:
                pid = {}
                json.dump({'XF': A['XF'].tolist(), 'F': A['F'], 'plane': [pid.setdefault((p[3], p[2]), len(pid)) for p in polys]},
                          open(f'../results/mesh_{mode}_{nm}_{nmax}.json', 'w'))
            print(f"{mode} {nm} n={nmax} {rd}: pieces {len(pieces)}, polys {len(polys)}, corners {sm['corners']} (spike {sm['spikes']} pit {sm['pits']} "
                  f"flat {sm['flat']}; convex {sm['convex']} dimple {sm['concave']} saddle {sm['saddle']}), comps {[(c['kind'], c['chi']) for c in sm['components']]}, "
                  f"total {sm['total_deficit_num']:.9f} = 360*chi {360 * sm['chi']} (err {sm['descartes_err']:.1e}, integer {sm['descartes_integer_ok']}); "
                  f"distinct {len(sm['distinct'])}; min|def| {sm['min_abs']:.6f}; unpaired {sm['unpaired_halfedges']} nonmanifold {sm['nonmanifold_halfedges']} "
                  f"open {sm['open_cycles']} [{time.time() - t0:.0f}s]", flush=True)
        json.dump(ring, open(f'../results/ring_{mode}_{nm}_{nmax}.json', 'w'), default=str)
main()
