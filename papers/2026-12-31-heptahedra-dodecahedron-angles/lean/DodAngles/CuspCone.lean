import DodAngles.CuspDefs


/-!
# Cusp coordinates of the middle cones (step 3c/3d)

For a cone `W` (corners in `ℤ[φ]³`, in the plane `dA^⟂`) and `v` in the plane:
`κ_W`, `β_W(v)`, the partner triple `T_W(v) = p × q` (`β = p + qφ`), its sum `H_W(v)`, the rational special vector
`m_W = im(κ × κ̄)` and the cusp coordinate `θ_W(v) = (β_W(v) × m_W)·κ̄_W` (unnormalised).
The plane is parametrised by `planeV x y = (x, y, −φ²x)`, `x, y ∈ ℤ[φ]`.

With Claude (Anthropic).
-/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

def toZ (x : ℤ × ℤ) : ZPhi := ⟨x.1, x.2⟩
def zv3 (v : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : V3 ZPhi := (toZ v.1, toZ v.2.1, toZ v.2.2)
/-- The axis `(φ, 0, φ − 1)`. -/
def dZ : V3 ZPhi := (⟨0, 1⟩, 0, ⟨-1, 1⟩)
/-- Corners of a cone as vectors over `ℤ[φ]`. -/
abbrev C3 := V3 ZPhi × V3 ZPhi × V3 ZPhi
def corners (T : ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) × ((ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ))) : C3 := (zv3 T.1, zv3 T.2.1, zv3 T.2.2)

def kapC (W : C3) : V3 ZPhi := kappa dZ W.1 W.2.1 W.2.2
def betaC (W : C3) (v : V3 ZPhi) : V3 ZPhi := beta dZ W.1 W.2.1 W.2.2 v
def TC (W : C3) (v : V3 ZPhi) : V3 ℤ := cross (re3 (betaC W v)) (im3 (betaC W v))
def HC (W : C3) (v : V3 ZPhi) : ℤ := (TC W v).1 + (TC W v).2.1 + (TC W v).2.2
def mC (W : C3) : V3 ℤ := im3 (cross (kapC W) (star3 (kapC W)))
def thC (W : C3) (v : V3 ZPhi) : ZPhi := dot (cross (betaC W v) (cast3 (mC W))) (star3 (kapC W))
def planeV (x y : ZPhi) : V3 ZPhi := (x, y, -(⟨1, 1⟩ * x))

end DodAngles.Cusp
