# Goldberg Revisited Part III (DICTO, with Claude (Anthropic)): check that every theorem stated in Challenge.lean is stated
# word for word in Solution.lean, and that the definitions block of Challenge.lean (from `namespace GoldbergRevisited` to
# `-- END DEFINITIONS`) is exactly the definitions block of GoldbergRevisited/Statement.lean (Parts I and II, then the
# Part III copies in namespace Heptahedra), verbatim, in ONE module: Lean names auxiliary proof terms after the first
# definition of a module that needs one and reuses them, so a block split across modules gives different constants (met
# 13 Dec: the comparator rejected goldberg7XXXV). Definitions of the Parts I-II block must not be defined again elsewhere;
# no other library file may open the namespace Heptahedra. The comparator (scripts/verify-comparator.sh) is the final judge.
# Usage: python3 compare_statements3.py <Challenge.lean> <Solution.lean> <dir containing GoldbergRevisited/>
import re, sys, os
ch, so, root = sys.argv[1], sys.argv[2], sys.argv[3]
norm = lambda t: ' '.join(t.split())
def theorems(text):
    return {m.group(1): norm(m.group(0)) for m in re.finditer(r'^theorem (\S+)(.*?):=', text, re.S | re.M)}
def defs(text):
    return {m.group(2): norm(m.group(1)) for m in re.finditer(r'^((?:noncomputable )?def (\S+).*?)(?=\n\n|\n/-|\n--|\Z)', text, re.S | re.M)}
C, S = open(ch).read(), open(so).read()
tc, ts = theorems(C), theorems(S)
bad = 0
for n, t in tc.items():
    if ts.get(n) != t:
        bad += 1; print('THEOREM DIFFERS OR MISSING:', n)
lib = os.path.join(root, 'GoldbergRevisited')
stmt = open(os.path.join(lib, 'Statement.lean')).read()
full = stmt[stmt.index('namespace GoldbergRevisited'):stmt.index('-- END DEFINITIONS') + len('-- END DEFINITIONS')]
sblock = full[:full.index('namespace Heptahedra')].rstrip(); hblock = full[full.index('namespace Heptahedra'):]
cblock = C[C.index('namespace GoldbergRevisited'):C.index('-- END DEFINITIONS') + len('-- END DEFINITIONS')]
if cblock != full:
    bad += 1; print('DEFINITIONS BLOCK OF Challenge.lean IS NOT THE DEFINITIONS BLOCK OF Statement.lean, verbatim')
d1 = defs(sblock)
for f in sorted(os.listdir(lib)):
    if not f.endswith('.lean') or f == 'Statement.lean':
        continue
    src = open(os.path.join(lib, f)).read()
    if re.search(r'^namespace (GoldbergRevisited\.)?Heptahedra\b', src, re.M):
        bad += 1; print('namespace Heptahedra ALSO OPENED IN', f)
    for n in d1:
        if re.search(r'^(?:noncomputable )?(?:def|abbrev) ' + re.escape(n) + r'\b', src, re.M):
            bad += 1; print('DEFINITION ALSO IN', f + ':', n)
print('theorems', len(tc), 'Parts I-II definitions', len(d1), 'Part III definitions', len(defs(hblock)))
print('FINAL ok' if bad == 0 else 'FINAL FAIL (%d)' % bad)
