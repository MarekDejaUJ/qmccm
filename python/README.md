# qmccm

Q-Multi-Criteria Consensus Model in Python.

The package builds one priority structure out of the disagreement of two constituencies. An expert panel ranks items within thematic blocks, ranks the evaluation criteria and rates every block on every criterion; stakeholders rate the same items. Ranks become Blom normal scores, the criterion ranks become weights, the block ratings become fuzzy TOPSIS, VIKOR and WASPAS scores against the bounds of the rating scale and PROMETHEE net flows with thresholds in scale units, the demand of the stakeholders is gated by the strategic block weights, and the integrated scores fill a forced distribution of tiers declared before the analysis. Diagnostics report Q-factors with distinguishing and consensus items, fuzzy c-means memberships, the multivariate Q protocol of Gao and Soranzo, rank acceptability under weight perturbation and bootstrap intervals.

The functions mirror the R package `qmccm` in the folder `r/` of the same repository and reproduce its results within 10^-6 or better on shared test data; the random streams of the simulation functions differ between the two languages.

## Installation

The package installs from GitHub, with the plotting functions as an option:

```bash
python -m pip install "git+https://github.com/MarekDejaUJ/qmccm.git#subdirectory=python"
python -m pip install "qmccm[plot] @ git+https://github.com/MarekDejaUJ/qmccm.git#subdirectory=python"
```

## Example

```python
import qmccm

experts = qmccm.simulate_experts({"P1": 5, "P2": 5, "P3": 5}, seed=101)
stakeholders = qmccm.simulate_stakeholders(seed=202)

fit = qmccm.qmccm(experts, stakeholders, qmccm.qmccm_control(criterion_mode="blom", primary="topsis"))
print(fit.block_weights)
print(fit.integration.sort_values("rank").head())

from qmccm import plots
plots.plot_qgrid(fit.tiers, order_by=fit.integration["score"])
```

Real data enter through `qmccm_design()`, `expert_data()` and `stakeholder_data()`.

## Main functions

| Step | Functions |
|---|---|
| Design and data | `qmccm_design`, `demo_design`, `expert_data`, `stakeholder_data` |
| Normal scores | `blom_scores`, `normal_scores`, `ratings_to_ranks`, `track_scores` |
| Criterion weights | `rank_weights`, `criterion_weights`, `bwm_vectors`, `bwm_solve`, `bwm_consistency`, `objective_weights`, `combine_weights`, `kendall_w` |
| Block weights | `fuzzy_matrix`, `fuzzy_topsis`, `fuzzy_vikor`, `fuzzy_promethee`, `fuzzy_waspas`, `mcdm_scores`, `block_weights` |
| Integration and tiers | `item_position`, `integrate_priorities`, `qsort_preset`, `assign_tiers` |
| Pipeline | `qmccm`, `qmccm_control` |
| Structure of the panel | `q_factor`, `fuzzy_cmeans`, `kmeans_clusters`, `adjusted_rand_index`, `gao_soranzo`, `subgroup_weights` |
| Robustness | `oat_sensitivity`, `rank_acceptability`, `bootstrap_weights`, `jackknife_weights` |
| Plots (`qmccm.plots`) | `plot_qgrid`, `plot_tier_heatmap`, `plot_consensus_map`, `plot_memberships`, `plot_rank_acceptability`, `plot_block_weights`, `plot_agreement` |
| Simulation | `simulate_experts`, `simulate_stakeholders` |

## Documentation

The method, with every formula, is documented in the vignettes of the R package; the docstrings of every function and the Sphinx sources in `docs/` give the API reference.

## License

MIT
