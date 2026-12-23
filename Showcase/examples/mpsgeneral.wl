mps[L_] := Module[{ket = Table[{α[k - 1], σ[k], α[k]}, {k, L}]},
  ket[[1]] = Rest[ket[[1]]]; ket[[L]] = Most[ket[[L]]];
  Join[ket, ket /. α -> β] -> {}];
mpsShapes[L_, d_, χ_] := With[{bond = Min[d^Min[#, L - #], χ] &},
   Join[#, #] &[Table[Which[k == 1, {d, bond[1]}, k == L, {bond[L - 1], d},
      True, {bond[k - 1], d, bond[k]}], {k, L}]]];
mps[3]