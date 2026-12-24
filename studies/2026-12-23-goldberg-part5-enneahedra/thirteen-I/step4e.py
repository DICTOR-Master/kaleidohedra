# Step 4e: shifts on the diagonal segment v = (u, h - u) (h = half lattice diagonal), u in [1.22, 1.31], where every
# tile's break points match P's ((a) direct, (b) with z-flip). Impose the cell congruences as equalities, solve the
# overlay LP, sample the family, build the cell over P and count faces/edges/vertices against 13 / 32 / 21.
import numpy as np, math, sys, json, itertools
from collections import Counter
from scipy.spatial import ConvexHull
from scipy.linalg import null_space
from scipy.optimize import linprog
from shapely.geometry import Polygon, Point
import congruent as C
from overlay import solve
import step4d as D
h=abs(C.a[0]); P=C.P
def run(v, nsamp=300, rng=np.random.default_rng(1)):
    up=[T+v for T in D.near]; below=[T-v for T in D.near]
    tP=D.vset(P,up); bP=D.vset(P,below)
    match=[]
    for k,gs in D.reps.items():
        for R,t in gs:
            Q=P@R.T+t; tQ=D.vset(Q,up); bQ=D.vset(Q,below)
            gt={tuple(np.round(R@np.array(p)+t,5)) for p in tP}; gb={tuple(np.round(R@np.array(p)+t,5)) for p in bP}
            if D.same(gt,tQ) and D.same(gb,bQ): match.append((R,t,'a')); break
            if D.same(gt,bQ) and D.same(gb,tQ): match.append((R,t,'b')); break
    if len(match)<4: return None
    def extra(cls,cid,pts,n):
        rows=[]
        def F(p):
            c=cls(p); return cid.get(c)
        for R,t,case in match:
            g=lambda p: R@np.asarray(p)+t
            terms=[]
            if case=='a':
                for p in tP: terms.append([(F(g(p)),1),(F(p),-1)])
                for p in bP: terms.append([(F(g(p)+v),1),(F(np.asarray(p)+v),-1)])
            else:
                for p in bP: terms.append([(F(g(p)),1),(F(np.asarray(p)+v),1)])
                for p in tP: terms.append([(F(g(p)+v),1),(F(p),1)])
            if any(i is None for tm in terms for i,_ in tm): return [np.ones(n+2)]   # unmatched: force infeasible
            base=terms[0]
            for tm in terms[1:]:
                row=np.zeros(n+2)
                for i,c in tm: row[i]+=c
                for i,c in base: row[i]-=c
                rows.append(row)
        return rows
    out,(regions,RV,classes,cid,res,Aeq,Aub,pts)=solve(C.tiles,C.L,v,R=4.0,extra=extra)
    if not out['margin']: return dict(v=list(np.round(v,4)),margin=None)
    n=len(classes)
    def cls(p):
        c=C.Linv@np.asarray(p); c=c-np.floor(c+1e-9); return tuple(np.round(np.round(c,6)%1.0,6))
    top=[p for p in pts if Polygon(P).distance(Point(p))<1e-6]
    bot=[(q[0]-v[0],q[1]-v[1]) for q in pts if Polygon(P+v).distance(Point(q))<1e-6]
    N=null_space(Aeq[:, :n+1]); x0=res.x[:n+1]
    formulas=Counter(); examples={}
    for s in range(nsamp):
        x=x0+0.5*N@rng.normal(size=N.shape[1]) if s else x0
        if np.any(Aub[:, :n+1]@x > -1e-6): continue        # creases must stay strict
        def f(p):
            c=cls(p)
            if c in cid: return x[cid[c]]
            for (i,j,X),vs in zip(regions,RV):
                if X.buffer(1e-9).contains(Point(p)):
                    a,b,d=vs[0],vs[1],max(vs,key=lambda r: abs((vs[1][0]-vs[0][0])*(r[1]-vs[0][1])-(vs[1][1]-vs[0][1])*(r[0]-vs[0][0])))
                    M=np.array([[a[0],b[0],d[0]],[a[1],b[1],d[1]],[1,1,1]]); w=np.linalg.solve(M,[p[0],p[1],1])
                    return sum(wi*x[cid[cls(q)]] for wi,q in zip(w,(a,b,d)))
            raise KeyError(p)
        Hmin=max(f((p[0]+v[0],p[1]+v[1]))-f(p) for p in top+bot)
        for H in (Hmin+0.02, Hmin+0.2, Hmin+0.6, Hmin+1.5):
            V=[(p[0],p[1],f(p)) for p in top]+[(p[0],p[1],f((p[0]+v[0],p[1]+v[1]))-H) for p in bot]
            V=np.unique(np.round(np.array(V),9),axis=0)
            try: hull=ConvexHull(V)
            except Exception: continue
            planes={}
            for k,e in enumerate(np.round(hull.equations,6)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
            hv=set(hull.vertices); F=len(planes); Vn=len(hv)
            key=(F,Vn+F-2,Vn,tuple(sorted(Counter(len(s&hv) for s in planes.values()).items())))
            formulas[key]+=1; examples.setdefault(key,(s,round(H,3)))
    return dict(v=list(np.round(v,4)),margin=out['margin'],dim=out['equality_solution_dim'],
                formulas=[(list(k),c) for k,c in formulas.most_common(8)])
if __name__=='__main__':
    for u in (1.22,1.25,1.28,1.31):
        r=run(np.array([u,h-u]))
        print(json.dumps(r))
