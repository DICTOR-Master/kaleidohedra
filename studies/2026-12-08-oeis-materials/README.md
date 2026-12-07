# OEIS checks of the overnight materials (DICTO 8 Dec 2026). With Claude (Anthropic). scripts/seqs.py (FINAL ok), OEIS searched 8 Dec.
- Cubic perovskite B-O framework: B site 1,6,6,30,18,78,38,150 = A066714 (ReO3 net, Re atom); O site = A066394 (ReO3, O). KNOWN (validation).
- 2H perovskite B-O net: isolated face-sharing chains (1,6,2,6,2,...): one-dimensional, not a candidate.
- 6H perovskite (hexagonal BaTiO3) B-O net: B 1,6,4,18,15,72,27,90 and O 1,2,8,6,30,24,96,30: NOT FOUND. Caveat: 6H has two B sites
  (corner- and face-sharing) and two O sites; the sampled sequences must be split by site class before any entry (seqs.py printed one per type).
- MoS2 single layer (Mo-S bonds): Mo site 1,6,6,18,12,30,18,42,24 matches A298026 (Dual(3.6.3.6) tiling, hexavalent node): check whether the
  graphs are isomorphic or the terms merely agree; S site 1,3,13,9,24,15,36,21,48 NOT FOUND (the two S of one prism column are not bonded
  to each other but share their 3 Mo, unlike the rhombille's trivalent nodes).
- Graphite: covalent net = honeycomb (classical, in the OEIS). Clathrate water nets (zeolite MEP, MTN): likely in the OEIS (zeolite series);
  the foam has unequal edge lengths, so bonds must come from the Voronoi edges, not one distance: not yet computed.
Candidates: 6H perovskite sites (after splitting), MoS2 S site (after the graph check), 8H SiC x 4 (checked).
