"""Negative controls for ContactWalk step 1 (paper #127, Proposition 4 (b), (c); with Claude (Anthropic)): each must FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/ContactWalk.lean').read()
MUT = [('turn_at_c', 'dl w M m (if letter w m = true then rot D else D)', 'dl w M m (if letter w m = false then rot D else D)'),
       ('bottom_wrong_frame', '(fun v => ptw w M t κ 0 + dl w M (idx t - 1) (unscale v))', '(fun v => ptw w M t κ 0 + dl w M (idx t) (unscale v))')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_w1.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_w1.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
