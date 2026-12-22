"""Part IV (23 Dec 2026): split the generated P4ColJoins.lean (one section per piece) into one module per piece, so that the
pieces build in parallel and each within modest memory; P4ColJoins.lean keeps the wrappers and imports the pieces."""
import re
s = open('P4ColJoins.lean').read()
head = s[:s.index('section p8I1')]
groups = [('P4CJ8I', ['p8I1', 'p8I2']), ('P4CJ8XXII', ['p8XXII']), ('P4CJ8XXIIi', ['p8XXIIi']),
          ('P4CJ8XXIII', ['p8XXIII']), ('P4CJ8XXIIIi', ['p8XXIIIi'])]
last = s.index('end p8XXIIIi') + len('end p8XXIIIi')
for mod, secs in groups:
    body = ''
    for sec in secs:
        a = s.index(f'section {sec}\n'); b = s.index(f'end {sec}\n', a) + len(f'end {sec}\n'); body += s[a:b] + '\n'
    open(mod + '.lean', 'w').write(head + body + 'end GoldbergRevisited\n')
    print(mod, body.count('\n'), 'lines')
imports = ''.join(f'public import GoldbergRevisited.{m}\n' for m, _ in groups)
newhead = head.replace('public import GoldbergRevisited.P4HexPrisms\n', imports)
assert newhead != head
open('P4ColJoins.lean', 'w').write(newhead + s[last:])
n = (newhead + s[last:]).count('\n')
print('P4ColJoins.lean', n, 'lines;', 'FINAL ok' if n < 200 and 'fillsSpace' in s[last:] else 'FINAL FAIL')
