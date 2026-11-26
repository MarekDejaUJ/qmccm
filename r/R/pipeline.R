#' Settings of a Q-MCCM analysis
#'
#' Collects every choice that has to be fixed before the data are seen: the
#' criterion weighting mode, the fuzzy aggregation, the reference of the MCDA
#' scores, the methods and the primary method, the normalisation of block
#' weights, the integration operator, the ranking scope of stakeholder ratings
#' and the forced distribution of tiers.
#'
#' @param criterion_mode Criterion weighting of [rank_weights()]: `"blom"`
#'   (Mode 1) or `"geometric"` (Mode 2), or a surrogate scheme.
#' @param anchor Ratio of the best to the worst criterion weight in Mode 2: one
#'   value for the panel or one value per expert (the stated best-to-worst
#'   comparison of each expert).
#' @param alpha Plotting-position constant of the normal scores.
#' @param aggregation Fuzzy aggregation of the block ratings, see
#'   [aggregate_tfn()].
#' @param spread Half-width of the rating triangles.
#' @param reference `"scale"` or `"sample"` reference of the MCDA scores.
#' @param methods MCDA methods to run.
#' @param primary Method whose block weights enter the integration.
#' @param vikor_v,waspas_lambda Parameters of VIKOR and WASPAS.
#' @param promethee A list of arguments of [fuzzy_promethee()].
#' @param normalization Block weight normalisation, see [block_weights()].
#' @param objective Optional objective weighting method of
#'   [objective_weights()].
#' @param combine Combination of subjective and objective weights.
#' @param weights_source `"subjective"`, `"objective"` or `"combined"`.
#' @param operator Integration operator, see [integrate_priorities()].
#' @param integration_alpha Weight of demand in the geometric and additive
#'   operators.
#' @param expert_factor Logical; include the expert position of every item in
#'   the integrated score.
#' @param scope Ranking scope of stakeholder ratings, `"global"` or `"block"`.
#' @param preset Name of the forced distribution, see [qsort_preset()].
#'
#' @return A list of class `qmccm_control`.
#' @examples
#' qmccm_control(criterion_mode = "geometric", primary = "vikor")
#' @export
qmccm_control <- function(criterion_mode = c("blom", "geometric", "rank_sum", "rank_reciprocal", "roc", "equal"),
                          anchor = 9, alpha = 3 / 8, aggregation = c("mean", "envelope"), spread = 1,
                          reference = c("scale", "sample"),
                          methods = c("topsis", "vikor", "promethee", "waspas"), primary = "topsis",
                          vikor_v = 0.5, waspas_lambda = 0.5, promethee = list(pref = "v-shape", q = 0, p = NULL),
                          normalization = c("proportional", "shift"), objective = NULL,
                          combine = c("multiplicative", "average"),
                          weights_source = c("subjective", "objective", "combined"),
                          operator = c("multiplicative", "geometric", "additive"), integration_alpha = 0.5,
                          expert_factor = FALSE, scope = c("global", "block"), preset = "sym7_32") {
  ctl <- list(criterion_mode = match.arg(criterion_mode), anchor = anchor, alpha = alpha,
              aggregation = match.arg(aggregation), spread = spread, reference = match.arg(reference),
              methods = match.arg(methods, c("topsis", "vikor", "promethee", "waspas"), several.ok = TRUE),
              primary = match.arg(primary, c("topsis", "vikor", "promethee", "waspas")),
              vikor_v = vikor_v, waspas_lambda = waspas_lambda, promethee = promethee,
              normalization = match.arg(normalization), objective = objective, combine = match.arg(combine),
              weights_source = match.arg(weights_source), operator = match.arg(operator),
              integration_alpha = integration_alpha, expert_factor = expert_factor,
              scope = match.arg(scope), preset = preset)
  if (!ctl$primary %in% ctl$methods) ctl$methods <- c(ctl$primary, ctl$methods)
  if (ctl$weights_source != "subjective" && is.null(objective)) {
    stop("`objective` is needed when `weights_source` is not \"subjective\".", call. = FALSE)
  }
  structure(ctl, class = "qmccm_control")
}

#' @export
print.qmccm_control <- function(x, ...) {
  cat("Q-MCCM settings\n")
  cat("  criterion weights:", x$criterion_mode, if (x$criterion_mode == "geometric") paste0("(anchor ", if (length(x$anchor) > 1) "per expert" else x$anchor, ")"), "\n")
  cat("  fuzzy aggregation:", x$aggregation, "| MCDA reference:", x$reference, "\n")
  cat("  methods:", paste(x$methods, collapse = ", "), "| primary:", x$primary, "\n")
  cat("  block weights:", x$normalization, "| integration:", x$operator, "\n")
  cat("  stakeholder scope:", x$scope, "| tiers:", x$preset, "\n")
  invisible(x)
}

