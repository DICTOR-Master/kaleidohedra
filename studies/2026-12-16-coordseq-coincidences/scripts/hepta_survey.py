"""DICTO 16 Dec 2026: "progress on heptahedra parallel counts with atoms?" Survey across stackings, in parallel with the atoms' survey
(coinc.py): for every stacking of period <= PMAX (as h/c words), #127's one-piece tiling, every piece kind: (1) the hexagon-contact
sequence (= the atom sequence, control), (2) the FULL contact-network sequence (contacts.py, exact). Then: which pieces of DIFFERENT
stackings share their full contact sequence (the heptahedra's own coincidences), and for every pair with equal atom sequences, whether
the contact sequences are equal too. Uses contacts.py unchanged. With Claude (Anthropic)."""
import os, sys, itertools
from collections import defaultdict
RAD = float(os.environ.get('RAD', '6')); KMAX = int(os.environ.get('KMAX', '8')); PMAX = int(os.environ.get('PMAX', '6'))
sys.argv = [sys.argv[0], '3', str(RAD), str(KMAX)]
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
def hcwords(pmax):
    seen = set(); out = []
    for p in range(1, pmax + 1):
        for w in itertools.product('hc', repeat=p):
            w = ''.join(w)
            if any(p % q == 0 and w == w[:q] * (p // q) for q in range(1, p)): continue
            rots = [w[i:] + w[:i] for i in range(p)]; c = min(rots + [r[::-1] for r in rots])
            if c not in seen: seen.add(c); out.append(c)
    return out
atom = defaultdict(set); cont = defaultdict(set); both = {}
WL = hcwords(PMAX)
for wi, unit in enumerate(WL):
    print(f'PROGRESS {wi / len(WL):.3f} word {unit} ({wi + 1} of {len(WL)})', flush=True)
    p = len(unit); L = 6 * p + 5; w = (unit * L)[:L - 1]
    ctx = lambda j, u=unit: ''.join(u[(m - 1) % len(u)] for m in (j - 1, j, j + 1, j + 2))
    P = apply_word(build(L, RAD), w); E = contacts_exact(P)
    inner = [i for i, q in enumerate(P) if 4 < q['s0'] < 4 * L - 4 and q['r0'] < RAD - 4]
    rule, key, cons = rule_of(P, E, ctx, inner); closed = all(kk in rule for v in rule.values() for kk in v[2])
    hexE = {(i, j) for i, j in E if len(set(P[i]['C']) & set(P[j]['C'])) == 6}
    rh, keyh, consh = rule_of(P, hexE, ctx, inner)
    print(f'{unit}: {len(P)} pieces, kinds {len(rule)}, consistent {cons}, closed {closed}, hexagon rule consistent {consh}', flush=True)
    for k0 in rule:
        cs, _ = count(rule, k0, KMAX); hs, _ = count(rh, k0, KMAX) if k0 in rh else ([], [])
        cs, hs = tuple(cs), tuple(hs); atom[hs].add(unit); cont[cs].add(unit); both.setdefault((unit, k0[1]), (hs, cs))
        print(f'   {k0[1]}: atoms {list(hs)}; contacts {list(cs)}', flush=True)
print('pieces of different stackings with equal CONTACT sequences:')
for cs, us in cont.items():
    if len(us) > 1: print('  ', list(cs), sorted(us))
print('atom-equal across stackings -> contact-equal?')
pairs = defaultdict(lambda: [0, 0])
items = list(both.items())
for (a, (ha, ca)), (b, (hb, cb)) in itertools.combinations(items, 2):
    if a[0] != b[0] and ha == hb: pairs[ca == cb][0] += 1
print('   equal atoms & equal contacts:', pairs[True][0], '; equal atoms & different contacts:', pairs[False][0])
print('survey report (no claim)')
