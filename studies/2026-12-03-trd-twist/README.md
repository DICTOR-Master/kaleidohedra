# The TRD's heptahedra are the RD's, one half turned 60°, except at the turning plane (3 Dec 2026)
DICTO 3 Dec: "maybe they create analog of trd or trd can be created from other parts we might have checked already". #127 v2 step 0.
With Claude (Anthropic). Script scripts/twist.py, log logs/twist.out (job trd-twist, FINAL ok). Exact: coordinates (a, b√3, c√(2/3))
with a, b, c rational; no floating point.

Construction as 2 Dec (studies/2026-12-02-heptahedra-trd-and-stacking): centre, each face split through the foot of the
perpendicular, one piece per face edge, outer corners cut at a third. 3-fold axis = z, close-packed plane z = 0 through the centre.

Result (exact):
- Classical: the TRD is the RD with its lower half (z ≤ 0) turned 60° about the 3-fold axis (vertex sets equal at 60°, 180°, 300°).
- The plane z = 0 crosses 12 of the RD's 48 pieces (and 12 of the TRD's); 18 lie above it and 18 below in each.
- At a 60° turn, all 36 RD pieces not crossed by the plane are TRD pieces: the upper 18 unmoved, the lower 18 turned.
- The other 12 TRD pieces are new: all cross z = 0, all on the six faces the plane meets, two shapes of 6 each (mirror images as
  one), none congruent to the RD piece. They replace the RD's 12 crossed pieces. TRD shape counts 36 + 6 + 6, as on 2 Dec, now exact.
- Controls: the RD build is unchanged by a 120° turn (positive); turning the RD's lower half by 60° keeps only 18 of the RD's own
  48 pieces (negative: the turn really changes the build).
So the TRD's heptahedra are the RD's 36 whole ones and a band of 12 new ones round the turning plane. Contrast with #127
(regular heptahedron, diamond): there the turning plane is free (no piece crosses it) and the turn keeps every piece; here the
plane is not free in the RD build, and the 12 crossed pieces must change.

LEADS: (1) is there a free plane in the RD (cube-piece) tiling at all (#127 v2 step 1); (2) do the TRD's 12 band pieces with the
36 RD pieces build every fcc/hcp stacking (a band at each h plane), and is each band layer the same 12 pieces; (3) prior art for the
two band shapes; (4) Lean.