#' Run the Q-Multi-Criteria Consensus Model
#'
#' Derives the criterion weights from the criterion ranks of the experts,
#' aggregates the block ratings into a fuzzy decision matrix, scores the blocks
#' with the MCDA methods of the settings, turns the scores of the primary
#' method into strategic block weights, places every item on the probability
#' scale of the demand of the stakeholders (or of the experts when no
#' stakeholder data are given), integrates demand and strategy and assigns the
#' items to the tiers of the forced distribution. Item rankings obtained with
#' the block weights of the other methods measure the convergence of the
#' methods, and the ranking under equal block weights isolates the effect of
#' the strategic filter.
#'
#' @param experts A `qmccm_experts` object.
#' @param stakeholders An optional `qmccm_stakeholders` object with the same
#'   design.
#' @param control A [qmccm_control()] object.
#'
#' @return An object of class `qmccm`.
#' @examples
#' x <- simulate_experts(seed = 101)
#' s <- simulate_stakeholders(seed = 202)
#' fit <- qmccm(x, s)
#' fit
#' @export
qmccm <- function(experts, stakeholders = NULL, control = qmccm_control()) {
  if (!inherits(experts, "qmccm_experts")) stop("`experts` must come from expert_data().", call. = FALSE)
  d <- experts$design
  if (!is.null(stakeholders) && !identical(stakeholders$design$items$id, d$items$id)) {
    stop("Experts and stakeholders must share the items of one design.", call. = FALSE)
  }
  blocks <- d$items$block
  type <- d$criteria$type
  zE <- track_scores(experts, alpha = control$alpha)
  cw <- criterion_weights(experts$criteria_ranks, control$criterion_mode, control$anchor, control$alpha)
  fm <- fuzzy_matrix(experts, control$aggregation, control$spread)
  wo <- if (is.null(control$objective)) NULL else objective_weights(defuzzify(fm), control$objective, type)
  w <- switch(control$weights_source,
              subjective = cw$weights,
              objective = wo,
              combined = combine_weights(cw$weights, wo, control$combine))
  ms <- mcdm_scores(fm, w, type, control$methods, control$reference, d$scale, control$vikor_v,
                    control$waspas_lambda, control$promethee, control$normalization)
  W <- ms$weight[, control$primary]
  E <- item_position(zE)
  zU <- if (is.null(stakeholders)) NULL else track_scores(stakeholders, control$scope, control$alpha)
  D <- if (is.null(zU)) NULL else item_position(zU)
  signal <- D %||% E
  ex <- if (control$expert_factor && !is.null(D)) E else NULL
  integ <- integrate_priorities(signal, W, blocks, ex, control$operator, control$integration_alpha)
  tiers <- assign_tiers(stats::setNames(integ$score, integ$item), qsort_preset(control$preset))
  by_method <- sapply(control$methods, function(mth) {
    integrate_priorities(signal, ms$weight[, mth], blocks, ex, control$operator, control$integration_alpha)$score
  })
  by_method <- matrix(by_method, ncol = length(control$methods), dimnames = list(integ$item, control$methods))
  eq <- stats::setNames(rep(1 / nrow(d$blocks), nrow(d$blocks)), d$blocks$id)
  base <- integrate_priorities(signal, eq, blocks, ex, control$operator, control$integration_alpha)$score
  structure(list(design = d, control = control, criterion_weights = cw, weights = w, objective_weights = wo,
                 fuzzy_matrix = fm, mcdm = ms, block_weights = W, expert_scores = zE, stakeholder_scores = zU,
                 expert_position = E, demand_position = D, integration = integ, tiers = tiers,
                 item_scores = by_method,
                 item_agreement = if (ncol(by_method) > 1) stats::cor(by_method, method = "spearman") else NULL,
                 filter_agreement = stats::cor(integ$score, base, method = "spearman"),
                 unfiltered_score = stats::setNames(base, integ$item)),
            class = "qmccm")
}

#' @export
print.qmccm <- function(x, ...) {
  cat("Q-MCCM result (", nrow(x$design$items), " items, ", nrow(x$design$blocks), " blocks)\n", sep = "")
  cat("Criterion weights (", x$control$criterion_mode, "): ",
      paste(names(x$weights), round(x$weights, 3), sep = "=", collapse = " "), "\n", sep = "")
  cat("Block weights (", x$control$primary, "): ",
      paste(names(x$block_weights), round(x$block_weights, 3), sep = "=", collapse = " "), "\n", sep = "")
  top <- utils::head(x$integration[order(x$integration$rank), c("item", "block", "score")], 5)
  cat("Top items:", paste0(top$item, " (", round(top$score, 3), ")", collapse = ", "), "\n")
  cat(sprintf("Spearman rho with the unfiltered ranking: %.3f\n", x$filter_agreement))
  invisible(x)
}

#' @export
summary.qmccm <- function(object, ...) {
  ms <- object$mcdm
  structure(list(weights = object$criterion_weights, block = data.frame(
    block = rownames(ms$score), ms$score, weight = object$block_weights, row.names = NULL),
    block_agreement = ms$agreement, item_agreement = object$item_agreement,
    filter_agreement = object$filter_agreement,
    top = utils::head(object$integration[order(object$integration$rank), ], 10),
    tiers = table(object$tiers)), class = "summary.qmccm")
}

#' @export
print.summary.qmccm <- function(x, ...) {
  print(x$weights)
  cat("\nBlock scores and weights\n")
  print(x$block, digits = 3, row.names = FALSE)
  if (!is.null(x$block_agreement)) {
    cat("\nSpearman correlations of block rankings across methods\n")
    print(round(x$block_agreement, 3))
  }
  if (!is.null(x$item_agreement)) {
    cat("\nSpearman correlations of item rankings across methods\n")
    print(round(x$item_agreement, 3))
  }
  cat(sprintf("\nSpearman rho of the integrated and the unfiltered ranking: %.3f\n", x$filter_agreement))
  cat("\nTop items\n")
  print(x$top, digits = 3, row.names = FALSE)
  invisible(x)
}
