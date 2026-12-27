exec(open("p7_ix_fit3.py").read().split("x0=np.load")[0])
y=np.load("p7ix3_12-IX.npy"); k=int(y[-2]); y=y[:-2]
P=third(y[0],y[1])@G[k].T
ang=y[2:5]; e,psi,s,tx,ty,fy,sx=y[5:12]
R=rotm(*ang); F,S=views(R,e,psi)
# crop offsets: DD = full[15:1600,20:1420]; figure crop coordinates = DD + (20,15)
for p in P:
    t=s*(R[:2]@p)+[tx,ty]; f=s*(F[:2]@p)+[tx,fy]; si=s*(S[:2]@p)+[sx,fy]
    print("top (%4.0f,%4.0f)  front z %4.0f  side s %4.0f"%(t[0]+20,t[1]+15,f[1]+15,si[0]+20))
print("t,c",y[:2],"e,psi",e,psi)
