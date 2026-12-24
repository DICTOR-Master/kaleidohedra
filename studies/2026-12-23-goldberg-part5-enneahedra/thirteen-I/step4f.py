# Step 4f: Goldberg's lateral faces: two rhombs, one hexagon (over the uncut base AE), two vanish. In the column model:
# top = bottom at every corner of P (no vertical edges), and top = bottom along the whole of BA and ED (the two
# vanishing faces). Linear in (f, H). Re-solve with these, sample, build, count.
import numpy as np, json, sys
from collections import Counter
from scipy.spatial import ConvexHull
from scipy.linalg import null_space
from scipy.optimize import linprog
from shapely.geometry import Polygon, Point, LineString
import congruent as C, step4e as E, step4d as D
from overlay import solve
h=abs(C.a[0]); P=C.P
def go(v, vanish=(1,3), nsamp=400, rng=np.random.default_rng(2)):
    # rebuild the congruence solve to get the system
    import types
    r=None
    up=[T+v for T in D.near]; below=[T-v for T in D.near]
    # reuse step4e internals by copying its run up to the LP
    src=open('step4e.py').read()
    out=E.run.__globals__
    # call solve with the same extra as step4e.run
    tP=D.vset(P,up); bP=D.vset(P,below); match=[]
    for k,gs in D.reps.items():
        for R,t in gs:
            Q=P@R.T+t; tQ=D.vset(Q,up); bQ=D.vset(Q,below)
            gt={tuple(np.round(R@np.array(p)+t,5)) for p in tP}; gb={tuple(np.round(R@np.array(p)+t,5)) for p in bP}
            if D.same(gt,tQ) and D.same(gb,bQ): match.append((R,t,'a')); break
            if D.same(gt,bQ) and D.same(gb,tQ): match.append((R,t,'b')); break
    if len(match)<4: return dict(v=list(v),note='no match')
    def extra(cls,cid,pts,n):
        rows=[]
        F=lambda p: cid.get(cls(p))
        for R,t,case in match:
            g=lambda p: R@np.asarray(p)+t; terms=[]
            if case=='a':
                for p in tP: terms.append([(F(g(p)),1),(F(p),-1)])
                for p in bP: terms.append([(F(g(p)+v),1),(F(np.asarray(p)+v),-1)])
            else:
                for p in bP: terms.append([(F(g(p)),1),(F(np.asarray(p)+v),1)])
                for p in tP: terms.append([(F(g(p)+v),1),(F(p),1)])
            if any(i is None for tm in terms for i,_ in tm): return [np.ones(n+2)]
            for tm in terms[1:]:
                row=np.zeros(n+2)
                for i,c in tm: row[i]+=c
                for i,c in terms[0]: row[i]-=c
                rows.append(row)
        return rows
    o,(regions,RV,classes,cid,res,Aeq,Aub,pts)=solve(C.tiles,C.L,v,R=4.0,extra=extra)
    n=len(classes)
    def cls(p):
        c=C.Linv@np.asarray(p); c=c-np.floor(c+1e-9); return tuple(np.round(np.round(c,6)%1.0,6))
    def lin(p):
        c=cls(p)
        if c in cid: return {cid[c]:1.0}
        for (i,j,X),vs in zip(regions,RV):
            if X.buffer(1e-9).contains(Point(p)):
                a,b=vs[0],vs[1]; d=max(vs,key=lambda r: abs((b[0]-a[0])*(r[1]-a[1])-(b[1]-a[1])*(r[0]-a[0])))
                M=np.array([[a[0],b[0],d[0]],[a[1],b[1],d[1]],[1,1,1]]); w=np.linalg.solve(M,[p[0],p[1],1]); out={}
                for wi,q in zip(w,(a,b,d)): out[cid[cls(q)]]=out.get(cid[cls(q)],0)+wi
                return out
        raise KeyError(p)
    top=[p for p in pts if Polygon(P).distance(Point(p))<1e-6]
    bot=[(q[0]-v[0],q[1]-v[1]) for q in pts if Polygon(P+v).distance(Point(q))<1e-6]
    # pinch rows: top(p) - bottom(p) = 0 with bottom(p) = f(p+v) - H; H is variable index n
    def pinch(p):
        row=np.zeros(n+2)
        for i,c in lin(p).items(): row[i]+=c
        for i,c in lin((p[0]+v[0],p[1]+v[1])).items(): row[i]-=c
        row[n]+=1; return row
    rows=[pinch(tuple(c)) for c in P]
    for e in vanish:
        seg=LineString([P[e],P[(e+1)%5]])
        for p in top+bot:
            if seg.distance(Point(p))<1e-6: rows.append(pinch(p))
    A2=np.vstack([Aeq]+rows); b2=np.zeros(len(A2))
    c=np.zeros(n+2); c[n+1]=-1
    bounds=[(-1,1)]*n+[(-10,10),(0,1)]
    r=linprog(c,A_ub=Aub,b_ub=np.zeros(len(Aub)),A_eq=A2,b_eq=b2,bounds=bounds,method='highs')
    if not r.success or r.x[n+1]<1e-7: return dict(v=list(np.round(v,4)),feasible=False)
    N=null_space(A2[:, :n+1]); x0=r.x[:n+1]
    forms=Counter(); ex={}
    for s in range(nsamp):
        x=x0+0.3*N@rng.normal(size=N.shape[1]) if s and N.shape[1] else x0
        if np.any(Aub[:, :n+1]@x > -1e-7): continue
        H=x[n]
        val=lambda p: sum(c*x[i] for i,c in lin(p).items())
        V=[(p[0],p[1],val(p)) for p in top]+[(p[0],p[1],val((p[0]+v[0],p[1]+v[1]))-H) for p in bot]
        V=np.unique(np.round(np.array(V),8),axis=0)
        try: hull=ConvexHull(V)
        except Exception: continue
        planes={}
        for k,e in enumerate(np.round(hull.equations,6)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
        hv=set(hull.vertices); F=len(planes); Vn=len(hv)
        key=(F,Vn+F-2,Vn,tuple(sorted(Counter(len(s&hv) for s in planes.values()).items())))
        forms[key]+=1; ex.setdefault(str(key),[float(t) for t in x])
    return dict(v=list(np.round(v,4)),feasible=True,dim=int(N.shape[1]),forms=[(list(k),c) for k,c in forms.most_common(6)],ex=ex)
if __name__=='__main__':
    res=[]
    for u in np.round(np.arange(1.22,1.32,0.01),3):
        for van in ((1,3),()):
            r=go(np.array([u,h-u]),van,nsamp=150); r['vanish']=list(van); res.append(r)
            print(json.dumps({k:r[k] for k in r if k!='ex'})[:700])
    json.dump(res,open('step4f.json','w'))
