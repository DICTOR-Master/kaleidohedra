"""The relabelling certificates for Lean: the build's triangles are the dual triangulations of C20 and C60.
Cone t -> a vertex of the cage, corner label -> a face of the cage: fix one cone and one labelling of its corners, then
propagate across shared sides (two triangles sharing two labels <-> two cage vertices sharing two faces); Lean checks it."""
import sys, json, os, itertools
sys.path.insert(0, os.path.dirname(__file__))
from leandata import load

def solve(tri, faces):
    vf = {}
    for f, fv in enumerate(faces):
        for x in fv: vf.setdefault(x, set()).add(f)
    for v0 in [min(vf)]:
        for perm in itertools.permutations(sorted(vf[v0])):
            gamma = dict(zip(tri[0], perm)); beta = {0: v0}; ok = True
            todo = [0]
            while todo and ok:
                t = todo.pop()
                for t2, lab in enumerate(tri):
                    if t2 in beta: continue
                    sh = set(lab) & set(tri[t])
                    if len(sh) != 2: continue
                    img = {gamma[x] for x in sh}
                    cand = [w for w in vf if w != beta[t] and img <= vf[w]]
                    if len(cand) != 1: ok = False; break
                    w = cand[0]; [x] = set(lab) - sh; [g] = vf[w] - img
                    if gamma.get(x, g) != g or g in [gamma[y] for y in gamma if y != x]: ok = False; break
                    gamma[x] = g; beta[t2] = w; todo.append(t2)
            if ok and len(beta) == len(tri) and all({gamma[x] for x in tri[t]} == vf[beta[t]] for t in beta):
                return [beta[t] for t in range(len(tri))], [gamma[x] for x in range(len(gamma))]
    raise ValueError

D = load(sys.argv[1]); out = {}
for tag, tri, faces in (('ico', D['icoTri'], D['dodFaces']), ('dod', D['dodTri'], D['tiFaces'])):
    beta, gamma = solve(tri, faces)
    assert sorted(beta) == list(range(len(beta))) and sorted(gamma) == list(range(len(faces)))
    out[tag] = {'beta': beta, 'gamma': gamma}
    print(tag, 'beta', beta); print(tag, 'gamma', gamma)
json.dump(out, open(sys.argv[2], 'w'))
