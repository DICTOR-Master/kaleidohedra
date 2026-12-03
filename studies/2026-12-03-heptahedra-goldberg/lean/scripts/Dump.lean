import DictoHeptahedra
open DictoHeptahedraProof
def dodP : Poly := ⟨cube1 ++ cyc0 (-1, 1) (0, 1), cyc0 (0, 1) (1, 0), (8, -4), []⟩
def tiP : Poly := ⟨cyc0 (1, 0) (0, 3) ++ cyc3 (1, 0) (2, 1) (0, 2) ++ cyc3 (0, 1) (2, 0) (1, 2),
  cyc0 (1, 0) (0, 1) ++ cube1 ++ cyc0 (0, 1) (-1, 1), (4, 0), []⟩
def dodPF : Poly := { dodP with faces := (List.range dodP.nf).map dodP.faceC }
def tiPF : Poly := { tiP with faces := (List.range tiP.nf).map tiP.faceC }
#eval IO.println ("FACES_D " ++ toString dodPF.faces)
#eval IO.println ("FACES_T " ++ toString tiPF.faces)
#eval IO.println ("GP_I0 " ++ toString ((List.range 20).map dodPF.nbrs))
#eval IO.println ("GP_I1 " ++ toString ((List.range dodPF.nch).map dodPF.chNbrs))
#eval IO.println ("GP_D0 " ++ toString ((List.range 60).map tiPF.nbrs))
#eval IO.println ("GP_D1 " ++ toString ((List.range tiPF.nch).map tiPF.chNbrs))
#eval IO.println ("NET_I0 " ++ toString ((List.range 20).map (nbrIdxs icoData 20 0 (by decide))))
#eval IO.println ("NET_I1 " ++ toString ((List.range 80).map (nbrIdxs icoData 20 1 (by decide))))
#eval IO.println ("NET_D0 " ++ toString ((List.range 60).map (nbrIdxs dodData 60 0 (by decide))))
#eval IO.println ("NET_D1 " ++ toString ((List.range 240).map (nbrIdxs dodData 60 1 (by decide))))
