import sys
from mpmath import mp, mpf, cos, pi, matrix, det, eigsy
mp.dps=40
def test(N,a,mode):
    a=[mpf(x)*pi/N for x in a]
    if mode=='edge': a=[a[1],a[0],a[3],a[2],a[5],a[4]]  # edge ij lies between the two other faces
    M=matrix(4,4)
    for i in range(4): M[i,i]=1
    for k,(i,j) in enumerate([(0,1),(2,3),(0,2),(1,3),(0,3),(1,2)]): M[i,j]=M[j,i]=-cos(a[k])
    E,Q=eigsy(M); E=list(E); o=sorted(range(4),key=lambda t:E[t])
    v=[Q[r,o[0]] for r in range(4)]
    return abs(E[o[0]])<mpf(10)**-30 and E[o[1]]>mpf(10)**-10 and (all(x>1e-10 for x in v) or all(x<-1e-10 for x in v))
c={'face':0,'edge':0}; bad=[]; n=0
for l in sys.stdin:
    N,r=l.split(':'); a=[int(x) for x in r.split(',')]; n+=1
    f,e=test(int(N),a,'face'),test(int(N),a,'edge'); c['face']+=f; c['edge']+=e
    eqp=any(a[k]==a[k+1] for k in(0,2,4))
    if not(f and e): bad.append((N,a,f,e,'pair equal' if eqp else 'no equal pair'))
print(n,c)
for b in bad: print(*b)
# control: a broken row must fail
print('control', test(12,[3,4,3,4,6,7],'face'), test(12,[3,4,3,4,6,7],'edge'))
