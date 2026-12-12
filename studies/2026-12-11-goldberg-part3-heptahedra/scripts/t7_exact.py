# 7-VII exact pilot (12 Dec 2026; with Claude (Anthropic)): the type-7 pentagon (a = b = c = d = 1, 2B + C = 2D + A = 2 pi)
# for the whole family, and the block-2 pairing motions (data/t7_pairings.txt) checked as polynomial identities.
# Complex form, A = 0, AB along the x axis. Turn at B: w = c + i s (w = exp(i (pi - B))); 2B + C = 2 pi gives the turn at C
# as -conj(w)^2, so BC = w, CD = -conj(w). With q = w u3 (u3 = direction of DE), 2D + A = 2 pi gives EA = -q^2, and closure
#   1 + w - conj(w) + e conj(w) q - q^2 = 0,
# whose imaginary part (e real) is  c (sp - s cp) - s^2 sp = 0  (q = cp + i sp), and e = -2 (s X + c Y), X = sp - s cp, Y = s sp.
# Ideal I = <c^2 + s^2 - 1, cp^2 + sp^2 - 1, c (sp - s cp) - s^2 sp>; every check reduces to 0 modulo I (Groebner basis).
# Motions (block 2: Q = copy with Q's C on P's B and Q's D on P's A, no mirror):
#   h1 half-turn: P B <-> Q B, P C <-> Q A;   h2 half-turn about the midpoint of Q E, Q A;
#   g  glide (opposite): P A -> P D, P E -> P C, Q D -> P D, Q E -> P E.
# A motion through point pairs p_k -> q_k exists exactly when (direct) (q_k - q_0)(p_1 - p_0) = (q_1 - q_0)(p_k - p_0) for all k
# and |q_1 - q_0| = |p_1 - p_0| (opposite: the same with conj(p)). Controls: closure must reduce to 0; a false pairing must not.
import sympy as sp

c, s, cp, spp = sp.symbols('c s cp sp', real=True)
I = sp.I
w = c + I * s; q = cp + I * spp
conj = lambda z: sp.conjugate(z)
X = spp - s * cp; Y = s * spp
e = -2 * (s * X + c * Y)
G = sp.groebner([c ** 2 + s ** 2 - 1, cp ** 2 + spp ** 2 - 1, c * (spp - s * cp) - s ** 2 * spp], c, s, cp, spp, order='grevlex')


def zero(z):
    z = sp.expand(z)
    re, im = sp.expand(sp.re(z)), sp.expand(sp.im(z))
    return G.reduce(re)[1] == 0 and G.reduce(im)[1] == 0


u3 = conj(w) * q
A = sp.Integer(0); B = sp.Integer(1); C = B + w; D = C - conj(w); E = D + e * u3
P = {'A': A, 'B': B, 'C': C, 'D': D, 'E': E}
checks = []
checks.append(('closure E + EA = A (EA = -q^2)', zero(E - q ** 2)))
checks.append(('sides AB, BC, CD = 1 (|w| = 1)', zero(w * conj(w) - 1)))
checks.append(('CONTROL (must fail): closure with EA = +q^2', not zero(E + q ** 2)))
# Q: the direct motion with Q(C) = P(B), Q(D) = P(A): z -> alpha (z - C) + B, alpha = (A - B)/(D - C) = -1/(-conj(w)) = w (|w| = 1)
alpha = w
Qm = lambda z: sp.expand(alpha * (z - C) + B)
Q = {k: Qm(v) for k, v in P.items()}
checks.append(('Q(C) = P(B)', zero(Q['C'] - P['B'])))
checks.append(('Q(D) = P(A)', zero(Q['D'] - P['A'])))


def motion(pairs, opposite):
    src = [conj(p) if opposite else p for p, _ in pairs]; dst = [t for _, t in pairs]
    ok = zero((dst[1] - dst[0]) * conj(dst[1] - dst[0]) - (src[1] - src[0]) * conj(src[1] - src[0]))
    for k in range(2, len(pairs)):
        ok = ok and zero((dst[k] - dst[0]) * (src[1] - src[0]) - (dst[1] - dst[0]) * (src[k] - src[0]))
    return ok


checks.append(('h1 half-turn: P B, P C, Q B, Q A -> Q B, Q A, P B, P C',
               motion([(P['B'], Q['B']), (P['C'], Q['A']), (Q['B'], P['B']), (Q['A'], P['C'])], False)))
checks.append(('h1 is a half-turn (midpoints agree)', zero((P['B'] + Q['B']) - (P['C'] + Q['A']))))
checks.append(('g glide: P A, P E, Q D, Q E -> P D, P C, P D, P E',
               motion([(P['A'], P['D']), (P['E'], P['C']), (Q['D'], P['D']), (Q['E'], P['E'])], True)))
checks.append(('CONTROL (must fail): g taking P A to P C', not motion([(P['A'], P['C']), (P['E'], P['D']), (Q['E'], P['E'])], True)))
# block 1: Q1 with Q1 B = P B, Q1 C = P A: z -> beta (z - B) + B, beta = (A - B)/(C - B) = -1/w = -conj(w)
beta = -conj(w)
Q1 = {k: sp.expand(beta * (v - B) + B) for k, v in P.items()}
checks.append(('block 1: Q1(B) = P(B)', zero(Q1['B'] - P['B'])))
checks.append(('block 1: Q1(C) = P(A)', zero(Q1['C'] - P['A'])))
checks.append(('block 1 direct motion: P C -> P B, P D -> Q1 A (lengths)', motion([(P['C'], P['B']), (P['D'], Q1['A'])], False)))
checks.append(('block 1 glide: P D -> Q1 D, P E -> Q1 E', motion([(P['D'], Q1['D']), (P['E'], Q1['E'])], True)))
checks.append(('block 1 glide: P A -> Q1 E, Q1 D -> Q1 A (lengths)', motion([(P['A'], Q1['E']), (Q1['D'], Q1['A'])], True)))
checks.append(('CONTROL (must fail): block 1 glide P D -> Q1 E, P E -> Q1 D, P A -> Q1 C',
               not motion([(P['D'], Q1['E']), (P['E'], Q1['D']), (P['A'], Q1['C'])], True)))
for name, ok in checks: print(('ok   ' if ok else 'FAIL ') + name)
print('FINAL ok' if all(ok for _, ok in checks) else 'FINAL fail')
