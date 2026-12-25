"""Part V / 13-I (25 Dec 2026), after DICTO's reading of Goldberg's Figures 5-7: each drawn layer holds ONE orientation class
of the pentagons (upper layer: the upright pairs; hatched lower layer: the sideways pairs), so the layers interlock. Model: the
p4g orbit of (a, 1/2 - a) (pentagons of type 4), the points of rotation classes 0, 2 at heights 2kh and of classes 1, 3 at
heights (2k+1)h (a quarter turn about a 4-fold centre raises by h: a 4_2 screw), optionally the second class moved by (t, -t)
along the mirror line. Cells = Dirichlet cells (exact, rational a, t, h^2); all congruent (one orbit of a space group), so they
fill space by construction. Look for Goldberg's rows: 14-VIII F14 E36 8060-(24); 13-I F13 E32 1(10)20-1(20); 13-I-0 F13 E30 850-3(16).
With Claude (Anthropic)."""
import os, sys
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'pinunions9.py')).read(); exec(src[:src.index('allok = True\ndef target')])
def points(a, h2, t):
    b = Fr(1, 2) - a; base = [(a, b), (-b, a), (-a, -b), (b, -a)]
    out = []
    for c, (x, y) in enumerate(base):
        sx, sy = (t, -t) if c % 2 else (Fr(0), Fr(0))
        for i in range(-2, 3):
            for j in range(-2, 3):
                for k in (-2, -1, 0, 1, 2):
                    out.append((x + i + sx, y + j + sy, 2 * k + (c % 2)))   # z in units of h
    return out
def cell(a, h2, t):
    P = points(a, h2, t); p = (a, Fr(1, 2) - a, 0); H = []
    for q in P:
        if q == p: continue
        dx, dy, k = q[0] - p[0], q[1] - p[1], q[2]
        if dx * dx + dy * dy + k * k * h2 > Fr(9, 4) + 4 * h2: continue
        H.append(((2 * dx, 2 * dy, 2 * k * h2), q[0]**2 + q[1]**2 - p[0]**2 - p[1]**2 + k * k * h2))
    H.sort(key=lambda nd: nd[1] * nd[1] / (nd[0][0]**2 + nd[0][1]**2 + nd[0][2]**2 / h2))
    box = [((Fr(s if i == 0 else 0), Fr(s if i == 1 else 0), Fr(s if i == 2 else 0)), Fr(50 if i < 2 else 500)) for i in range(3) for s in (1, -1)]
    act = H[:10]; rest = H[10:]
    while True:
        V = polyF(act + box); bad = [nd for nd in rest if any(dot(nd[0], v) > nd[1] for v in V)]
        if not bad: break
        act += bad[:6]; rest = [nd for nd in rest if nd not in bad[:6]]
    assert all(abs(v[0]) < 40 and abs(v[1]) < 40 and abs(v[2]) < 400 for v in V), 'unbounded'
    act = [nd for nd in act if sum(1 for v in V if dot(nd[0], v) == nd[1]) >= 3]
    V = polyF(act); return sig(V, act)
T14, T13, T130 = 'F14 E36 8060-(24)', 'F13 E32 1(10)20-1(20)', 'F13 E30 850-3(16)'
seen = {}
As = [Fr(k, 100) for k in (4, 8, 12, 16, 18, 20, 22, 24)]
Hs = [Fr(k, 200) for k in (1, 2, 4, 6, 8, 11, 14, 17, 20, 25, 30, 40, 60, 100)]
Ts = [Fr(0)] + [Fr(k, 40) for k in (1, 2, 3, 4, 5, 6, 8, 10)] + [Fr(-k, 40) for k in (1, 2, 4, 6, 8)]
for t in Ts:
    for a in As:
        row = []
        for h2 in Hs:
            try: s = cell(a, h2, t)
            except Exception as e: s = 'ERR ' + type(e).__name__
            seen.setdefault(s, []).append((str(t), str(a), str(h2))); row.append(s.split()[0] + ('*' if s in (T14, T13, T130) else ''))
        print(f't = {t}, a = {a}: ' + ' '.join(row), flush=True)
print(len(seen), 'different cells:')
for s, L in sorted(seen.items(), key=lambda kv: -len(kv[1])): print('  ', s, 'e.g. (t, a, h^2) =', L[0], f'({len(L)})')
for nm, T in (('14-VIII', T14), ('13-I', T13), ('13-I-0', T130)):
    print(f"Goldberg's {nm} row ({T}) found:", T in seen, seen.get(T, [])[:6])
