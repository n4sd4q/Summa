Many problems of counting are tensor networks: each site has a tensor of zeros and ones that says which local
configurations are allowed, and the contraction adds up the allowed configurations of the whole system. With symbols as
entries the result is a polynomial. Here the networks are written by code, for a lattice, a graph or a braid, and the
results are exact. Every block on this page runs after

```mathematica
Needs["Summa`"]
contract[network_, kept_: {}] := Einsum[Keys[network] -> kept, Sequence @@ Values[network]];
```

The function `contract` takes a network as a list of rules `labels -> tensor`, where the labels can be [any
expressions](Syntax.md#labels-of-any-kind), and the list of the indices kept in the result, by default none.

## Coverings of a lattice with dimers

A covering of a lattice is a set of dimers, each on two neighbouring sites, that touches every site once: on a
chessboard, a tiling with dominoes. Their number is the partition function of the dimer models of statistical mechanics,
and the squared norm of the resonating-valence-bond state in the quantum dimer model of [Rokhsar and Kivelson
(1988)](https://doi.org/10.1103/PhysRevLett.61.2376), where a dimer stands for a singlet of two spins and different
coverings are orthogonal states.

Each bond $e$ has an index $n_e$, equal to 1 if there is a dimer on it and to 0 otherwise. The tensor of a site is 1 if
exactly one of its bonds is occupied, and its labels are the bonds of the site, given by `IncidenceList`:

$$Z=\sum_{n}\thinspace\prod_{\mathrm{sites}\ i}\delta\Big(\sum_{e\ni i}n_e,\thinspace 1\Big).$$

```mathematica
one[d_] := Array[Boole[Total[{##}] == 1] &, ConstantArray[2, d], 0];
dimers[g_] := Table[IncidenceList[g, i] -> one[VertexDegree[g, i]], {i, VertexList[g]}];
board = GridGraph[{8, 8}];
{contract[dimers[board]], Round[Product[4 Cos[Pi j/9]^2 + 4 Cos[Pi k/9]^2, {j, 4}, {k, 4}]]}
```

$$\\{12988816,12988816\\}$$

The second number is the formula of [Kasteleyn (1961)](https://doi.org/10.1016/0031-8914%2861%2990063-5) and of
[Temperley and Fisher (1961)](https://doi.org/10.1080/14786436108243366) for a rectangle. `dimers` takes any graph.

If the index of a bond is kept, the result has two numbers, the coverings without and with a dimer on that bond. The
thickness of each line is proportional to the fraction with a dimer:

```mathematica
fraction[e_] := Last[#]/Total[#] &[contract[dimers[board], {e}]];
line[e_] := Directive[RGBColor["#8E3032"], Opacity[1], AbsoluteThickness[24 fraction[e]]];
Graph[board, VertexSize -> 0.15, VertexStyle -> White,
  EdgeStyle -> Table[e -> line[e], {e, EdgeList[board]}]]
```

<p align="center"><img src="images/dimer_fractions.png" width="360" alt="The square lattice of 8 by 8 sites, each bond drawn with a thickness proportional to the fraction of coverings with a dimer on it"></p>

A site at a corner has two bonds only, each occupied in half of the coverings. From there strong and weak bonds
alternate, most clearly along the sides; on the infinite lattice the fraction is 1/4 for every bond.

## The colourings of a graph and the Potts model

A colouring gives one of $q$ colours to each vertex of a graph, so that neighbours have different colours. The number of
colourings $P(q)$, the chromatic polynomial of [Birkhoff (1912)](https://doi.org/10.2307/1967597), is in physics the
number of ground states of the antiferromagnetic Potts model, if there is at least one colouring ([Wu,
1982](https://doi.org/10.1103/RevModPhys.54.235)).

In the Potts model every vertex has a variable $s_i=1,\dots,q$, and a bond has the weight $x=e^{J/k_BT}$ if its two
variables are equal, 1 if they differ. The colourings are what is left at $x=0$, that is for $J\lt0$ at zero
temperature:

$$Z(q,x)=\sum_{s}\thinspace\prod_{\mathrm{bonds}\ ij}\big[1+(x-1)\thinspace\delta_{s_is_j}\big],\qquad P(q)=Z(q,0).$$

Here the indices are the vertices, and each bond is a matrix whose labels are its two ends. For the cube, with three
colours and $x$ left as a symbol:

```mathematica
potts[g_, q_, x_] := contract[
   Table[List @@ e -> 1 + (x - 1) IdentityMatrix[q], {e, EdgeList[g]}]];
cube = HypercubeGraph[3];
Expand[potts[cube, 3, x]]
```

$$3 x^{12}+48 x^9+90 x^8+216 x^7+792 x^6+1224 x^5+1674 x^4+1392 x^3+792 x^2+216 x+114$$

The coefficient of $x^m$ is the number of configurations with $m$ bonds between equal colours: 114 are colourings, and 3
have a single colour on all the twelve bonds. The degree of $P(q)$ is the number of vertices, 8, so nine values of $q$
determine it. It is compared with `ChromaticPolynomial` of Mathematica:

```mathematica
colourings = Expand[InterpolatingPolynomial[Table[{q, potts[cube, q, 0]}, {q, 9}], q]];
{colourings, colourings === Expand[ChromaticPolynomial[cube, q]]}
```

$$\left\\{q^8-12 q^7+66 q^6-214 q^5+441 q^4-572 q^3+423 q^2-133 q,\text{True}\right\\}$$

## Square ice with domain walls

Square ice is a model of frozen water in two dimensions: every bond of a square lattice has an arrow, and at every
vertex two arrows point in and two point out, as two of the four protons around an oxygen are close to it. With the
arrows on the border fixed, inwards on the left and right sides and outwards on the top and bottom (domain walls), the
sum over all the others enters the norms of Bethe states ([Korepin, 1982](https://doi.org/10.1007/BF01212176)).

An index is 0 for an arrow to the right or upwards, 1 for an arrow to the left or downwards. With $l,u,r,d$ the bonds to
the left, above, to the right and below, the ice rule is $r-l=d-u$. It allows six vertices, with the weights of the
six-vertex model: $c$ if $r\ne l$, otherwise $a$ if $l\ne u$ and $b$ if $l=u$. The bond to the right of the site $(i,j)$
is `h[i, j]`, the one below it `v[i, j]`. The bonds of the left and top sides share the index `first`, fixed to 0 by a
vector, those of the right and bottom sides the index `last`, fixed to 1:

```mathematica
vertex[a_, b_, c_] := Table[Which[r - l != d - u, 0, r != l, c, l != u, a, True, b],
   {l, 0, 1}, {u, 0, 1}, {r, 0, 1}, {d, 0, 1}];
ice[w_] := With[{n = Length[w]}, contract[Join[     (* w: the matrix of the tensors *)
   Flatten[Table[{h[i, j - 1], v[i - 1, j], h[i, j], v[i, j]} -> w[[i, j]], {i, n}, {j, n}]] /.
     {h[_, 0] | v[0, _] -> first, h[_, n] | v[n, _] -> last},
   {{first} -> {1, 0}, {last} -> {0, 1}}]]];
{Table[ice[Table[vertex[1, 1, 1], n, n]], {n, 5}],
  Table[Product[(3 k + 1)!/(n + k)!, {k, 0, n - 1}], {n, 5}],
  Expand[ice[Table[vertex[a, b, c], 3, 3]]]}
```

$$\left\\{\\{1,2,7,42,429\\},\\{1,2,7,42,429\\},a^6 c^3+2 a^4 b^2 c^3+2 a^2 b^4 c^3+a^2 b^2 c^5+b^6 c^3\right\\}$$

With all weights equal to 1 the contraction counts the configurations of the $n\times n$ lattice. Each is an
alternating-sign matrix, with the element $r-l$, which is 0, 1 or −1, at each vertex; the product in the second list is
their number, conjectured by [Mills, Robbins and Rumsey (1983)](https://doi.org/10.1016/0097-3165%2883%2990068-7) and
derived from square ice by [Kuperberg (1996)](https://doi.org/10.1155/S1073792896000128). The polynomial contains the
seven configurations of the 3×3 lattice.

The tensors may differ from site to site. With a parameter $x_i$ for each row, $y_j$ for each column, and the weights
$a=x_i-y_j+1$, $b=x_i-y_j$, $c=1$, the partition function is the determinant of [Izergin, Coker and Korepin
(1992)](https://doi.org/10.1088/0305-4470/25/16/010):

$$Z=\frac{\prod_{i,j}(x_i-y_j)(x_i-y_j+1)}{\prod_{i\lt j}(x_i-x_j)(y_j-y_i)}\thinspace\det\left[\frac{1}{(x_i-y_j)(x_i-y_j+1)}\right].$$

```mathematica
weights = Table[vertex[x[i] - y[j] + 1, x[i] - y[j], 1], {i, 3}, {j, 3}];
f = Table[(x[i] - y[j]) (x[i] - y[j] + 1), {i, 3}, {j, 3}];
determinant = Times @@ Flatten[f] Det[1/f]/
   Product[(x[i] - x[j]) (y[j] - y[i]), {i, 3}, {j, i + 1, 3}];
Together[ice[weights] - determinant]
```

$$0$$

## The Yang–Baxter equation

In the six-vertex model a vertex has the weight $a$ if the two spins that meet are equal, $b$ if they are opposite and go on, $c$ if they are opposite and exchanged. The transfer matrices built with two different vertices
commute if a third vertex solves with them the Yang–Baxter equation, $R_{12}R_{13}^\prime R_{23}^{\prime\prime}=R_{23}^{\prime\prime}R_{13}^\prime R_{12}$, a relation between two networks of three tensors. With symbols for all the weights,
`a1, b1, c1` for $R^\prime$ and `a2, b2, c2` for $R^{\prime\prime}$, the difference of the two sides gives the equations for the third vertex, $R^{\prime\prime}$, linear and homogeneous in its weights. They have a non-zero solution when
their determinant vanishes:

```mathematica
R[a_, b_, c_] := Table[Which[i == j == k == l, a, i == k && j == l, b, i == l && j == k, c, True, 0],
   {i, 2}, {j, 2}, {k, 2}, {l, 2}];
difference = Einsum["ijab,aklc,bcmn->ijklmn", R[a, b, c], R[a1, b1, c1], R[a2, b2, c2]] -
   Einsum["jkbc,ican,ablm->ijklmn", R[a2, b2, c2], R[a1, b1, c1], R[a, b, c]];
equations = DeleteDuplicates[DeleteCases[Flatten[difference], 0], Expand[#1 - #2] === 0 || Expand[#1 + #2] === 0 &];
Factor[Det[D[equations, {{a2, b2, c2}}]]]
```

$$-c \text{c1} \left(a^2 \text{a1} \text{b1}-a \text{a1}^2 b-a b \text{b1}^2+a b \text{c1}^2+\text{a1} b^2 \text{b1}-\text{a1} \text{b1} c^2\right)$$

The factor in brackets is zero when $\Delta=(a^2+b^2-c^2)/(2ab)$ is the same for the two vertices, the condition of [Baxter (1972)](https://doi.org/10.1016/0003-4916%2872%2990335-1). Δ is the anisotropy of the XXZ chain, whose
Hamiltonian commutes with all these transfer matrices.

## The Jones polynomial of a knot

A knot is a closed curve in space, and the same knot can be drawn in many ways. The polynomial of [Jones
(1985)](https://doi.org/10.1090/S0273-0979-1985-15304-2) does not depend on the drawing: two drawings with different
polynomials are different knots. In physics it is the expectation value of a Wilson loop in Chern-Simons theory
([Witten, 1989](https://doi.org/10.1007/BF01217730)).

A knot is given as a braid, $n$ strands whose ends are then joined: in the word `{1, -2}` the strands in positions 1 and
2 cross, then those in positions 2 and 3, in the opposite sense. In the form of [Kauffman
(1987)](https://doi.org/10.1016/0040-9383%2887%2990009-7), a crossing of sign $\pm$ is the sum of two terms: the strands
go straight on, or turn back. With $a,b$ the indices of the two strands before the crossing, $c,d$ those after it, and
$A$ the variable of the polynomial,

$$X_{abcd}=A^{\pm1}\thinspace\delta_{ac}\delta_{bd}+A^{\mp1}\thinspace M_{ab}M_{cd},\qquad M_{12}=iA,\quad M_{21}=-i/A,\quad M_{11}=M_{22}=0.$$

The index `s[i, k]` is the strand in position `i` after `k` crossings. The strands outside a crossing go through an
identity matrix, and the ends are joined by $MM^T=\mathrm{diag}(-A^2,-A^{-2})$, whose trace is the value of a closed
loop:

```mathematica
id = IdentityMatrix[2]; M = {{0, I A}, {-I/A, 0}};
crossing[sign_] := A^sign Einsum["ac,bd->abcd", id, id] + A^-sign Einsum["ab,cd->abcd", M, M];
layer[n_, g_, k_] := With[{p = Abs[g]}, Prepend[
   Table[{s[i, k - 1], s[i, k]} -> id, {i, Complement[Range[n], {p, p + 1}]}],
   {s[p, k - 1], s[p + 1, k - 1], s[p, k], s[p + 1, k]} -> crossing[Sign[g]]]];
braid[n_, word_] := Join[Flatten[MapIndexed[layer[n, #1, First[#2]] &, word]],
   Table[{s[i, Length[word]], s[i, 0]} -> DiagonalMatrix[{-A^2, -A^-2}], {i, n}]];
```

With $w$ the sum of the signs of the crossings and $Z$ the contraction of the network, the polynomial is
$V(t)=(-A^3)^{-w}\thinspace Z/(-A^2-A^{-2})$ at $A=t^{-1/4}$, equal to 1 for a circle. For the trefoil, the trefoil
drawn with one more strand and one more crossing, the mirror image of the trefoil, and the figure-eight knot:

```mathematica
jones[n_, word_] := Expand[Simplify[
    (-A^3)^-Total[Sign[word]] contract[braid[n, word]]/(-A^2 - A^-2) /. A -> t^(-1/4), t > 0]];
{jones[2, {1, 1, 1}], jones[3, {1, 1, 1, 2}], jones[2, {-1, -1, -1}], jones[3, {1, -2, 1, -2}]}
```

$$\left\\{-t^4+t^3+t,-t^4+t^3+t,-\frac{1}{t^4}+\frac{1}{t^3}+\frac{1}{t},t^2+\frac{1}{t^2}-t-\frac{1}{t}+1\right\\}$$

The first two are equal, because the knot is the same. A reflection replaces $t$ with $1/t$: this changes the polynomial
of the trefoil, which therefore cannot be deformed into its mirror image, but not that of the figure-eight knot, which
can.

## The weight enumerators of a quantum code

A quantum code stores the state of a few qubits in a larger number $n$ of them, to protect it from errors. Its distance
is the smallest number of qubits that an error must touch to change the stored state without being detected; with
distance 3, any error on a single qubit can be corrected.

The errors are the $4^n$ products $E$ of the matrices $1,X,Y,Z$, one for each qubit, and the weight $|E|$ is the number
of qubits on which $E$ is not 1. With $P$ the projector on the code and $K$ its dimension, the enumerators of [Shor and
Laflamme (1997)](https://doi.org/10.1103/PhysRevLett.78.1600) are

$$A(z)=\frac{1}{K^2}\sum_Ez^{|E|}\thinspace(\mathrm{Tr}\thinspace EP)^2,\qquad B(z)=\frac{1}{K}\sum_Ez^{|E|}\thinspace\mathrm{Tr}\thinspace EPEP,$$

and the distance is the lowest power of $z$ with different coefficients in $A$ and $B$. For a code defined by products
of Pauli matrices, as here, $A$ counts the errors that leave every stored state unchanged, up to a sign, and $B$ all
those that are not detected.

The five-qubit code of [Laflamme, Miquel, Paz and Zurek (1996)](https://doi.org/10.1103/PhysRevLett.77.198) is, up to a
change of basis of each qubit, the space of dimension $K=2$ on which $XZZX1$ and its cyclic permutations are equal to 1.
The sum over the errors is one tensor for each qubit, the sum of $\sigma_{ab}\sigma_{cd}$ over the four matrices
$\sigma=1,X,Y,Z$, with a factor $z$ for the last three:

```mathematica
pauli[word_] := KroneckerProduct @@ PauliMatrix[word];
projector = Dot @@ Table[
    (IdentityMatrix[32] + pauli[RotateRight[{1, 3, 3, 1, 0}, k]])/2, {k, 0, 3}];
P = ArrayReshape[projector, ConstantArray[2, 10]];     (* five row indices, five column indices *)
error = Sum[If[k == 0, 1, z] TensorProduct[PauliMatrix[k], PauliMatrix[k]], {k, 0, 3}];
errors = Table[{a[i], b[i], c[i], d[i]} -> error, {i, 5}];
five[p_, q_] := Join[Array[p, 5], Array[q, 5]];
enumA = Expand[contract[Join[{five[b, a] -> P, five[d, c] -> P}, errors]]/4];
enumB = Expand[contract[Join[{five[b, c] -> P, five[d, a] -> P}, errors]]/2];
{enumA, enumB, Simplify[enumB == 2/2^5 (1 + 3 z)^5 (enumA /. z -> (1 - z)/(1 + 3 z))]}
```

$$\left\\{15 z^4+1,18 z^5+15 z^4+30 z^3+1,\text{True}\right\\}$$

The first difference is at $z^3$: the distance is 3. The last element is the quantum MacWilliams identity of Shor and
Laflamme, $B(z)=2^{-n}K\thinspace(1+3z)^nA\big(\frac{1-z}{1+3z}\big)$. With the projector written as a network of small
tensors, the same contraction serves for larger codes ([Cao, Gullans, Lackey and Wang,
2024](https://doi.org/10.1103/PRXQuantum.5.030313)).

## The 9j symbol

The 9j symbol relates two orders of adding four angular momenta: for two electrons in an atom, the states of given total
orbital momentum $L$ and spin $S$, and those in which each electron has its own $j$ (LS and jj coupling). Mathematica
has functions for the 3j and the 6j symbols only.

It is a sum of products of six 3j symbols, one for each row and one for each column ([Edmonds,
1957](https://doi.org/10.1515/9781400884186)); the nine indices are the magnetic quantum numbers $m$, each in one row
and in one column:

```mathematica
threej[j1_, j2_, j3_] := Table[
   If[m1 + m2 + m3 == 0, ThreeJSymbol[{j1, m1}, {j2, m2}, {j3, m3}], 0],
   {m1, -j1, j1}, {m2, -j2, j2}, {m3, -j3, j3}];
ninej[j_] := Simplify[
   Einsum["abc,def,ghi,adg,beh,cfi->", Sequence @@ threej @@@ Join[j, Transpose[j]]]];
EinsumDiagram["abc,def,ghi,adg,beh,cfi->", "TensorNames" -> {"R1", "R2", "R3", "C1", "C2", "C3"},
  "Layout" -> {{0, 0}, {3, 0}, {6, 0}, {2, 2}, {3, 2}, {4, 2}}]
```

<p align="center"><img src="images/ninej.png" width="600" alt="The network of the 9j symbol: the three rows R1, R2, R3 and the three columns C1, C2, C3, each row joined to each column by one bond"></p>

The amplitude of the state $(j_1,j_2)$ in the state $(L,S)$, for two electrons with $l=1$ and total momentum $J$, is the
9j symbol with the rows $(1,1,L)$, $(\frac12,\frac12,S)$, $(j_1,j_2,J)$, times $\sqrt{(2L+1)(2S+1)(2j_1+1)(2j_2+1)}$.
With $J=0$ the states have $L=S=0,1$ and $j_1=j_2=\frac12,\frac32$:

```mathematica
{Table[(2 S + 1) (2 j + 1) ninej[{{1, 1, S}, {1/2, 1/2, S}, {j, j, 0}}], {S, 0, 1}, {j, 1/2, 3/2}],
  ninej[ConstantArray[2, {3, 3}]],
  Sum[(-1)^(2 k) (2 k + 1) SixJSymbol[{2, 2, 2}, {2, 2, k}]^3, {k, 0, 4}]}
```

```math
\left\{\left(
\begin{array}{cc}
 \frac{1}{\sqrt{3}} & \sqrt{\frac{2}{3}} \\
 \sqrt{\frac{2}{3}} & -\frac{1}{\sqrt{3}} \\
\end{array}
\right),\frac{41}{2450},\frac{41}{2450}\right\}
```

In the matrix the rows are the values of $S$ and the columns those of $j=j_1=j_2$; it is orthogonal, as a change of
basis must be. The two numbers are the 9j symbol of nine angular momenta equal to 2, and the same symbol as a sum over
$k$ of products of three 6j symbols, also in Edmonds.