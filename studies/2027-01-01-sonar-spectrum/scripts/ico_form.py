# Icosahedron: the harmonics c_k contain no logarithm (1 January 2027).
# Reason (proved by hand): every segment end of the limit measure is the projection of a vertex of the icosahedron
# other than +-A, and all ten project to the same radius and to angles that are multiples of 36 degrees; so in
# I_m(a, b) = alpha + beta Log(conj a / conj b) the Log is i * (rational multiple of pi), and c_k = ((9/2) M_k + (9/pi^2) X_k) / (45 + 90/pi^2),
# M_k (middle cones) and X_k (axis cones) each of the form x + y pi, x, y algebraic.  Here (observed, integer relation search, not a proof of the field): find x_k, y_k in Q(phi)
# from 300-digit balls of c_k, and re-check each relation on the ball.
# Usage: ico_form.py KMAX OUT.json
import sys, json
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
import spec
from flint import arb, acb, ctx
import mpmath as mp
KMAX = int(sys.argv[1]); OUT = sys.argv[2]
mp.mp.dps = 300
P = spec.pieces_I(); out = []
PHI = (1 + arb(5).sqrt()) / 2
TI = 45 + 90 / arb.pi() ** 2; WAX = 9 / arb.pi() ** 2 / TI; WMID = arb(9) / 2 / TI
AXP = [(arb(1), a, b) for w, a, b in P if (w - WAX).contains(0)]
MIDP = [(w / WMID, a, b) for w, a, b in P if not (w - WAX).contains(0)]
assert len(AXP) == 10 and len(MIDP) == 30
for k in range(10, KMAX + 1, 10):
  row = dict(k=k)
  for nm, PP in (('M', MIDP), ('X', AXP)):
    c = spec.ck_pieces(PP, k).real
    x = mp.mpf(c.mid().str(320, radius=False))
    ph = (1 + mp.sqrt(5)) / 2
    s = mp.sqrt(10 + 2 * mp.sqrt(5)); B = [1, ph, s, s * ph]; B = B + [b * mp.pi for b in B]
    rel = mp.pslq([x] + B, maxcoeff=10 ** 40, maxsteps=10 ** 6)
    ok = None; form = None
    if rel and rel[0] != 0:
        sb = (10 + 2 * arb(5).sqrt()).sqrt(); Bb = [arb(1), PHI, sb, sb * PHI]; Bb = Bb + [b * arb.pi() for b in Bb]
        val = -sum((q * b for q, b in zip(rel[1:], Bb)), arb(0)) / rel[0]
        ok = bool((val - c).contains(0)) and c.rad() < arb('1e-250')
        names = ['1', 'phi', 's', 's phi', 'pi', 'phi pi', 's pi', 's phi pi']
        form = 'c_%d = -(%s) / %d,  s = sqrt(10 + 2 sqrt5)' % (k, ' + '.join('%d %s' % (q, nm_) for q, nm_ in zip(rel[1:], names) if q), rel[0])
    print(k, form, 'holds on the 300-digit ball:', ok, flush=True)
    row[nm] = dict(relation=rel, form=form.replace('c_', nm + '_') if form else None, holds_on_ball=ok, ball_radius=c.rad().str(3))
  ck = (WMID * spec.ck_pieces(MIDP, k).real + WAX * spec.ck_pieces(AXP, k).real); row['c_k_check'] = ck.str(30)
  out.append(row)
json.dump(out, open(OUT, 'w'), indent=1)
print('FINAL done')
