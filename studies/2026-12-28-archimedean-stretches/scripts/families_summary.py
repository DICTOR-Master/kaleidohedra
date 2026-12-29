"""Summary table of the one-parameter cap families (results/families/*.json), written to results/families/SUMMARY.{log,json}.
Hull checks: a family with none in <ABBR>.json takes them from the part files <ABBR>.hulls-<i>-<j>.json (families.py hulls=99 fams=i:j),
keyed by family name; a family checked in both places is an error (no double count)."""
import glob, json, os, sys
D = os.path.join(sys.argv[1] if len(sys.argv) > 1 else '../results', 'families')
ORDER = ['T', 'C', 'O', 'D', 'I', 'TT', 'CO', 'TC', 'TO', 'RCO', 'TCO', 'SC', 'ID', 'TD', 'TI', 'RID', 'TID', 'SD']
rows, lines = [], []
tot = dict(fam=0, arcs=0, walls=0, acl=0, wcl=0, hull=0, hull_ok=0)
for ab in ORDER:
    p = os.path.join(D, ab + '.json')
    if not os.path.exists(p):
        lines.append(f'{ab:4s} not run (queued)')
        continue
    R = json.load(open(p))
    acl = sum(len(r['arc_classes']) for r in R)
    wcl = sum(len(r['wall_classes']) for r in R)
    vef = {(c['V'], c['E'], c['F']) for r in R for c in r['arc_classes'] + r['wall_classes']}
    eq = sum(c['equal_edged'] for r in R for c in r['wall_classes'] + r['arc_classes'])
    reg = sum(c['regular_faced'] for r in R for c in r['wall_classes']) + sum(bool(c['regular_member']) for r in R for c in r['arc_classes'])
    part = {}
    for q in sorted(glob.glob(os.path.join(D, ab + '.hulls-*.json'))):
        for e in json.load(open(q)):
            assert e['family'] not in part, (q, e['family'])
            part[e['family']] = e['hull_checks']
    names = {r['family'] for r in R}
    assert set(part) <= names, (ab, set(part) - names)
    for r in R:
        assert not (r['hull_checks'] and r['family'] in part), (ab, r['family'], 'hull checks in both places')
    hc = [x for r in R for x in (r['hull_checks'] or part.get(r['family'], []))]
    row = dict(abbr=ab, solid=R[0]['solid'], families=len(R), arcs=sum(r['arcs'] for r in R), walls=sum(r['walls'] for r in R),
               arc_classes=acl, wall_classes=wcl, distinct_VEF=len(vef), equal_edged_classes=eq, regular_classes=reg,
               hull_checks=f'{sum(hc)}/{len(hc)}', max_field_degree=max(r['field_degree'] for r in R))
    rows.append(row)
    for k, kk in (('fam', 'families'), ('arcs', 'arcs'), ('walls', 'walls'), ('acl', 'arc_classes'), ('wcl', 'wall_classes')):
        tot[k] += row[kk]
    tot['hull'] += len(hc); tot['hull_ok'] += sum(hc)
    lines.append(f'{ab:4s} {row["solid"]:28s} families {len(R):2d} | arcs {row["arcs"]:4d} walls {row["walls"]:4d} | classes: arcs {acl:3d} walls {wcl:3d} | '
                 f'distinct V,E,F {len(vef):3d} | equal-edged classes {eq:3d} | regular {reg} | field degree <= {row["max_field_degree"]:2d} | hull checks {row["hull_checks"]}')
lines.append(f'total: families {tot["fam"]}, arcs {tot["arcs"]}, walls {tot["walls"]}, arc classes {tot["acl"]}, wall classes {tot["wcl"]}, hull checks {tot["hull_ok"]}/{tot["hull"]}')
open(os.path.join(D, 'SUMMARY.log'), 'w').write('\n'.join(lines) + '\n')
json.dump(dict(rows=rows, total=tot), open(os.path.join(D, 'SUMMARY.json'), 'w'), indent=1)
print('\n'.join(lines))
