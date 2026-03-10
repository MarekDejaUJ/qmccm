<!-- badges: start -->

[![R-CMD-check](https://img.shields.io/badge/R--CMD--check-passing-brightgreen)](https://github.com/MarekDejaUJ/cIPMA)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

<!-- badges: end -->

**Q-Multi-Criteria Consensus Model** is an R package for constructing consensus-weighted cognitive priority structures by integrating Q methodology with fuzzy multi-criteria decision-making. It separates strategic governance signal from expert panels and operational demand signal from users or stakeholders, then combines them into stabilized priority scores and actionable tier structures.

## Overview

Q-MCCM treats prioritization as a dual-track inference problem. Expert Q-sorts and criterion judgments define the strategic architecture of the domain, while stakeholder ratings define demand intensity. These signals are processed separately and then integrated through explicit weighting and reconstruction logic to produce a reproducible Knowledge Organization System.

```mermaid
graph TD
    subgraph Input ["Phase 1: Dual-Track Data Collection"]
        direction TB
        TrackA[("<b>Track A: Expert Data</b><br/>(Strategic Source)")]
        TrackB[("<b>Track B: User Data</b><br/>(Demand Source)")]
    end

    subgraph ExpertLogic ["Phase 2: Strategic Processing (Expert)"]
        direction TB
        TrackA -->|Within-Block Ranks| Blom["<b>Blom Transform</b>"]
        Blom --> Z_Exp["<b>Expert Z-Scores</b><br/>(Cognitive Structure)"]

        TrackA -->|Criteria Ranks| BWM_Prop["<b>Vector Propagation</b><br/>(BWM Extension)"]
        TrackA -->|Block Ratings| Fuzzy["<b>Fuzzy Decision Matrix</b>"]

        BWM_Prop -->|Weights w_j| MCDM["<b>Fuzzy MCDM Engine</b><br/>(TOPSIS / VIKOR / PROMETHEE)"]
        Fuzzy --> MCDM
        MCDM --> BlockW["<b>Strategic Block Weights (W_b)</b>"]
    end

    subgraph UserLogic ["Phase 2: Demand Processing (User)"]
        direction TB
        TrackB -->|Likert Ratings| NormB["<b>Standardization</b>"]
        NormB --> Z_User["<b>User Demand Signal</b><br/>(Operational Gap)"]
    end

    subgraph Integration ["Phase 3: Consensus Stabilization"]
        direction TB
        Z_User --> Mixer(("<b>Integration Core</b><br/>S* = Demand × Strategy"))
        BlockW ==>|Strategic Filter| Mixer
        Mixer --> S_Star["<b>Stabilized Priority Scores</b>"]
    end

    subgraph Output ["Phase 4: Managerial Output"]
        direction TB
        S_Star --> Recon["<b>Pyramid Reconstruction</b><br/>(Actionable Tiers)"]
        Recon --> Final["<b>Knowledge Organization System</b><br/>(Core / High / Peripheral)"]

        Z_Exp & S_Star -.-> Diag["<b>Diagnostics</b><br/>Strategic Consensus<br/>Algorithm Stability"]
    end

    linkStyle default stroke-width:2px,fill:none,stroke:gray
    style Input fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style ExpertLogic fill:#fff3e0,stroke:#e65100,stroke-width:2px
    style UserLogic fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
    style Integration fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style Output fill:#eceff1,stroke:#455a64,stroke-width:2px
```

## Installation

Install the development version from GitHub:

```r
# install.packages("devtools")
devtools::install_github("MarekDejaUJ/qmccm")
```

## Quick Start

```r
library(qmccm)
set.seed(2025)
```

A typical workflow starts by defining the domain architecture, generating or importing expert and user data, running one or both tracks, and then checking stability and consensus diagnostics.

### Metadata contract

Before data collection, the analyst should lock the item, block, and criterion structure of the domain.

```r
items_meta    <- qmccm:::build_item_meta()
blocks_meta   <- qmccm:::build_block_meta()
criteria_meta <- qmccm:::build_criteria_meta()
item_vars     <- qmccm:::build_item_variables()
```

### Generate test data

Q-MCCM includes generators for demonstration, simulation, and method testing.

```r
# Expert panel data (Track A)
qdata_A <- generate_expert_testdata(
  profile_counts = c(Biostatistician = 5, Clinician_Educator = 5, Methodologist = 5),
  qsort_preset   = "sym7_32",
  seed           = 101
)

# User or stakeholder data (Track B)
qdata_B <- generate_likert_testdata(
  profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
  scale_range    = c(1, 7),
  direction      = "high_is_important",
  rank_scope     = "global",
  qsort_preset   = "sym7_32",
  seed           = 202
)
```

## Track A: expert strategic signal

Track A estimates the strategic architecture of the domain from expert Q-sort information, criterion preferences, and block ratings.

```r
results_A <- run_qmccm(
  track_a                = qdata_A,
  criteria_weight_method = "blom",
  mcdm_methods           = c("topsis", "vikor", "promethee"),
  integration_method     = "vikor",
  qsort_preset           = "sym7_32"
)

results_A$track_a$block_weights
head(results_A$track_a$integration$qgrid, 10)
```

## Track B: user demand signal

Track B standardizes user ratings into an operational demand structure. The `rank_scope` decision is substantive because `"global"` and `"within_block"` impose different comparability assumptions.

```r
results_B <- run_qmccm(
  track_b      = qdata_B,
  qsort_preset = "sym7_32"
)

table(results_B$track_b$integration$qgrid)
```

You can test whether the prespecified rank scope materially changes the reconstructed pyramid:

```r
qdata_B_wb <- generate_likert_testdata(
  profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
  scale_range    = c(1, 7),
  direction      = "high_is_important",
  rank_scope     = "within_block",
  qsort_preset   = "sym7_32",
  seed           = 202
)

results_B_wb <- run_qmccm(
  track_b      = qdata_B_wb,
  qsort_preset = "sym7_32"
)

cor(
  results_B$track_b$integration$qgrid,
  results_B_wb$track_b$integration$qgrid,
  method = "spearman"
)
```

A Spearman correlation substantially below 1 indicates that ranking scope is a material design decision, not a cosmetic implementation detail.

## Dual-track integration

When both tracks are supplied, the expert-derived block weights filter the user demand signal to produce stabilized priorities.

```r
results_dual <- run_qmccm(
  track_a                = qdata_A,
  track_b                = qdata_B,
  criteria_weight_method = "blom",
  integration_method     = "vikor",
  qsort_preset           = "sym7_32"
)

results_dual$track_a$block_weights
colMeans(results_dual$track_b$integration$s_star, na.rm = TRUE)
```

You can compare dual-track priorities with demand-only priorities to quantify the strategic filtering effect:

```r
mean_s_star    <- colMeans(results_dual$track_b$integration$s_star, na.rm = TRUE)
mean_demand_eq <- colMeans(results_B$track_b$integration$s_star, na.rm = TRUE)

cor(rank(-mean_s_star), rank(-mean_demand_eq), method = "spearman")
```

## Diagnostics

Q-MCCM includes diagnostic routines for pyramid validity, sensitivity, and convergence across MCDM engines.

```r
diag_A <- run_diagnostics(
  results_A,
  checks = c("pyramid_shape", "sensitivity", "mcdm_convergence")
)

diag_A$mcdm_convergence
diag_A$pyramid_shape$track_a
diag_A$sensitivity
```

These outputs help determine whether the resulting tier structure is stable, whether the resource envelope was respected, and whether different MCDM methods converge on a comparable strategic ordering.

## Weighting methods

The package supports subjective, objective, and combined weighting regimes. These choices should be prespecified and reported because they encode different assumptions about how criterion importance is established.

```r
qdata_wt <- generate_expert_testdata(
  profile_counts = c(Biostatistician = 5, Clinician_Educator = 5, Methodologist = 5),
  qsort_preset   = "sym7_32",
  seed           = 505
)

# Subjective weighting
res_blom <- run_qmccm(
  track_a                = qdata_wt,
  criteria_weight_method = "blom"
)

res_bwm <- run_qmccm(
  track_a                = qdata_wt,
  criteria_weight_method = "bwm"
)

# Objective weighting
res_entropy <- run_qmccm(
  track_a                = qdata_wt,
  mcdm_weights_source    = "objective",
  objective_weight_method = "entropy"
)

res_merec <- run_qmccm(
  track_a                = qdata_wt,
  mcdm_weights_source    = "objective",
  objective_weight_method = "merec"
)

# Hybrid weighting
res_hybrid <- run_qmccm(
  track_a                 = qdata_wt,
  mcdm_weights_source     = "combined",
  criteria_weight_method  = "blom",
  objective_weight_method = "cilos",
  combine_method          = "multiplicative"
)
```

You can inspect structural agreement between weighting modes:

```r
wt_blom    <- as.numeric(res_blom$track_a$mcdm$criteria_weights_used)
wt_bwm     <- as.numeric(res_bwm$track_a$mcdm$criteria_weights_used)
wt_entropy <- as.numeric(res_entropy$track_a$mcdm$criteria_weights_used)

cor(wt_blom, wt_bwm, method = "spearman")
cor(wt_blom, wt_entropy, method = "spearman")
```

## Heterogeneity modeling

Q-MCCM supports crisp and graded subgroup detection to identify latent viewpoints inside expert panels.

```r
qdata_het <- generate_expert_testdata(
  profile_counts = c(Biostatistician = 12, Clinician_Educator = 10, Methodologist = 8),
  qsort_preset   = "sym7_32",
  seed           = 606
)

grp_qfactor <- run_group_comparison(
  qdata_het,
  group_method = "qfactor",
  group_params = list(nfactors = 3)
)

grp_kmeans <- run_group_comparison(
  qdata_het,
  group_method = "kmeans",
  group_params = list(k = 3, cluster_on = "z_scores")
)

grp_fcm <- run_group_comparison(
  qdata_het,
  group_method = "fcm",
  group_params = list(k = 3, m = 1.5, cluster_on = "z_scores")
)

table(grp_fcm$groups)
grp_fcm$fcm_diagnostics$boundary_respondents
```

Agreement between segmentation approaches can also be assessed:

```r
fcm_vs_qfactor(grp_fcm$groups, grp_qfactor$groups)$rand_index
```

## Gao-Soranzo consensus protocol

The Gao-Soranzo procedure tests whether a pooled strategic structure is defensible or whether subgroup-specific taxonomies should be reported instead.

```r
qdata_gs <- generate_expert_testdata(
  profile_counts = c(Biostatistician = 9, Clinician_Educator = 8, Methodologist = 5),
  qsort_preset   = "sym7_32",
  seed           = 888
)

gs_results <- run_gao_soranzo(
  qdata_gs,
  nfactors     = 3,
  qsort_preset = "sym7_32"
)

gs_results$analysis1_overall_preference$anova
gs_results$analysis4_interaction_preference$anova
gs_results$analysis3_individual_differences$consensus
gs_results$analysis3_individual_differences$distinguishing
```

The main interpretation logic is straightforward. When Analysis 1 is significant and Analysis 4 is non-significant, the panel exhibits strategic consensus and a pooled structure is justified. When Analysis 1 and Analysis 4 are both significant, the panel is strategically divergent and subgroup-specific structures should be reported. When Analysis 2 is significant, item-variable classes materially shape preferences and should be discussed explicitly.

A polarized demonstration can be used to show consensus failure:

```r
qdata_polarized <- generate_expert_testdata(
  profile_counts = c(Biostatistician = 20, Clinician_Educator = 20),
  qsort_preset   = "sym7_32",
  seed           = 707
)

gs_polarized <- run_gao_soranzo(
  qdata_polarized,
  nfactors     = 2,
  qsort_preset = "sym7_32"
)

gs_polarized$analysis4_interaction_preference$anova
```

A significant Block × Q-Factor interaction indicates that pooling is not warranted.

## Q-sort presets

Q-sort presets define the shape of the resource envelope used during reconstruction. Symmetric presets yield `qgrid` outputs, whereas asymmetric presets return `priority_tiers`.

```r
res_sym5 <- run_qmccm(track_a = qdata_A, qsort_preset = "sym5_32")
res_sym7 <- run_qmccm(track_a = qdata_A, qsort_preset = "sym7_32")
res_sym9 <- run_qmccm(track_a = qdata_A, qsort_preset = "sym9_32")

register_qsort_preset(
  "funnel_32",
  c("2" = 4, "1" = 4, "0" = 6, "-1" = 8, "-2" = 10)
)

res_funnel <- run_qmccm(
  track_a      = qdata_A,
  qsort_preset = "funnel_32"
)

is.null(res_funnel$track_a$integration$qgrid)
table(res_funnel$track_a$integration$priority_tiers)
```

## Edge cases

The package is designed to handle adverse conditions such as small panels, asymmetric presets, and incomplete MCDM information.

```r
qdata_edge <- generate_edge_case_testdata(
  profile_counts = c(Biostatistician = 4, Clinician_Educator = 4, Methodologist = 2),
  qsort_preset   = "asym5_32",
  missing_rate   = 0.05,
  seed           = 1234
)

res_edge <- run_qmccm(
  track_a                = qdata_edge,
  criteria_weight_method = "blom",
  mcdm_methods           = c("topsis", "vikor"),
  integration_method     = "topsis",
  qsort_preset           = "asym5_32"
)

diag_edge <- run_diagnostics(
  res_edge,
  checks = c("pyramid_shape", "mcdm_convergence")
)

diag_edge$mcdm_convergence
```

## Key design decisions to prespecify

These choices should be fixed before data collection because they materially affect the resulting priority structure.

| Decision                | Options                                 | Impact                                                             |
| ----------------------- | --------------------------------------- | ------------------------------------------------------------------ |
| Q-sort preset           | `sym5_32`, `sym7_32`, `sym9_32`, custom | Controls tier granularity and the resource envelope                |
| Rank scope              | `"global"` or `"within_block"`          | Changes the comparability structure of user demand                 |
| Criteria weighting      | `"blom"`, `"bwm"`, objective, hybrid    | Changes how strategic importance is encoded                        |
| Objective weight method | `"entropy"`, `"merec"`, `"cilos"`       | Emphasizes different information structures in the criteria matrix |
| MCDM methods            | `"topsis"`, `"vikor"`, `"promethee"`    | Divergence may indicate instability or method dependence           |
| Integration method      | `"vikor"` or `"topsis"`                 | Affects final block-weight aggregation                             |
| Heterogeneity method    | `"qfactor"`, `"kmeans"`, `"fcm"`        | Supports crisp or graded subgroup detection                        |

## Citation

If you use `qmccm` in your research, please cite:

```bibtex
@software{deja2025qmccm,
  author  = {Deja, Marek},
  title   = {qmccm: Q-Multi-Criteria Consensus Model},
  year    = {2025},
  url     = {https://github.com/MarekDejaUJ/qmccm}
}
```
