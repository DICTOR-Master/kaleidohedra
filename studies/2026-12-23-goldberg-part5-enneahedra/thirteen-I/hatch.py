import json, numpy as np
from skimage.io import imread
from skimage.measure import label, regionprops, find_contours, approximate_polygon
from scipy.ndimage import uniform_filter, binary_fill_holes
a=imread('raw-000.png')[1609:2441,355:1555]; ink=~a
dens=uniform_filter(ink.astype(float),31)
lb=label(dens>0.12); out=[]
for r in regionprops(lb):
    if r.area<20000: continue
    m=binary_fill_holes(lb==r.label)
    c=max(find_contours(m.astype(float),0.5),key=len)
    poly=approximate_polygon(c,tolerance=12)
    out.append(dict(area=int(r.area),centroid=[round(r.centroid[1],1),round(r.centroid[0],1)],poly=[[round(p[1],1),round(p[0],1)] for p in poly]))
print(len(out)); [print(o['area'],o['centroid'],len(o['poly'])) for o in out]
json.dump(out,open('hatched.json','w'))
