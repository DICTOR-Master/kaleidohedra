# the truncated octahedron |x|,|y|,|z| <= 2, |x|+|y|+|z| <= 3 tiles by the BCC lattice (one copy)
from fractions import Fraction as F
H=[((s,0,0),2) for s in (1,-1)]+[((0,s,0),2) for s in (1,-1)]+[((0,0,s),2) for s in (1,-1)]
H+=[((a,b,c),3) for a in (1,-1) for b in (1,-1) for c in (1,-1)]
H=[(tuple(F(x) for x in n),F(l)) for n,l in H]
mots=[(((1,0,0),(0,1,0),(0,0,1)),(0,0,0))]
basis=[(4,0,0),(0,4,0),(2,2,2)]
PFX='to'; OUT='/tmp/tocert.lean'
exec(open(__file__.replace('gen_to.py','gencert_core.py')).read())
