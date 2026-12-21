"""Extract the exact corner codes (a + b*sqrt(d)) of the catalogued pieces from the library's generated Lean files
(Gen*.lean: `XPc` as a matrix or as the list `XPcL`). Output: lib_corners.json {name: {"d": d, "P": [[[a,b]]*3]}}.
Usage: python3 extract_lib_corners.py <library lib dir> > ../results/lib_corners.json"""
import re, sys, json, os
lib = sys.argv[1]
FILES = {'Packets/GenAnt.lean': 'ant', 'Packets/GenOG.lean': 'og', 'Packets/GenTO.lean': 'to', 'Packets/GenIH.lean': 'ih',
         'Packets/GenTD.lean': 'td', 'Packets/GenTT.lean': 'tt', 'Packets/GenDH.lean': 'dh', 'Packets/GenTID.lean': 'tid',
         'Packets/GenID.lean': 'id', 'Packets/GenHC.lean': 'hc', 'Packets/GenCutOG.lean': 'cog', 'Packets/GenPyrI.lean': 'pyrI',
         'Packets/GenTCO.lean': 'tco', 'Packets/GenJ63.lean': 'j63', 'Packets/GenTI.lean': 'ti', 'Packets/GenPyrD.lean': 'pyrD',
         'FacePyr/GenPyrO.lean': 'pyrO', 'FacePyr/GenPyrT.lean': 'pyrT', 'FacePyr/GenPyrC.lean': 'pyrC',
         'PlatonicFill/GenOC.lean': 'oc', 'PlatonicFill/GenTE.lean': 'te', 'PlatonicFill/GenCU.lean': 'cu'}
out = {}
for f, x in FILES.items():
    t = open(os.path.join(lib, f)).read()
    d = 2 if 'sqrt2' in t.split('-/')[0] or '√2' in t.split('def ')[1] and '√5' not in t else 5
    m = re.search(r'def %sPc : Fin \d+ → V3 :=\s*(!\[.*?\]\])\n' % x, t, re.S)
    if m:
        nums = [int(n) for n in re.findall(r'-?\d+', m.group(1))]
    else:
        parts = re.findall(r'def %sPcL\d : List ℤ :=\s*\[(.*?)\]' % x, t, re.S)
        nums = [int(n) for p in parts for n in re.findall(r'-?\d+', p)]
    assert len(nums) % 6 == 0, (x, len(nums))
    P = [[nums[i:i + 2], nums[i + 2:i + 4], nums[i + 4:i + 6]] for i in range(0, len(nums), 6)]
    out[x] = {'d': d, 'P': P, 'file': f}
json.dump(out, sys.stdout)
print({k: (v['d'], len(v['P'])) for k, v in out.items()}, file=sys.stderr)
