"""DICTO 16 Dec 2026: "the heptahedra give the same values as atoms when stacked" -> "test the stacked heptahedra". The one-piece
tilings of #127 (heptahedron H, every stacking word; cores on the diamond-type network, bonds = whole shared hexagons, Theorem 2(b),
machine-checked) give the atoms' sequences through the hexagon contacts by construction. The real test: the FULL contact network of the
pieces (touching along positive area: hexagons, triangles on parts of pentagons, ...). Do the 4H piece of the hexagonal layer and the 8H
piece of the middle cubic layer, which share the atom sequence A403005, also share their contact-network sequence? Uses the exact
contact code of studies/2026-12-02-hepta-diamond-stacking/contacts.py unchanged. Words: one letter per layer plane (h = eclipsed).
With Claude (Anthropic)."""
import os, sys
RAD = float(os.environ.get('RAD', '6')); KMAX = int(os.environ.get('KMAX', '10'))
sys.argv = [sys.argv[0], '3', str(RAD), str(KMAX)]
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
out = {}
for name, unit in (('4H', 'hc'), ('8H', 'hccc')):
    p = len(unit); L = 6 * p + 5; w = (unit * L)[:L - 1]
    ctx = lambda j, u=unit: ''.join(u[(m - 1) % len(u)] for m in (j - 1, j, j + 1, j + 2))
    P = apply_word(build(L, RAD), w); E = contacts_exact(P)
    inner = [i for i, q in enumerate(P) if 4 < q['s0'] < 4 * L - 4 and q['r0'] < RAD - 4]
    rule, key, cons = rule_of(P, E, ctx, inner); closed = all(kk in rule for v in rule.values() for kk in v[2])
    hexE = {(i, j) for i, j in E if len(set(P[i]['C']) & set(P[j]['C'])) == 6}
    rh, keyh, consh = rule_of(P, hexE, ctx, inner)
    print(f'{name} ({unit}): {len(P)} pieces, rule consistent {cons} closed {closed}; hexagon rule consistent {consh}; kinds {len(rule)}', flush=True)
    for k0 in sorted(rule, key=lambda k: k[1]):
        cs, _ = count(rule, k0, KMAX); hs, _ = count(rh, k0, KMAX) if k0 in rh else ([], [])
        out[(name, k0)] = (cs, hs)
        print(f'   planes {k0[1]}: contacts {len(rule[k0][1])}; contact network {cs}; hexagon (atom) network {hs}', flush=True)
print('MATCHES across 4H and 8H:')
names = list(out)
for i, a in enumerate(names):
    for b in names[i + 1:]:
        if a[0] != b[0]:
            same_h = out[a][1] == out[b][1]; same_c = out[a][0] == out[b][0]
            if same_h or same_c: print(f'   {a[0]} {a[1][1]} ~ {b[0]} {b[1][1]}: atom sequences equal {same_h}; contact sequences equal {same_c}')
print('FINAL ok' if out else 'FINAL FAIL')
