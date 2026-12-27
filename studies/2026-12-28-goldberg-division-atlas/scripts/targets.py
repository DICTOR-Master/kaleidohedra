"""Every printed Goldberg row we hold, as face-vertex formulas in his right-to-left format (largest faces first, then '-', largest
vertex degree first; two-digit counts in brackets), read from the earlier parts' own outputs (read-only): Part IV gallery
(8-), Part V gallery (9-), Part VI p6_final (10-, all 26 printed rows), Part VII p7_rowcheck ROWS (12-); 8-XXXVI added from
Goldberg's table (2024-28; not rebuilt in Part IV). With Claude (Anthropic)."""
import re, os
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
def fmt(counts): return ''.join(str(c) if c < 10 else f'({c})' for c in counts)
def load():
    T = {}
    for line in open(os.path.join(S, '2026-12-14-goldberg-part4-octahedra/results/fig_p4_gallery_2026-12-23.txt')):
        m = re.match(r'(8-[\w-]+) .*Goldberg E(\d+) (\S+)', line)
        if m: T[m.group(1)] = (int(m.group(2)), m.group(3))
    T['8-XXXVI'] = (16, '2024-28')
    for line in open(os.path.join(S, '2026-12-23-goldberg-part5-enneahedra/results/fig_p5_gallery_2026-12-23.txt')):
        m = re.match(r'(9-[\w-]+) .*Goldberg (\d+) (\S+)', line)
        if m: T[m.group(1)] = (int(m.group(2)), m.group(3))
    for line in open(os.path.join(S, '2026-12-23-goldberg-part6-decahedra/results/p6_final.out')):
        m = re.match(r'(10-[\w-]+) (\S+) (\d+) ', line)
        if m: T[m.group(1)] = (int(m.group(3)), m.group(2))
    src = open(os.path.join(S, '2026-12-27-goldberg-part7-dodecahedra/scripts/p7_rowcheck.py')).read()
    R = eval(src[src.index('ROWS = {') + 7: src.index('}', src.index('ROWS = {')) + 1])
    for k, (f, v, e) in R.items():
        T[k] = (e, (fmt(f).lstrip('0') or '0') + '-' + fmt(v).lstrip('0'))
    return T
if __name__ == '__main__':
    T = load(); print(len(T), 'printed rows'); [print(k, v) for k, v in list(T.items())[::20]]
