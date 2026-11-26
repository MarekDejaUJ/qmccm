# qmccm: Q-Multi-Criteria Consensus Model

The Q-Multi-Criteria Consensus Model (Q-MCCM) builds a consensus-weighted priority structure from two constituencies. An expert panel ranks items within thematic blocks, ranks the evaluation criteria and rates every block on every criterion; stakeholders rate the same items. Rankings become Blom normal scores, criterion ranks become weights (null-anchored normal-score weights, or Best-Worst Method weights from a multiplicatively consistent propagation), block ratings become scale-anchored fuzzy TOPSIS, VIKOR, PROMETHEE and WASPAS scores, the demand of the stakeholders is gated by the strategic block weights, and the integrated scores fill a forced distribution of tiers declared before the analysis. The diagnostics report Q-factors with distinguishing and consensus items, fuzzy c-means memberships, the multivariate Q protocol of Gao and Soranzo for within-block designs, rank acceptability under weight perturbation and bootstrap intervals.

## Contents

| Folder | Content |
|---|---|
| [`r/`](r) | R package `qmccm` |
| [`python/`](python) | Python package `qmccm` |
| [`data/`](data) | Data of the article that introduces Q-MCCM |

The two packages implement the same functions with the same defaults and agree to floating-point precision on shared data.

## Installation

R:

```r
install.packages("qmccm", repos = c("https://marekdejauj.r-universe.dev", "https://cloud.r-project.org"))
remotes::install_github("MarekDejaUJ/qmccm", subdir = "r")
```

Python:

```bash
python -m pip install qmccm
python -m pip install "git+https://github.com/MarekDejaUJ/qmccm.git#subdirectory=python"
```

## Documentation

The guide with the reference of the R package and articles on the method and the diagnostics is at <https://marekdejauj.github.io/qmccm/>. The API reference of the Python package is at <https://marekdejauj.github.io/qmccm/python/>.

## Citation

The file [`CITATION.cff`](CITATION.cff) gives the citation of the software; every release is archived on Zenodo.

## License

MIT for the code, CC BY 4.0 for the data in `data/`.
