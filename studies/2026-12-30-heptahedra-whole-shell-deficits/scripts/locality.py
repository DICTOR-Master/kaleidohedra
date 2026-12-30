# Locality check for the whole-shell deficits (30 Dec 2026, with Claude (Anthropic)); the computational half of the proof in README
# "PROOF". For one solid and ring n (body + whole shells 1..n) it recomputes the outer surface with the pilot's code and, for every
# corner, finds exactly (Q(sqrt5)) the body cones K_T = {sum s_i a_i : s >= 0}, a_i = (2/3) T_i, that contain it, and checks:
#   (1) the corner lies in 1 cone (interior), in exactly 2 cones with one zero coordinate each (wall), or in cones where it has two
#       zero coordinates (edge = ray through a corner T_i of a body tetrahedron);
#   (2) its s-coordinates are in (1/2)Z, and its level lam = sum s - n is in {0, 1/2, 1, 3/2, 2} (W_n lies in n <= sum s <= n + 2 in every cone);
#   (3) its class: interior (cone, f = s mod 1, lam); wall (the two shared corners, f along each, lam); edge (the shared corner, lam).
#       The proof says deficit, sign and shape are functions of the class; recorded here (and compared across rings by predict.py);
#   (4) the surface mesh has one vertex cycle per vertex (no pinched vertex) and no non-manifold half-edge.
# Usage: python3 locality.py SOLID N [N ...]  -> results/classes_<SOLID>_<N>.json
import sys, json, time
src = open('whole_deficits.py').read().rsplit('def main():', 1)[0]
exec(src)
HALF = Fr(1, 2)
def half_int(x): return x.b == 0 and (2 * x.a).denominator == 1
def run(nm, n, tets, turned, base):
    t0 = time.time()
    pieces = []
    for d in range(n + 1): pieces += shell(tets, turned, d, 'whole')
    polys, _ = boundary(pieces, base)
    exact = {}
    for P, *_ in polys:
        for p in P: exact[tuple(round(c.f(), 7) for c in p)] = p
    A = analyse(polys, 'solid'); sm = summarise(A, keep_corners=False)
    distinct_vertices = len({v for f in A['F'] for v in f})
    # cones: generators a_i, exact inverse by Cramer
    cones = []
    for T in tets:
        a = [vmul(TWO3, T[i]) for i in (1, 2, 3)]
        det = dot(a[0], cross(a[1], a[2]))
        rows = [cross(a[1], a[2]), cross(a[2], a[0]), cross(a[0], a[1])]
        M = np.array([vf(r) for r in rows]) / det.f()
        cones.append((a, det, rows, M, [vkey(T[i]) for i in (1, 2, 3)]))
    classes = {}; bad = []
    for c in A['corners']:
        x = np.array(c['xyz']); X = exact[tuple(round(v, 7) for v in x)]
        inn = []
        for ci, (a, det, rows, M, gk) in enumerate(cones):
            sf = M @ x
            if (sf < -1e-7).any(): continue
            s = [dot(r, X) / det for r in rows]
            if any(si.sign() < 0 for si in s): continue
            inn.append((ci, s))
        ok = len(inn) >= 1 and all(half_int(si) for _, s in inn for si in s)
        lams = {sum(s, Q5()) - n for _, s in inn}
        ok &= len(lams) == 1
        lam = next(iter(lams)); ok &= lam.b == 0 and lam.a in (0, HALF, 1, 3 * HALF, 2)
        zeros = [tuple(i for i in range(3) if s[i].iszero()) for _, s in inn]
        if len(inn) == 1 and zeros[0] == ():
            ci, s = inn[0]; key = ('I', ci, tuple(str(si.a % 1) for si in s), str(lam.a))
        elif len(inn) == 2 and all(len(z) == 1 for z in zeros):
            (c1, s1), (c2, s2) = inn
            g1 = {cones[c1][4][i]: s1[i] for i in range(3) if i != zeros[0][0]}
            g2 = {cones[c2][4][i]: s2[i] for i in range(3) if i != zeros[1][0]}
            ok &= g1 == g2
            key = ('W', tuple(sorted((str(k), str(v.a % 1)) for k, v in g1.items())), str(lam.a))
        elif len(inn) >= 2 and all(len(z) == 2 for z in zeros):
            gs = {(cones[ci][4][[i for i in range(3) if i not in z][0]], s[[i for i in range(3) if i not in z][0]]) for (ci, s), z in zip(inn, zeros)}
            ok &= len(gs) == 1
            g, t = next(iter(gs)); key = ('E', str(g), str(lam.a))
        else:
            ok = False; key = ('?',)
        if not ok: bad.append(c['xyz'])
        typ = (round(c['deficit_num'], 9), 'spike' if c['deficit_num'] > 1e-9 else ('pit' if c['deficit_num'] < -1e-9 else 'flat'),
               'convex' if all(k == 'convex' for k in c['folds']) else ('concave' if all(k == 'reflex' for k in c['folds']) else 'saddle'))
        e = classes.setdefault(repr(key), {'key': key, 'types': set(), 'count': 0}); e['types'].add(typ); e['count'] += 1
    single = all(len(e['types']) == 1 for e in classes.values())
    res = {'solid': nm, 'n': n, 'corners': len(A['corners']), 'vertex_cycles': A['nV'], 'distinct_vertices': distinct_vertices,
           'nonmanifold_halfedges': A['nonman'], 'corners_failing_1_2': len(bad), 'type_single_valued': single,
           'classes': [{'key': e['key'], 'type': sorted(e['types'])[0], 'types': sorted(e['types']), 'count': e['count']} for e in classes.values()]}
    res['ok'] = (not bad and single and A['nV'] == distinct_vertices and A['nonman'] == 0)
    json.dump(res, open(f'../results/classes_{nm}_{n}.json', 'w'), indent=0, default=str)
    print(f"{nm} n={n}: corners {len(A['corners'])}, classes {len(classes)} (I {sum(e['key'][0] == 'I' for e in classes.values())}, "
          f"W {sum(e['key'][0] == 'W' for e in classes.values())}, E {sum(e['key'][0] == 'E' for e in classes.values())}), failing {len(bad)}, "
          f"type single-valued {single}, vertex cycles {A['nV']} = vertices {distinct_vertices}, non-manifold {A['nonman']}; {'ok' if res['ok'] else 'FAIL'} [{time.time() - t0:.0f}s]", flush=True)
nm = sys.argv[1]; tets, shapes, turned, base = setup(nm)
for n in map(int, sys.argv[2:]): run(nm, n, tets, turned, base)
