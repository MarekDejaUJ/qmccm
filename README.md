# qmccm: Q-Multi-Criteria Consensus Model

The Q-Multi-Criteria Consensus Model (Q-MCCM) builds a consensus-weighted priority structure from two constituencies. An expert panel ranks items within thematic blocks, ranks the evaluation criteria and rates every block on every criterion; stakeholders rate the same items. Rankings become Blom normal scores, criterion ranks become weights (null-anchored normal-score weights, or Best-Worst Method weights from a multiplicatively consistent propagation), block ratings become fuzzy TOPSIS, VIKOR and WASPAS scores against the bounds of the rating scale and PROMETHEE net flows with thresholds in scale units, the demand of the stakeholders is gated by the strategic block weights, and the integrated scores fill a forced distribution of tiers declared before the analysis. The diagnostics report Q-factors with distinguishing and consensus items, fuzzy c-means memberships, the multivariate Q protocol of Gao and Soranzo for within-block designs, rank acceptability under weight perturbation and bootstrap intervals.

## Contents

| Folder | Content |
|---|---|
| [`r/`](r) | R package `qmccm` |
| [`python/`](python) | Python package `qmccm` |
| [`data/`](data) | Data of the article that introduces Q-MCCM |

The two packages implement the same functions with the same defaults and agree within 10^-6 or better on shared test data.

## Installation

R:

```r
remotes::install_github("MarekDejaUJ/qmccm", subdir = "r", build_vignettes = TRUE)
```

Python:

```bash
python -m pip install "git+https://github.com/MarekDejaUJ/qmccm.git#subdirectory=python"
```

## Documentation

The R package documents every function and installs three vignettes: getting started, the method with every formula, and the diagnostics (`browseVignettes("qmccm")`). The Python package documents every function in its docstrings, and the Sphinx sources of its reference are in `python/docs/`.

## Citation

The file [`CITATION.cff`](CITATION.cff) gives the citation of the software. Every release is archived on Zenodo: <https://doi.org/10.5281/zenodo.24561323> resolves to the latest version, <https://doi.org/10.5281/zenodo.24561324> to version 0.3.0 and <https://doi.org/10.5281/zenodo.24565237> to version 0.3.1.

## License

MIT for the code (see `LICENSE`), CC BY 4.0 for the data in `data/` (see `data/README.md`).
