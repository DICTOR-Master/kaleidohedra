"""Reading 2, step 2 (DICTO's pyrochlore heptahedra; with Claude (Anthropic)). Inside a cone the heptahedra touch as the fcc lattice
(hepta_contacts.py: faces along +-e_i, edges along +-(e_i - e_j)). Which selections of heptahedra, periodic mod 2 in the cone
coordinates (a union of the 8 classes n mod 2), have a pyrochlore contact graph: every chosen piece touches exactly 6 chosen pieces,
which split into two groups of three, each group with the piece forming 4 mutually touching pieces, the two groups not touching each
other? Exhaustive over all 2^8 unions. Prints the pyrochlore selections."""
import itertools
NB = sorted({tuple(s * x for x in e) for s in (1, -1) for e in [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, -1, 0), (1, 0, -1), (0, 1, -1)]})
add = lambda a, b: tuple(x + y for x, y in zip(a, b)); sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
CL = list(itertools.product((0, 1), repeat=3))
def pyro(sel):
    if not sel: return False
    for c in sel:                                   # periodic: test one representative of each chosen class
        ch = [d for d in NB if tuple(x % 2 for x in add(c, d)) in sel]
        if len(ch) != 6: return False
        touch = lambda a, b: sub(a, b) in NB
        tets = [q for q in itertools.combinations(ch, 3) if all(touch(a, b) for a, b in itertools.combinations(q, 2))]
        if len(tets) != 2 or set(tets[0]) & set(tets[1]): return False
        if any(touch(a, b) for a in tets[0] for b in tets[1]): return False
    return True
found = [sel for k in range(1, 9) for sel in itertools.combinations(CL, k) if pyro(set(sel))]
for s in found:
    print('pyrochlore selection, classes n mod 2:', s, '| tetrahedra at (0,0,0):',
          [sorted(q) for q in itertools.combinations([d for d in NB if tuple(x % 2 for x in d) in s], 3)
           if all(sub(a, b) in NB for a, b in itertools.combinations(q, 2))] if (0, 0, 0) in s else '-')
print(len(found), 'selections')
print('FINAL ok' if found else 'FINAL FAIL: no pyrochlore selection')
