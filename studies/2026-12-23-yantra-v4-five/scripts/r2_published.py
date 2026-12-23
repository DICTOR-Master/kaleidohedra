"""Kulaichev's (b), (c), (d) and admissibility for Huet's classical yantra and Kaivalyasrama's 48-grid (rhombus.py's model).
(b), (c): power of t1's and t9's right corner w^2 + b^2 - b (0 = on the circle); (d): incircle centre depth minus 1/2."""
import sys, os
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-08-sri-yantra/scripts'))
os.chdir(os.path.expanduser('~/k-research/studies/2026-11-08-sri-yantra/scripts'))
import mpmath as mp
mp.mp.dps = 40
import rhombus as rh
nout = 0
for name, P, Q, R, S in [('Huet classical', mp.mpf('0.332'), mp.mpf('0.537'), mp.mpf('0.602'), mp.mpf('0.835')),
                         ('Kaivalyasrama grid', mp.mpf(17) / 48, mp.mpf(27) / 48, mp.mpf(30) / 48, mp.mpf(42) / 48)]:
    u, v = rh.su(R), rh.sv(P)
    for root in (1, 0):
        try:
            t = rh.yantra(u, v, Q, S) if root == 1 else None
        except Exception as e:
            print(name, 'error', e); t = None
        if t is None: continue
        cb, cc, dd = rh.extra(t)
        print(f'{name}: u={mp.nstr(u, 8)} v={mp.nstr(v, 8)} (b) power {mp.nstr(cb, 4)} (c) power {mp.nstr(cc, 4)} (d) offset {mp.nstr(dd, 4)} admissible {rh.order_ok(t, mp.mpf(10)**-30)}')
        nout += 1
print('FINAL ok' if nout == 2 else f'FINAL FAIL {nout} of 2 yantras evaluated')
