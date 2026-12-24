step[x_] := #/Norm[#] &[transfer[x, tensorA, tensorA]];
fixedPoint = Nest[step, IdentityMatrix[8], 300];
transferMatrix = Einsum["asc,bsd->(ab)(cd)", tensorA, tensorA];
{Norm[transfer[fixedPoint, tensorA, tensorA]],
 Max[Abs[Eigenvalues[transferMatrix]]]}