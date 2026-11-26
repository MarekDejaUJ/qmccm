# qmccm

Q-Multi-Criteria Consensus Model in R.

The package builds one priority structure out of the disagreement of two constituencies. An expert panel ranks items within thematic blocks, ranks the evaluation criteria and rates every block on every criterion; stakeholders rate the same items. Ranks become Blom normal scores, the criterion ranks become weights, the block ratings become scale-anchored fuzzy TOPSIS, VIKOR, PROMETHEE and WASPAS scores, the demand of the stakeholders is gated by the strategic block weights, and the integrated scores fill a forced distribution of tiers declared before the analysis. Diagnostics report Q-factors with distinguishing and consensus items, fuzzy c-means memberships, the multivariate Q protocol of Gao and Soranzo, rank acceptability under weight perturbation and bootstrap intervals.

## Installation

```r
install.packages("qmccm", repos = c("https://marekdejauj.r-universe.dev", "https://cloud.r-project.org"))
```

The development version installs from GitHub:

```r
remotes::install_github("MarekDejaUJ/qmccm", subdir = "r")
```

## Example

```r
library(qmccm)

experts <- simulate_experts(n = c(P1 = 5, P2 = 5, P3 = 5), seed = 101)
stakeholders <- simulate_stakeholders(seed = 202)

fit <- qmccm(experts, stakeholders, qmccm_control(criterion_mode = "blom", primary = "topsis"))
summary(fit)

plot_qgrid(fit$tiers, design = fit$design, order_by = fit$integration$score)
```

Real data enter through `qmccm_design()`, `expert_data()` and `stakeholder_data()`.

## Main functions

| Step | Functions |
|---|---|
| Design and data | `qmccm_design()`, `demo_design()`, `expert_data()`, `stakeholder_data()` |
| Normal scores | `blom_scores()`, `normal_scores()`, `ratings_to_ranks()`, `track_scores()` |
| Criterion weights | `rank_weights()`, `criterion_weights()`, `bwm_vectors()`, `bwm_solve()`, `bwm_consistency()`, `objective_weights()`, `combine_weights()`, `kendall_w()` |
| Block weights | `fuzzy_matrix()`, `fuzzy_topsis()`, `fuzzy_vikor()`, `fuzzy_promethee()`, `fuzzy_waspas()`, `mcdm_scores()`, `block_weights()` |
| Integration and tiers | `item_position()`, `integrate_priorities()`, `qsort_preset()`, `assign_tiers()` |
| Pipeline | `qmccm()`, `qmccm_control()` |
| Structure of the panel | `q_factor()`, `fuzzy_cmeans()`, `kmeans_clusters()`, `adjusted_rand_index()`, `gao_soranzo()`, `subgroup_weights()` |
| Robustness | `oat_sensitivity()`, `rank_acceptability()`, `bootstrap_weights()`, `jackknife_weights()` |
| Plots | `plot_qgrid()`, `plot_tier_heatmap()`, `plot_consensus_map()`, `plot_memberships()`, `plot_rank_acceptability()`, `plot_block_weights()`, `plot_criterion_weights()`, `plot_agreement()` |
| Simulation | `simulate_experts()`, `simulate_stakeholders()` |

## Documentation

The guide at <https://marekdejauj.github.io/qmccm/> holds the reference and three articles: getting started, the method with every formula, and the diagnostics.

## Python

The Python package `qmccm` in the folder `python/` of the same repository implements the same functions with the same defaults.

## License

MIT
