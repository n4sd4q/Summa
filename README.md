<img src="Logo/Summa_logo.svg" align="right" width="88" alt="Summa logo: a matrix and its diagonal, the repeated index of a trace, in the tint">

# Summa

Einstein summation for the Wolfram Language, with the syntax of `numpy.einsum`. The entries can be machine numbers, exact
numbers or symbols, an index can be shared by any number of tensors, the order of the contractions is chosen to keep the
cost low, and the network can be drawn.

<!-- with: {A, B, R, c, r, d} = RandomReal[1, #] & /@ {{2, 3}, {3, 4}, {3, 3}, {3, 3, 3, 3}, {9, 2}, {9, 2, 3}}; -->
```mathematica
Einsum["ij,jk->ik", A, B]                           (* the product of two matrices *)
Einsum["ia,jb,kc,ld,abcd->ijkl", R, R, R, R, c]     (* a tensor with four indices, in rotated axes *)
Einsum["nk,nki,nkj->kij", r, d, d]                  (* a covariance matrix for every class k *)
```

The strings are those of Python, and can be copied from there. The three sums are

$$\sum_{j}A_{ij}B_{jk}\thinspace,\qquad\sum_{abcd}R_{ia}R_{jb}R_{kc}R_{ld}\thinspace c_{abcd}\thinspace,\qquad\sum_{n}r_{nk}\thinspace d_{nki}\thinspace d_{nkj}\thinspace.$$

A string also describes a tensor network. This one is the contraction that DMRG repeats at every step, the effective
Hamiltonian applied to the tensor *A* of a site: *L* and *R* are the rest of the chain, *W* is the matrix-product operator.

```mathematica
EinsumDiagram["awc,asb,wstv,bvd->ctd", "TensorNames" -> {"L", "A", "W", "R"},
  "Layout" -> {{0, 0}, {1.4, 1.2}, {1.4, 0}, {2.8, 0}}]
```

<img src="Documentation/readme_dmrg.svg" width="540" alt="The tensor network of the effective Hamiltonian of DMRG: the tensors L, W
and R in a row, joined to A by the bonds a and b and the physical index s, with the open legs c, t and d">

To start, [install the package](#installation) and open the guided tour, a notebook to run cell by cell. The
[website](https://n4sd4q.github.io/Summa/) shows the package on one page, the
[guides](https://github.com/n4sd4q/Summa/wiki) treat one task each, the
[showcase](https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf) collects worked examples, and the
[manual](https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf) describes every function.

## What it does

- The syntax of numpy: `"ij,jk->ik"`, with implicit output, ellipsis and broadcasting, and Unicode labels; or lists of
  labels of any kind, to write a network in code.
- An index in any number of tensors: diagonals, traces and sums, batch indices and hyperedges, in a single call.
- The order of the pairwise contractions, chosen to minimise the number of operations: an exact search up to eight tensors
  (fourteen on request), the cheaper of a greedy order and the order as written beyond; `EinsumPath` gives the order and its
  cost.
- Each contraction is computed by a BLAS product or by a vectorised one, with as few transposes as possible. Plans are
  cached, and `EinsumFunction` prepares an einsum for fixed shapes.
- Drawings: `EinsumDiagram` draws the tensor network, with the order of the contractions if one asks for it, `EinsumTree` the
  contraction tree with the cost of every step.
- Entries of any kind: machine numbers, exact and symbolic entries, complex numbers, `SparseArray`.
- `EinsumGradient` gives the derivative with respect to a tensor; with `"Operations" -> {Min, Plus}` the same network gives shortest paths and
  ground-state energies.

Summa is made for contractions of moderate size. It does not run on graphics cards; for
simulations with tensor networks there are [ITensor](https://itensor.org/) and [TeNPy](https://tenpy.readthedocs.io/), for large
networks [quimb](https://quimb.readthedocs.io/) and [cotengra](https://github.com/jcmgray/cotengra).

<details>
<summary>The functions, with their arguments and options</summary>

- `Einsum[spec, t1, t2, ...]`, with `spec` a numpy string (`"ij,jk->ik"`, `"...ij,...jk->...ik"`) or a rule of lists of
  labels (`{{i, j}, {j, k}} -> {i, k}`); options `"Path"` (`Automatic`, `"Optimal"`, `"Greedy"`, `"Sequential"` or a list of
  pairs), `"BatchMethod"` (`Automatic`, `"Dot"`, `"Vectorized"`), `"Cache"`, `"Operations"` (`{Plus, Times}`; `{Min, Plus}` for shortest paths and ground states)
- `EinsumPath[spec, t1, ...]` or `EinsumPath[spec, {dims1, ...}]`: the order of the contractions, its flops, the naive flops,
  the speed-up and the largest intermediate
- `EinsumFunction[spec, {dims1, ...}]`: a precompiled einsum for fixed shapes, with the properties `"Path"`, `"Flops"`,
  `"Speedup"`, `"Diagram"`, `"Tree"`, ...
- `EinsumGradient[spec, k, t1, ...]`: the derivative of an einsum with respect to its `k`-th tensor
- `EinsumDiagram[spec]`, `EinsumDiagram[spec, t1, ...]`: the tensor network; options `"ShowPath"`, `"Steps"`, `"Layout"`,
  `"TensorNames"`, `"Highlight"`, `"ShowDimensions"`
- `EinsumTree[spec, t1, ...]`: the contraction tree, with the indices and the flops of every intermediate
- `EinsumClearCache[]`; `$SummaVersion`, `SummaUpdateCheck[]`, `$SummaUpdateCheck`

</details>

## Examples

The inputs below can be run one after the other in a new notebook.

```mathematica
Needs["Summa`"]
```

A repeated index is summed. The trace of a matrix, and its square:

```mathematica
m = {{a, b}, {c, d}};
{Einsum["ii", m], Einsum["ij,jk->ik", m, m]}
```

```math
\left\{a+d,\left(
\begin{array}{cc}
 a^2+b c & a b+b d \\
 a c+c d & b c+d^2 \\
\end{array}
\right)\right\}
```

An index may appear in any number of tensors. Here `i` is shared by three vectors, $\sum_i x_iy_iz_i$:

```mathematica
Einsum["i,i,i->", {a, b}, {c, d}, {e, f}]
```

$$a c e+b d f$$

and in `"ai,bi,ci->abc"` by three matrices, the reconstruction of a tensor from its canonical decomposition.
`EinsumDiagram` draws such an index as a hyperedge:

```mathematica
EinsumDiagram["ai,bi,ci->abc"]
```

<img src="Documentation/readme_hyperedge.svg" width="360" alt="The tensor network of ai,bi,ci->abc: three tensors A, B, C, each
with an open leg a, b, c, joined by the hyperedge i, drawn as a purple dot">

The entries can be exact. The AKLT state of a chain of spins 1 is a matrix-product state, and the eigenvalues of its
transfer matrix give the correlation length, $1/\log 3$:

```mathematica
aklt = {Sqrt[2/3] {{0, 1}, {0, 0}}, -1/Sqrt[3] {{1, 0}, {0, -1}}, -Sqrt[2/3] {{0, 0}, {1, 0}}};
Eigenvalues[ArrayReshape[Einsum["sac,sbd->abcd", aklt, aklt], {4, 4}]]
```

$$\left\\{1,-\frac{1}{3},-\frac{1}{3},-\frac{1}{3}\right\\}$$

In a response function the same index is often in three factors. In the optical conductivity of a two-band chain,
$\sigma(\omega)=\frac{i}{N}\sum_k\sum_{nm}J_{nm}(k)J_{mn}(k)F_{nm}(k,\omega)$, the momentum and the two bands are in both
currents and in $F$, the array of the occupations and of the denominators. With $F$ tabulated, the sum is one einsum:

```mathematica
(* the Rice-Mele chain at half filling *)
h[k_] := (1 + 0.6 Cos[k]) PauliMatrix[1] + 0.6 Sin[k] PauliMatrix[2] + 0.4 PauliMatrix[3];
ks = Most[Subdivide[-Pi, Pi, 400]]; ws = Subdivide[0.5, 4., 350];
{e, u} = Transpose[Eigensystem /@ (h /@ ks)];
velocity = Table[D[h[q], q] /. q -> k, {k, ks}];
current = Einsum["kna,kab,kmb->knm", Conjugate[u], velocity, u];
f = UnitStep[-e];
F = Table[If[n == m, 0, With[{gap = e[[q, m]] - e[[q, n]]},
    (f[[q, n]] - f[[q, m]])/gap/(w - gap + 0.05 I)]], {q, 400}, {n, 2}, {m, 2}, {w, ws}];
sigma = I/400 Einsum["knm,kmn,knmw->w", current, current, F];
ListLinePlot[Transpose[{ws, Re[sigma]}], AxesLabel -> {"ω", "Re σ"}]
```

<img src="Documentation/readme_kubo.svg" width="680" alt="The real part of the optical conductivity of the Rice-Mele chain against
the frequency: two peaks at the edges of the interband transitions, near 1.2 and 3.3">

The order of the contractions does not change the result, only the cost. For the network of the opening Summa finds that
of the textbooks, whichever way the string is written: first $L$ and $A$, then $W$, then $R$.

```mathematica
EinsumTree["awc,asb,wstv,bvd->ctd", {{64, 5, 64}, {64, 2, 64}, {5, 2, 2, 5}, {64, 5, 64}},
  "TensorNames" -> {"L", "A", "W", "R"}]
```

<img src="Documentation/readme_tree.svg" width="600" alt="The contraction tree of the effective Hamiltonian: L with A, then W, then R,
with the cost of each step">

The norm of a matrix-product state of forty spins (a tensor train, in numerical analysis) is written here in the simplest
way, first all the tensors of the state and then those of its conjugate. Contracted in this order it would go through the
$2^{40}$ amplitudes of the state; in the usual order, site by site along the chain, which is the one that Summa finds, the
cost grows with the length of the chain:

```mathematica
n = 40; dim[k_] := Min[2^Min[k, n - k], 64];     (* the bonds, of dimension 64 at most *)
row[l_] := Table[{l[k - 1], p[k], l[k]}, {k, n}];
norm = Join[row[a], row[b]] -> {};
shapes = Join[#, #] &[Table[{dim[k - 1], 2, dim[k]}, {k, n}]];
EinsumPath[norm, shapes, "Path" -> #]["Flops"] & /@ {"Sequential", Automatic}
```

$$\\{5.58552\times 10^{14},3.24076\times 10^7\\}$$

A label can be any expression, and a network can be written by code. This is the partition function of the Ising model on a
torus: a spin is an index of the four bonds around it, its label the coordinates of the site, and the inverse temperature is
an index of all the bonds, seventy-two for the largest torus.

```mathematica
βs = Range[0.2, 0.8, 0.005];
bond = Table[Exp[β {{1, -1}, {-1, 1}}], {β, βs}];     (* two neighbouring Ising spins *)
torus[L_] := Flatten[Table[{{β, s[x, y], s[Mod[x + 1, L], y]}, {β, s[x, y], s[x, Mod[y + 1, L]]}},
    {x, 0, L - 1}, {y, 0, L - 1}], 2];
Z[L_] := Einsum[torus[L] -> {β}, Sequence @@ ConstantArray[bond, 2 L^2]];

heat[L_] := Transpose[{1/βs[[2 ;; -2]], βs[[2 ;; -2]]^2 Differences[Log[Z[L]], 2]/(0.005 L)^2}];
ListLinePlot[heat /@ {6, 5, 4, 3}, AxesLabel -> {"T/J", "C/N"},
  GridLines -> {{{2/Log[1 + Sqrt[2]], Dashed}}, None}]
```

<img src="Documentation/readme_ising.svg" width="760" alt="The specific heat per spin of the Ising model against the
temperature, for tori of 3 by 3 to 6 by 6 spins: the peak grows with the size and moves towards the critical temperature of
the infinite lattice, a dashed line at 2.27">

The specific heat for 3×3 to 6×6 spins (from light to dark), from the partition function summed over all the configurations,
with no sampling; dashed, the critical temperature of the infinite lattice.

The [guided tour](Examples.wl) goes through the syntax, repeated indices, orders and drawings step by step, and the
[wiki](https://github.com/n4sd4q/Summa/wiki) has the recipes. ``?Summa`*`` lists the functions and `?Name` explains each one.

## Installation

Install the paclet of the latest [release](https://github.com/n4sd4q/Summa/releases) once:

```mathematica
PacletInstall["https://github.com/n4sd4q/Summa/releases/download/v1.1.0/Summa-1.1.0.paclet"]
```

and load it in every session:

```mathematica
Needs["Summa`"]
```

There are no dependencies; the package needs Mathematica 12.1 or later. The guided tour, a notebook to run cell by cell,
comes with the paclet:

```mathematica
NotebookOpen[PacletObject["Summa"]["AssetLocation", "Examples"]]
```

In a notebook the package looks for a newer release on GitHub once a day; `$SummaUpdateCheck = False` before `Needs` turns
this off ([`SECURITY.md`](SECURITY.md) says more). Other ways to install, and updating: the wiki's
[Installation](https://github.com/n4sd4q/Summa/wiki/Installation) page.

## Documentation

| Document | Contents |
|---|---|
| [Website](https://n4sd4q.github.io/Summa/) | the package on one page: examples, the notation, installation, the documents |
| [Guided tour](Examples.wl) | a notebook to run cell by cell, from a trace to tensor networks (`Summa/Examples.nb` in the paclet) |
| [Guides](https://n4sd4q.github.io/Summa/guides/) | the syntax, repeated indices, orders and costs, speed, the diagrams; a FAQ (also as a [wiki](https://github.com/n4sd4q/Summa/wiki)) |
| [Showcase](https://n4sd4q.github.io/Summa/Showcase/Summa_Showcase.pdf) (PDF) | worked examples, from the syntax to tensor networks |
| [Manual](https://n4sd4q.github.io/Summa/Documentation/Summa_Manual.pdf) (PDF) | every function, option and message, the conventions and the limits |
| [Functions](https://n4sd4q.github.io/Summa/guides/functions.html) | what each function does, by task and in groups, with an example and a search |
| [Changelog](CHANGELOG.md) | what changed in each version |

Every output printed in the documents is computed by the code shown before it.

## Checks

`Einsum` is compared with `numpy.einsum` on 213 contractions in exact integer arithmetic, with every order and every method,
and on 40 networks the cost of the optimal order equals the lowest one found by an exhaustive search of all the orders
(`wolfram -script Tests/RunTests.wls`).
`sh Development/check_docs.sh` runs the code of the showcase, the manual, the guided tour, the README and the wiki again,
in fresh kernels, and compares it with what they print.

## Related software

[`numpy.einsum`](https://numpy.org/doc/stable/reference/generated/numpy.einsum.html) defines the syntax, and
[opt_einsum](https://github.com/dgasmith/opt_einsum) the search for the contraction order, which
[cotengra](https://github.com/jcmgray/cotengra) extends to large networks (all in Python). In Julia,
[TensorOperations.jl](https://github.com/QuantumKitHub/TensorOperations.jl) contracts indices that appear once or twice.
In Mathematica, the paclet [Wolfram/TensorNetworks](https://resources.wolframcloud.com/PacletRepository/resources/Wolfram/TensorNetworks/)
(14.3 or later) reads the same strings and searches for the order of a network; `TensorContract` sums over slots given by
their positions, and does the job when every index joins two tensors; `ResourceFunction["EinsteinSummation"]` takes names,
for pairs of indices.

## Citing

If you use Summa in published work, please cite it as described in [`CITATION.cff`](CITATION.cff).

## License

Released under the [GNU General Public License, version 3 or later](LICENSE), with two additional terms
([`NOTICE`](NOTICE)): the attribution to the author must be kept, and modified versions must say that they are modified,
by whom and when. Author: Nazzareno Africani (SISSA).