#!/usr/bin/env python3
"""The demo video, Media/demo.mp4, its looping preview and its poster: the session of README.md as a notebook that writes itself.
How it is made is common to the packages: family_video.py, a copy of the one of the hub. The scenes are listed here: the title,
how long the scene stays when it is complete (seconds), and its code blocks (0 the opening, 1, 2... those of "A first example").

    python3 Development/make_demo_video.py            (--poster: only the poster; --frames: the scenes, in build/video)
"""
import os

import family_video

SCENES = [("Indices, as on paper", 1.6, 2, 3),
          ("An index in any number of tensors", 1.8, 4),
          ("A Kubo formula", 2.4, 5),
          ("The network, and the order of its contractions", 2.6, 6, 7),
          ("A matrix-product state of forty spins", 2.4, 8),
          ("The Ising model on a torus", 3.4, 0)]

if __name__ == "__main__":
    family_video.make(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Summa", scenes=SCENES, first=-1, kernels=["Summa/Kernel/Summa.wl"],
                      style="#scene4 .result { zoom: 0.6; } #scene6 .result { zoom: 0.68; }")
