# Purpose: certificate for the full pencil cube (cube [-1,1]^3 + apexes (0,0,+-2)), six copies per 4x4x4 period:
# the even motions of Part III's half-pencil certificate (each pair (M,t),(-M,t) is one pencil cube).
import sys
import os; sys.path.insert(0, os.environ.get('GEN_CERTS_DIR', 'scripts'))  # the Lean entry's scripts/ folder (gen_certs.py)
from gen_certs import build, lean, F3
corners = [F3(v) for v in [(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(0,0,-2),(0,0,2)]]
P = ((0,0,1),(1,0,0),(0,1,0)); Q = ((0,1,0),(0,0,1),(1,0,0)); I = ((1,0,0),(0,1,0),(0,0,1))
mots = [(P,(2,0,0)),(P,(0,2,2)),(Q,(0,2,0)),(Q,(2,0,2)),(I,(0,0,2)),(I,(2,2,0))]
mots = [(tuple(tuple(F3(r)) for r in A), F3(t)) for A,t in mots]
c = build(corners, mots, [F3((4,0,0)),F3((0,4,0)),F3((0,0,4))])
r = c.check(); print({k: r[k] for k in r if k not in ('volQ','delta')}, r['volQ'], r['delta'])
print(lean('pc', c))
print("FINAL ok" if r['all'] else "FINAL FAIL")
