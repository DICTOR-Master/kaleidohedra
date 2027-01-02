# Per-cone forms: theta_W(planeV x y) = alpha x + beta y (raw), H_W(planeV (a,b) (c,d)) as a quadratic form in a, b, c, d.
import sys, json
exec(open('cusp_explore.py').read().split("phi2 = (F(1), F(1))")[0].replace("import sys, random", "import sys, random, math"))
def thraw(j, v):
    k = kappa(PB[j]); kk = cross(k, tuple(kc(x) for x in k)); m = tuple((x[1], F(0)) for x in kk)
    return dot(cross(beta(PB[j], v), m), tuple(kc(x) for x in k))
phi2 = (F(1), F(1))
def pv(a, b, c, d):
    x = (F(a), F(b)); y = (F(c), F(d)); return (x, y, ksc(-1, km(phi2, x)))
out = {}
for j in midI:
    al = thraw(j, pv(1, 0, 0, 0)); be = thraw(j, pv(0, 0, 1, 0))
    H = lambda *z: sum(Tvec(PB[j], pv(*z)))
    E = [[0]*4 for _ in range(4)]
    basis = [(1,0,0,0),(0,1,0,0),(0,0,1,0),(0,0,0,1)]
    for p in range(4):
        E[p][p] = H(*basis[p])
    q = {}
    for p in range(4):
        for r in range(p+1, 4):
            z = tuple(basis[p][k] + basis[r][k] for k in range(4)); q[(p, r)] = H(*z) - E[p][p] - E[r][r]
    coef = [int(E[0][0]), int(E[1][1]), int(E[2][2]), int(E[3][3])] + [int(q[k]) for k in sorted(q)]
    out[j] = {'alpha': [int(al[0]), int(al[1])], 'beta': [int(be[0]), int(be[1])], 'H': coef}
json.dump(out, open('coneforms.json', 'w'))
print(out[0])
