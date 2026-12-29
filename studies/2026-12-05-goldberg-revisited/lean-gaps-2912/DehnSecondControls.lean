module

public import GoldbergRevisited.DehnSecond

@[expose] public section

/-!
# Controls for the second-point certificates

* The second point is another solid: its corners do not pass for the half-space certificate of the first point.
* A tiling certificate with one changed period vector, or one changed corner, is rejected by the kernel check.
* A certificate with one motion replaced by its mirror image is not proper.
* A half-space certificate with one changed offset is rejected.
-/

namespace GoldbergRevisited

/-- **control (another solid)**: the corners of 6-I at the second point are not those of the first point -/
theorem control_second_sameQ : sameQ s6ICert.corners pp_d6I.rc = false := by decide +kernel

/-- **control (another solid)**: the same for 6-X -/
theorem control_second_sameQ_X : sameQ s6XCert.corners pp_d6X.rc = false := by decide +kernel

/-- **control (changed coefficient)**: the certificate of 6-X at the second point with the period vector
`(1, 1, 3)` changed to `(1, 1, 4)` is rejected -/
theorem control_second_period :
    ({ s6XCert with basis := ![![-3, -1, -1], ![-1, -3, -1], ![1, 1, 4]] } : Cert).check = false := by
  decide +kernel

/-- **control (changed coefficient)**: the certificate of 6-X at the second point with its first corner moved is
rejected -/
theorem control_second_corner :
    ({ s6XCert with corners := (s6XCorners.getD 0 0 + ![0, 0, 1 / 2]) :: s6XCorners.tail } : Cert).check = false := by
  decide +kernel

/-- the 6-III-1 certificate of the second point with its second motion replaced by a reflection -/
def s6III1MirrorCert : Cert where
  corners := s6III1Corners
  m := 4
  mot := ![s6III1Mots 0, ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩, s6III1Mots 2, s6III1Mots 3]
  basis := s6III1Basis
  reach := 1
  normals := s6III1Normals
  tets := s6III1Cert.tets

/-- **control (mirror copy)**: with the second motion of the 6-III-1 certificate replaced by a reflection, the
certificate is not proper -/
theorem control_second_mirror : s6III1MirrorCert.properOK = false := by decide +kernel

/-- **control (changed coefficient)**: the half-space certificate of 6-XIX at the second point with its first
offset raised by one is rejected -/
theorem control_second_pcert :
    ({ pp_s6XIX with fb := (pp_s6XIX.fb.getD 0 0 + 1) :: pp_s6XIX.fb.tail } : PCert).check = false := by
  decide +kernel

end GoldbergRevisited
