# The p4g tiling of the symmetric type-4 pentagon (four right angles at B and D, apex + two base corners at the others),
# and the layer shift: for each cut edge e_i of P (CB, BA, ED, DC; base AE uncut), the roof plane through e_i must also
# contain an edge e' of the shifted upper tiling, parallel to e_i, at the same inward distance w, with the upper tile
# lying on e's side of e' (its outward normal = -n_i). Unknowns: shift v (2D) and w > 0; four linear equations.
import numpy as np, math, itertools
def pent(al):
    a=math.radians(al)/2; C=np.array([0,0.]); B=np.array([math.sin(a),-math.cos(a)]); D=B*[-1,1]
    u=B-C; A=B+np.array([u[1],-u[0]]); E=A*[-1,1]; return np.array([C,B,A,E,D])
def rot(p,c,ang):
    R=np.array([[math.cos(ang),-math.sin(ang)],[math.sin(ang),math.cos(ang)]]); return (p-c)@R.T+c
def refl(p,a,b):
    d=(b-a)/np.linalg.norm(b-a); q=p-a; return a+2*np.outer(q@d,d)-q
def key(T): return tuple(sorted(tuple(np.round(v,6)) for v in T))
def tiling(al,R=4.0):
    P=pent(al); tiles={key(P):P}; todo=[P]
    while todo:
        T=todo.pop(); C,B,A,E,D=T
        new=[refl(T,A,E)]+[rot(T,B,s*math.pi/2) for s in (1,-1)]+[rot(T,D,s*math.pi/2) for s in (1,-1)]
        for N in new:
            k=key(N)
            if k in tiles or np.linalg.norm(N.mean(0))>R: continue
            tiles[k]=N; todo.append(N)
    return P,list(tiles.values())
def outward(T,i):
    p,q=T[i],T[(i+1)%5]; n=np.array([q[1]-p[1],-(q[0]-p[0])]); n/=np.linalg.norm(n)
    if n@T.mean(0)>n@p: n=-n
    return n, n@p
def solve(al):
    P,tiles=tiling(al); print('tiles',len(tiles))
    # check it is a tiling: total area within radius vs disc? (rough) and no overlaps by vertex angle sums
    cut=[0,1,3,4]; cand={}
    for i in cut:
        n,d=outward(P,i); cs=set()
        for T in tiles:
            for j in range(5):
                m,c=outward(T,j)
                if np.allclose(m,-n,atol=1e-6): cs.add(round(-c,6))   # line n.x = -c, tile on -n side... 
        cand[i]=(n,d,sorted(cs))
    best=[]
    for choice in itertools.product(*[cand[i][2] for i in cut]):
        A=[];b=[]
        for i,c in zip(cut,choice):
            n,d,_=cand[i]; A.append([n[0],n[1],1.0]); b.append(d-c)
        A=np.array(A);b=np.array(b); x,res,rk,sv=np.linalg.lstsq(A,b,rcond=None)
        r=np.linalg.norm(A@x-b)
        if x[2]>1e-6 and r<1e-6: best.append((round(x[2],4),round(x[0],4),round(x[1],4)))
    return sorted(set(best))[:12]
if __name__=='__main__':
    for al in (120.0,133.5):
        print(al, solve(al))

    # scan alpha: drawing offset delta(alpha) (fit of the inner pentagon's sides) against the layer-shift width w(alpha)
    def offs(P,ds):
        L=[]
        for i in range(5):
            n,d=outward(P,i); L.append((n,d-ds[i]))
        Q=[]
        for i in range(5):
            (n1,c1),(n2,c2)=L[i-1],L[i]; M=np.array([n1,n2]); Q.append(np.linalg.solve(M,[c1,c2]))
        return np.array(Q)
    obs=np.array([84.5,125.8,56.6])
    def delta_fit(al):
        best=None
        for d in np.arange(0.2,0.45,0.0005):
            Q=offs(pent(al),[d,d,0,d,d]); S=[np.linalg.norm(Q[(i+1)%5]-Q[i]) for i in range(5)]
            k=obs[0]/S[0]; e=abs(S[1]*k-obs[1])+abs(S[2]*k-obs[2])
            if best is None or e<best[0]: best=(e,d)
        return best
    print('alpha  delta_fit(err px)  w-solutions with vx=0 (w, vy)')
    for al in np.arange(128,140.1,1.0):
        e,d=delta_fit(al); sols=[s for s in solve(al) if abs(s[1])<1e-6]
        print(round(al,1), round(d,4), round(e,2), [(s[0],s[2]) for s in sols if 0.15<s[0]<0.5])
