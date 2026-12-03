"""Negative controls for ContactBall step 2 (paper #127, Proposition 4 (b), (c); with Claude (Anthropic)): each must FAIL."""
import subprocess, os
env = dict(os.environ, PATH=os.path.expanduser('~/.elan/bin') + ':' + os.environ['PATH'])
os.makedirs('negctl', exist_ok=True)
src = open('DictoStacking/ContactBall.lean').read()
MUT = [('bottom_in_top_frame', '(fun v => p + rotN (ex b (layOf κ0 p + 1).toNat) v)', '(fun v => p + rotN (ex b (layOf κ0 p + 2).toNat) v)'),
       ('top_letter_from_below', '(RA (b (layOf κ0 p)) (kindOf κ0 p) ++ RB (b (layOf κ0 p)) (kindOf κ0 p)).map',
        '(RA (b (layOf κ0 p - 1)) (kindOf κ0 p) ++ RB (b (layOf κ0 p - 1)) (kindOf κ0 p)).map'),
       ('turn_count_shifted', '| n + 1 => ex b n + (if b ((n : ℤ) - 2) then 1 else 0)', '| n + 1 => ex b n + (if b ((n : ℤ) - 1) then 1 else 0)'),
       ('kind_read_wrong', 'def kindOf (κ0 : Bool) (p : Z3) : Bool := decide ((sv p - bk κ0) % 24 = 9)',
        'def kindOf (κ0 : Bool) (p : Z3) : Bool := decide ((sv p - bk κ0) % 24 = 15)')]
ok = True
for name, a, b in [('positive', None, None)] + MUT:
    text = src if a is None else (src.replace(a, b) if src.count(a) == 1 else None)
    if text is None: print(name, 'pattern not unique'); ok = False; continue
    text = text.replace('module\n', '', 1).replace('public import', 'import').replace('@[expose] public section', '')
    open(f'negctl/{name}_ball.lean', 'w').write(text)
    r = subprocess.run(['lake', 'env', 'lean', f'negctl/{name}_ball.lean'], capture_output=True, text=True, env=env)
    errs = [l for l in (r.stdout + r.stderr).splitlines() if ': error' in l]
    print(f'PROGRESS {name}: exit {r.returncode}, {len(errs)} errors; first: {errs[0] if errs else "-"}')
    ok &= (r.returncode == 0 and not errs) if a is None else (r.returncode != 0 or bool(errs))
print('FINAL ok' if ok else 'FINAL FAIL')
