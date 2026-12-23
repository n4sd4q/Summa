"""Writes index.html, the website of Summa (GitHub Pages serves the main branch: https://n4sd4q.github.io/Summa/), from
README.md, Summa/PacletInfo.wl, CITATION.cff and the PDFs, which state every fact on it. How the page is made and how it looks
is common to the packages: family_site.py, family.css, fonts.css and palette.json are copies of the files of the hub
(https://github.com/n4sd4q/n4sd4q.github.io, design/). The pictures are those of the README (readme_pictures.py).

    python3 Development/make_site.py            # writes index.html (needs pdflatex and pdftocairo, for the formulas)
    python3 Development/make_site.py --check    # exits with 1 if index.html is not what the sources give
"""
import os

import family_site

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

if __name__ == "__main__":
    page = family_site.package_page(ROOT, "Summa", info="Summa/PacletInfo.wl", kernels=["Summa/Kernel/Summa.wl"])
    family_site.write(page, os.path.join(ROOT, "index.html"))
