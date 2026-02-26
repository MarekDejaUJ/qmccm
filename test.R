# test_01_expert_pathway.R

library(qmccm)

qdata_expert <- generate_expert_testdata(
  n_resp = 15,
  profile_counts = c(Biostatistician = 5, Clinician_Educator = 5, Methodologist = 5),
  qsort_preset = "sym7_32"
)

results_expert <- run_qmccm(
  track_a = qdata_expert,
  criteria_weight_method = "blom",
  mcdm_methods = c("topsis", "vikor", "promethee"),
  integration_method = "vikor",
  qsort_preset = "sym7_32"
)

results_expert$track_a$block_weights
head(results_expert$track_a$integration$consensus_priority_tiers)

diag_expert <- run_diagnostics(
  results_expert,
  checks = c("pyramid_shape", "sensitivity", "mcdm_convergence")
)

diag_expert$mcdm_convergence
diag_expert$pyramid_shape$track_a

# test_02_likert_pathway.R

# direction="high_is_important" means 7 = top priority
qdata_student <- generate_likert_testdata(
  n_resp = 80,
  profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
  scale_range = c(1, 7),
  direction = "high_is_important",
  rank_scope = "global",
  qsort_preset = "sym7_32"
)

# Without Track A, block weights default to equal (1/5 each)
results_student <- run_qmccm(
  track_b = qdata_student,
  qsort_preset = "sym7_32"
)

# Compare with within-block ranking mode
qdata_student_wb <- generate_likert_testdata(
  n_resp = 80,
  profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
  rank_scope = "within_block"
)

results_student_wb <- run_qmccm(
  track_b = qdata_student_wb,
  qsort_preset = "sym7_32"
)

pyr_global <- results_student$track_b$integration$qgrid
pyr_within <- results_student_wb$track_b$integration$qgrid
cor(pyr_global, pyr_within, method = "spearman")

# test_03_combined_consensus.R

# Experts define STRATEGY (weights), students define DEMAND (item preferences)
qdata_expert <- generate_expert_testdata(n_resp = 10, seed = 42)
qdata_student <- generate_likert_testdata(n_resp = 100, seed = 99)

results_combined <- run_qmccm(
  track_a = qdata_expert,
  track_b = qdata_student,
  criteria_weight_method = "blom",
  integration_method = "vikor",
  qsort_preset = "sym7_32"
)

expert_consensus <- results_combined$track_a$integration$s_star
student_integrated <- results_combined$track_b$integration$s_star

results_combined$track_a$block_weights

head(format_pyramid(
  qdata_student$meta$items,
  colMeans(student_integrated),
  results_combined$track_b$integration$qgrid
))

# test_04_grouping_options.R

qdata <- generate_expert_testdata(n_resp = 30)

# Q-Factor (PCA + Varimax)
grp_qfactor <- run_group_comparison(
  qdata,
  group_method = "qfactor",
  group_params = list(nfactors = 3)
)

# K-Means on z-scores (hard partition)
grp_kmeans <- run_group_comparison(
  qdata,
  group_method = "kmeans",
  group_params = list(k = 3, cluster_on = "z_scores")
)

# Fuzzy C-Means (soft partition, identifies boundary experts)
grp_fcm <- run_group_comparison(
  qdata,
  group_method = "fcm",
  group_params = list(k = 3, m = 1.5, cluster_on = "z_scores")
)

head(grp_fcm$fcm_diagnostics$entropy)
grp_fcm$fcm_diagnostics$boundary_respondents
fcm_vs_qfactor(grp_fcm$groups, grp_qfactor$groups)$rand_index

# test_05_weighting_sensitivity.R

qdata <- generate_expert_testdata(n_resp = 12)

res_blom <- run_qmccm(qdata, criteria_weight_method = "blom")
res_bwm  <- run_qmccm(qdata, criteria_weight_method = "bwm")

res_entropy <- run_qmccm(
  qdata,
  mcdm_weights_source = "objective",
  objective_weight_method = "entropy"
)

res_merec <- run_qmccm(
  qdata,
  mcdm_weights_source = "objective",
  objective_weight_method = "merec"
)

res_combined <- run_qmccm(
  qdata,
  criteria_weight_method = "blom",
  objective_weight_method = "cilos",
  combine_method = "multiplicative"
)

weights_df <- data.frame(
  Criterion = names(res_blom$track_a$mcdm$criteria_weights_used),
  Blom = as.numeric(res_blom$track_a$mcdm$criteria_weights_used),
  BWM = as.numeric(res_bwm$track_a$mcdm$criteria_weights_used),
  Entropy = as.numeric(res_entropy$track_a$mcdm$criteria_weights_used),
  MEREC = as.numeric(res_merec$track_a$mcdm$criteria_weights_used),
  Combined = as.numeric(res_combined$track_a$mcdm$criteria_weights_used)
)
round(weights_df[, -1], 3)

# test_06_qsort_shapes.R

qdata <- generate_expert_testdata(n_resp = 10)

res_sym7 <- run_qmccm(qdata, qsort_preset = "sym7_32")
table(res_sym7$track_a$integration$qgrid)

res_sym5 <- run_qmccm(qdata, qsort_preset = "sym5_32")
table(res_sym5$track_a$integration$qgrid)

res_sym9 <- run_qmccm(qdata, qsort_preset = "sym9_32")
table(res_sym9$track_a$integration$qgrid)

# Custom asymmetric funnel: selection logic rather than sorting logic
custom_counts <- c("2" = 4, "1" = 4, "0" = 6, "-1" = 8, "-2" = 10)
register_qsort_preset("funnel_32", custom_counts)

res_funnel <- run_qmccm(qdata, qsort_preset = "funnel_32")
table(res_funnel$track_a$integration$qgrid)

# test_07_gao_soranzo_protocol.R

qdata <- generate_expert_testdata(n_resp = 22)

gs_results <- run_gao_soranzo(
  qdata,
  nfactors = 3,
  qsort_preset = "sym7_32"
)

gs_results$analysis1_overall_preference$anova
gs_results$analysis2_overall_dominance$anova
head(gs_results$analysis3_individual_differences$consensus)
gs_results$analysis4_interaction_preference$anova
gs_results$analysis5_interaction_dominance$anova

# test_08_edge_case.R

# Small panel, asymmetric preset, 5% missing MCDM data
qdata_edge <- generate_edge_case_testdata(
  n_resp = 10, seed = 999,
  qsort_preset = "asym5_32",
  missing_rate = 0.05
)

res_edge <- run_qmccm(
  track_a = qdata_edge,
  criteria_weight_method = "blom",
  mcdm_methods = c("topsis", "vikor"),
  integration_method = "topsis",
  qsort_preset = "asym5_32"
)

res_edge$track_a$block_weights
table(res_edge$track_a$integration$qgrid)

diag_edge <- run_diagnostics(
  res_edge,
  checks = c("pyramid_shape", "mcdm_convergence")
)
diag_edge$pyramid_shape$track_a
