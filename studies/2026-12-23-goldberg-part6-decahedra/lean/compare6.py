# Goldberg Revisited Part VI (DICTO, with Claude (Anthropic)): adapted from Part IV's compare_statements.py. Check that every
# theorem stated in Challenge.lean is stated word for word in Solution.lean, and that the definitions block of Challenge.lean
# (from `namespace GoldbergRevisited` to `-- END DEFINITIONS`) is the Parts I-II block of GoldbergRevisited/Statement.lean
# followed by its namespace Decahedra (inserted right after the Parts I-II block, before Heptahedra; verbatim; no proofs or matches).
# Definitions of the Parts I-II block must not be defined again elsewhere; no other library file may open namespace Decahedra.
# The comparator (scripts/verify-comparator.sh) is the final judge.
# Usage: python3 compare6.py <Challenge.lean> <Solution.lean> <dir containing GoldbergRevisited/>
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
if C.count('sorry') != len(tc): bad += 1; print('Challenge: sorry count differs from theorem count')
if 'sorry' in S: bad += 1; print('Solution contains sorry')
lib = os.path.join(root, 'GoldbergRevisited')
stmt = open(os.path.join(lib, 'Statement.lean')).read()
oblock = stmt[stmt.index('namespace Decahedra'):stmt.index('end Decahedra') + len('end Decahedra')]
sblock = stmt[stmt.index('namespace GoldbergRevisited'):stmt.index('namespace Decahedra')].rstrip()
if stmt[stmt.index('end Decahedra') + len('end Decahedra'):].lstrip().split('\n')[0] != 'namespace Heptahedra':
    bad += 1; print('Statement.lean: the Decahedra block does not stand right before namespace Heptahedra')
if re.search(r':= by|\bmatch\b|\bfun\s*\|', oblock):
    bad += 1; print('Decahedra block: a definition contains a proof or a match')
cblock = C[C.index('namespace GoldbergRevisited'):C.index('-- END DEFINITIONS') + len('-- END DEFINITIONS')]
if cblock != sblock + '\n\n' + oblock + '\n\n-- END DEFINITIONS':
    bad += 1; print('DEFINITIONS BLOCK OF Challenge.lean IS NOT Statement.lean (Parts I-II, then Decahedra), verbatim')
d1 = defs(sblock)
for f in sorted(os.listdir(lib)):
    if not f.endswith('.lean') or f in ('Statement.lean',):
        continue
    src = open(os.path.join(lib, f)).read()
    if re.search(r'^namespace (GoldbergRevisited\.)?Decahedra\b', src, re.M):
        bad += 1; print('namespace Decahedra ALSO OPENED IN', f)
    for n in d1:
        if re.search(r'^(?:noncomputable )?(?:def|abbrev) ' + re.escape(n) + r'\b', src, re.M):
            bad += 1; print('DEFINITION ALSO IN', f + ':', n)
print('theorems', len(tc), 'Parts I-II definitions', len(d1), 'Part VI definitions', len(defs(oblock)))
print('FINAL ok' if bad == 0 else 'FINAL FAIL (%d)' % bad)
