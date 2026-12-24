import sys, json, numpy as np
from skimage.io import imread
from skimage.transform import probabilistic_hough_line
from skimage.morphology import skeletonize
out={}
for name,fn,box in [('fig6','raw-000.png',(355,1609,1555,2441)),('fig7','raw-001.png',(355,300,1555,1159))]:
    im=imread(fn); im=im if im.ndim==2 else im[...,0]
    x0,y0,x1,y1=box; a=im[y0:y1,x0:x1]
    ink=(~a) if a.dtype==bool else (a<128)
    sk=skeletonize(ink)
    lines=probabilistic_hough_line(sk,threshold=20,line_length=60,line_gap=4,rng=1)
    out[name]=[[int(p[0][0]),int(p[0][1]),int(p[1][0]),int(p[1][1])] for p in lines]
    print(name, ink.shape, len(lines))
json.dump(out,open('lines.json','w'))
