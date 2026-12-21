# Exact kinds of heptahedron per set (21 Dec 2026; with Claude (Anthropic)). Kind = congruence class of the cone with its apex
# (kept corner): the six squared edge lengths in Q(sqrt5) with the apex apart, least over relabellings of the base; mirror images
# apart by the sign of the determinant over the minimising relabellings (both signs = the kind is its own mirror image).
# Usage: APEX=corner|edge|face python3 kinds_exact.py   (centre = #126 for comparison with APEX=centre)
import os, sys, itertools, json
sys.argv = [sys.argv[0], 'none']
src = open('whole_shells.py').read().split("if mode == 'check':")[0]; exec(src)
def key_of(T):
    best = None; signs = set()
    for p in itertools.permutations(range(3)):
        x = [T[i] for i in p]
        L = [vdot(x[i], x[i]) for i in range(3)] + [vdot(vsub(x[1], x[2]), vsub(x[1], x[2])), vdot(vsub(x[0], x[2]), vsub(x[0], x[2])), vdot(vsub(x[0], x[1]), vsub(x[0], x[1]))]
        k = tuple((F(a), F(b)) for a, b in L); sg = qsign(vdot(x[0], vcross(x[1], x[2])))
        if best is None or k < best: best, signs = k, {sg}
        elif k == best: signs.add(sg)
    return best, frozenset(signs)
mode_apex = os.environ.get('APEX', 'corner'); out = {}
for nm in ORDER:
    if mode_apex == 'centre':
        body, _sc, V, _k = exact_body(nm, Sf); body = [[tuple(X) for X in T] for T in body]
    else:
        body, _sc, _ = setup(nm)
    ks = [key_of(T) for T in body]
    kinds = {k for k, s in ks}
    oriented = set()
    for k, s in ks: oriented.add((k, s) if len(s) == 2 else (k, s))
    out[nm] = dict(cones=len(body), kinds=len(kinds), kinds_mirror_apart=len(oriented))
    print(f'{mode_apex:7s} {nm:13s} cones {len(body):3d} kinds {len(kinds)} mirror images apart {len(oriented)}', flush=True)
ok = (mode_apex != 'centre') or all(v['kinds'] == 1 for v in out.values())
json.dump(out, open(f'../results/kinds_exact_{mode_apex}.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL: #126 centre bodies should have one kind each')
