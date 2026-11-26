#' qmccm: Q-Multi-Criteria Consensus Model
#'
#' The Q-Multi-Criteria Consensus Model (Q-MCCM) turns the disagreement of two
#' constituencies into one priority structure. An expert panel ranks items within
#' thematic blocks, ranks the evaluation criteria and rates every block on every
#' criterion. Stakeholders rate the same items. The package converts ranks into
#' Blom normal scores, derives criterion weights from the criterion ranks, scores
#' the blocks with fuzzy TOPSIS, VIKOR and WASPAS against the bounds of the
#' rating scale and with PROMETHEE thresholds in scale units,
#' gates stakeholder demand by the strategic block weights and maps the
#' integrated scores onto a declared forced distribution of tiers.
#'
#' The diagnostic layer reports Q-factor analysis with distinguishing and
#' consensus items, fuzzy c-means memberships with a boundary index, the five
#' analyses of the multivariate Q protocol of Gao and Soranzo, rank
#' acceptability under weight perturbation and bootstrap intervals for block
#' weights. [simulate_experts()] and [simulate_stakeholders()] implement the
#' data-generating process used to evaluate the model.
#'
#' The main entry point is [qmccm()], configured by [qmccm_control()].
#'
#' @keywords internal
#' @importFrom ggplot2 .data
"_PACKAGE"
