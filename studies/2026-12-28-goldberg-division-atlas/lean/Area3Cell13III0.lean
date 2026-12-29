import P5Cell13z
import Area3Lemmas
/-!
# Area 3 (29 Dec 2026): 13-III-0 restated from Part V

`P5Cell13z.lean` is the file of the Part V library (Goldberg Revisited Part V, `GoldbergRevisited/P5Cell13z.lean`), copied
unchanged next to this file and compiled against the Part VII library; it proves `goldberg13III_fillsSpaceZ` (13-III with
layer height 1, Goldberg's 13-III-0). Restated here under the Area 3 name. With Claude (Anthropic).
-/
namespace GoldbergRevisited

/-- **13-III-0** (Part V's theorem, restated) -/
theorem area3_13III0 : FillsSpace goldberg13IIIZ := goldberg13III_fillsSpaceZ

#print axioms area3_13III0
end GoldbergRevisited
