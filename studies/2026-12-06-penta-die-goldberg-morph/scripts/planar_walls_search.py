#!/usr/bin/env python3
"""Locator (claims nothing proved): can the side walls of the layer be planar? (6 Dec 2026). With Claude (Anthropic).
A wall between two cells is planar iff the Penta-die edge and the matching outer edge are coplanar. With the Penta-die fixed
inside, unknowns of an I-symmetric outer surface: theta, eps, h6 at fixed pentagon depth R (R = 1.2, 1.5, 2); equations: the
three I-orbits of die edges coplanar with their outer edges. 45 starts per R with eps0 > 0 (fsolve, double precision).
Result printed: every converged solution; it reports the largest |eps| found (0 means only mirror-symmetric, die-type outer
surfaces, i.e. no Goldberg outer surface with planar walls was found from these starts).
Usage (from the study folder): scripts/planar_walls_search.py
"""
import sys, json, numpy as np
sys.path.insert(0,'scripts')
from common import *
from scipy.optimize import fsolve
exec(open('scripts/morph.py').read().split('# ---- canonical GP(2,1)')[0])
Ndie=normals(THETA_DIE,0); Hd=np.r_[np.ones(12),DEP*np.ones(60)]
dedges=[]
Vd_=Vd
for a in range(110):
    for b in range(a+1,110):
        c=Td[a]&Td[b]
        if len(c)==2: dedges.append((a,b,tuple(sorted(c))))
NP = normals(THETA_DIE, 0.1)
PIr=[[int(np.where(np.abs(NP-g@n).max(1)<1e-9)[0][0]) for n in NP] for g in ROT]
orbs=[];seen=set()
for e in dedges:
    if e[2] in seen: continue
    o={tuple(sorted((p[e[2][0]],p[e[2][1]]))) for p in PIr}; seen|=o; orbs.append(e)
assert len(dedges) == 180 and len(orbs) == 3
found = []
def outer_end(trip, a, fpair):
    t=Td[a]
    if len(t)==3: return trip.index(tuple(sorted(t)))
    ks=[k for k,s in enumerate(trip) if set(s)<=t and set(fpair)<=set(s)]; assert len(ks)==1; return ks[0]
def res(p,R):
    th,ep,h6=p; N=normals(th,ep); H=np.r_[R*np.ones(12),h6*np.ones(60)]
    out=[]
    for a,b,fp in orbs:
        A=Vd[a];B=Vd[b]
        a2=vertex(N,H,T21[outer_end(T21,a,fp)]); b2=vertex(N,H,T21[outer_end(T21,b,fp)])
        out.append(np.linalg.det(np.array([B-A,a2-A,b2-A]))/np.linalg.norm(B-A)**2)
    return out
for R in (1.2,1.5,2.0):
  for ep0 in (0.02,0.05,0.1,0.2,0.3):
    for th0 in (THETA_DIE-0.1,THETA_DIE,THETA_DIE+0.1):
        p,info,ier,msg=fsolve(res,[th0,ep0,DEP*R],args=(R,),full_output=True)
        if ier==1 and np.abs(res(p,R)).max()<1e-12: found.append((R, *p))
found = np.array(found)
good = found[found[:, 3] > 0.5 * found[:, 0]]                   # discard degenerate roots (hexagon depth near 0)
print(f'{len(found)} converged solutions, {len(good)} with hexagon depth > R/2; largest |eps| among those: {np.abs(good[:, 2]).max():.3e}')
for r in found[found[:, 3] <= 0.5 * found[:, 0]]: print('  discarded degenerate root: R, theta, eps, h6 =', np.round(r, 6))
print('FINAL ok' if len(found) > 0 else 'FINAL FAIL')
