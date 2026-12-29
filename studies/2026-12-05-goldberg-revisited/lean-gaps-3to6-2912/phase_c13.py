"""Lean gaps Parts III-VI (29 Dec 2026): the rows of the Dirichlet region of the 13-I family against two curves in the
(a, h^2) plane, exact arithmetic. With t = |1/2 - 2a| and D = h^2, the computation finds:
  D < t: 13-I, 1(10)20-1(20);  D = t: 13-I-0, 850-3(16);  t < D < 1/4 + t^2: 8060-(24) (the row of 14-VIII);
  D = 1/4 + t^2: (12)0-68;  D > 1/4 + t^2: 4080-2(16).
The first curve comes from curve_c13.py (a corner of 13-I reaches one more bisector plane: factor 2D + 4a - 1); the second
was found by bracketing and is tested here. A computation at the listed points, not a proof.
Run on the compute host: python3 phase_c13.py. With Claude (Anthropic)."""
exec(open(__file__.replace('phase_c13.py', 'scan_c13.py')).read().split("rows = {}")[0].replace('scan_c13.py', 'phase_c13.py'))
WANT = ['1(10)20-1(20)', '850-3(16)', '8060-(24)', '(12)0-68', '4080-2(16)']
bad = 0
for a in [R(1, 24), R(1, 12), R(1, 8), R(1, 6), R(1, 5), R(5, 24), R(7, 24), R(1, 3), R(3, 8), R(11, 24)]:
    t = abs(R(1, 2) - 2 * a); c2 = R(1, 4) + t * t; e = R(1, 200)
    pts = [t - min(e, t / 2), t, (t + c2) / 2, c2, c2 + e]
    got = [cell(a, D)[4] for D in pts]
    ok = got == WANT; bad += not ok
    print(str(a), 't =', t, 'curve 2 at', c2, got, 'ok' if ok else 'DIFFERENT')
print('ALL AS STATED' if bad == 0 else f'{bad} values of a differ')
