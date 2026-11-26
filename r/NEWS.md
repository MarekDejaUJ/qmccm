# qmccm 0.3.1

* `bootstrap_weights()`, `jackknife_weights()` and `subgroup_weights()` carry one anchor per expert, the stated best-to-worst ratios of `qmccm_control(anchor = )`, into every resample, reduced panel and subgroup together with the experts. In 0.3.0 the bootstrap paired the anchors with the wrong experts, and the jackknife and the subgroup weights stopped with an error.
* The same three functions derive the criterion weights as `qmccm()` does, from `weights_source`, `objective` and `combine` of the control. In 0.3.0 they used the subjective weights under every control, so the intervals under objective or combined weights described other weights than the model used. The `criterion_weights` they return are the weights that enter the block scores.
* Results under subjective weights with one anchor for the panel, the default, are unchanged.
* `subgroup_weights()` checks that `groups` has one entry per expert.

# qmccm 0.3.0

The package is rewritten around a documented and tested set of functions; code written for 0.2.x needs to be adapted.

## Model

* Criterion weights from ranks have two modes. `rank_weights(method = "blom")` gives null-anchored normal-score weights, positive and summing to one in closed form. `rank_weights(method = "geometric")` propagates normal scores into Best-Worst Method vectors with `a_Bj = anchor^t_j` and `a_jW = anchor^(1 - t_j)`, which are multiplicatively consistent; the weights solve the method exactly. The linear map of 0.2.x is kept in `bwm_vectors(map = "linear")` and is inconsistent by construction, as `bwm_consistency()` shows. `criterion_weights()` and `qmccm_control()` accept one anchor for the panel or one anchor per expert, so the best-to-worst ratio each expert states fixes the intensity of that expert's weights.
* Ties in rankings receive the mean normal score of the positions they occupy; ratings are ranked with average ranks. Random tie breaking is gone.
* The fuzzy aggregation of block ratings averages the vertices of the triangular fuzzy numbers (`aggregate_tfn(method = "mean")`). The envelope of minimum, geometric mean and maximum of 0.2.x widens with the size of the panel and is kept as an option.
* TOPSIS, VIKOR and WASPAS score blocks against the bounds of the rating scale (`reference = "scale"`), so the score of a block does not depend on the other blocks. PROMETHEE thresholds are fixed in scale units.
* Block weights are proportional to the method scores (`block_weights(method = "proportional")`). The shift by the smallest observed score of 0.2.x, which gave the lowest block an almost null weight, is kept as `method = "shift"`.
* The integration multiplies positive quantities: the demand position `pnorm(mean z)` and the block weight. Geometric and additive operators are available.

## Diagnostics

* `q_factor()` implements Q-factor analysis with parallel analysis by within-block permutation, Brown's flagging rule, within-block factor arrays and distinguishing and consensus items with the standard error of differences.
* `fuzzy_cmeans()`, `kmeans_clusters()`, `membership_entropy()`, `adjusted_rand_index()` (Hubert and Arabie) and `rand_index()`.
* `gao_soranzo()` runs the multivariate Q protocol for within-block designs: a rank-ordered logit for item-variable preferences (`rank_ordered_logit()`), split-plot analyses of variance with the Greenhouse-Geisser correction for block ratings and dominance (`split_plot_anova()`), and a dominance index for unequal level sizes (`q_dominance()`).
* `subgroup_weights()`, `oat_sensitivity()`, `rank_acceptability()`, `bootstrap_weights()` and `jackknife_weights()`.

## Plots

* `plot_qgrid()` draws the Q-grid with tiers on the horizontal axis, as a pyramid or an inverted pyramid, shaded by block or by any item statistic. `plot_tier_heatmap()`, `plot_consensus_map()`, `plot_memberships()`, `plot_rank_acceptability()`, `plot_block_weights()`, `plot_criterion_weights()` and `plot_agreement()` complete the set.

## Simulation

* `simulate_experts()` and `simulate_stakeholders()` implement the data-generating process with a separation parameter, item displacements shared by the panel, global rankings and latent utilities.

# qmccm 0.2.2

* Version of the submitted article.
