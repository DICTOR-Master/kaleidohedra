"""Inclined prisms, pilot (13 Dec 2026; with Claude (Anthropic)); float.
Column construction: the prism over P with lateral v fills space if P' (P projected along v onto the plane normal to v)
tiles the plane. P' is P squeezed along the tilt direction; up to similarity every affine image M P, M = R(-phi) diag(1, lam) R(phi),
0 < lam <= 1, occurs (lam = cos of the tilt from vertical). For sample members of types 2-9 (Goldberg's conditions, a = EA ... e = DE)
find all (phi, lam) at which M P is again of type 2 (codimension 2: isolated tilts expected) or of the member's own type, under all
10 labellings (5 turns x mirror). Prints per member the solution sets; FINAL line conditional on controls (lam = 1 found for own type;
type-2 control member finds its glide-axis curve)."""
import numpy as np, itertools, time
from scipy.optimize import least_squares
pi = np.pi; rng = np.random.default_rng(7)
def angs(P): return [np.angle((P[i-1]-P[i])/(P[(i+1)%5]-P[i])) % (2*pi) for i in range(5)]
def sides(P): A,B,C,D,E = P; return [abs(A-E), abs(B-A), abs(C-B), abs(D-C), abs(E-D)]
def res(t, P):
    A,B,C,D,E = angs(P); a,b,c,d,e = sides(P)
    return {2: [C+E-pi, a-d], 3: [A-2*pi/3, C-2*pi/3, D-2*pi/3, a-b, d-c-e], 4: [A-pi/2, C-pi/2, a-b, c-d],
            5: [A-pi/3, C-2*pi/3, a-b, c-d], 6: [A+B+D-2*pi, A-2*C, a-b, a-e, c-d], 7: [2*B+C-2*pi, 2*D+A-2*pi, a-b, b-c, c-d],
            8: [2*A+B-2*pi, 2*C+D-2*pi, a-b, b-c, c-d], 9: [E-pi/2, A+D-pi, B-(pi+D)/2, C-(pi-D/2), e-a, a-d-b]}[t]
def pent(x): return [1+0j, x[0]+1j*x[1], x[2]+1j*x[3], x[4]+1j*x[5], 0j]
def ok(P):
    A = angs(P); s = sides(P); ar = sum((P[i].conjugate()*P[(i+1)%5]).imag for i in range(5))
    return ar > 0 and all(0.08 < x < pi-0.08 for x in A) and min(s) > 0.08*max(s)
def member(t):
    reg = [np.exp(2j*pi*k/5) for k in range(5)]
    while True:
        base = [(z - reg[4])/(reg[0]-reg[4]) for z in reg]   # E=0, A=1
        x0 = np.array([base[1].real, base[1].imag, base[2].real, base[2].imag, base[3].real, base[3].imag]) + rng.normal(0, .25, 6)
        r = least_squares(lambda x: res(t, pent(x)), x0, xtol=1e-15, ftol=1e-15, gtol=1e-15)
        P = pent(r.x)
        if max(map(abs, res(t, P))) < 1e-11 and ok(P): return P
def labellings(P):
    out = []
    for m in (0, 1):
        Q = P if m == 0 else [z.conjugate() for z in P[::-1]]
        for r in range(5): out.append(((m, r), Q[r:] + Q[:r]))
    return out
def M(phi, lam, P):
    w = np.exp(1j*phi); return [w*((z/w).real + 1j*lam*(z/w).imag) for z in P]
def solve(P, t):
    sols = []
    for phi0, lam0 in itertools.product(np.linspace(0, pi, 18, endpoint=False), np.linspace(0.1, 1.0, 10)):
        for lab in range(10):
            f = lambda x: res(t, labellings(M(x[0], x[1], P))[lab][1])
            try: r = least_squares(f, [phi0, lam0], bounds=([-1, 0.03], [pi+1, 1.0]), xtol=1e-15, ftol=1e-15, gtol=1e-15)
            except Exception: continue
            if max(map(abs, f(r.x))) < 1e-10:
                phi = r.x[0] % pi; lam = r.x[1]
                if lam > 1-1e-7: phi = 0.0
                if not any(abs(phi-p) < 1e-5 and abs(lam-l) < 1e-5 for p, l, _ in sols): sols.append((phi, lam, lab))
    return sols
t0 = time.time(); ctrl_own = True; ctrl2 = None
for t in [2, 3, 4, 5, 6, 7, 8, 9]:
    for k in range(2):
        P = member(t)
        own = solve(P, t); two = solve(P, 2) if t != 2 else own
        ctrl_own &= any(l > 1-1e-7 for _, l, _ in own)
        if t == 2 and k == 0: ctrl2 = len(own)
        fmt = lambda S: sorted({(round(p, 4), round(l, 4)) for p, l, _ in S})
        print(f'type {t} member {k}: angles(deg) {np.round(np.degrees(angs(P)),2).tolist()}', flush=True)
        print(f'   own type at {len(own)} tilts: {fmt(own)[:8]}{" ..." if len(own) > 8 else ""}')
        if t != 2: print(f'   type 2 at {len(two)} tilts: {fmt(two)[:8]}{" ..." if len(two) > 8 else ""}')
print('time', round(time.time()-t0), 's')
print('FINAL ok' if ctrl_own and ctrl2 and ctrl2 > 3 else 'FINAL controls failed', ctrl_own, ctrl2)
