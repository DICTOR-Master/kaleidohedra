import numpy as np; from PIL import Image, ImageDraw
exec(open('p7_vii0_fit.py').read().split("a,d,s,h=232.")[0])
V,E=model(232.,127.,66.,35.); cam=np.load('p7fit_cam.npy'); SENSE[0]=cam[8]; A=cam[:6].reshape(2,3); t=cam[6:8]+np.array([75,268])
im=Image.open('g7vii0-07.png').convert('RGB'); dr=ImageDraw.Draw(im)
for u,v in visible(V,E,A): dr.line([tuple(A@V[u]+t),tuple(A@V[v]+t)],fill=(220,40,40),width=2)
im.crop((60,255,420,440)).resize((720,370)).save('p7ov.png'); print('ok')
