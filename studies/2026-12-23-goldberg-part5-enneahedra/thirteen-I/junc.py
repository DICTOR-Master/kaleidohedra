import json, numpy as np
from skimage.io import imread, imsave
from skimage.morphology import skeletonize, binary_dilation, disk
from scipy.ndimage import uniform_filter, convolve, label, center_of_mass
res={}
for name,fn,box in [('fig6','raw-000.png',(355,1609,1555,2441)),('fig7','raw-001.png',(355,300,1555,1159))]:
    a=imread(fn); x0,y0,x1,y1=box; a=a[y0:y1,x0:x1]; ink=~a
    dens=uniform_filter(ink.astype(float),31)
    hm=dens>0.12
    lb,nn=label(hm); sz=np.bincount(lb.ravel()); keep=np.zeros_like(sz,bool); keep[1:]=sz[1:]>20000
    hatch=binary_dilation(keep[lb],disk(6))
    sk=skeletonize(ink & ~hatch)
    nb=convolve(sk.astype(int),np.ones((3,3),int),mode='constant')-sk
    J=sk&(nb>=3)
    J=binary_dilation(J,disk(5))
    lab,n=label(J); pts=center_of_mass(J,lab,range(1,n+1))
    res[name]={'hatch_frac':float(hatch.mean()),'junctions':[[round(p[1],1),round(p[0],1)] for p in pts]}
    rgb=np.stack([np.where(ink,0,255)]*3,-1).astype(np.uint8)
    rgb[hatch & ~ink]=[255,230,180]
    for x,y in res[name]['junctions']:
        yy,xx=int(y),int(x); rgb[max(0,yy-6):yy+7,max(0,xx-6):xx+7]=[220,0,0]
    imsave(f'junc_{name}.png',rgb[::2,::2]); print(name,n,round(hatch.mean(),3))
json.dump(res,open('junctions.json','w'))
