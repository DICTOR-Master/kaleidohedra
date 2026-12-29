"""Guard for the docstrings of the definitions and theorems INSIDE the Part V library modules (GoldbergRevisited/P5*.lean and
GoldbergFurther/*.lean), not only their headers (final review 9, 29 Dec 2026: S2 and S3 came through that gap).
Usage: chk_moddocs.py <entry dir> [-v].  Exit 1 if any check is WRONG.
Every docstring is read and listed by module; the rules below are decided exactly from the declaration that follows it:
  (count)   "the <n> corners of ..." = the number of points in the declaration's corner set or list;
  (layer)   "layer height h" = the longest vertical edge of the corner set (corners (x, y, 0) and (x, y, h));
  (member)  in a module whose title names a '-0' member P-0, a docstring naming the parent P without '-0' is WRONG unless the
            docstring is in ALLOW below (with its reason);
  (name)    the bold symbol at the head of a docstring = the symbol of the declaration's name (goldberg9XI2 -> 9-XI-2; a name with
            the suffix Z, after the symbol or at the end, in a '-0' module -> the '-0' member).
The geometric content of the other docstrings (planes, axes, Dirichlet regions, fractions) is checked by chk5.py, chk5b.py,
chk_further.py and chk_oct.py; docstrings no rule here reaches are counted and, with -v, listed for the reader.
With Claude (Anthropic)."""
import os, re, sys, glob
from fractions import Fraction as F
D = sys.argv[1]; VERB = '-v' in sys.argv
FILES = sorted(glob.glob(os.path.join(D, 'GoldbergRevisited', 'P5*.lean'))) + sorted(glob.glob(os.path.join(D, 'GoldbergFurther', '*.lean')))
WORDS = {w: i for i, w in enumerate('zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen '
                                     'sixteen seventeen eighteen nineteen twenty'.split())}
WORDS.update({'twenty-one': 21, 'twenty-two': 22, 'twenty-three': 23, 'twenty-four': 24})
SYM = r"\d+-[IVX]+(?:-\d)?"
ALLOW = {}   # (module, declaration) -> reason a parent symbol without '-0' is meant there
R = []
def rep(item, ok, info=''):
    R.append(ok); print(('RIGHT ' if ok else 'WRONG ') + item + ('  | ' + str(info) if info else ''))
def top_split(s):
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch in '([': depth += 1
        if ch in ')]': depth -= 1
        if ch == ',' and depth == 0: out.append(cur.strip()); cur = ''
        else: cur += ch
    out.append(cur.strip()); return out
def points(stmt):
    """the corner literals !₂[a, b, c] or ![a, b, c] of a statement, as lists of component strings"""
    pts, i = [], 0
    while True:
        m = re.compile(r'!₂?\[').search(stmt, i)
        if not m: return pts
        j, depth = m.end(), 1
        while depth:
            depth += {'[': 1, ']': -1}.get(stmt[j], 0); j += 1
        pts.append(top_split(stmt[m.end():j - 1])); i = j
def rat(s):
    s = s.strip()
    while s.startswith('(') and s.endswith(')'): s = s[1:-1].strip()
    return F(s)
ROMAN = re.compile(r'^goldberg(\d+)((?:X|V|I)+)(\d?)(Z?)(?:_|$)')
n_doc = n_hit = 0; unreached = []
for path in FILES:
    mod = os.path.relpath(path, D); src = open(path).read()
    title = re.search(r'^# (.*)$', src, re.M); title = title.group(1) if title else ''
    zero = {s[:-2] for s in re.findall(SYM, title) if s.endswith('-0')}
    for m in re.finditer(r'/--(.*?)-/', src, re.S):
        doc = ' '.join(m.group(1).split()); n_doc += 1
        rest = src[m.end():]
        dm = re.search(r'^(?:@\[[^\]]*\]\s*)?(?:(?:noncomputable|private|protected|public)\s+)*(def|theorem|lemma|abbrev|instance)\s+([^\s:(]+)', rest, re.M)
        name = dm.group(2) if dm else '?'
        decl = rest[dm.start():] if dm else ''
        decl = re.split(r'\n\s*\n|\n/--', decl)[0]
        stmt = decl.split(':= by')[0]
        where = '%s %s: "%s"' % (mod, name, doc[:110])
        hit = False
        c = re.search(r'\bthe ([a-z\-]+|\d+) corners\b', doc)
        if c and (c.group(1) in WORDS or c.group(1).isdigit()):
            want = WORDS.get(c.group(1)) if not c.group(1).isdigit() else int(c.group(1)); got = len(points(stmt))
            rep('(count) ' + where, want == got, 'stated %d, the declaration has %d' % (want, got)); hit = True
        lh = re.search(r'layer height `?(?:h = )?(\d+(?:/\d+)?)', doc)
        if lh:
            pts = points(stmt); best = None
            try:
                zs = {}
                for p in pts: zs.setdefault((p[0].replace(' ', ''), p[1].replace(' ', '')), set()).add(rat(p[2]))
                v = [max(s) for s in zs.values() if 0 in s and max(s) > 0]; best = max(v) if v else None
            except Exception as e: best = None
            if best is None: unreached.append('(layer, no corner list) ' + where)
            else: rep('(layer) ' + where, F(lh.group(1)) == best, 'stated %s, longest vertical edge %s' % (lh.group(1), best)); hit = True
        if zero:
            bad = [p for p in zero if re.search(r"(?<!\d)" + re.escape(p) + r'(?!-\d)(?![IVX])', doc)]
            if bad:
                ok = (mod, name) in ALLOW
                rep('(member) ' + where, ok, 'names %s without -0 in a module of %s' % (', '.join(sorted(bad)), ', '.join(sorted(p + '-0' for p in zero))) + (' (allowed: ' + ALLOW[(mod, name)] + ')' if ok else ''))
            else: rep('(member) ' + where, True, 'every symbol of %s with -0' % ', '.join(sorted(p for p in zero if p in doc)) if any(p in doc for p in zero) else 'no parent symbol')
            hit = True
        nm = ROMAN.match(name); hb = re.match(r"\*\*(?:Goldberg's )?(" + SYM + r")\b", doc)
        if nm and hb:
            want = '%s-%s' % (nm.group(1), nm.group(2)) + ('-' + nm.group(3) if nm.group(3) else '')
            if (nm.group(4) or name.endswith('Z')) and want in zero: want += '-0'
            rep('(name) ' + where, hb.group(1) == want, 'head %s, declaration %s' % (hb.group(1), want)); hit = True
        n_hit += hit
        if not hit: unreached.append(where)
print('docstrings read: %d in %d modules; reached by a rule here: %d; the others (%d) are listed with -v' % (n_doc, len(FILES), n_hit, len(unreached)))
if VERB:
    for u in unreached: print('   not reached:', u)
print('checks: %d, WRONG: %d' % (len(R), R.count(False)))
print('FINAL ok' if all(R) else 'FINAL WRONG')
sys.exit(0 if all(R) else 1)
