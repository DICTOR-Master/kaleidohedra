"""DICTO 27 Dec 2026: is the chipless heptahedron (grey 8-faced half of Part III Fig. 11 with one small face left off) an
affine half of a prism? A half by a plane through an affine 2-fold axis: there is an affine half-turn g whose axis lies in the
cut plane, which maps the cut face onto itself, with S u gS a pentagonal prism of twice the volume. Given g's action in the
cut plane (an affine mirror of the cut polygon), g has ONE free number alpha (the -1 eigenspace is span(w, n + alpha*l);
the other component cancels). For each face plane pi_i of S whose trace in the cut plane is carried onto the trace of a face
plane pi_j, g(pi_i) = pi_j is linear in alpha. Every root alpha is then tested exactly as stated. Every face of S is tried as
the cut. Controls: the -s halves and the grey halves themselves must PASS (their own prism). FINAL ok = all controls pass."""
import sys, itertools, numpy as np; sys.argv=sys.argv[:1]+['/dev/null']
src=open('fig_halves.py').read(); exec(src[:src.index('ok = True; rows_out')])
from scipy.spatial import HalfspaceIntersection
def tv(Q): return Q[ConvexHull(Q).vertices]
def oplanes(Q):
    h=ConvexHull(Q); out=[]
    for eq in h.equations:
        e=eq/np.linalg.norm(eq[:3])
        if not any(np.allclose(e,m,atol=1e-7) for m in out): out.append(e)
    return out
def faceverts(Q,e): return Q[np.abs(Q@e[:3]+e[3])<1e-7]
def ppoly(C,n):
    c=C.mean(0); u=C[0]-c; u/=np.linalg.norm(u); v=np.cross(n,u); return C[np.argsort(np.arctan2((C-c)@v,(C-c)@u))]
def prism_test(U):
    N=[]
    for eq in ConvexHull(U).equations:
        e=eq/np.linalg.norm(eq[:3])
        if not any(np.allclose(e,m,atol=1e-5) for m in N): N.append(e)
    N=[e[:3] for e in N]
    if len(N)!=7: return False
    for i,j in itertools.combinations(range(7),2):
        if abs(abs(N[i]@N[j])-1)<1e-7:
            rest=np.array([N[k] for k in range(7) if k not in (i,j)])
            if np.linalg.svd(rest)[1][-1]<1e-7: return True
    return False
