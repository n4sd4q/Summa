Seven calculations from statistics, engineering and chemistry, each with its formula and the einsum that computes it. The string of an einsum gives the indices of every
tensor, separated by commas, and after the arrow those of the result; an index that is not in the result is summed ([the syntax](Syntax.md)). Every block on this page runs after

```mathematica
Needs["Summa`"]
```

## Distances from a mean, and a Gaussian mixture

Two measured quantities are often correlated, and a pair of values can be unusual although each value is ordinary. The squared Mahalanobis distance of a row $x_n$ of the data
from the mean $\mu$ takes the covariance matrix $\Sigma$ into account; it is used to find outliers and to assign a point to a class. It is a quadratic form for every row:

$$q_n=\sum_{ij}(x_{ni}-\mu_i)\thinspace(\Sigma^{-1})_{ij}\thinspace(x_{nj}-\mu_j).$$

Here are two rows with the mean already subtracted, for two quantities of variance 1 and correlation $\rho$:

```mathematica
rows = {{2, 2}, {2, -2}}; Simplify[Einsum["ni,ij,nj->n", rows, Inverse[{{1, ρ}, {ρ, 1}}], rows]]
```

$$\left\\{\frac{8}{\rho +1},-\frac{8}{\rho -1}\right\\}$$

All the values are two standard deviations from the mean, but when $\rho$ is close to 1 the second row is much farther than the first: it goes against the correlation.

A Gaussian mixture describes points that come from several groups, when the group of each point is not known. The EM algorithm
([Dempster, Laird and Rubin 1977](https://doi.org/10.1111/j.2517-6161.1977.tb01600.x)) repeats two steps. The first (E step) computes the probability $r_{nk}$ that the point $n$
belongs to the group $k$: it is proportional to $w_k\thinspace e^{-q_{nk}/2}/\sqrt{\det\Sigma_k}$, where $w_k$ is the fraction of the points in the group and $q_{nk}$ the
squared distance from its mean. The second (M step) computes $w_k=N_k/N$ for the $N$ points, and the mean and the covariance of each group, weighted by $r_{nk}$:

$$N_k=\sum_n r_{nk},\qquad\mu_{ki}=\frac1{N_k}\sum_n r_{nk}\thinspace x_{ni},\qquad\Sigma_{kij}=\frac1{N_k}\sum_n r_{nk}\thinspace(x_{ni}-\mu_{ki})\thinspace(x_{nj}-\mu_{kj}).$$

The data are 900 points drawn from three Gaussians, and the algorithm starts from one point of each group and unit covariances. The ellipses are at a Mahalanobis distance of 2
from the means:

```mathematica
SeedRandom[3];
points = Join @@ MapThread[RandomVariate[MultinormalDistribution[#1, #2], 300] &,
   {{{0, 0}, {3.2, 1.2}, {0.8, 3.4}}, {{{1, .5}, {.5, .6}}, {{.5, -.3}, {-.3, .8}}, {{.9, 0}, {0, .2}}}}];
step[{weights_, means_, covariances_}] := Module[{d, q, r, m},
  d = Outer[Subtract, points, means, 1];                                  (* the indices are n, k, i *)
  q = Einsum["nki,kij,nkj->nk", d, Inverse /@ covariances, d];
  r = # weights/Sqrt[Det /@ covariances] & /@ Exp[-q/2]; r = r/Total[r, {2}];
  m = Einsum["nk,ni->ki", r, points]/Total[r]; d = Outer[Subtract, points, m, 1];
  {Mean[r], m, Einsum["nk,nki,nkj->kij", r, d, d]/Total[r]}]
start = {{1, 1, 1}/3, points[[{1, 301, 601}]], ConstantArray[N[IdentityMatrix[2]], 3]};
{weights, means, covariances} = Nest[step, start, 100];
Graphics[{GrayLevel[0.6], Point[points], Opacity[0.25], EdgeForm[Black],
  MapThread[{#1, Ellipsoid[#2, 4 #3]} &, {{Red, Blue, Orange}, means, covariances}]}]
```

<p align="center"><img src="images/mixture.png" width="360" alt="Three clouds of grey points, each with the ellipse of its Gaussian: the three ellipses have different sizes and inclinations"></p>

## Inference in a Bayesian network

A Bayesian network writes the joint probability of many variables as a product of small conditional tables, and the question is what some observations say about the other
variables. In the chest clinic of [Lauritzen and Spiegelhalter (1988)](https://doi.org/10.1111/j.2517-6161.1988.tb01721.x) the variables are true or false: a visit to Asia
`a`, smoking `s`, tuberculosis `t`, lung cancer `l`, bronchitis `b`, `e` (tuberculosis or lung cancer), a positive X-ray `x`, shortness of breath `d`. In the diagram a disc is
a table, and a variable joins the tables that contain it:

```mathematica
table[yes_] := Map[{#, 1 - #} &, yes, {-1}];       (* from the probability of "yes", those of "yes" and "no" *)
tables = table /@ {1/100, 1/2, {5, 1}/100, {10, 1}/100, {60, 30}/100,          (* P(a), P(s), P(t|a), P(l|s), P(b|s) *)
    {{1, 1}, {1, 0}}, {98, 5}/100, {{90, 70}, {80, 10}}/100};                   (* P(e|t,l), P(x|e), P(d|e,b) *)
network = "a,s,at,sl,sb,tle,ex,ebd";
EinsumDiagram[network <> "->", "TensorNames" -> {"A", "S", "T", "L", "B", "E", "X", "D"}]
```

<p align="center"><img src="images/chest_clinic.png" width="400" alt="The network of the eight tables, named after their variables: s joins the tables S, L and B, and e joins E, X and D, as hyperedges"></p>

An observation is one more vector on the index of its variable, `{1, 0}` for "yes" and `{0, 1}` for "no". For a patient who has been in Asia and is short of breath, these are
the probabilities of tuberculosis, lung cancer and bronchitis:

```mathematica
clinic[v_, options___] := Einsum[network <> ",a,d->" <> v, Sequence @@ tables, {1, 0}, {1, 0}, options];
First[Normalize[clinic[#], Total]] & /@ {"t", "l", "b"}
```

$$\left\\{\frac{3160}{36011},\frac{3584}{36011},\frac{146097}{180055}\right\\}$$

The most probable explanation is the most probable state of all the variables together, given the observations. It needs the maximum in place of the sum
([Dechter 1999](https://doi.org/10.1016/S0004-3702%2899%2900059-4)). With one variable left in the result, the einsum gives the largest joint probability for each of its two
values, and the larger one tells the value in the explanation (when the maximum is unique, as here):

```mathematica
AssociationMap[If[Greater @@ clinic[#, "Operations" -> {Max, Times}], "yes", "no"] &, Characters["astlbexd"]]
```

```text
<|a -> yes, s -> yes, t -> no, l -> no, b -> yes, e -> no, x -> no, d -> yes|>
```

In this explanation the patient smokes and has bronchitis, without tuberculosis or cancer, and the X-ray is negative.

## The stiffness matrix of a finite element

The finite element method divides an elastic body into small elements, and describes its deformation by the displacements of their corners, the nodes. The stiffness matrix of
an element gives the forces at its nodes from their displacements:

$$K_{ia,jb}=\sum_q w_q\sum_{kl}\partial_kN_i(x_q)\thinspace C_{akbl}\thinspace\partial_lN_j(x_q),$$

where $N_i$ is the shape function of the node $i$ (1 there, 0 at the other nodes), $a$ and $b$ are the components of the displacement, $k$ and $l$ the directions of the
derivatives, $C$ is the elastic tensor, $x_q$ and $w_q$ are the points and weights of the integration over the element. Here is a square of thickness $h$ with four nodes, in
plane stress, in units of $Eh/(1-\nu^2)$, with $E$ Young's modulus and $\nu$ Poisson's ratio; for this element the four points of Gauss give the exact integral:

```mathematica
shape = {(1 - x) (1 - y), x (1 - y), x y, (1 - x) y}; id = IdentityMatrix[2];
gauss = Tuples[{1 - 1/Sqrt[3], 1 + 1/Sqrt[3]}/2, 2]; w = {1, 1, 1, 1}/4;
grad = Table[D[shape, {{x, y}}] /. Thread[{x, y} -> point], {point, gauss}];
c = Einsum["ak,bl->akbl", ν id, id] + (1 - ν)/2 (Einsum["ab,kl->akbl", id, id] + Einsum["al,kb->akbl", id, id]);
First[Expand[Einsum["q,qik,akbl,qjl->(ia)(jb)", w, grad, c, grad]]]
```

$$\left\\{\frac{1}{2}-\frac{\nu }{6},\frac{\nu }{8}+\frac{1}{8},-\frac{\nu }{12}-\frac{1}{4},\frac{3 \nu }{8}-\frac{1}{8},\frac{\nu }{12}-\frac{1}{4},-\frac{\nu }{8}-\frac{1}{8},\frac{\nu }{6},\frac{1}{8}-\frac{3 \nu }{8}\right\\}$$

The parentheses in `(ia)(jb)` join the node and the component into one index of an 8 × 8 matrix. Its first row contains the eight numbers in the code of
[Sigmund (2001)](https://doi.org/10.1007/s001580050176) for topology optimisation.

In a mesh of distorted elements every element *e* has its own gradients, and its weights contain the determinant of the Jacobian: with these two arrays,
`Einsum["eq,eqik,akbl,eqjl->e(ia)(jb)", w, grad, c, grad]` gives the matrices of all the elements.

A plate is made of many elements. In the array `place`, the entry `e`, `i`, `n` is 1 when the corner `i` of the element `e` is the node `n` of the plate, and 0 otherwise. The
matrix of the plate is the sum over the elements, again with grouped indices; the left side is held, and a force in the plane pulls down the middle of the right side. The
picture is redder where the elastic energy of the element is larger, near the support and along the two edges:

```mathematica
nodes = Tuples[{Range[0, 12], Range[0, 4]}];
corners = Table[e + i, {e, Tuples[{Range[0, 11], Range[0, 3]}]}, {i, {{0, 0}, {1, 0}, {1, 1}, {0, 1}}}];
place = Table[Boole[p == n], {e, corners}, {p, e}, {n, nodes}];
k = Einsum["q,qik,akbl,qjl->iajb", w, grad, c, grad] /. ν -> 0.3;
plate = Einsum["ein,iajb,ejm->(na)(mb)", place, k, place];
force = Flatten[Table[If[n == {12, 2}, {0, -0.01}, {0, 0}], {n, nodes}]];
free = Span[11, All];                                       (* the first five nodes, ten components, do not move *)
u = Partition[Join[ConstantArray[0, 10], LinearSolve[plate[[free, free]], force[[free]]]], 2];
energy = Einsum["ein,na,iajb,ejm,mb->e", place, u, k, place, u]/2;
Graphics[{EdgeForm[Gray], MapThread[{Blend[{White, Darker[Red]}, #1], Polygon[#2]} &,
   {energy/Max[energy], Einsum["ein,na->eia", place, nodes + u]}]}]
```

<p align="center"><img src="images/plate.png" width="480" alt="A bent plate of 12 by 4 squares held at its left side: the squares of the upper and lower edges near the support are dark red, those in the middle and at the free end are almost white"></p>

## The elastic constants of a polycrystal

A metal is usually made of many small crystals with random orientations, and as a whole it is isotropic, with two elastic constants. Voigt's estimate of them, which assumes
the same strain in every crystal, is the average of the elastic tensor $C$ of the crystal over all the rotations $R$:

$$\langle C\rangle_{ijkl}=\sum_{abcd}\langle R_{ia}R_{jb}R_{kc}R_{ld}\rangle\thinspace C_{abcd},\qquad\langle R_{ia}R_{jb}R_{kc}R_{ld}\rangle=\sum_{mn}T^m_{ijkl}\thinspace(G^{-1})_{mn}\thinspace T^n_{abcd}.$$

The second formula ([Andrews and Thirunamachandran 1977](https://doi.org/10.1063/1.434725)) contains the three isotropic tensors of rank four,
$T^1_{ijkl}=\delta_{ij}\delta_{kl}$, $T^2_{ijkl}=\delta_{ik}\delta_{jl}$ and $T^3_{ijkl}=\delta_{il}\delta_{jk}$, and the matrix $G_{mn}$ of their scalar products. The crystal
can have any symmetry: in general it has 21 constants $C_{IJ}$, where $I$ and $J$ number the pairs 11, 22, 33, 23, 13, 12 from 1 to 6. The average is isotropic: its shear
modulus is $\langle C\rangle_{1212}$ and its bulk modulus $\langle C\rangle_{1111}-\frac43\langle C\rangle_{1212}$.

```mathematica
δ = IdentityMatrix[3]; pair = {{1, 6, 5}, {6, 2, 4}, {5, 4, 3}};
t = {Einsum["ij,kl->ijkl", δ, δ], Einsum["ik,jl->ijkl", δ, δ], Einsum["il,jk->ijkl", δ, δ]};
g = Einsum["mabcd,nabcd->mn", t, t];
crystal = Table[Subscript[C, 10 Min[#] + Max[#]] &[{pair[[i, j]], pair[[k, l]]}], {i, 3}, {j, 3}, {k, 3}, {l, 3}];
average = Einsum["mijkl,mn,nabcd,abcd->ijkl", t, Inverse[g], t, crystal];
Simplify[{average[[1, 1, 1, 1]] - 4/3 average[[1, 2, 1, 2]], average[[1, 2, 1, 2]]}]
```

$$\left\\{\frac{1}{9} \left(C_{11}+2 C_{12}+2 C_{13}+C_{22}+2 C_{23}+C_{33}\right),\frac{1}{15} \left(C_{11}-C_{12}-C_{13}+C_{22}-C_{23}+C_{33}+3 C_{44}+3 C_{55}+3 C_{66}\right)\right\\}$$

These are the bulk modulus and the shear modulus of Voigt, as given by [Hill (1952)](https://doi.org/10.1088/0370-1298/65/5/307).

## Shortest paths

A table gives the fare $f_{ab}$ of the direct journey between two cities, ∞ if there is none, and the question is the cheapest way to go from one to another. With one stop in
$b$, where a night costs $h_b$, the answer is $\min_b\thinspace(f_{ab}+h_b+f_{bc})$: the einsum `"ab,b,bc->ac"` with the minimum in place of the sum, and the sum in place of
the product (the min-plus product of matrices). Repeated until no cost changes, it allows any number of stops:

```mathematica
fare = {{0, 3, 9, ∞}, {3, 0, 4, 9}, {9, 4, 0, 2}, {∞, 9, 2, 0}}; night = {1, 1, 2, 1};
oneMore[cost_] := MapThread[Min, {cost, Einsum["ab,b,bc->ac", cost, night, fare, "Operations" -> {Min, Plus}]}, 2];
FixedPointList[oneMore, fare][[{1, 2, -1}, 1]]
```

```text
{{0, 3, 9, Infinity}, {0, 3, 8, 13}, {0, 3, 8, 12}}
```

The rows are the costs from the first city to all four with direct journeys only, with at most one stop and with any number. The cheapest way to the fourth has two stops.

## The factors of a tensor

Some mixtures contain the same few substances in different amounts, and the fluorescence of each mixture $a$ is measured at many wavelengths of emission $b$ and of excitation
$c$. The canonical polyadic decomposition of these data, called PARAFAC in chemometrics ([Bro 1997](https://doi.org/10.1016/S0169-7439%2897%2900032-4)), gives the amounts and
the spectra of each substance $i$:

$$T_{abc}\approx\sum_i U_{ai}\thinspace V_{bi}\thinspace W_{ci},\qquad\sum_jU_{aj}\thinspace(V^TV)_{ji}\thinspace(W^TW)_{ji}=\sum_{bc}T_{abc}\thinspace V_{bi}\thinspace W_{ci}.$$

The second formula is the linear system for the best $U$ in the sense of least squares, with $V$ and $W$ fixed. Alternating least squares
([Kolda and Bader 2009](https://doi.org/10.1137/07070111X)) solves it for one factor after the other, many times. The right-hand side is the derivative of `"abc,ai,bi,ci->"`
with respect to $U$: `EinsumGradient` gives it for each factor, from its position in the string (the data are the first tensor). The data are synthetic, with two
substances and a little noise. The factors are found up to the order of the substances and the scale of each column; the picture compares the emission spectra found, divided by
their maximum (points), with those that made the data (lines):

```mathematica
SeedRandom[1]; line = Subdivide[0., 1., 30];
emission = Transpose[{Exp[-40 (line - 0.35)^2], Exp[-40 (line - 0.6)^2]}];
excitation = Transpose[{Exp[-30 (line - 0.3)^2], Exp[-60 (line - 0.5)^2]}];
amounts = RandomReal[1, {6, 2}]; noise = RandomVariate[NormalDistribution[0, 0.01], {6, 31, 31}];
data = Einsum["ai,bi,ci->abc", amounts, emission, excitation] + noise;
improve[factors_, k_] := ReplacePart[factors, k ->
    EinsumGradient["abc,ai,bi,ci->", k + 1, data, Sequence @@ factors] .
     Inverse[Times @@ (Transpose[#] . # & /@ Delete[factors, k])]];
found = Nest[Fold[improve, #, {1, 2, 3}] &, RandomReal[1, {#, 2}] & /@ {6, 31, 31}, 200];
spectra = SortBy[#/First[MaximalBy[#, Abs]] & /@ Transpose[found[[2]]], Ordering[#, -1] &];  (* in order of wavelength *)
Show[ListLinePlot[Transpose[emission], DataRange -> {0, 1}, InterpolationOrder -> 2, PlotRange -> All,
  AxesLabel -> {"wavelength", "emission"}], ListPlot[spectra, DataRange -> {0, 1}, PlotStyle -> PointSize[0.015]]]
```

<p align="center"><img src="images/parafac.png" width="480" alt="Two bell-shaped spectra that overlap: the points of the decomposition lie on the lines of the spectra used to make the data"></p>

## The correlation energy of a molecule

The Hartree–Fock approximation leaves out a part of the energy of a molecule, the correlation energy, and second-order perturbation theory
([Møller and Plesset 1934](https://doi.org/10.1103/PhysRev.46.618)) gives a first estimate of it. It needs the integrals of the Coulomb repulsion between the orbitals of the
molecule, $(pq|rs)$, from those between the orbitals of the atoms, $(\mu\nu|\rho\sigma)$:

$$(pq|rs)=\sum_{\mu\nu\rho\sigma}c_{\mu p}\thinspace c_{\nu q}\thinspace(\mu\nu|\rho\sigma)\thinspace c_{\rho r}\thinspace c_{\sigma s},\qquad E^{(2)}=\sum_{iajb}\frac{(ia|jb)\thinspace[2(ia|jb)-(ib|ja)]}{\varepsilon_i+\varepsilon_j-\varepsilon_a-\varepsilon_b}.$$

The columns of $c$ are the orbitals of the molecule and $\varepsilon$ their energies; $i,j$ are doubly occupied, $a,b$ empty. The example is H₂ with the nuclei at 1.4 bohr, in
the basis STO-3G ([Hehre, Stewart and Pople 1969](https://doi.org/10.1063/1.1672392)), with one orbital on each atom. The data, in atomic units, are the overlap `s` of the two
orbitals, the one-electron integrals `h` and the repulsion `ao`. The orbitals of the molecule are the sum and the difference of the atomic ones, and their energies are the
diagonal of the Fock matrix, $h_{pq}+\sum_i[2(pq|ii)-(pi|iq)]$:

```mathematica
s = 0.6593; h = {{-1.1204, -0.9584}, {-0.9584, -1.1204}};
ao = {{{{0.7746, 0.4441}, {0.4441, 0.5697}}, {{0.4441, 0.2970}, {0.2970, 0.4441}}},
      {{{0.4441, 0.2970}, {0.2970, 0.4441}}, {{0.5697, 0.4441}, {0.4441, 0.7746}}}};
orbitals = Transpose[{{1, 1}/Sqrt[2 (1 + s)], {1, -1}/Sqrt[2 (1 - s)]}]; {occ, vir} = {{1}, {2}};
mo = Einsum["μp,νq,μνρσ,ρr,σs->pqrs", orbitals, orbitals, ao, orbitals, orbitals];
ε = Diagonal[Einsum["μp,μν,νq->pq", orbitals, h, orbitals] + 2 Einsum["pqii->pq", mo[[All, All, occ, occ]]] -
    Einsum["piiq->pq", mo[[All, occ, occ, All]]]];
v = mo[[occ, vir, occ, vir]];
den = Table[1/(ε[[i]] + ε[[j]] - ε[[a]] - ε[[b]]), {i, occ}, {a, vir}, {j, occ}, {b, vir}];
2 Einsum["iajb,iajb,iajb->", v, v, den] - Einsum["iajb,ibja,iajb->", v, v, den]
```

$$-0.0131504$$

The energy is in hartree, and with these data its first three digits are significant. With one occupied and one empty orbital the sum has a single term,
$(12|12)^2/[2(\varepsilon_1-\varepsilon_2)]$. For a larger molecule with closed shells the lines from `mo` on are the same, with longer lists `occ` and `vir`; its orbitals
come from a self-consistent Hartree–Fock calculation.