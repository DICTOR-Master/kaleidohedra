import Area3XII
import Area3Sixths
/-!
# Area 3 (29 Dec 2026): 6-XII has 1/24 of the volume of the truncated octahedron
(`volume_orbitCone` of `Area3Sixths.lean` with the 24 rotations of `Area3XII.lean`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set MeasureTheory

/-- **6-XII (the 24th of the truncated octahedron) has 1/24 of its volume** -/
theorem area3_6XII_volume : ((23 : ENNReal) + 1) * volume (truncOct ∩ orbitCone vtx24) = volume truncOct := by
  have h := volume_orbitCone isCompact_truncOct7 vtx24 vtx24_inj rot24
    (fun j x y => inner_isoR0 _ _ x y) rot24_truncOct (fun j => by rw [rot24_vtx, pi24_zero]) (fun j k => ⟨_, rot24_vtx j k⟩)
  simpa using h

#print axioms area3_6XII_volume
end GoldbergRevisited
