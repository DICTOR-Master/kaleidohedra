"""DICTO 14 Dec 2026, reading A: a skin on the truncated icosahedron (TI) whose outside is a truncated octahedron (TO).
Step 1 (exact, sympy over Q(sqrt5)): the TI in the cube frame (pyritohedral symmetry Th shared with the TO), the face
orbits under Th, the sizes k of TO(k) = {|x|,|y|,|z| <= 2k, |x|+|y|+|z| <= 3k} that contain the TI, and for each TI face
the TO faces that its cone from the centre reaches (the outer end of a radial piece)."""
import itertools, sympy as sp
r5 = sp.sqrt(5); f = (1 + r5) / 2
def S(e): return sp.nsimplify(sp.simplify(e), [r5])
def evenperms(p):
    return [p, (p[1], p[2], p[0]), (p[2], p[0], p[1])]
def signs(p):
    out = set()
    for s in itertools.product([1, -1], repeat=3):
        out.add(tuple(S(a * b) for a, b in zip(s, p)))
    return out
V = set()
for base in [(0, 1, 3 * f), (1, 2 + f, 2 * f), (f, 2, 2 * f + 1)]:
    for q in evenperms(base):
        V |= signs(q)
V = sorted(V, key=lambda v: [float(c) for c in v]); assert len(V) == 60
d2 = lambda a, b: S(sum((x - y) ** 2 for x, y in zip(a, b)))
assert min(S(d2(a, b)) for a, b in itertools.combinations(V, 2)) == 4      # edge 2
# face normals: pentagons on icosahedron corners, hexagons on dodecahedron corners
P = set();  [P.update(signs(q)) for q in evenperms((0, 1, f)) + evenperms((0, f, 1))]
H = set(signs((1, 1, 1)));  [H.update(signs(q)) for q in evenperms((0, 1 / f, f)) + evenperms((0, f, 1 / f))]
def face(n):
    h = max(S(sum(a * b for a, b in zip(n, v))) for v in V)
    return h, [v for v in V if S(sum(a * b for a, b in zip(n, v)) - h) == 0]
def pick(cands, m):
    return {n for n in cands if len(face(n)[1]) == m}
P, H = pick(P, 5), pick(H, 6); assert len(P) == 12 and len(H) == 20, (len(P), len(H))
faces = []
for kind, N in [('pent', P), ('hex', H)]:
    for n in N:
        h, vs = face(n); assert len(vs) == (5 if kind == 'pent' else 6)
        faces.append(dict(kind=kind, n=tuple(S(c) for c in n), h=h, vs=vs))
assert len(faces) == 32
# Th orbits: rotations = cyclic perms with even sign changes, plus the inversion
def th(v):
    out = set()
    for q in evenperms(v):
        for s in itertools.product([1, -1], repeat=3):
            out.add(tuple(S(a * b) for a, b in zip(s, q)))
    return out
for F in faces:
    nn = F['n']
    if F['kind'] == 'hex' and all(abs(c) == 1 for c in nn): F['orbit'] = 'H8 (body diagonal)'
    elif F['kind'] == 'hex': F['orbit'] = 'H12'
    else: F['orbit'] = 'P12'
from collections import Counter
print('orbits', Counter(F['orbit'] for F in faces))
# TO(k) containing the TI
ksq = max(S(max(abs(c) for c in v) / 2) for v in V)
khx = max(S(sum(abs(c) for c in v) / 3) for v in V)
k0 = max(ksq, khx, key=float)
print('k needed by squares', ksq, float(ksq), '; by hexagons', khx, float(khx), '; k_min', k0, float(k0))
for name, kk in [('squares', ksq), ('hexagons', khx)]:
    touch = [v for v in V if (S(max(abs(c) for c in v) / 2) == kk if name == 'squares' else S(sum(abs(c) for c in v) / 3) == kk)]
    print(' touching the TO', name, 'plane at k = %s:' % name, len(touch), 'TI corners')
# TO face planes (normal, rhs factor): x_i = +-2k, +-x+-y+-z = 3k
TOP = [(tuple(s if j == i else 0 for j in range(3)), 2, 'sq') for i in range(3) for s in (1, -1)]
TOP += [(s, 3, 'hx') for s in itertools.product([1, -1], repeat=3)]
def radial(v, k):
    """scale t with t*v on the TO surface; the TO faces hit"""
    ts = [(S(c * k / sum(a * b for a, b in zip(n, v))), n, typ) for n, c, typ in TOP if S(sum(a * b for a, b in zip(n, v))) > 0]
    t = min((x[0] for x in ts), key=float)
    return t, [(n, typ) for (x, n, typ) in ts if S(x - t) == 0]
