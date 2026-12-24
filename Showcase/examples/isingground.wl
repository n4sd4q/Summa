couplings = {1, -1, 1, 1, -1, 1, 1, -1, 1, 1, 1, -1};   (* one for each bond of lattice *)
bondEnergies = -# {{1, -1}, {-1, 1}} & /@ couplings;
energy[s_] := With[{c = AssociationThread[Characters["abcdefghi"], s]},
   -couplings . (c[#1] c[#2] & @@@ bonds)];
{Einsum[lattice, Sequence @@ bondEnergies, "Operations" -> {Min, Plus}],
 Min[energy /@ Tuples[{1, -1}, 9]]}