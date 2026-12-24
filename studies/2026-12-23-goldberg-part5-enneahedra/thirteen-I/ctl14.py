# Control: 14-VIII from Cairo prisms (apex 120). Scan diagonal shifts for congruent cells, then build and count.
import numpy as np, json
import congruent as C, step4d as D, step4e as E
from shapely.geometry import Polygon
h=abs(C.a[0]); P=C.P
print('alpha',C.al,'h',round(h,4))
seen=[]
for k in (0,1):
  for sgn in (1,-1):
    for u in np.round(np.arange(-h,h+1e-9,0.02),3):
        v=np.array([u,sgn*u+k*h])
        up=[T+v for T in D.near]
        ntop=sum(1 for T in up if Polygon(P).intersection(Polygon(T)).area>1e-7)
        r=E.run(v,nsamp=60) if ntop>=4 else None
        if r and r.get('margin'):
            print(json.dumps(dict(v=r['v'],ntop=ntop,dim=r['dim'],top=r['formulas'][:3]))[:500])
