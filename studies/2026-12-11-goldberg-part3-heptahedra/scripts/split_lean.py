# Split a generated single Lean module into base / per-pair / final modules (memory cage). Blocks are separated by blank lines;
# a block belongs to pair (k, kk) when it holds "theorem {P}_near_{k}_{kk}_" or "theorem {P}_null_{k}_{kk} ". With Claude (Anthropic).
import re, sys, os
src, prefix, mod, section, varline = sys.argv[1:6]
s = open(src).read()
head_end = s.index('\nnamespace GoldbergRevisited')
END = f'\nend {section}\n\nend GoldbergRevisited\n'
body = s[:s.rindex(f'end {section}')]
blocks = body.split('\n\n')
pat = re.compile(rf'theorem {prefix}_(?:near|null)_(\d+)_(\d+)')
first = next(i for i, b in enumerate(blocks) if pat.search(b))
last = max(i for i, b in enumerate(blocks) if pat.search(b))
base = blocks[:first]; final = blocks[last + 1:]; pairs = {}
for b in blocks[first:last + 1]:
    m = pat.search(b)
    if not m: base.append(b); continue
    pairs.setdefault((m.group(1), m.group(2)), []).append(b)
D = os.path.dirname(src)
def hdr(imps, doc):
    return ('module\n\n' + ''.join(f'public import GoldbergRevisited.{m}\n' for m in imps) + '\n@[expose] public section\n\n/-! ' + doc +
            ' -/\n\nnamespace GoldbergRevisited\n\nopen Set MeasureTheory\nopen scoped Pointwise\n\n' + f'section {section}\n\n{varline}\n\n')
open(os.path.join(D, f'{mod}.lean'), 'w').write('\n\n'.join(base) + '\n' + END)
names = []
for (k, kk), bl in sorted(pairs.items()):
    nm = f'{mod}p{k}{kk}'; names.append(nm)
    open(os.path.join(D, f'{nm}.lean'), 'w').write(hdr([mod], f'{mod}: piece {k} against the near translates of piece {kk} (generated)') + '\n\n'.join(bl) + '\n' + END)
open(os.path.join(D, f'{mod}T.lean'), 'w').write(hdr(names, f'{mod}: volume and the tiling (generated)') + '\n\n'.join(final) + '\n' + END)
print('base', len(base), 'blocks; pairs', len(pairs), '; final', len(final), 'blocks')
