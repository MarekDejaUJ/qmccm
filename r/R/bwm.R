#' Best-Worst Method vectors from a ranking
#'
#' Vector Propagation derives the two comparison vectors of the Best-Worst
#' Method from a ranking of criteria. The ranks become Blom normal scores `z`;
#' the best criterion `B` has the largest and the worst criterion `W` the
#' smallest score, and `t_j = (z_B - z_j) / (z_B - z_W)` locates criterion `j`
#' between them.
#'
#' * `map = "geometric"`: `a_Bj = anchor^t_j` and `a_jW = anchor^(1 - t_j)`.
#'   Every pair satisfies `a_Bj * a_jW = a_BW = anchor`, the consistency
#'   condition of the method, so the comparison system is fully consistent and
#'   its input-based consistency ratio is zero.
#' * `map = "linear"`: `a_Bj = 1 + (anchor - 1) t_j` and
#'   `a_jW = 1 + (anchor - 1) (1 - t_j)`. The product `a_Bj * a_jW` exceeds
#'   `anchor` whenever `0 < t_j < 1`, so the map itself produces inconsistency.
#'
#' @param ranks A numeric vector of ranks of the criteria, 1 for the most
#'   important.
#' @param anchor Comparison value of the best over the worst criterion, the top
#'   of the comparison scale.
#' @param map `"geometric"` or `"linear"`.
#' @param round Logical; round the vectors to integers of the comparison scale.
#' @inheritParams blom_scores
#'
#' @return A list with `best`, `worst`, `best_to_others` and
#'   `others_to_worst`.
#' @examples
#' bwm_vectors(c(CR1 = 1, CR2 = 4, CR3 = 6, CR4 = 2, CR5 = 5, CR6 = 3))
#' @export
bwm_vectors <- function(ranks, anchor = 9, map = c("geometric", "linear"), round = FALSE, alpha = 3 / 8) {
  map <- match.arg(map)
  z <- blom_scores(ranks, alpha)
  nm <- names(ranks) %||% paste0("C", seq_along(ranks))
  b <- which.max(z)
  w <- which.min(z)
  span <- z[b] - z[w]
  t <- if (span < 1e-12) rep(0, length(z)) else (z[b] - z) / span
  if (map == "geometric") {
    bo <- anchor^t
    ow <- anchor^(1 - t)
  } else {
    bo <- 1 + (anchor - 1) * t
    ow <- 1 + (anchor - 1) * (1 - t)
  }
  if (span < 1e-12) {
    bo <- rep(1, length(z))
    ow <- rep(1, length(z))
  }
  if (round) {
    bo <- pmin(pmax(base::round(bo), 1), anchor)
    ow <- pmin(pmax(base::round(ow), 1), anchor)
  }
  names(bo) <- nm
  names(ow) <- nm
  list(best = nm[b], worst = nm[w], best_to_others = bo, others_to_worst = ow)
}

#' Solve the linear Best-Worst Method
#'
#' Solves the linear model of Rezaei (2016): minimise `xi` subject to
#' `|w_B - a_Bj w_j| <= xi`, `|w_j - a_jW w_W| <= xi`, `sum(w) = 1` and
#' `w >= 0`.
#'
#' @param best_to_others,others_to_worst Numeric comparison vectors named by
#'   criterion.
#' @param best,worst Names of the best and the worst criterion.
#'
#' @return A list with the `weights` and the optimal `xi`.
#' @examples
#' v <- bwm_vectors(c(CR1 = 1, CR2 = 3, CR3 = 2, CR4 = 4))
#' bwm_solve(v$best_to_others, v$others_to_worst, v$best, v$worst)
#' @export
bwm_solve <- function(best_to_others, others_to_worst, best, worst) {
  nm <- names(best_to_others)
  n <- length(nm)
  ib <- match(best, nm)
  iw <- match(worst, nm)
  rows <- list()
  rhs <- numeric(0)
  add <- function(coef) {
    rows[[length(rows) + 1]] <<- coef
    rhs[length(rhs) + 1] <<- 0
  }
  for (j in seq_len(n)) {
    if (j != ib) {
      v <- numeric(n + 1)
      v[ib] <- v[ib] + 1
      v[j] <- v[j] - best_to_others[j]
      add(c(v[1:n], -1))
      add(c(-v[1:n], -1))
    }
    if (j != iw) {
      v <- numeric(n + 1)
      v[j] <- v[j] + 1
      v[iw] <- v[iw] - others_to_worst[j]
      add(c(v[1:n], -1))
      add(c(-v[1:n], -1))
    }
  }
  A <- rbind(do.call(rbind, rows), c(rep(1, n), 0))
  dir <- c(rep("<=", length(rows)), "=")
  b <- c(rhs, 1)
  sol <- lpSolve::lp("min", c(rep(0, n), 1), A, dir, b)
  if (sol$status != 0) stop("The linear BWM has no solution.", call. = FALSE)
  w <- sol$solution[1:n]
  names(w) <- nm
  list(weights = w, xi = sol$solution[n + 1])
}

#' Input-based consistency ratio of the Best-Worst Method
#'
#' Computes the input-based consistency ratio of Liang, Brunelli and Rezaei
#' (2020): for every criterion `|a_Bj a_jW - a_BW|` divided by
#' `a_BW^2 - a_BW` (or by one when `a_BW = 1`), and its maximum over criteria.
#' The ratio is zero for a fully consistent comparison system.
#'
#' @inheritParams bwm_solve
#'
#' @return A list with the ratio of every criterion and the overall ratio.
#' @examples
#' v <- bwm_vectors(1:6, map = "linear")
#' bwm_consistency(v$best_to_others, v$others_to_worst, v$best, v$worst)$ratio
#' @export
bwm_consistency <- function(best_to_others, others_to_worst, best, worst) {
  abw <- best_to_others[[worst]]
  denom <- if (abw > 1) abw^2 - abw else 1
  cr <- abs(best_to_others * others_to_worst - abw) / denom
  list(criterion = cr, ratio = max(cr))
}
