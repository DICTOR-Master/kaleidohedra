"""Exact substitution of an algebraic member T0 into a polynomial in (gens, T): each coefficient (a polynomial in T) is reduced
modulo m, the minimal polynomial of T0, and read in K = Q(T0) = QQ.algebraic_field(CRootOf(m, k)) (whose generator is T0).
Avoids sympy's simplification of CRootOf powers, which produced zoo on the degree-40 7-IX polynomials."""
import sympy as sp
def toK(f, T, m, K, gens):
    Pf = sp.Poly(sp.expand(f), *gens, T)
    d = {}
    for mon, c in Pf.terms():
        d[mon[:-1]] = d.get(mon[:-1], 0) + c * T**mon[-1]
    out = {}
    for key, c in d.items():
        cr = sp.Poly(sp.rem(sp.expand(c), m, T), T)
        if not cr.is_zero: out[key] = K([K.dom.convert(x) for x in cr.all_coeffs()])
    return sp.Poly.from_dict(out, *gens, domain=K) if out else sp.Poly(0, *gens, domain=K)
