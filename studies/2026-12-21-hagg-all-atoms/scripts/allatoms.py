# #138 last line: do the coordination sequences of ALL atoms of a polytype together fix it
# (up to shift, turning over, changing every sign)? Per #138 Thm 2 an atom's sequence is exactly its
# Hagg sums |w_k| up and |v_k| down; we use the unordered pair (weakest data) and also the ordered pair.
import sys, itertools, json, random
NMAX = int(sys.argv[1])
def canon(s):
    n=len(s); c=[]
    for t in (s, tuple(-x for x in s), s[::-1], tuple(-x for x in s[::-1])):
        for r in range(n): c.append(t[r:]+t[:r])
    return min(c)
def primitive(s):
    n=len(s); return all(s!=s[d:]+s[:d] for d in range(1,n) if n%d==0)
def inv(s, ordered):
    n=len(s); K=2*n; S=[0]
    for x in (s*5): S.append(S[-1]+x)
    atoms=[]
    for i in range(2*n,3*n):
        w=tuple(abs(S[i+k]-S[i]) for k in range(1,K+1)); v=tuple(abs(S[i]-S[i-k]) for k in range(1,K+1))
        atoms.append((w,v) if ordered else tuple(sorted((w,v))))
        if ordered: atoms.append((v,w))
    return tuple(sorted(atoms))
# controls
random.seed(1)
for _ in range(200):
    n=random.randint(2,12); s=tuple(random.choice((1,-1)) for _ in range(n))
    for t in (s[3%n:]+s[:3%n], tuple(-x for x in s), s[::-1]):
        assert inv(s,0)==inv(t,0) and inv(s,1)==inv(t,1), 'symmetry control failed'
assert inv((1,1,1),0)!=inv((1,-1),0), '3C vs 2H control failed'
print('controls ok', flush=True)
out={}; total_coll=0
for n in range(1,NMAX+1):
    seen={}; cls={0:{},1:{}}
    for s in itertools.product((1,-1),repeat=n):
        if not primitive(s): continue  # rhombohedral (sum not divisible by 3) included: 3C, 9R, ...
        c=canon(s)
        if c in seen: continue
        seen[c]=1
        for o in (0,1): cls[o].setdefault(inv(c,o),[]).append(c)
    res={o:[v for v in cls[o].values() if len(v)>1] for o in (0,1)}
    print(f'period {n}: {len(seen)} polytypes; unordered collisions {len(res[0])}; ordered collisions {len(res[1])}', flush=True)
    for o in (0,1):
        for v in res[o][:3]: print(f'   {"ordered" if o else "unordered"} pair:', [''.join("+" if x>0 else "-" for x in c) for c in v], flush=True)
    total_coll+=len(res[0])+len(res[1])
    out[n]={str(o):[[list(c) for c in v] for v in res[o]] for o in (0,1)}
    json.dump(out,open('allatoms_result.json','w'))
print('FINAL ok (no collisions)' if total_coll==0 else f'FINAL FAIL: {total_coll} collision classes found (see pairs above)')
