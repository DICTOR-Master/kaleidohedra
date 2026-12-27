"""12-IX joint fit of Fig. 9's top AND front views (one scale; front x = top x, as Goldberg's connector line shows): view from the
16-I outline fit, third placed by each of the 24 symmetries of 16-I, t over all three ranges, both front senses; refine the best."""
import numpy as np, itertools
src=open('p7_ix_fit.py').read(); exec(src[:src.index('res={}')])
full=np.array(Image.open('g9f-08.png').convert('L'))<128
DD=full[15:1600,35:700]; dtD=edt(~DD)
x=np.load('p7ixfit_23.npy'); R0=rotm(*x[1:4]); s0=x[4]; t20=x[5:7]
G=[]
for p in itertools.permutations(range(3)):
    for sg in itertools.product((1,-1),repeat=3):
        M=np.zeros((3,3))
        for i in range(3): M[i,p[i]]=sg[i]
        if np.allclose(sorted(map(tuple,np.round(V16@M.T,6))),sorted(map(tuple,np.round(V16,6)))): G.append(M)
def draw(dr,P,R,s,t2,outline,dashed=False):
    A=s*R[:2]; vd=R[2]
    for n,f in facelist(P):
        Q=P[f]; cq=Q.mean(0); ex=Q-cq; ang=np.arctan2(ex@R[1],ex@R[0]); Q=Q[np.argsort(ang)]
        vis=n@vd>1e-9
        if vis or dashed:
            for i in range(len(Q)): dr.line([tuple(A@Q[i]+t2),tuple(A@Q[(i+1)%len(Q)]+t2)],fill=255,width=2)
    if outline is not None:
        pr=outline@A.T+t2; hv=ConvexHull(pr).vertices
        for i in range(len(hv)): dr.line([tuple(pr[hv[i]]),tuple(pr[hv[(i+1)%len(hv)]])],fill=255,width=1)
def sc2(P,sense,s,t2,fy,ret=False):
    im=Image.new('L',(DD.shape[1],DD.shape[0]),0); dr=ImageDraw.Draw(im)
    draw(dr,P,R0,s,t2,V16)
    RF=np.array([R0[0],-sense*R0[2],sense*R0[1]])   # front: same x, image-down = -(top view direction)*sense
    draw(dr,P,RF,s,np.array([t2[0],fy]),None,dashed=True)
    Rr=np.array(im)>0
    if ret: return Rr
    return 0.5*(dtD[Rr].mean()+edt(~Rr)[DD].mean())
ts=list(np.linspace(0.03,0.30,8))+list(np.linspace(0.38,0.95,8))+list(-1/np.linspace(0.08,0.92,8))
out=[]
for k,M in enumerate(G):
    for t in ts:
        P=third(t)@M.T
        for sense in (1,-1):
            for fy in (1050,1150,1250):
                out.append((sc2(P,sense,s0,t20,fy),t,k,sense,fy))
out.sort(key=lambda z:z[0]); print('best starts:',[(round(a,2),round(b,3),c,d,e) for a,b,c,d,e in out[:6]],flush=True)
best=None
for a,t,k,sense,fy in out[:4]:
    f=lambda y: sc2(third(y[0])@G[k].T,sense,y[1],y[2:4],y[4])
    o=minimize(f,np.r_[t,s0,t20,fy],method='Powell',options=dict(maxiter=3000))
    print('  refined %.2f px at t = %.4f (symmetry %d, sense %d)'%(o.fun,o.x[0],k,sense),flush=True)
    if best is None or o.fun<best[0].fun: best=(o,k,sense)
o,k,sense=best; Rr=sc2(third(o.x[0])@G[k].T,sense,o.x[1],o.x[2:4],o.x[4],ret=True)
im=np.stack([~DD*255]*3,-1).astype(np.uint8); im[Rr]=[220,40,40]; Image.fromarray(im).save('ov_ix_joint.png')
print('JOINT best %.2f px at t = %.4f'%(o.fun,o.x[0]))
