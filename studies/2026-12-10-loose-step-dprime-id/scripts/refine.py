exec(open("scripts/search.py").read().split("# A Dancing copies")[0].replace("S=json.load(open(sys.argv[1]))","S=json.load(open('stations.json'))"))
def w53(b):
    hs=[[*u,-1] for u in u5]+[[*(-u),-1] for u in u5]+[[*u,-b] for u in u3]+[[*(-u),-b] for u in u3]
    return HalfspaceIntersection(np.array(hs),np.zeros(3)).intersections
def h53(b): return np.vstack([u5,-u5,b*u3,-b*u3])
for name,fn,lo,hi in (("Wulff 5+3 (truncated-icosahedron forms)",w53,0.75,1.3),("axis hull 5+3 (dodecahedron-icosahedron hulls)",h53,0.6,1.3)):
    bs=np.linspace(lo,hi,2201); rs=[]
    for b in bs:
        try: l1,l2,h=lam_pair(fn(b)); rs.append(l2/l1)
        except Exception: rs.append(np.nan)
    rs=np.array(rs); print(name,": r from %.5f to %.5f"%(np.nanmin(rs),np.nanmax(rs)))
    for k in range(len(bs)-1):
        if np.isfinite(rs[k]) and np.isfinite(rs[k+1]) and (rs[k]-1)*(rs[k+1]-1)<0:
            a,c=bs[k],bs[k+1]
            for _ in range(60):
                m=(a+c)/2; l1,l2,h=lam_pair(fn(m)); 
                if (l2/l1-1)*(rs[k]-1)>0: a=m
                else: c=m
            l1,l2,h=lam_pair(fn(a)); print("   crossing at b = %.12f : lam = %.10f, corners %d, faces %s"%(a,l1,len(h.vertices),faces(h,fn(a))))
print("--- contacts at the crossing ---")
bstar=0.838939048243
for name,fn in (("truncated-icosahedron form",w53),("pentakis form",h53)):
    P=fn(bstar); h=ConvexHull(P); E=h.equations; E=E/(-E[:,3:4]); lmin=max((E[:,:3]@v).max() for v in Dp)
    holdD=sum(1 for v in Dp if abs((E[:,:3]@v).max()-lmin)<1e-7)
    V=lmin*P[h.vertices]; onID=sum(1 for x in V if np.abs(eqID[:,:3]@x+eqID[:,3]).min()<1e-7)
    inside=all((eqID[:,:3]@x+eqID[:,3]).max()<1e-7 for x in V)
    print(f"{name}: scale {lmin:.10f}; corners of D' on its faces {holdD} of 20; its corners on faces of ID {onID} of {len(V)}; inside ID {inside}")
