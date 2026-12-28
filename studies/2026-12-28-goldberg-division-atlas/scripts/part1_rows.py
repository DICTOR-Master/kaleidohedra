"""Part I rows for the Goldberg concordance (DICTO 29 Dec 2026, so the Kaleidohedra Goldberg world's Concordance links resolve).

Adds (or replaces) one row per pentahedron 5-* in ../goldberg-concordance.json, in the existing row format, and leaves every other row
untouched. Run after concordance.py and lineage.py (which rewrite the file without Part I). Sources, read only:
  construction  Goldberg's caption, 2026-12-05-goldberg-revisited/data/pentahedra.json (goldberg_name);
  parent        the parent and fraction of the Kaleidohedra Goldberg world (src/app/goldberg-data.js), each checked exactly by its
                generator (scripts/build-goldberg-data.py: the copies are congruent, disjoint, fill the parent's hull, and the hull's
                corners are Goldberg's parent's);
  printed       null: Part I's printed table rows are not in targets.py (as for Part II);
  lean          the space-filling theorem of the public Part I Lean entry (goldberg-revisited-lean, Challenge.lean), every member;
  siblings      the other Part I symbols with the same parent;
  root_chain    the parent, then TO CHECK (lineage.py has not traced Part I).
Usage: python3 part1_rows.py <path to kaleidohedra/src/app/goldberg-data.js>.  With Claude (Anthropic)."""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
CONC = os.path.join(HERE, '..', 'goldberg-concordance.json')
PENTA = os.path.join(HERE, '..', '..', '2026-12-05-goldberg-revisited', 'data', 'pentahedra.json')

def main(datajs):
    C = json.load(open(CONC)); P = json.load(open(PENTA)); s = open(datajs).read()
    syms = re.findall(r'^  "(5-[^"]+)": \{', s, re.M)
    assert len(syms) == 19 and all(x in P for x in syms), syms
    rows = {}
    for sym in syms:
        blk = s[s.index('"%s": {' % sym):]
        name, frac = re.search(r'parent: \{ name: "([^"]*)", fraction: "([^"]*)"', blk).groups()
        thm = re.search(r'theorem: "([^"]*)"', blk).group(1)
        parent = re.sub(r'^(a|an|the) ', '', name)
        rows[sym] = dict(symbol=sym, part='I', construction=P[sym]['goldberg_name'], fraction=frac, parent=parent, printed=None,
                         lean='%s (Challenge.lean)' % thm, siblings=[], root_chain=[parent, 'TO CHECK'])
    for sym, r in rows.items():
        r['siblings'] = [t for t, q in rows.items() if t != sym and q['parent'] == r['parent']]
    out = {k: v for k, v in rows.items()}
    out.update({k: v for k, v in C.items() if v.get('part') != 'I'})
    json.dump(out, open(CONC, 'w'), indent=1, ensure_ascii=False)
    print('Part I rows: %d; rows in all: %d (before: %d)' % (len(rows), len(out), len(C)))

if __name__ == '__main__':
    main(sys.argv[1])
