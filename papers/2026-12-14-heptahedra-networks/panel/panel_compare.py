# Model comparison for the in-house panel (DICTO 15 Dec 2026: "yes to all": test Qwen3.5-122B-A10B against the current models).
# The same three reviewers (geometer, literature, reviewer stand-in) read the #136 v3 draft on each model in turn; each report is
# written to out/<model>-<role>.md. Claude judges the reports point by point afterwards; nothing here changes the paper.
# Prints START, PROGRESS per report, FINAL.
import json, pathlib, re, html, time, subprocess, urllib.request, sys
d = pathlib.Path(__file__).parent; out = d / 'out'; out.mkdir(exist_ok=True)
txt = html.unescape(re.sub(r'<[^>]+>', ' ', (d / 'paper.html').read_text())); txt = re.sub(r'\s+', ' ', txt)
M = pathlib.Path.home() / 'models'
MODELS = {'qwen35b': M / 'Qwen3.5-35B-A3B-UD-Q4_K_XL.gguf', 'gptoss120b': M / 'gpt-oss-120b-MXFP4.gguf',
          'qwen122b': M / 'MXFP4_MOE/Qwen3.5-122B-A10B-MXFP4_MOE-00001-of-00003.gguf'}
COMMON = ('Read this draft research paper. List at most 8 numbered points, most valuable first. Do not invent facts or references; '
          'if you think prior work exists, say what to search for. Check every number you can by hand. Be concise and specific.')
ROLES = {
 'geometer': 'You are an expert in polyhedra, tilings and quasicrystal geometry. Propose concrete, checkable additions to Theorem 5 and '
             'Section 9: named solids, tilings, symmetries or incidences hidden in the icosahedral network, its walls and cones, that the '
             'paper has not stated. For each, say exactly how to check it.',
 'literature': 'You are a scholar of quasicrystal and icosahedral tiling literature (Kowalewski, Ammann, Kramer-Neri, Duneau-Katz, Elser, '
               'Socolar-Steinhardt, Senechal). Say which results here are known, which look new, which credits are missing, and what to search.',
 'reviewer': 'You are a referee deciding whether the six-dimensional result could warrant a serious research note. Name the result that '
             'would most raise its research interest, and every overclaim or gap in Theorem 5 and its proof.'}
print(f'START {len(MODELS)} models x {len(ROLES)} reviewers', flush=True)
n = 0; total = len(MODELS) * len(ROLES)
for name, path in MODELS.items():
    srv = subprocess.Popen([str(pathlib.Path.home() / 'llama.cpp/build/bin/llama-server'), '--host', '127.0.0.1', '--port', '8090',
                            '-m', str(path), '-ngl', '99', '-fa', 'on', '-c', '65536', '--jinja', '--alias', name],
                           stdout=open(out / f'{name}-server.log', 'w'), stderr=subprocess.STDOUT)
    try:
        for _ in range(180):
            try: urllib.request.urlopen('http://127.0.0.1:8090/health', timeout=5); break
            except Exception: time.sleep(5)
        for role, text in ROLES.items():
            t0 = time.time()
            body = json.dumps({'model': name, 'messages': [{'role': 'system', 'content': text + ' ' + COMMON},
                               {'role': 'user', 'content': 'PAPER:\n' + txt}], 'max_tokens': 6000, 'temperature': 0.2}).encode()
            try:
                r = urllib.request.Request('http://127.0.0.1:8090/v1/chat/completions', data=body, headers={'Content-Type': 'application/json'})
                res = json.load(urllib.request.urlopen(r, timeout=3600))
                msg = res['choices'][0]['message']; o = (msg.get('content') or '').strip()
                (out / f'{name}-{role}.md').write_text(o + '\n')
                u = res.get('usage', {})
                info = f"{time.time() - t0:.0f} s, {len(o)} chars, prompt {u.get('prompt_tokens')} tok"
            except Exception as e:
                info = f'ERROR {e}'
            n += 1; print(f'PROGRESS {n / total:.2f} {name} {role} ({info})', flush=True)
    finally:
        srv.terminate(); srv.wait(timeout=120)
ok = [p for p in out.glob('*-*.md') if p.stat().st_size > 300]
print('FINAL ok' if len(ok) == total else f'FINAL FAIL: {len(ok)} of {total} reports')
