import Area3Cell12Xa
/-!
# Area 3 (29 Dec 2026): negative control for the certificate of 12-X

`c12xBad`: the certificate of `Area3Cell12Xa.lean` with the half-turn about the line `E₁E₂` taken at height `L + 1/2`
instead of `L` (translation part `(7, 7, 7)` instead of `(6, 6, 6)`): the turned copies no longer fit the first layer, and the
separation check of the first copy fails (`c12xBad_row0_fails`). With Claude (Anthropic).
-/
namespace GoldbergRevisited

def c12xBadMots : Fin 6 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 0, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 0, 0]⟩,
  ⟨![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]], ![7, 7, 7]⟩,
  ⟨![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]], ![7, 7, 7]⟩,
  ⟨![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]], ![7, 7, 7]⟩]

def c12xBad : Cert := { c12xCert with mot := c12xBadMots }

/-- **negative control**: with the half-turn at the wrong height the separation check fails -/
theorem c12xBad_row0_fails : c12xBad.sepRow ⟨0, by decide⟩ = false := by decide +kernel

#print axioms c12xBad_row0_fails
end GoldbergRevisited
