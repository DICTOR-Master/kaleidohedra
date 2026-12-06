# Exact counterexample to spectral inclusion for DICTO O (P = unit cube, H = its half x + y + z <= 3/2). With Claude (Anthropic).
# Claim: lambda1(H) < pi^2 = the smallest nonzero Neumann eigenvalue of the cube, and lambda1(H) > 0, so lambda1(H) is NOT an
# eigenvalue of the cube. Proof data checked here in exact arithmetic (sympy):
#  (1) u = cos(pi x) - cos(pi y) has mean 0 on H;  (2) its Rayleigh quotient on H is exactly pi^2;
#  (3) its normal derivative on the hexagon x + y + z = 3/2 is not identically 0 (value at the hexagon corner (1, 1/2, 0)).
# Then lambda1(H) = min Rayleigh quotient over mean-zero H^1(H) <= pi^2, and equality would make u a minimiser, hence a weak
# Neumann eigenfunction, forcing du/dn = 0 on the boundary, contradicting (3). So lambda1(H) < pi^2 strictly.
import sympy as sp                                # any Python with sympy (run with sympy 1.14)
x, y, z = sp.symbols('x y z', real=True)
u = sp.cos(sp.pi * x) - sp.cos(sp.pi * y)
g2 = sum(sp.diff(u, s) ** 2 for s in (x, y, z))
def over_H(f):   # H = {0 <= x, y, z <= 1, x + y + z <= 3/2}, split so that every bound is linear
    h = sp.Rational(1, 2); t = sp.Rational(3, 2)
    a = sp.integrate(f, (z, 0, 1), (y, 0, h - x), (x, 0, h))
    b = sp.integrate(f, (z, 0, t - x - y), (y, h - x, 1), (x, 0, h))
    c = sp.integrate(f, (z, 0, t - x - y), (y, 0, t - x), (x, h, 1))
    return sp.simplify(a + b + c)
vol, mean, K, M = over_H(sp.Integer(1)), over_H(u), over_H(g2), over_H(u ** 2)
n = sp.Matrix([1, 1, 1]) / sp.sqrt(3); dn = (sp.Matrix([sp.diff(u, s) for s in (x, y, z)]).T * n)[0]
dn_corner = sp.simplify(dn.subs({x: 1, y: sp.Rational(1, 2), z: 0}))
rq = sp.simplify(K / M)
print('volume of H =', vol, '(must be 1/2)'); print('mean of u on H: integral =', mean)
print('integral |grad u|^2 =', K, '; integral u^2 =', M, '; Rayleigh quotient =', rq)
print('du/dn at hexagon corner (1, 1/2, 0) =', dn_corner)
ok = vol == sp.Rational(1, 2) and mean == 0 and sp.simplify(rq - sp.pi ** 2) == 0 and dn_corner != 0
print('PROVED (with the argument in the header): 0 < lambda1(H) < pi^2, so lambda1(H) is not a Neumann eigenvalue of the cube' if ok else 'not proved')
print('FINAL ok' if ok else 'FINAL FAIL')
