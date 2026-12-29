"""Compare all .lean files of a commit and the working tree with comments removed (line, block, doc, module doc)."""
import subprocess, sys, os
def strip(s):
    out, i, depth, n = [], 0, 0, len(s)
    while i < n:
        if s.startswith('/-', i): depth += 1; i += 2; continue
        if depth and s.startswith('-/', i): depth -= 1; i += 2; continue
        if depth: i += 1; continue
        if s.startswith('--', i):
            j = s.find('\n', i); i = n if j < 0 else j; continue
        if s[i] == '"':
            j = i + 1
            while j < n and s[j] != '"': j += 2 if s[j] == '\\' else 1
            out.append(s[i:j+1]); i = j + 1; continue
        out.append(s[i]); i += 1
    return ' '.join(''.join(out).split())
base = sys.argv[1]
files = subprocess.run(['git', 'ls-files', '*.lean'], capture_output=True, text=True, check=True).stdout.split()
changed = subprocess.run(['git', 'diff', '--name-only', base, '--', '*.lean'], capture_output=True, text=True, check=True).stdout.split()
bad = 0
for f in changed:
    old = subprocess.run(['git', 'show', base + ':' + f], capture_output=True, text=True, check=True).stdout
    new = open(f).read()
    same = strip(old) == strip(new); bad += not same
    print(('TERMS SAME ' if same else 'TERMS DIFFER ') + f)
print('lean files changed since', base, ':', len(changed), '; term changes:', bad)
print('STRIP OK' if bad == 0 else 'STRIP FAIL')
