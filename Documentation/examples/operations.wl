distances = {{0, 3, 8}, {3, 0, 2}, {8, 2, 0}};
Einsum["ij,jk->ik", distances, distances, "Operations" -> {Min, Plus}]