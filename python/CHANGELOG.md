# Changelog

## 0.3.1

`bootstrap_weights()`, `jackknife_weights()` and `subgroup_weights()` carry one anchor per expert, the stated best-to-worst ratios of `qmccm_control(anchor=...)`, into every resample, reduced panel and subgroup together with the experts. In 0.3.0 the bootstrap paired the anchors with the wrong experts, and the jackknife and the subgroup weights stopped with an error. The same three functions derive the criterion weights as `qmccm()` does, from `weights_source`, `objective` and `combine` of the control; in 0.3.0 they used the subjective weights under every control. The returned criterion weights are the weights that enter the block scores. `subgroup_weights()` checks that `groups` has one entry per expert. Results under subjective weights with one anchor for the panel, the default, are unchanged. The changes mirror the R package `qmccm` 0.3.1.

## 0.3.0

First release of the Python package. It implements the functions of the R package `qmccm` 0.3.0 with the same defaults: Blom normal scores with exact tie handling, null-anchored and geometric criterion weights with one anchor for the panel or one stated best-to-worst ratio per expert, Best-Worst Method vectors with the input-based consistency ratio, scale-anchored fuzzy TOPSIS, VIKOR, PROMETHEE and WASPAS scores, proportional block weights, multiplicative, geometric and additive integration, forced distributions of tiers, Q-factor analysis with parallel analysis and distinguishing and consensus items, fuzzy c-means, the adjusted Rand index, the multivariate Q protocol of Gao and Soranzo for within-block designs, weight sensitivity, rank acceptability, bootstrap and jackknife resampling, simulation and greyscale plots.
