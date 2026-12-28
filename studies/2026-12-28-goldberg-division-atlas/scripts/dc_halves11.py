"""Division completeness (29 Dec 2026), 8-XXXVI second reading ("1/2 of the 11-faced space-filler"): every half of 16-I by a
plane through its centre whose normal a symmetry reverses (normal n = (0, 1, t), 0 <= t <= 1, up to symmetry), and the half's OWN
symmetries. Claim checked: every isometry of every such half is a symmetry of 16-I that fixes n.
Strata of t: the values where the plane meets a vertex of 16-I, and the open intervals between them. At each special value the
check is direct. On each open interval the vertices of the half are rational functions of t; for each combinatorial automorphism
of the half other than those induced by 16-I, the conditions "all squared distances preserved" are polynomial equations in t, and
the script counts the real roots of their greatest common divisor in the interval exactly (Sturm sequences, sympy count_roots).
Combinatorial automorphisms: backtracking on the edge graph with the faces preserved. With Claude (Anthropic)."""
import sympy as sp
from dc_lib import *
F, V, E = parent('P16'); t = sp.symbols('t')
def auts(faces, vs):
    idx = {v: i for i, v in enumerate(vs)}; n = len(vs)
    FS = {frozenset(idx[v] for v in f) for f in faces}; adj = [set() for _ in range(n)]
    for f in faces:
        for i in range(len(f)): a, b = idx[f[i]], idx[f[(i + 1) % len(f)]]; adj[a].add(b); adj[b].add(a)
    inv = [(len(adj[i]), tuple(sorted(len(f) for f in FS if i in f))) for i in range(n)]; out = []
    def rec(perm):
        i = len(perm)
        if i == n:
            if {frozenset(perm[x] for x in f) for f in FS} == FS: out.append(tuple(perm))
            return
        for j in range(n):
            if j in perm or inv[j] != inv[i]: continue
            if all((perm[k] in adj[j]) == (k in adj[i]) for k in range(i)): rec(perm + [j])
    rec([]); return out
def d2(a, b): return sum((x - y) ** 2 for x, y in zip(a, b))
def from_td(vs, p): return any(all(act(g, vs[i]) == vs[p[i]] for i in range(len(vs))) for g in TD)
breaks = sorted({Fr(-v[1], v[2]) for v in V if v[2] != 0 and 0 <= Fr(-v[1], v[2]) <= 1} | {Fr(0), Fr(1)})
print('special values of t:', [str(b) for b in breaks]); ok = True
for b in breaks:
    n = (Fr(0), Fr(1), b); A = clip(F, n); vs = sorted({v for f in A for v in f}); au = auts(A, vs)
    iso = [p for p in au if all(d2(vs[i], vs[j]) == d2(vs[p[i]], vs[p[j]]) for i in range(len(vs)) for j in range(i))]
    good = all(from_td(vs, p) for p in iso); ok &= good
    print(f't = {b}: {signature(A)}; combinatorial automorphisms {len(au)}, isometries {len(iso)}, all of them symmetries of 16-I: {good}')
for a, b in zip(breaks, breaks[1:]):
    m = (a + b) / 2; n = (Fr(0), Fr(1), m); A = clip(F, n); vs = sorted({v for f in A for v in f}); au = auts(A, vs); sym = []
    for v in vs:
        if v in V: sym.append(tuple(sp.Rational(x) for x in v)); continue
        e = [(p, q) for (p, q) in E if sgn(dot(n, p)) * sgn(dot(n, q)) < 0 and all(c == 0 for c in cross(sub(v, p), sub(q, p)))]
        assert len(e) == 1; p, q = e[0]; lam = sp.Rational(p[1]) + t * sp.Rational(p[2]); mu = sp.Rational(q[1]) + t * sp.Rational(q[2])
        pt = tuple(sp.Rational(p[k]) + (sp.Rational(q[k]) - sp.Rational(p[k])) * lam / (lam - mu) for k in range(3))
        assert all(sp.simplify(pt[k].subs(t, sp.Rational(m)) - sp.Rational(v[k])) == 0 for k in range(3)); sym.append(pt)
    extra = [p for p in au if not from_td(vs, p)]; roots = 0
    for p in extra:
        g = sp.Poly(0, t)
        for i in range(len(vs)):
            for j in range(i):
                num = sp.numer(sp.together(d2(sym[i], sym[j]) - d2(sym[p[i]], sym[p[j]]))); g = sp.gcd(g, sp.Poly(num, t))
        assert not g.is_zero
        roots += 0 if g.degree() == 0 else g.count_roots(sp.Rational(a), sp.Rational(b)) - sum(g.eval(sp.Rational(x)) == 0 for x in (a, b))
    ok &= roots == 0
    print(f'{a} < t < {b}: {signature(A)}; combinatorial automorphisms {len(au)}, not induced by 16-I: {len(extra)}; values of t in the interval where one of these is an isometry: {roots}')
print('FINAL ok: every isometry of every such half of 16-I is a symmetry of 16-I' if ok else 'FINAL: look above')
