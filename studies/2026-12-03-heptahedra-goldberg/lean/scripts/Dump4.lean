import DictoHeptahedra.Builds2
import DictoHeptahedra.GPNet
import DictoHeptahedra.ClassData
import DictoHeptahedra.IsoDefs
open DictoHeptahedraProof

def c11D : CData := ⟨c11Dirs, c11Tri, c11Part, c11Sg, c11Sg', c11W, c11Mult, c11Inc⟩
#eval IO.println ("NET_c11 " ++ toString ((List.range 60).map (nbrIdxs c11D.toB 60 0 (by decide))))
#eval IO.println ("TRIS_c11 " ++ toString (netTris 1 1))
#eval IO.println ("GP_c11 " ++ toString (nbrsOf (netTris 1 1)))
def c20D : CData := ⟨c20Dirs, c20Tri, c20Part, c20Sg, c20Sg', c20W, c20Mult, c20Inc⟩
#eval IO.println ("NET_c20 " ++ toString ((List.range 80).map (nbrIdxs c20D.toB 80 0 (by decide))))
#eval IO.println ("TRIS_c20 " ++ toString (netTris 2 0))
#eval IO.println ("GP_c20 " ++ toString (nbrsOf (netTris 2 0)))
def c21D : CData := ⟨c21Dirs, c21Tri, c21Part, c21Sg, c21Sg', c21W, c21Mult, c21Inc⟩
#eval IO.println ("NET_c21 " ++ toString ((List.range 140).map (nbrIdxs c21D.toB 140 0 (by decide))))
#eval IO.println ("TRIS_c21 " ++ toString (netTris 2 1))
#eval IO.println ("GP_c21 " ++ toString (nbrsOf (netTris 2 1)))
def c31D : CData := ⟨c31Dirs, c31Tri, c31Part, c31Sg, c31Sg', c31W, c31Mult, c31Inc⟩
#eval IO.println ("NET_c31 " ++ toString ((List.range 260).map (nbrIdxs c31D.toB 260 0 (by decide))))
#eval IO.println ("TRIS_c31 " ++ toString (netTris 3 1))
#eval IO.println ("GP_c31 " ++ toString (nbrsOf (netTris 3 1)))
def c32D : CData := ⟨c32Dirs, c32Tri, c32Part, c32Sg, c32Sg', c32W, c32Mult, c32Inc⟩
#eval IO.println ("NET_c32 " ++ toString ((List.range 380).map (nbrIdxs c32D.toB 380 0 (by decide))))
#eval IO.println ("TRIS_c32 " ++ toString (netTris 3 2))
#eval IO.println ("GP_c32 " ++ toString (nbrsOf (netTris 3 2)))
