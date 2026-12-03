"""Negative controls for ContactCount step 3 (paper #127, Proposition 4 (b), (c); with Claude (Anthropic)): each must FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/ContactCount.lean').read()
MUT = [('wrong_value_set', '(39, 16, 314), (43, 18, 286)]', '(39, 16, 314), (43, 18, 288)]'),
       ('drop_bottom_letter', '      vals (letter w (idx x.1.1 - 2)) (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1))\n        x.1.2 := by',
        '      vals false (letter w (idx x.1.1 - 1)) (letter w (idx x.1.1)) (letter w (idx x.1.1 + 1))\n        x.1.2 := by'),
       ('table_entry_wrong', '  | true, false, false, false, true => (34, 18, 332)', '  | true, false, false, false, true => (33, 18, 334)'),
       ('side_swapped', '(if κ then b0 else b3) = true := by', '(if κ then b3 else b0) = true := by'),
       ('walk3_wrong_list', '((mN b κ0 a).map fun q => if q ∈ mN b κ0 0 then 1 else 0).sum).sum', '((mN b κ0 a).map fun q => if q ∈ mN b κ0 a then 1 else 0).sum).sum')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_count.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_count.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
