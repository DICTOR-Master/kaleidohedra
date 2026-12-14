import sympy as sp, itertools
r5=sp.sqrt(5); ph=(1+r5)/2
V=[(0,1,ph),(0,-1,ph),(1,ph,0),(-1,ph,0),(ph,0,1),(ph,0,-1)]
C=[(s,k) for k in range(6) for s in (1,-1)]
def P(c): s,k=c; return sp.Matrix(V[k])*s
def d2(a,b): return sp.expand(((P(a)-P(b)).T*(P(a)-P(b)))[0])
F=[t for t in itertools.combinations(C,3) if all(sp.simplify(d2(a,b)-4)==0 for a,b in itertools.combinations(t,2))]
assert len(F)==20 and all(len({k for _,k in t})==3 for t in F)
lines=[]
for n,t in enumerate(F):
    for a,b in itertools.combinations(t,2):
        e=d2(a,b)  # as polynomial in r5 with r5^2 replaced: rebuild symbolically
        q=sp.symbols('q'); vv=lambda c: [x.subs(r5,q) for x in P(c)]
        poly=sp.expand(sum((x-y)**2 for x,y in zip(vv(a),vv(b))))
        coef=sp.Poly(poly,q).coeff_monomial(q**2)
        lines.append((n,a,b,coef))
def cs(c):
    s,k=c; return f"{'' if s==1 else '-'}v {k}"
out=[]
for n,a,b,coef in lines:
    out.append(f"theorem ico_edge_{n}_{a[1]}{'p' if a[0]==1 else 'm'}_{b[1]}{'p' if b[0]==1 else 'm'} : d2 ({cs(a)}) ({cs(b)}) = 4 := by\n  simp only [d2, v, φ]; simp; linear_combination ({sp.nsimplify(coef)}) * hs")
open('/tmp/hnet/ico_edges.lean','w').write("\n".join(out)+"\n")
print(len(F), "faces;", len(out), "edge facts")
print("faces:", [[(s,k) for s,k in t] for t in F])
