"""Equal great triangles (Kulaichev's (a): u = v) across the traditional window, with Huet's conditions, (b), (c), admissibility.
For each slope u: every admissible member (yfam.members), its (d) miss (incentre depth of the innermost triangle minus 1/2,
yfam.bindu), its counts (odd regions, triangles, marmas, sandhis; decimal mode at 60 digits, computed, not certified).
Natural exact slopes inside the window are listed; the golden rhombus u = sqrt(2 sqrt5 - 4) meets (a) and uv = 2/phi^3."""
import sys, os
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-20-yantra-traditional-interval/scripts'))
import mpmath as mp
mp.mp.dps = 80
import yfam
clo = mp.mpf('0.346198290229885036933'); cst = mp.mpf('0.556510833490959503531')
phi = (1 + mp.sqrt(5)) / 2
named = [('1/phi', 1 / phi), ('3/5', mp.mpf(3) / 5), ('33/56', mp.mpf(33) / 56), ('28/45', mp.mpf(28) / 45), ('2/3', mp.mpf(2) / 3),
         ('sqrt(2/phi^3) golden', mp.sqrt(2 / phi**3)), ('7/10', mp.mpf(7) / 10), ('1/sqrt2', 1 / mp.sqrt(2)),
         ('sqrt(c*) - 1e-4', mp.sqrt(cst) - mp.mpf('1e-4')), ('sqrt(c*) - 1e-6', mp.sqrt(cst) - mp.mpf('1e-6')),
         ('sqrt(c*) + 1e-6', mp.sqrt(cst) + mp.mpf('1e-6')), ('3/4 Rh345', mp.mpf(3) / 4), ('Kulaichev u', mp.mpf('0.75043851602221402440'))]
scan = [(f'scan c={float(c):.3f}', mp.sqrt(c)) for c in [mp.mpf(k) / 100 for k in range(35, 56)]]
bad = 0; rows = 0
for name, u in named + scan:
    c = u * u
    ms = yfam.members(u, u)
    for y in ms:
        dm, r = yfam.bindu(y)
        mar, san = yfam.counts_traditional(y, dig=60)
        rg = yfam.regions(y, dig=60)
        m = yfam.margin(y)
        rows += 1
        if clo < c < cst and (rg['odd'] != 43 or mar != 18 or san != 24): bad += 1
        print(f'{name:24s} u={mp.nstr(u, 20)} c={mp.nstr(c, 12)} inwin={clo < c < cst} t={mp.nstr(y["t"], 15)} S={mp.nstr(y["S"], 15)} '
              f'dmiss={mp.nstr(dm, 15)} b5={mp.nstr(y["b"][5], 12)} odd={rg["odd"]} tri={rg["odd_tri"]} rings={rg["rings"]} marma={mar} sandhi={san} adm_slack={mp.nstr(m[0], 4)} ({m[1]})', flush=True)
    if not ms: print(f'{name:24s} u={mp.nstr(u, 20)} c={mp.nstr(c, 12)}: no admissible member', flush=True)
print('FINAL ok' if rows > 0 and bad == 0 else f'FINAL FAIL rows={rows} non-traditional in window={bad}')
