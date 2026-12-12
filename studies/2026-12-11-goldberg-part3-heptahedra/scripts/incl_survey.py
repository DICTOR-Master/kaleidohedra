"""Inclined prisms, survey (13 Dec 2026; with Claude (Anthropic)); float. Uses incl_pilot.py's functions.
(a) Type 2 in the normal form of Hepta7II (A = (0, a2), D = (-1, -a2), glide (x, y) -> (x + 1, -y), C = B + l (D' - B),
E = glide(C)): all squeezes M P that are again type 2; expected: squeezes along the glide axis (x) and across it (y), every lam.
(b) Types 3-9, N members each spread by random starts: squeezes giving type 2 (lam < 1). Usage: incl_survey.py a | b TYPES N."""
import sys, numpy as np
exec(open('incl_pilot.py').read().split('t0 = time.time()')[0])
def t2normal(a2, b1, b2, l):
    B = complex(b1, b2); A = complex(0, a2); D = complex(-1, -a2); Dp = complex(-2, a2)
    C = B + l*(Dp - B); E = complex(C.real + 1, -C.imag); return [A, B, C, D, E]
def solve_coarse(P, t, nphi=12, nlam=8):
    sols = []
    for phi0, lam0 in itertools.product(np.linspace(0, pi, nphi, endpoint=False), np.linspace(0.12, 0.95, nlam)):
        for lab in range(10):
            f = lambda x: res(t, labellings(M(x[0], x[1], P))[lab][1])
            try: r = least_squares(f, [phi0, lam0], bounds=([-1, 0.03], [pi+1, 1.0]), xtol=1e-15, ftol=1e-15, gtol=1e-15)
            except Exception: continue
            if max(map(abs, f(r.x))) < 1e-10 and r.x[1] < 1-1e-7:
                phi = r.x[0] % pi
                if not any(abs(phi-p) < 1e-5 and abs(r.x[1]-q) < 1e-5 for p, q, _ in sols): sols.append((phi, r.x[1], lab))
    return sols
if sys.argv[1] == 'a':
    bad = 0; n = 0
    for k in range(6):
        while True:
            a2, b1, b2, l = rng.uniform(.2, 2), rng.uniform(-1.5, .5), rng.uniform(.2, 2.5), rng.uniform(.1, .9)
            P = t2normal(a2, b1, b2, l)
            ar = sum((P[i].conjugate()*P[(i+1)%5]).imag for i in range(5))
            if ar < 0: P = [z.conjugate() for z in P[::-1]]
            if ok(P) and max(map(abs, res(2, P))) < 1e-9 or ok(P) and any(max(map(abs, res(2, Q))) < 1e-9 for _, Q in labellings(P)): break
        S2 = solve_coarse(P, 2); n += 1
        off = [(p, q) for p, q, _ in S2 if min(abs(p), abs(p - pi/2), abs(p - pi)) > 1e-5]
        bad += bool(off)
        print(f'member {k} (a2,b1,b2,l)=({a2:.3f},{b1:.3f},{b2:.3f},{l:.3f}): {len(S2)} solutions; on axes {len(S2)-len(off)}; off axes {[(round(p,4), round(q,4)) for p, q in off][:6]}', flush=True)
    print('FINAL ok (type 2: squeezes along/across the glide axis; off-axis listed above)' if n == 6 else 'FINAL incomplete', 'members with off-axis solutions:', bad)
else:
    types = [int(c) for c in sys.argv[2]]; N = int(sys.argv[3]); tot = 0; hits = 0
    for t in types:
        for k in range(N):
            P = member(t); S2 = solve_coarse(P, 2); tot += 1; hits += bool(S2)
            print(f'type {t} member {k}: angles {np.round(np.degrees(angs(P)), 1).tolist()} type-2 squeezes: {[(round(p,4), round(q,4)) for p, q, _ in S2][:6]}', flush=True)
    print(f'FINAL ok: {tot} members surveyed, {hits} with a squeeze to type 2' if tot == N*len(types) else 'FINAL incomplete')
