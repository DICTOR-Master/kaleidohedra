# 8-XXX worked from Goldberg's drawing (1977, p. 334), exact.
# Purpose: build the piece read from the drawing (faces 3113-(12), 18 edges, triangles at both ends,
# full bottom edge, middle strips on the lower-right and right faces, small triangle on the upper-right face)
# and test whether it fills space, with controls that must fail.
# Regular hexagon, side 1, vertex up: T(0,1) UR(c,1/2) LR(c,-1/2) B(0,-1); axis x; half-column y >= 0.
# Piece P(L,z9) = {0<=x<=L, y>=0, inside hexagon, z <= f(x)}, f(x) = min(m(x-L/4), m(3L/4-x)), m = -4 z9/L.
import sympy as sp, itertools, random
from sympy import sqrt, Rational as R
c = sqrt(3)/2
def halfspaces(L, z9, z1=None):
    m = -4*z9/L
    H = [((-1,0,0),0), ((1,0,0),L), ((0,-1,0),0), ((0,1,0),c),
         ((0,1/sqrt(3),1),1), ((0,1/sqrt(3),-1),1)]            # y<=c, y/sqrt3 + z <= 1 (TR), y/sqrt3 - z <= 1 (BR)
    if z1 is None:
        H += [((-m,0,1), -m*L/4), ((m,0,1), 3*m*L/4)]          # z <= m(x-L/4), z <= m(3L/4-x)
    else:   # control: ridge height z1 different from -z9 (planes through P9,P10 and the ridge)
        k = (z1 - z9)/(L/2)
        H += [((-k,0,1), z9), ((k,0,1), z9 + k*L)]
    return [(sp.Matrix(n), sp.nsimplify(b)) for n,b in H]
def vertices(H):
    V = set()
    for (n1,b1),(n2,b2),(n3,b3) in itertools.combinations(H,3):
        M = sp.Matrix.hstack(n1,n2,n3).T
        if M.det() == 0: continue
        p = M.LUsolve(sp.Matrix([b1,b2,b3])); p = sp.Matrix([sp.nsimplify(sp.simplify(e)) for e in p])
        if all(sp.simplify((n.T*p)[0] - b) <= 0 for n,b in H): V.add(tuple(p))
    return [sp.Matrix(v) for v in V]
def faces(H, V):
    F = []
    for n,b in H:
        on = [v for v in V if sp.simplify((n.T*v)[0]-b) == 0]
        if len(on) >= 3: F.append(len(on))
    return sorted(F)
def volume(V):
    import scipy.spatial as ss
    return ss.ConvexHull([[float(e) for e in v] for v in V]).volume
L, z9 = R(4), R(-3,4)          # member used for the check (the drawing's ratio (L-2x3)/(L-2x11) = 1/5 gives z9 = -3/4)
H = halfspaces(L, z9); V = vertices(H); F = faces(H, V)
E = sum(F)//2
print("corners", len(V), "edges", E, "faces", F, "Euler", len(V)-E+len(F))
tri,quad,pent,hexa = (F.count(k) for k in (3,4,5,6))
print("face-vertex formula", f"{tri}{quad}{pent}{hexa}-({len(V)})", "Goldberg: 3113-(12), 18 edges")
vol = volume(V); col = float(3*sqrt(3)/2*L)
print("volume / (hexagonal prism of length L) =", round(vol/col, 12))
# tiling of the half-column y>=0: P + jL and P' + jL, P' = mirror z -> -z of P moved by L/2
f = lambda x, L, z9: min(-4*z9/L*(x-L/4), -4*z9/L*(3*L/4-x))
def fper(x, L, z9): return f(x % L, L, z9)
def check(L, z9, z1=None, N=20000):
    Lf, zf = float(L), float(z9); bad = 0; random.seed(1)
    Hn = halfspaces(L, z9, z1); Hn = [([float(e) for e in n], float(b)) for n,b in Hn]
    def inP(p, eps=1e-9): return all(n[0]*p[0]+n[1]*p[1]+n[2]*p[2] <= b + eps for n,b in Hn)
    for _ in range(N):
        x = random.uniform(-2*Lf, 2*Lf); y = random.uniform(0, 0.866); z = random.uniform(-1, 1)
        if y/3**.5 + abs(z) > 1: continue
        cnt = 0
        for j in range(-4, 5):
            if inP((x - j*Lf, y, z), -1e-9): cnt += 1                     # P + jL (strict interior)
            if inP((x - j*Lf - Lf/2, y, -z), -1e-9): cnt += 1             # P' + jL
        near = any(inP((x - j*Lf - s, y, sg*z), 1e-6) and not inP((x - j*Lf - s, y, sg*z), -1e-6)
                   for j in range(-4,5) for s,sg in ((0,1),(Lf/2,-1)))
        if cnt != 1 and not near: bad += 1
    return bad
res = [len(V)==12, E==18, F==[3,3,3,4,5,6,6,6], abs(vol/col-0.25)<1e-12]
b0 = check(L, z9); res.append(b0==0)
print("tiling test, member L=4, z9=-3/4: points covered other than once:", b0)
for LL, zz in [(R(2), R(-3,5)), (R(7), R(-9,10)), (R(3), R(-51,100))]:
    b = check(LL, zz, N=8000); res.append(b==0)
    print(f"tiling test, member L={LL}, z9={zz}:", b)
for zz1 in (R(9,10), R(6,10)):
    b = check(L, z9, z1=zz1, N=8000); res.append(b>0)
    print(f"CONTROL ridge z1={zz1} != -z9 (must fail):", b)
x, Ls, zs = sp.symbols('x L z9', real=True)
m = -4*zs/Ls
left  = m*(x - Ls/4)          # f on [0, L/2]
right = m*(3*Ls/4 - x)        # f on [L/2, L]
ok = sp.simplify(right.subs(x, x + Ls/2) + left) == 0 and sp.simplify(left.subs(x, x - Ls/2) + right) == 0
print("triangle-wave identity f(x+L/2) = -f(x) (exact, symbolic L, z9):", ok)
res.append(ok)
print("FINAL ok" if all(res) else "FINAL FAIL", res)
