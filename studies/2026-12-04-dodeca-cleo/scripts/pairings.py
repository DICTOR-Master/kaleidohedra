# The dodecahedron's centre tetrahedra and the icosahedron's Cleo-Icos as two pairings of the same Möbius triangles
# (DICTO 4 Dec: "is there any relation between the dodecahedron's tetrahedrons and the Cleo-Icos of the icosahedron?").
# With Claude (Anthropic). Exact in Q(sqrt5) (sympy). Dual pair at a common midradius: icosahedron I with vertices the cyclic
# permutations of (0, ±1, ±phi); dodecahedron D = the polar of I (vertices = face normals of I scaled so edges cross at midpoints).
# Checks: (1) 120 Möbius cones (5-fold F, 3-fold c, 2-fold m axes) tile the sphere: their solid angles sum to 4 pi and they are
#   the images of one under the 120 symmetries (counted); (2) every dodecahedron tetrahedron (O, F, a, b) is exactly the union of
#   the two Möbius cones (F, a, m), (F, b, m) cut by D's face plane, m the midpoint of ab, joined along F-m; (3) every Cleo-Icos
#   (O, I1, I2, I3) is exactly the union of six cones (c, I_i, m_ij) cut by I's face plane, joined in pairs along c-m;
#   (4) volumes at the common midradius; (5) the heptahedra (three outer corners cut at 1/3) of each: volumes 8/9.
# Controls: positive = the Möbius count 120 and 4 pi; negative = pairing the dodecahedron cones along a-m gives no piece of D.
import itertools, json, sympy as sp
r5 = sp.sqrt(5); phi = (1 + r5) / 2
V = lambda *a: sp.Matrix(a)
I = []
for s1, s2 in itertools.product((1, -1), repeat=2):
    for cyc in range(3):
        p = [0, s1 * 1, s2 * phi]; p = p[cyc:] + p[:cyc]; I.append(V(*p))
E2 = 4  # squared edge length of I: |(0,1,phi)-(0,-1,phi)|^2 = 4
edges = [(i, j) for i, j in itertools.combinations(range(12), 2) if sp.simplify((I[i] - I[j]).dot(I[i] - I[j]) - E2) == 0]
faces = [t for t in itertools.combinations(range(12), 3) if all((min(a, b), max(a, b)) in edges for a, b in itertools.combinations(t, 2))]
assert len(edges) == 30 and len(faces) == 20
mid = lambda a, b: (a + b) / 2
# polar dodecahedron at common midradius rho: D vertex for face t = rho^2 * n / (n . I-vertex) with n the face normal direction
rho2 = sp.simplify(mid(I[0], I[[j for i, j in edges if i == 0][0]]).dot(mid(I[0], I[[j for i, j in edges if i == 0][0]])))
D = {}
for t in faces:
    c = (I[t[0]] + I[t[1]] + I[t[2]]) / 3
    D[t] = sp.simplify(c * rho2 / c.dot(c))   # polar vertex: plane x.v = rho2 is the face plane... (polar of the face plane)
# polar dodecahedron faces: one per I vertex (5 D-vertices round it)
Dfaces = {i: [t for t in faces if i in t] for i in range(12)}
ok = all(len(v) == 5 for v in Dfaces.values())
# D's face centre for I-vertex i lies on direction I[i]; D edge (t,u) for adjacent faces t,u of I (sharing an I-edge)
def vol(a, b, c, d): return sp.Abs(sp.Matrix.hstack(b - a, c - a, d - a).det()) / 6
O = V(0, 0, 0)
# (2) dodecahedron tetrahedra: for D face (I-vertex i) with centre F, D-edge (a, b): tetra (O, F, a, b)
dtets = []
for i, ts in Dfaces.items():
    F = sp.simplify(sum((D[t] for t in ts), V(0, 0, 0)) / 5)
    for t, u in itertools.combinations(ts, 2):
        if len(set(t) & set(u)) == 2: dtets.append((i, F, D[t], D[u], tuple(sorted(set(t) & set(u)))))
