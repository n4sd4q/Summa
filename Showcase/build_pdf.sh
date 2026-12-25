#!/bin/sh
# Computes the examples and typesets the showcase: pdflatex runs until the cross-references (the contents) are settled.
cd "$(dirname "$0")"
export TEXINPUTS="../Development:$TEXINPUTS"   # the common style, n4sd4q.sty
SRC=examples.wl OUT=examples wolfram -script ../Development/run_examples.wl > examples.log 2>&1 || exit 1
pdflatex -recorder -interaction=nonstopmode -halt-on-error Summa_Showcase.tex > /dev/null || exit 1
for run in 2 3; do
  pdflatex -recorder -interaction=nonstopmode Summa_Showcase.tex > /dev/null
  grep -q "Rerun to get" Summa_Showcase.log || break
done
grep -E "Warning|Overfull|Error|missing example" Summa_Showcase.log | grep -v "Font Warning" | head
sh ../Development/pdf_sources.sh --record Summa_Showcase      # what the PDF is made from, to tell when it is out of date
rm -f Summa_Showcase.fls Summa_Showcase.aux Summa_Showcase.out Summa_Showcase.toc Summa_Showcase.listing
