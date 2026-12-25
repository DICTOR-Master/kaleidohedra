# Goldberg 14-VIII/13-I as ONE cell from its own planes, with the lateral plane over the uncut edge optional
# (Goldberg 1979 p.495: "Rhombic parts of four of the lateral faces are retained" -> lateral face over the uncut edge absent).
# Cell = lateral planes of P over edges in Lset; top+bottom roof planes through the four cut edges, slope t (sig=+1 rises
# inward, -1 overhangs); truncations |z|<=hp+tau. Count faces by size.
import numpy as np, math, itertools, sys
from collections import Counter
from scipy.spatial import HalfspaceIntersection, ConvexHull
def pent(al):
    a=math.radians(al)/2; C=np.array([0,0.]); B=np.array([math.sin(a),-math.cos(a)]); D=B*[-1,1]
    u=B-C; A=B+np.array([u[1],-u[0]]); E=A*[-1,1]; return np.array([C,B,A,E,D])
def cell(al,hp,t,tau,sig,Lset,cut=(0,1,3,4)):
    P=pent(al); cen=P.mean(0); H=[]
    for i in range(5):
        p,q=P[i],P[(i+1)%5]; n=np.array([q[1]-p[1],-(q[0]-p[0])]); n/=np.linalg.norm(n)
        if n@cen>n@p: n=-n
        d=n@p
        if i in Lset: H.append([n[0],n[1],0,-d])
        if i in cut:
            H.append([sig*t*n[0],sig*t*n[1],1,-hp-sig*t*d]); H.append([sig*t*n[0],sig*t*n[1],-1,-hp-sig*t*d])
    H.append([0,0,1,-(hp+tau)]); H.append([0,0,-1,-(hp+tau)])
    H.append([0,0,0,-1])
    hs=HalfspaceIntersection(np.array(H,float),np.array([cen[0],cen[1],0.0]))
    V=hs.intersections
    if np.abs(V).max()>50: return None
    hull=ConvexHull(V); planes={}
    for k,e in enumerate(np.round(hull.equations,6)): planes.setdefault(tuple(e),set()).update(hull.simplices[k])
    hv=set(hull.vertices); F=len(planes); Vn=len(hv)
    return F,Vn+F-2,Vn,tuple(sorted(Counter(len(s&hv) for s in planes.values()).items()))
T14=(14,36,24,((4,6),(6,8))); T13=(13,32,21,((4,2),(5,10),(6,1)))
import sys
MODE=sys.argv[1] if len(sys.argv)>1 else "scan"
for al in ((120.0,) if MODE=="scan" else ()):
    hits=Counter(); ex={}
    for k in range(0,6):
        for Lset in itertools.combinations(range(5),k):
            for sig in (1,-1):
                for hp in (0.0,0.1,0.3,0.6,1.0):
                    for t in (0.2,0.4,0.7,1.0,1.5,2.5,4.0):
                        for tau in (0.02,0.05,0.1,0.2,0.35,0.5,0.8,1.2):
                            try: r=cell(al,hp,t,tau,sig,Lset)
                            except Exception: r=None
                            if r and r[0] in (13,14):
                                key=(Lset,sig)+r; hits[key]+=1; ex.setdefault(key,(hp,t,tau))
    print('apex',al)
    for key,n in hits.most_common(400):
        tag=' <== 14-VIII' if key[2:]==T14 else (' <== 13-I' if key[2:]==T13 else '')
        if tag or n>=20: print(n,key,ex[key],tag)
if MODE=="wide":
    import numpy as np
    for al in (120.0,133.5):
        hits=Counter(); ex={}
        for cut in itertools.combinations(range(5),4):
          for k in range(2,6):
            for Lset in itertools.combinations(range(5),k):
              for sig in (1,-1):
                for hp in np.arange(0,1.01,0.1):
                  for t in (0.1,0.2,0.3,0.5,0.7,1.0,1.5,2.5,4.0):
                    for tau in (0.01,0.03,0.06,0.1,0.15,0.2,0.3,0.45,0.6,0.8,1.2,2.0):
                        try: r=cell(al,hp,t,tau,sig,Lset,cut)
                        except Exception: r=None
                        if r and r in (T14,T13):
                            key=(cut,Lset,sig,r[0]); hits[key]+=1; ex.setdefault(key,[]).append((round(hp,2),t,tau))
        print('apex',al)
        for key,n in hits.most_common():
            L=ex[key]; print(n,key,'hp',sorted({x[0] for x in L}),'t',sorted({x[1] for x in L}),'tau',sorted({x[2] for x in L}))
if MODE=="t14":
    import numpy as np
    al=120.0; c=Counter(); ex={}
    for cut in itertools.combinations(range(5),4):
      for Lset in [cut, tuple(range(5))]:
        for sig in (1,-1):
          for hp in np.arange(-1.0,1.01,0.05):
            for t in (0.1,0.2,0.3,0.5,0.7,1.0,1.5,2.5,4.0,8.0):
              for tau in np.arange(0.01,2.0,0.04):
                try: r=cell(al,hp,t,tau,sig,Lset,cut)
                except Exception: r=None
                if r and r[0]==14: k=(cut,Lset,sig)+r; c[k]+=1; ex.setdefault(k,(round(hp,2),t,round(tau,2)))
    for k,n in c.most_common(25): print(n,k,ex[k],'<== 14-VIII' if k[3:]==T14 else '')
    print('14-VIII hits:',[k for k in c if k[3:]==T14])
