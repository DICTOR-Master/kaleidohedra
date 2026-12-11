from fractions import Fraction as F
from itertools import combinations
def solve3(P):
    M=[list(p[0])+[p[1]] for p in P]
    n=3
    for i in range(n):
        piv=next((r for r in range(i,n) if M[r][i]!=0),None)
        if piv is None: return None
        M[i],M[piv]=M[piv],M[i]
        for r in range(n):
            if r!=i and M[r][i]!=0:
                k=M[r][i]/M[i][i]; M[r]=[x-k*y for x,y in zip(M[r],M[i])]
    return tuple(M[i][3]/M[i][i] for i in range(3))
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def poly(H):  # H: list of (normal, level) meaning n.z <= level
    V=set()
    for T in combinations(range(len(H)),3):
        p=solve3([H[t] for t in T])
        if p and all(dot(n,p)<=l for n,l in H): V.add(p)
    V=list(V); faces=[]
    for n,l in H:
        on=frozenset(i for i,p in enumerate(V) if dot(n,p)==l)
        if len(on)>=3 and on not in faces:
            # keep only maximal (distinct planes give distinct sets if 2-dim)
            faces.append(on)
    faces=[f for f in faces if not any(f<g for g in faces)]
    E=set()
    for i,j in combinations(range(len(V)),2):
        if sum(1 for f in faces if i in f and j in f)>=2: E.add((i,j))
    return V,faces,E
def hexH(w,b,c,L,dx):
    H=[((0,0,-1),0),((0,0,1),L)]
    pts=[(0,b+c),(w,b),(w,-b),(0,-(b+c)),(-w,-b),(-w,b)]
    for k in range(6):
        (x1,y1),(x2,y2)=pts[k],pts[(k+1)%6]
        nx,ny=(y2-y1),-(x2-x1)       # outward for clockwise order
        lev=nx*x1+ny*y1
        if nx*0+ny*0>lev: nx,ny,lev=-nx,-ny,-lev
        H.append(((nx,ny,-(nx*dx)/L),lev))  # shear along (dx,0,L)
    return H
def report(name,H,expect):
    V,fs,E=poly(H)
    sizes=sorted((sum(1 for (i,j) in E if i in f and j in f) for f in fs),reverse=True)
    print(f"{name}: faces {len(fs)} corners {len(V)} edges {len(E)} face sizes {sizes} | table: {expect}")
for (w,b,c,L,dx) in [(F(3),F(2),F(1),F(4),F(0)),(F(5),F(3),F(2),F(7),F(2))]:
    print("params w,b,c,L,dx =",w,b,c,L,dx)
    Hq=hexH(w,b,c,L,dx); report(" prism",Hq,"8 faces, 18 edges")
    report(" 7-XI",Hq+[((L,0,-(2*w+dx)),-(w*L))],"7 faces, 15 edges, F11")
    report(" 7-XI other half",Hq+[((-L,0,(2*w+dx)),(w*L))],"same")
    report(" axis-A plane, other slope",Hq+[((L,0,-(3*w+dx)),-(F(3,2)*w*L))],"(not Goldberg's)")
    if dx==0:
        for t,nm,ex in [(b/2,"7-XII","7 faces, 15 edges, F23"),(b,"7-XII-0","7 faces, 13 edges, F30"),(b+c/2,"axis-B, t in (b,b+c)","?")]:
            report(f" {nm} t={t}",Hq+[((0,L,-2*t),-t*L)],ex)