def tests(S):
    S=tv(S); vol=ConvexHull(S).volume; PL=oplanes(S); found=[]
    for cut in PL:
        n=cut[:3]; C=ppoly(faceverts(S,cut),n); m=len(C); c0=C.mean(0)
        e1=C[1]-C[0]; e1/=np.linalg.norm(e1); e2=np.cross(n,e1)
        X2=np.c_[(C-c0)@e1,(C-c0)@e2]
        for r in range(m):
            perm=[(r-i)%m for i in range(m)]
            A=np.c_[X2,np.ones(m)]; sol=np.linalg.lstsq(A,X2[perm],rcond=None)[0]
            if np.abs(A@sol-X2[perm]).max()>1e-7: continue
            L2=sol[:2].T; tr=sol[2]
            ev,evec=np.linalg.eig(L2)
            if not np.allclose(sorted(ev.real),[-1,1],atol=1e-7): continue
            ax=evec[:,np.argmax(ev.real)].real; rf=evec[:,np.argmin(ev.real)].real
            la=ax[0]*e1+ax[1]*e2; lw=rf[0]*e1+rf[1]*e2
            q0=np.linalg.lstsq(np.eye(2)-L2,tr,rcond=None)[0]; p0=c0+q0[0]*e1+q0[1]*e2   # fixed point in plane
            def G(al):
                B=np.c_[la,lw,n+al*la]; M=B@np.diag([1,-1,-1])@np.linalg.inv(B); return lambda P:(np.atleast_2d(P)-p0)@M.T+p0
            # linear equations in alpha: for plane i and j, a point x on pi_i off the cut plane maps into pi_j
            Binv=np.linalg.inv(np.c_[la,lw,n])
            alphas=set()
            others=[e for e in PL if not np.allclose(e,cut)]
            for ei in others:
                F=faceverts(S,ei); off=F[np.abs(F@n+cut[3])>1e-7]
                if len(off)==0: continue
                x=off[0]; a_,b_,c_=Binv@(x-p0)
                for ej in others:
                    # g(x) = p0 + (a_-2 al c_) la - b_ lw - c_ n ; need ej.g(x)+d = 0 -> linear in al
                    k0=ej[:3]@(p0+a_*la-b_*lw-c_*n)+ej[3]; k1=ej[:3]@(-2*c_*la)
                    if abs(k1)>1e-12:
                        al=-k0/k1
                        # also require the whole face pi_i to land in pi_j (all its corners)
                        if np.abs(G(al)(F)@ej[:3]+ej[3]).max()<1e-7: alphas.add(round(al,9))
            from scipy.optimize import minimize_scalar
            vrf=lambda al: ConvexHull(np.vstack([S,G(al)(S)])).volume/(2*vol)-1
            grid=np.linspace(-6,6,1201); vals=np.array([vrf(x) for x in grid])
            for i in range(1,len(grid)-1):
                if vals[i]<=vals[i-1] and vals[i]<=vals[i+1] and vals[i]<1e-2:
                    o=minimize_scalar(vrf,bounds=(grid[i-1],grid[i+1]),method='bounded',options=dict(xatol=1e-12))
                    alphas.add(round(o.x,9))
            if globals().get('DEBUG'): print('  cut',np.round(cut,3),'mirror r',r,'alphas',sorted(alphas)[:12])
            for al in alphas:
                gS=G(al)(S); U=tv(np.unique(np.round(np.vstack([S,gS]),8),axis=0)); vr=ConvexHull(U).volume/(2*vol)-1
                if globals().get('DEBUG'): print('     al %.6f vr %.2e'%(al,vr))
                if abs(vr)<1e-8:
                    found.append((round(al,6),counts(U),prism_test(U)))
    return found
def dropface(Q,which):
    PL=oplanes(tv(Q)); ar=[]
    for e in PL:
        F=ppoly(faceverts(Q,e),e[:3]); c=F.mean(0); ar.append(0.5*sum(np.linalg.norm(np.cross(F[i]-c,F[(i+1)%len(F)]-c)) for i in range(len(F))))
    order=np.argsort(ar); H=np.array([PL[k] for k in range(len(PL)) if k!=order[which]])
    return tv(HalfspaceIntersection(H,Q.mean(0)).intersections)
ok=True
for name,P,plane,f_,zc,tomap in ROWS:
    bks=sorted(set(round((p[2]-zc)/f_(p),12) for p in P if abs(f_(p))>1e-12 and (p[2]-zc)/f_(p)>1e-9)); a,b=bks[0],bks[1]
    print(name, flush=True)
    for lab,k,drop in [('control -s',a/2,None),('control grey',(a+b)/2,None)]+[('chipless',a+(b-a)*t,w) for t in (0.25,0.5,0.75) for w in (0,1)]:
        n_,c_=plane(k); Q=clip(P,n_,c_); Q=tomap(Q) if tomap else Q
        S=Q if drop is None else dropface(Q,drop)
        fd=tests(S); pr=[x for x in fd if x[2]]
        print('  %-12s k=%.4f drop=%s %s: %d convex doubled unions, %s'%(lab,k,drop,counts(S),len(fd),'PRISM HALF (alpha, union counts) %s'%pr[:2] if pr else 'no prism %s'%[x[1] for x in fd]), flush=True)
        if lab.startswith('control'): ok&=bool(pr)
print('FINAL ok' if ok else 'FINAL FAIL (controls)')
