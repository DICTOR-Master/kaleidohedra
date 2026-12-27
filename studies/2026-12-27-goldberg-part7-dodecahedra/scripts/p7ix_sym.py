"""12-IX: view fixed by the 16-I outline fit (p7ixfit001, 'near 2/3' run); now place the third in each of the 24 positions given by
the symmetries of 16-I (Td) and scan t over both ranges, small refinement of scale/shift; score the full drawing."""
import numpy as np, itertools
src=open('p7_ix_fit.py').read(); exec(src[:src.index('res={}')])
x=np.load('p7ixfit_23.npy'); R0=rotm(*x[1:4]); s0=x[4]; t20=x[5:7]
G=[]
for p in itertools.permutations(range(3)):
    for sg in itertools.product((1,-1),repeat=3):
        M=np.zeros((3,3))
        for i in range(3): M[i,p[i]]=sg[i]
        if np.prod(sg)*np.linalg.det(np.eye(3)[list(p)])>0 or True:
            if np.allclose(sorted(map(tuple,np.round(V16@M.T,6))),sorted(map(tuple,np.round(V16,6)))): G.append(M)
print(len(G),'symmetries of 16-I')
out=[]
for t in list(np.linspace(0.02,0.31,12))+list(np.linspace(0.36,0.97,14)):
    P=third(t)
    for k,M in enumerate(G):
        out.append((score(P@M.T,R0,s0,t20,V16),t,k))
out.sort(); print('best:',[(round(a,2),round(b,3),c) for a,b,c in out[:6]])
a,t,k=out[0]; f=lambda y: score(third(y[0])@G[k].T,R0,y[1],y[2:4],V16)
o=minimize(f,np.r_[t,s0,t20],method='Powell',options=dict(maxiter=3000))
print('refined: %.2f px at t = %.4f (symmetry %d)'%(o.fun,o.x[0],k)); np.save('p7ix_best.npy',np.r_[o.x,k])
P=third(o.x[0])@G[k].T; Rr=raster(P,R0,o.x[1],o.x[2:4],V16)
from PIL import Image
im=np.stack([~D*255]*3,-1).astype(np.uint8); im[Rr]=[220,40,40]; Image.fromarray(im).save('ov_ix_best.png')
