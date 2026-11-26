# Data of the article

Deja, M. Q-Multi-Criteria Consensus Model: Synthesizing cognitive priority structures from multi-actor
disagreement. *Soft Computing* (under review).

The folder holds the data sets and result files of the numerical studies of the article. All data are
simulated with the R package `qmccm` 0.3.0 from fixed seeds; they describe no real persons. Every table and
figure of Section 4 of the article and of its Online Resource 1 is computed from these files. The data are
released under the Creative Commons Attribution 4.0 International license (CC BY 4.0).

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
| `demo_presets.csv`, `demo_edge_blocks.csv`, `demo_edge_summary.csv` | Forced distributions and the edge case | Section 4.8; Online Resource 1, Table S8 |
| `demo_oat.csv`, `demo_oat_orders.csv`, `demo_acceptability.csv`, `demo_bootstrap_blocks.csv`, `demo_bootstrap_criteria.csv`, `demo_jackknife.csv`, `demo_sensitivity_summary.csv`, `demo_plotting_positions.csv`, `demo_modes.csv`, `demo_links.csv`, `demo_operators.csv`, `demo_block_weight_variants.csv`, `demo_aggregation_spread.csv` | Robustness and specification checks | Table 14 |
| `mc_summary.csv`, `mc_replicates.csv`, `mc_reference_weights.csv` | Monte Carlo recovery, 9 conditions by 500 replicates | Fig. 3; Online Resource 1, Tables S3 and S4 |
| `population_check.csv` | Agreement of two independent populations with the same item displacements | Section 4.10 |
| `stakeholder_size_summary.csv`, `stakeholder_size_replicates.csv` | Recovery by stakeholder sample size | Table 15 |
| `intensity_summary.csv` | Accuracy of rank-based weighting schemes | Table 16; Online Resource 1, Tables S5 and S6 |
| `within_block_summary.csv`, `within_block_replicates.csv` | Within-block and global sorting | Table 17 |
| `plotting_position_accuracy.csv` | Plotting positions against exact expected normal order statistics | Online Resource 1, Table S7 |
| `dgp_item_baselines.csv`, `dgp_rating_baselines.csv` | Parameters of the data-generating process | Online Resource 1, Tables S1 and S2 |

## Designs of Studies 2 to 5

| Study | Design | Seeds |
|---|---|---|
| 2, Monte Carlo recovery | Expert panels of 10 (P1 4, P2 3, P3 3), 15 (5, 5, 5) and 30 (10, 10, 10) by separation 0.5, 1 and 2; 80 stakeholders; 500 replicates per condition | experts 10000 c + r, stakeholders 10000 c + r + 5000 (condition c = 1, ..., 9; replicate r) |
| 3, stakeholder sample size | 40, 80, 160, 320 and 640 stakeholders in the shares 35:28:17; noise-free reference experts; 500 replicates per size | 40000 + 1000 c + r |
| 4, preference intensity | 4, 6 and 8 criteria; true weights from the uniform distribution on the simplex (N-1) or from normalized uniform components (N); ranking noise 0 and 0.5; 10,000 trials per condition | 31 (L'Ecuyer-CMRG streams) |
| 5, within-block and global sorting | 30 experts, archetype pairs P1-P2 and P1-P3, separation 1 and 2; 500 replicates per condition | 20000 + 1000 c + r |

The population values of the item priorities in Studies 2 and 3 use a stakeholder population fifty times the
sample with the item displacements of the replicate (seed 1000000 plus the replicate seed).

The data sets of Study 1 can be regenerated in R, for example
`qmccm::simulate_experts(n = c(P1 = 5, P2 = 5, P3 = 5), seed = 101)` for the standard panel.
