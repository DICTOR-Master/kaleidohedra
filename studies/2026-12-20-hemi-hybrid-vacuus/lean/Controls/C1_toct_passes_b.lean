import HybridHemi

/-! CONTROL (must NOT compile). The truncated octahedron passing (b): the certificate is refuted by the kernel. -/
open HybridHemi

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
example : toct.CentralPlanesArePolygons := toct.planes_of_cert (by decide +kernel)
