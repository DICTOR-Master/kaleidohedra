import DictoHeptahedra.IsoDefs
import DictoHeptahedra.OcData
open DictoHeptahedraProof
def octData' : BData := ⟨octDirs, octTri, octPart, octSg, octSg', octW, octS⟩
def cubData' : BData := ⟨cubDirs, cubTri, cubPart, cubSg, cubSg', cubW, cubS⟩
def cubePoly' : Poly := ⟨cube1, [], (4, 0), []⟩
def truncOctPoly' : Poly := ⟨cyc0 (1, 0) (2, 0) ++ cyc0 (2, 0) (1, 0), [], (2, 0), []⟩
#eval IO.println ("NET_O0 " ++ toString ((List.range 8).map (nbrIdxs octData' 8 0 (by decide))))
#eval IO.println ("NET_C0 " ++ toString ((List.range 24).map (nbrIdxs cubData' 24 0 (by decide))))
#eval IO.println ("NET_O1 " ++ toString ((List.range 32).map (nbrIdxs octData' 8 1 (by decide))))
#eval IO.println ("NET_C1 " ++ toString ((List.range 96).map (nbrIdxs cubData' 24 1 (by decide))))
#eval IO.println ("GP_O0 " ++ toString ((List.range 8).map cubePoly'.nbrs))
#eval IO.println ("GP_C0 " ++ toString ((List.range 24).map truncOctPoly'.nbrs))
