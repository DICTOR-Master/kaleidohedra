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

class GB:
    """Groebner basis computed in the ring K[gens] (lex), no expression round trip; .exprs, .polys, .is_zero_dimensional as sympy's"""
    def __init__(self, polys, gens, K):
        from sympy.polys.rings import ring
        from sympy.polys.orderings import lex
        from sympy.polys.groebnertools import groebner as _gb
        R, *_ = ring([str(g) for g in gens], K, lex)
        F = [R.from_dict(dict(p.as_dict(native=True)) if hasattr(p, 'as_dict') else p) for p in polys]
        F = [f for f in F if f != 0]
        Gl = _gb(F, R)
        self.ring, self.gens, self.K = R, gens, K
        self.polys = [sp.Poly.from_dict(dict(g.items()), *gens, domain=K) for g in Gl]
        self.exprs = [1] if len(Gl) == 1 and Gl[0].is_ground else [p.as_expr() for p in self.polys]
        n = len(gens)
        pure = set()
        for g in Gl:
            lm = g.LM
            nz = [i for i in range(n) if lm[i] > 0]
            if len(nz) == 1: pure.add(nz[0])
        self.is_zero_dimensional = len(pure) == n
