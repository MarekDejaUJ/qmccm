# Data of the article

Deja, M. Q-Multi-Criteria Consensus Model: Synthesizing cognitive priority structures from multi-actor
disagreement. *Soft Computing* (under review).

The folder holds the data sets and result files of the numerical studies of the article. All data are
simulated with the R package `qmccm` 0.3.0 from fixed seeds; they describe no real persons. Every table and
figure of Section 4 of the article is computed from these files.

## `design/`

| File | Columns |
|---|---|
| `items.csv` | `id` item (A1 to E8), `block` (A to E), `label` |
| `item_variables.csv` | `id`, `knowledge_type` (Declarative, Procedural, Strategic), `orientation` (Receptive, Productive), `tool_mediated` (Yes, No) |
| `blocks.csv` | `id`, `label`, `n_items` |
| `criteria.csv` | `id` (CR1 to CR6), `label`, `type` (`max`: larger is better) |

Ratings use the scale 1 to 7.

## `study1/`

One data set per scenario of Study 1, generated with `simulate_experts()` and `simulate_stakeholders()`.

| Scenario | Experts (archetypes) | Separation | Seed |
|---|---|---|---|
| `standard` | 15 (P1 5, P2 5, P3 5) | 1 | 101 |
| `heterogeneity` | 30 (P1 10, P2 10, P3 10) | 1 | 303 |
| `balanced` | 22 (P1 9, P2 8, P3 5) | 1 | 505 |
| `polarized` | 40 (P1 20, P2 20) | 2 | 606 |
| `edge` | 10 (P1 4, P2 4, P3 2), 15 of 300 ratings missing (seed 708) | 1 | 707 |

The stakeholder sample (`stakeholders_standard.csv`) has 80 stakeholders (Novice 35, Intermediate 28,
Advanced 17), seed 202, and serves the standard and the edge scenario.

| File | Columns |
|---|---|
| `experts_<scenario>_rankings.csv` | `expert`, `archetype`, one column per item with the rank within its block (1 = highest priority) |
| `experts_<scenario>_criteria_ranks.csv` | `expert`, `archetype`, one column per criterion with its rank (1 = most important) |
| `experts_<scenario>_ratings.csv` | `expert`, `archetype`, `block`, one column per criterion with the rating of the block (empty = missing) |
| `stakeholders_standard.csv` | `stakeholder`, `archetype`, one column per item with the demand rating |

## `results/`

| Files | Content | Article |
|---|---|---|
| `demo_blocks.csv`, `demo_method_agreement.csv` | Block scores, weights and ranks by method; agreement of the methods | Table 5 |
| `demo_demand.csv`, `demo_scope.csv` | Demand positions; global and within-block scope | Table 6 |
| `demo_integration.csv`, `demo_filter.csv` | Integrated scores and tiers; effect of the strategic filter | Table 7, Fig. 2 |
| `demo_criterion_weights.csv`, `demo_weight_diagnostics.csv` | Criterion weights by scheme; concordance, consistency, correlations | Table 8 |
| `demo_heterogeneity.csv`, `demo_heterogeneity_table.csv`, `demo_heterogeneity_assignments.csv` | Q-factors, clusters, agreement and membership of the heterogeneity panel | Table 9 |
| `demo_gao_soranzo_balanced.csv`, `demo_balanced_summary.csv`, `demo_balanced_table.csv`, `demo_pl_balanced.csv` | Multivariate Q protocol of the balanced panel | Table 10 |
| `demo_consensus_items_balanced.csv` | Distinguishing and consensus items | Table 11 |
| `demo_polarized_block_means.csv`, `demo_gao_soranzo_polarized.csv`, `demo_polarized_summary.csv` | Block ratings and tests of the polarized panel | Table 12 |
| `demo_polarized_subgroup_weights.csv` | Subgroup block weights | Table 13 |
| `demo_presets.csv`, `demo_edge_blocks.csv`, `demo_edge_summary.csv` | Forced distributions and the edge case | Table 14 |
| `demo_oat.csv`, `demo_acceptability.csv`, `demo_bootstrap_blocks.csv`, `demo_bootstrap_criteria.csv`, `demo_jackknife.csv`, `demo_sensitivity_summary.csv`, `demo_plotting_positions.csv`, `demo_modes.csv`, `demo_operators.csv`, `demo_block_weight_variants.csv`, `demo_aggregation_spread.csv` | Robustness and specification checks | Table 15 |
| `mc_summary.csv`, `mc_replicates.csv`, `mc_reference_weights.csv` | Monte Carlo recovery, 9 conditions by 500 replicates | Table 16, Fig. 3 |
| `population_check.csv` | Agreement of two independent populations with the same item displacements | Section 4.10 |
| `stakeholder_size_summary.csv`, `stakeholder_size_replicates.csv` | Recovery by stakeholder sample size | Table 17 |
| `intensity_summary.csv` | Accuracy of rank-based weighting schemes | Table 18 |
| `within_block_summary.csv`, `within_block_replicates.csv` | Within-block and global sorting | Table 19 |
| `plotting_position_accuracy.csv` | Plotting positions against exact expected normal order statistics | Section 2.1.1 |

The data sets of Study 1 can be regenerated in R, for example
`qmccm::simulate_experts(n = c(P1 = 5, P2 = 5, P3 = 5), seed = 101)` for the standard panel.
