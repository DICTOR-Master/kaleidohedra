import numpy as np, math, json, sys
from shift13 import pent, tiling
from overlay import solve
al=float(sys.argv[1]) if len(sys.argv)>1 else 134.0
P,tiles=tiling(al,R=9.0)
# translation lattice: tiles that are pure translates of P
tr=[]
for T in tiles:
    d=T-P
    if np.allclose(d,d[0],atol=1e-6) and np.linalg.norm(d[0])>1e-6: tr.append(d[0])
tr=sorted(tr,key=np.linalg.norm); a=tr[0]; b=[t for t in tr if abs(a[0]*t[1]-a[1]*t[0])>1e-6][0]
L=np.column_stack([a,b]); print('alpha',al,'tiles',len(tiles),'lattice',np.round(a,4),np.round(b,4),'area',round(abs(np.linalg.det(L)),4))
# mirror line of P: the y-axis (apex C at origin, base below). Shift along it by vy.
for vy in [float(x) for x in sys.argv[2:]] or [-0.4,-0.6,-0.8,-1.0,-1.2,-1.4462,0.4,0.7225,1.1]:
    out,_=solve(tiles,L,np.array([0.0,vy]),R=4.0,label=f'pentagons alpha {al}, shift (0,{vy})')
    print(vy, out['regions'], out['vertex_classes'], 'dim',out['equality_solution_dim'],'margin',out['margin'])