for kname, k in [('k_min', k0)]:
    print('\nradial outer ends at', kname)
    seen = {}
    for F in faces:
        hits = set()
        for v in F['vs']:
            t, fs = radial(v, k)
            hits |= {typ + str(n) for n, typ in fs}
        # centre of the face too
        c = tuple(S(sum(v[i] for v in F['vs']) / len(F['vs'])) for i in range(3))
        t, fs = radial(c, k)
        key = F['orbit']
        seen.setdefault(key, []).append((len(hits), sorted({h[:2] for h in hits}), fs[0][1]))
    for key, L in seen.items():
        print(' ', key, Counter((a, tuple(b), c) for a, b, c in L))

# ---- step 1b: the body-centred packing at k = phi^2 (exact)
k = k0; assert S(k - f ** 2) == 0
H8 = [F for F in faces if F['orbit'].startswith('H8')]
for F in H8:                                   # each diagonal hexagon lies in the TO hexagon plane of its direction
    n = F['n']; assert all(S(sum(a * b for a, b in zip(n, v)) - 3 * k) == 0 for v in F['vs'])
# the neighbour cell across the hexagon x+y+z = 3k is centred at (2k,2k,2k); its TI is the translate; same hexagon?
F = [F for F in H8 if F['n'] == (1, 1, 1)][0]
G = [G for G in H8 if G['n'] == (-1, -1, -1)][0]
moved = {tuple(S(c + 2 * k) for c in v) for v in G['vs']}
shared = moved == set(F['vs']); print('neighbour TI across a TO hexagon shares the whole hexagon:', shared)
# the eight neighbours: all body diagonals by symmetry; neighbours across squares (4k,0,0): gap between TIs
mx = max(v[0] for v in V); print('gap between TIs across a TO square: 4k - 2*max x =', S(4 * k - 2 * mx), float(4 * k - 2 * mx))
VTO = S(32 * k ** 3)
# TI volume by cones over the 32 faces (h * area / 3); face area by fan from the face centre
def area(vs, n):
    c = [sum(v[i] for v in vs) / len(vs) for i in range(3)]
    import math
    nn = sp.sqrt(sum(x * x for x in n)); u = [x / nn for x in n]
    # order corners by angle in the plane
    e1 = [vs[0][i] - c[i] for i in range(3)]; e2 = [u[1] * e1[2] - u[2] * e1[1], u[2] * e1[0] - u[0] * e1[2], u[0] * e1[1] - u[1] * e1[0]]
    ang = lambda v: math.atan2(float(sum((v[i] - c[i]) * e2[i] for i in range(3))), float(sum((v[i] - c[i]) * e1[i] for i in range(3))))
    o = sorted(vs, key=ang); A = 0
    for a, b in zip(o, o[1:] + o[:1]):
        p = [a[i] - c[i] for i in range(3)]; q = [b[i] - c[i] for i in range(3)]
        cr = [p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]]
        A += sum(cr[i] * u[i] for i in range(3)) / 2
    return S(A)
VTI = S(sum(S(F['h'] / sp.sqrt(sum(x * x for x in F['n'])) * area(F['vs'], F['n']) / 3) for F in faces))
print('V(TO) =', VTO, '; V(TI) =', VTI, float(VTI), '(check 250 + 86*sqrt5:', S(VTI - 250 - 86 * r5) == 0, ')')
print('skin per cell V(TO) - V(TI) =', S(VTO - VTI), float(VTO - VTI), '; TI fraction', float(VTI / VTO))
# rotation between the TI hexagon and the TO hexagon in the same plane
c = (k, k, k); a = [x - y for x, y in zip(F['vs'][0], c)]
best = min(sp.acos(S(sum(p * q for p, q in zip(a, [x - y for x, y in zip(t, c)])) / (2 * k * sp.sqrt(2)))) for t in
           [(0, k, 2 * k), (0, 2 * k, k), (k, 0, 2 * k), (2 * k, 0, k), (k, 2 * k, 0), (2 * k, k, 0)])
print('TI hexagon turned against the TO hexagon by', float(best * 180 / sp.pi), 'deg (edges: TI 2, TO', S(k * sp.sqrt(2)), ')')
ok = shared and S(k0 - f ** 2) == 0 and S(VTO - VTI - 38 - 42 * r5) == 0 and S(VTI - 250 - 86 * r5) == 0
print('FINAL ok' if ok else 'FINAL FAIL: a step-1 check failed')
