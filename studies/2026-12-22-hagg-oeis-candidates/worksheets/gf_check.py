"""G.f. check (24 Dec 2026). Purpose: the g.f. of each worksheet, reduced, has the b-file (n = 0..80) as its series; Data lengths. Usage: run in this folder."""
import sys
from fractions import Fraction as F
def pmul(a,b):
    r=[0]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        for j,y in enumerate(b): r[i+j]+=x*y
    return r
def pdiv(a,b):  # exact division or None
    a=a[:]; q=[0]*(len(a)-len(b)+1)
    for i in range(len(q)-1,-1,-1):
        c=F(a[i+len(b)-1],b[-1]); q[i]=c
        for j,y in enumerate(b): a[i+j]-=c*y
    return [int(x) for x in q] if all(x==0 for x in a) and all(x.denominator==1 for x in q) else None
def fmt(P):
    s=[]
    for k,c in enumerate(P):
        if c==0: continue
        t = '' if abs(c)==1 and k>0 else str(abs(c)); t += ('' if k==0 else ('*' if t else '')+('x' if k==1 else f'x^{k}'))
        s.append(('- ' if c<0 else '+ ')+t)
    out=' '.join(s); return out[2:] if out.startswith('+ ') else '-'+out[2:]
T={l.split()[0]:None for l in []}
files={'2H':'b-file-lonsdaleite.txt','hex4H':'b-file-4H-hexagonal.txt','cub4H':'b-file-4H-cubic.txt','h6H':'b-file-6H-hexagonal.txt','a6H':'b-file-6H-cubic-bonded-to-h.txt','b6H':'b-file-6H-cubic-bonded-to-c.txt'}
cyc={'(1-x)':[1,-1],'(1+x)':[1,1],'(1+x+x^2)':[1,1,1],'(1-x+x^2)':[1,-1,1],'(1+x^2)':[1,0,1]}
den={'2H':['(1-x)']*3,'hex4H':['(1-x)']*3+['(1+x)','(1+x^2)'],'cub4H':['(1-x)']*3+['(1+x)','(1+x^2)'],
     'h6H':['(1-x)']*3+['(1+x)','(1+x+x^2)','(1-x+x^2)']*2,'a6H':['(1-x)']*3+['(1+x)','(1+x+x^2)','(1-x+x^2)']*2,'b6H':['(1-x)']*3+['(1+x)','(1+x+x^2)','(1-x+x^2)']*2}
for k,f in files.items():
    a=[int(l.split()[1]) for l in open(f)]
    D=[1]
    for c in den[k]: D=pmul(D,cyc[c])
    P=pmul(a,D)[:len(a)]; deg=max(i for i,c in enumerate(P) if c); P=P[:deg+1]
    assert all(c==0 for c in pmul(a,D)[deg+1:len(a)])
    fs=den[k][:]
    changed=True
    while changed:
        changed=False
        for c in list(dict.fromkeys(fs)):
            q=pdiv(P,cyc[c])
            if q is not None: P=q; fs.remove(c); changed=True; break
    # check: series of P/D' equals a
    D2=[1]
    for c in fs: D2=pmul(D2,cyc[c])
    s=[];
    for n in range(len(a)):
        v=(P[n] if n<len(P) else 0)-sum(D2[j]*s[n-j] for j in range(1,min(n,len(D2)-1)+1)); s.append(v)
    from collections import Counter
    cnt=Counter(fs); dtxt='*'.join(c+(f'^{m}' if m>1 else '') for c,m in cnt.items())
    print(k, 'series = b-file to n=80:', s==a, '| G.f.: ('+fmt(P)+')/('+dtxt.replace('(1-x)','(1 - x)').replace('(1+x)','(1 + x)').replace('(1+x+x^2)','(1 + x + x^2)').replace('(1-x+x^2)','(1 - x + x^2)').replace('(1+x^2)','(1 + x^2)')+')')
    N=0
    while len(', '.join(map(str,a[:N+2])))<=260: N+=1
    print('   Data n=0..%d, %d chars with ", "'%(N,len(', '.join(map(str,a[:N+1])))))
