import os
import sys

sys.path.insert(0, os.path.abspath("../src"))

project = "qmccm"
author = "Marek Deja"
copyright = "2026, Marek Deja"
release = "0.3.1"
extensions = ["sphinx.ext.autodoc", "sphinx.ext.autosummary", "sphinx.ext.mathjax", "numpydoc"]
autosummary_generate = True
numpydoc_show_class_members = False
html_theme = "alabaster"
exclude_patterns = ["_build"]
