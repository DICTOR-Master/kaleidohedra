"""Read the build tables and the C20/C60 face lists from the Lean sources (no transcription by hand)."""
import re, sys, os

def _grab(text, name):
    m = re.search(r'def ' + re.escape(name) + r'\s*:[^=]*:=\s*(\[.*?\])\s*\n\s*\n', text, re.S)
    if not m:
        m = re.search(r'def ' + re.escape(name) + r'\s*:[^=]*:=\s*(\[.*?\])\s*$', text, re.S | re.M)
    return m.group(1)

def _tuples(s):
    nums = [int(x) for x in re.findall(r'-?\d+', s)]
    return nums

def load(root):
    bd = open(os.path.join(root, 'DictoHeptahedra/BuildData.lean')).read()
    fd = open(os.path.join(root, 'DictoHeptahedra/FaceData.lean')).read()
    out = {}
    for pre in ('ico', 'dod'):
        nd = _tuples(_grab(bd, pre + 'Dirs'))
        out[pre + 'Dirs'] = [tuple((nd[6*i+2*j], nd[6*i+2*j+1]) for j in range(3)) for i in range(len(nd)//6)]
        for tab in ('Tri', 'Part', 'Sg', "Sg'"):
            nt = _tuples(_grab(bd, pre + tab))
            out[pre + tab] = [tuple(nt[3*i:3*i+3]) for i in range(len(nt)//3)]
    for nm in ('dodFaces', 'tiFaces'):
        line = [l for l in fd.splitlines() if l.startswith('def ' + nm)][0]
        body = line.split(':=', 1)[1]
        out[nm] = [[int(x) for x in re.findall(r'\d+', g)] for g in re.findall(r'\[([\d, ]+)\]', body)]
    return out

if __name__ == '__main__':
    d = load(sys.argv[1])
    for k, v in d.items():
        print(k, len(v), v[:2])
