# Changelog

The versions are MAJOR.MINOR.PATCH (semantic versioning): a major version may change the results of code written for the
previous one, a minor version only adds, a patch fixes. Changes to the documents alone need no release.

## 1.1.4 (2026-12-26)

- Fixed: `Einsum[{} -> {}]`, with no tensors, gives 1, the product of none, and no longer an internal expression.

## 1.1.3 (2026-12-25)

- Fixed: `EinsumFunction[...]["Tree"]` and `["Diagram"]` drew the automatic order also when the function had been made with a `"Path"` of its own. They show the order that the function follows.
- Documents: corrections from a reader (what the largest intermediate counts, the conditions of some formulas).

## 1.1.2 (2026-12-25)

- The logo is the long s of a sum, with an index at each end, also in the message shown at loading and in the documents.
- Documents: new examples on the website and new guides (the Yang–Baxter equation); the list of messages in the FAQ is complete.

## 1.1.1 (2026-12-24)

- The manual said that `"i->ii"` is not allowed, that only lists and `SparseArray` objects are tensors, and left out the option `"Operations"`; it now describes what the package has done since 1.1.0. The usage message
  of `Einsum` says what `{Min, Plus}` and `{Max, Times}` give: the lengths of the shortest paths, the probability of the most probable configuration.
- Two new guides: *Exact networks* (dimer coverings, colourings, square ice, the Jones polynomial, quantum codes, the 9j symbol) and *Data and engineering* (Gaussian mixtures, Bayesian networks, finite
  elements, polycrystals, shortest paths, the factors of a tensor, a molecule). The partial trace of a density matrix is in *Repeated indices*.

## 1.1.0 (2026-12-24)

- New: `EinsumGradient[spec, k, t1, ...]`, the derivative of an einsum with respect to its $k$-th tensor, numerical or symbolic.
- New option `"Operations" -> {sum, product}`: with `{Min, Plus}` the shortest paths and the energy of a ground state, with
  `{Max, Times}` the most probable configuration, with the same strings and the same orders.
- In the output of a string, parentheses join indices into one, `"ij,kl->(ik)(jl)"`, and an index written twice puts the result on a
  diagonal, `"i->ii"` (it was the error `Einsum::outrep`).
- `NumericArray`, `SymmetrizedArray` and `QuantityArray` objects are tensors: before, they were taken for scalars.
- Batches of small matrices use a vectorised kernel that moves the batch index to the last place. The results are the same.
- Beyond eight tensors the default order is the cheaper of the greedy one and of the one in which the tensors are written
  (`"Sequential"`), which the greedy search can miss: it never costs more than contracting from left to right.
- In the syntax with lists a label can be a list too, as the coordinates `{x, y}` of the sites of a lattice.
- `EinsumDiagram[..., "Colors" -> "Indices"]` gives every index its own colour, wire and label, instead of every tensor.
- In `EinsumDiagram` and `EinsumTree` the names and the indices are in italics with serifs, as in a formula.
- `EinsumDiagram` with `"ShowPath" -> True`: when two tensors share several indices, the number of a step no longer covers the
  wire next to its own.
- The showcase and the manual have the look of the website: a page as a notebook on paper, without bands and boxes.
- The website has a page of the functions, with a field to find one: what each does, as `?` prints it.
- A new logo, a matrix and its diagonal: the repeated index of a trace. The demo video is the session of the README, as a
  notebook that writes itself.
- Documents: the norm of a matrix-product state is that of four sites in the middle of a chain, where a large bond has a meaning,
  or of a chain whose bonds grow from its ends.

## 1.0.0 (2026-11-10)

The first public release.

- `Einsum` with the syntax of `numpy.einsum` (implicit output, ellipsis and broadcasting, Unicode labels, the arrow →) and a
  list syntax with labels of any kind; indices repeated any number of times, within a tensor (diagonals, traces) and
  across tensors (hyperedges, batch indices shared by three or more tensors).
- The order of the contractions: an exact search over subsets up to eight tensors (fourteen on request), greedy beyond;
  `EinsumPath` gives its flops, the naive flops, the speed-up and the largest intermediate.
- The kernels: BLAS `Dot`, batched contractions (a loop of `Dot` or broadcasting on packed arrays, by a cost model),
  broadcasting products, and a product with `Total` in place for two operands with the same indices; plans cached;
  `EinsumFunction` precompiles an einsum for fixed shapes.
- The drawings: `EinsumDiagram` (bonds, open legs, traces, summed indices, hyperedges, the order of the contractions, one
  frame per step) and `EinsumTree` (the contraction tree with the cost of every step).
- In a notebook, a banner (version, license, how to cite, links) and, at most once a day, a check for a newer release on
  GitHub (`$SummaUpdateCheck`, `SummaUpdateCheck[]`; `SECURITY.md`).
- The paclet in `Summa/`, installed with one line from the GitHub release; the documents: a website, a showcase and a
  manual (PDF, every output computed), a guided tour (`Summa/Examples.nb`), a wiki; 735 tests.