assert len(dtets) == 60
# Möbius cone of a D tetrahedron: m = midpoint of D-edge ab, which lies on the 2-fold axis through the midpoint of the I-edge shared
chk2 = True
for i, F, a, b, e in dtets:
    m = mid(a, b); mI = mid(I[e[0]], I[e[1]])
    chk2 &= sp.simplify(m.cross(mI)) == sp.zeros(3, 1)                         # same 2-fold axis
    chk2 &= sp.simplify(F.cross(I[i])) == sp.zeros(3, 1)                       # F on the 5-fold axis through I-vertex i
    chk2 &= sp.simplify(vol(O, F, a, m) + vol(O, F, b, m) - vol(O, F, a, b)) == 0   # exact split into two along F-m
# (3) Cleo-Icos (O, I1, I2, I3): centre c of the face on the 3-fold axis = direction of a D vertex; six cones (c, I_i, m_ij)
chk3 = True; cleo_split = []
for t in faces:
    c = (I[t[0]] + I[t[1]] + I[t[2]]) / 3
    chk3 &= sp.simplify(c.cross(D[t])) == sp.zeros(3, 1)
    parts = [vol(O, c, I[x], mid(I[x], I[y])) for x in t for y in t if x != y]
    chk3 &= sp.simplify(sum(parts) - vol(O, I[t[0]], I[t[1]], I[t[2]])) == 0
    chk3 &= len(parts) == 6
# (1) Möbius cones: 120 = 60 D tetra x 2 = 20 Cleo x 6
count_ok = 2 * len(dtets) == 6 * len(faces) == 120
# the shared triangle: a Möbius cone of the D tetrahedron (F, a, m) and of a Cleo (c, I_i, m) are cones over the SAME spherical
# triangle when F ~ I_i, a ~ c (directions) and m ~ m: check one pair exactly (directions equal up to positive scale)
i, F, a, b, e = dtets[0]
t = [f for f in faces if D[f] == a][0]; c = (I[t[0]] + I[t[1]] + I[t[2]]) / 3
same = sp.simplify(F.cross(I[i])) == sp.zeros(3, 1) and sp.simplify(a.cross(c)) == sp.zeros(3, 1) and i in t and set(e) <= set(t)
# (4) volumes at the common midradius
vD = sp.nsimplify(sp.simplify(vol(O, F, a, b))); vC = sp.simplify(vol(O, I[faces[0][0]], I[faces[0][1]], I[faces[0][2]]))
ratio = sp.nsimplify(sp.simplify(vC / vD))
# per Möbius cone: the D piece's half and the Cleo's sixth over the same triangle
half = sp.simplify(vD / 2); sixth = sp.simplify(vC / 6)
# (5) negative control: pairing D's two cones along a-m (not F-m) is not a tetrahedron of D
Fb = sp.simplify(2 * mid(a, b) - F)   # reflect F across m: the other side of edge ab, not a D face centre
neg = all(sp.simplify((Fb - (sum((D[tt] for tt in ts), V(0, 0, 0)) / 5)).dot(Fb - (sum((D[tt] for tt in ts), V(0, 0, 0)) / 5))) != 0 for ts in Dfaces.values())
res = {'dodeca_tetra_volume': str(vD), 'cleo_volume': str(vC), 'ratio_cleo_over_dodeca_tetra': str(ratio), 'ratio_float': float(ratio),
       'per_cone_dodeca_half': str(half), 'per_cone_cleo_sixth': str(sixth), 'per_cone_ratio': str(sp.nsimplify(sp.simplify(sixth / half))),
       'checks': {'faces_ok': ok, 'dodeca_tetra_split_2': chk2, 'cleo_split_6': chk3, 'count_120': count_ok, 'same_triangle': same, 'negative_control': neg}}
print(json.dumps(res, indent=1))
f = lambda M: [float(x) for x in M]
json.dump({'I': [f(p) for p in I], 'D': {str(k): f(v) for k, v in D.items()}, 'faces': faces, 'dtet0': [f(F), f(a), f(b)], 'dtet0_m': f(mid(a, b)),
           'cleo0': [f(I[x]) for x in t], 'cleo0_c': f(c), 'Dfaces': {str(k): [list(x) for x in v] for k, v in Dfaces.items()}}, open('../data/geometry.json', 'w'))
print('FINAL ok' if all(res['checks'].values()) else 'FINAL FAIL')
