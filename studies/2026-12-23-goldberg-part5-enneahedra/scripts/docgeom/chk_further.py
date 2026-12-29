"""Five further Dirichlet regions of GoldbergFurther and the 9-VI wording (usage: chk_further.py <entry dir>). The 9-VI line tests the claim as it stood before the 29 Dec fix; verify_new.py checks the new wording."""
import sys, re, os; sys.path.insert(0, '.')
src = open('chk5b.py').read()
exec(src.split('K23 = [')[0])
D = os.path.join(sys.argv[1], 'GoldbergFurther') + os.sep  # the entry directory
def corners(mod):
    s = open(D + mod + '.lean').read()
    m = re.search(r'def p5k\w+Corners : List Q3 := \[(.*?)\]\n', s, re.S)
    return [tuple(F(x.strip()) for x in t.split(',')) for t in re.findall(r'!\[([^\]]*)\]', m.group(1))]
Pn3m = closure([(M, Z) for M in Td] + [(tuple(tuple(-x for x in r) for r in M), (h,h,h)) for M in Td], [Z]); print('Pn-3m ops', len(Pn3m))
g220 = (((0,1,0),(1,0,0),(0,0,1)), (F(1,4), F(1,4), F(1,4)))
I43d = closure(P213() + [g220], Icen); print('I-43d ops', len(I43d))
groups['Pn-3m (224)'] = (Pn3m, [Z]); groups['I-43d (220)'] = (I43d, Icen)
for mod, p, grp, sym, nE in (('P5KB', (F(1,12),F(1,3),F(1,3)), 'Pn-3m (224)', '252-38', 18), ('P5KC', (F(1,24),F(7,24),F(5,12)), 'I432 (211)', '1125-127', 17),
                             ('P5KD', (0,0,F(1,8)), 'I-43d (220)', '36-143', 15), ('P5KE', (F(1,24),F(5,24),F(7,24)), 'I4_132 (214)', '1026-135', 16),
                             ('P5KF', (F(1,12),F(1,3),F(1,3)), 'I4_132 (214)', '216-135', 16)):
    P = hull(corners(mod)); ops, cen = groups[grp]
    a, b, c, nf = dirichlet_check(P, p, orbit(tuple(map(F, p)), ops, cen))
    s = show(mod, P)
    rep('%s: Dirichlet region of %s under %s; %s, %d edges, nine faces' % (mod, p, grp, sym, nE), a and b and c and s['sym'] == sym and s['E'] == nE and s['F'] == 9, (a, b, c, s['sym']))
# 9-VI: the quarter of 16-I nearest one hexagon: q16cone contains exactly one hexagonal face of 16-I
c16 = [(-3,-1,1),(-3,1,-1),(-2,-2,2),(-2,2,-2),(-1,-3,1),(-1,-1,3),(-1,1,-3),(-1,3,-1),(1,-3,-1),(1,-1,-3),(1,1,3),(1,3,1),(2,-2,-2),(2,2,2),(3,-1,-1),(3,1,1)]
cell16 = hull(c16)
hexes = [on for on in cell16.faces.values() if len(on) == 6]
inq = [all(v[1]+v[2] >= 0 and v[0]+v[2] >= 0 and v[0]+v[1] >= 0 for v in on) for on in hexes]
rep('9-VI: cell16Quarter (q16cone) holds exactly one of the four hexagons of 16-I', sum(inq) == 1, inq)
print('SUMMARY', sum(1 for _, o in R if o), 'RIGHT', sum(1 for _, o in R if not o), 'WRONG')
