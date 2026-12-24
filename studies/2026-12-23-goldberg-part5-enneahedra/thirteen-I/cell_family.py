# 13-I cell family (step 2). Symmetric type-4 pentagon P: apex C, right angles at B and D (next to C),
# |CB| = |BA| = |CD| = |DE| = s, base EA; apex angle alpha (Cairo: 120 deg). Goldberg: planes through four of the
# five edges at one tilt; by symmetry the uncut edge is the base EA. Truncating the roof at height t gives a top face
# = P with the four cut edges moved inward by delta = t / tan(tilt), the base edge kept: same angles, other sides.
import math
def pent(alpha, s):
    # C at origin, axis along -y; B and D at angle alpha/2 either side
    a=math.radians(alpha)/2
    C=(0.0,0.0); B=(s*math.sin(a),-s*math.cos(a)); D=(-B[0],B[1])
    # right angle at B: BA perpendicular to CB, length s
    u=(B[0]-C[0],B[1]-C[1]); r=(u[1]/s*s, -u[0]/s*s)   # rotate CB by -90
    r=(-u[1],u[0]) if (B[0]+(-u[1]))<B[0] or True else r
    A=(B[0]+u[1], B[1]-u[0]); E=(-A[0],A[1])
    return [C,B,A,E,D]
def line(p,q):
    nx,ny=q[1]-p[1],-(q[0]-p[0]); L=math.hypot(nx,ny); nx,ny=nx/L,ny/L
    return nx,ny,nx*p[0]+ny*p[1]
def inter(l1,l2):
    a,b,c=l1; d,e,f=l2; det=a*e-b*d
    return ((c*e-b*f)/det,(a*f-c*d)/det)
def offset(P, deltas):
    n=len(P); cen=(sum(p[0] for p in P)/n,sum(p[1] for p in P)/n); Ls=[]
    for i in range(n):
        nx,ny,c=line(P[i],P[(i+1)%n])
        if nx*cen[0]+ny*cen[1]>c: nx,ny,c=-nx,-ny,-c       # outward normal
        Ls.append((nx,ny,c-deltas[i]))
    return [inter(Ls[i-1],Ls[i]) for i in range(n)]
def sides(Q): return [math.dist(Q[i],Q[(i+1)%len(Q)]) for i in range(len(Q))]
def angles(Q):
    n=len(Q); out=[]
    for i in range(n):
        a,b,c=Q[i-1],Q[i],Q[(i+1)%n]; v=(a[0]-b[0],a[1]-b[1]); w=(c[0]-b[0],c[1]-b[1])
        out.append(math.degrees(math.acos((v[0]*w[0]+v[1]*w[1])/math.hypot(*v)/math.hypot(*w))))
    return out
if __name__=='__main__':
    P=pent(134,1.0); print('P angles',[round(x,1) for x in angles(P)],'sides',[round(x,3) for x in sides(P)])
    # edges: 0 CB, 1 BA, 2 AE (base, uncut), 3 ED, 4 DC
    obs=dict(apex=84.5,long=125.8,base=56.6)
    best=None
    for al10 in range(1250,1420,5):
        al=al10/10
        for d1000 in range(0,600,2):
            d=d1000/1000; Q=offset(pent(al,1.0),[d,d,0,d,d]); S=sides(Q)
            apex,long_,base=S[0],S[1],S[2]
            if min(S)<=0: continue
            k=obs['apex']/apex; err=abs(long_*k-obs['long'])+abs(base*k-obs['base'])
            if best is None or err<best[0]: best=(err,al,d,[round(x*k,1) for x in S],[round(x,1) for x in angles(Q)])
    print('best fit, uncut base: err %.2f px, alpha %.1f, delta/s %.3f, inner sides %s, angles %s'%best)
