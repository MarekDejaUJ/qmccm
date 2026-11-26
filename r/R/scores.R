#' Blom normal scores of a ranking
#'
#' Converts ranks, with 1 for the highest priority, into normal scores that
#' increase with priority. For `n` ranked objects the object at ascending
#' position `i` receives `qnorm((i - alpha) / (n + 1 - 2 * alpha))`. With the
#' default `alpha = 3/8` this is the approximation of Blom (1958) to the
#' expected value of the `i`-th order statistic of `n` standard normal
#' variables. Tied objects, given as average ranks, receive the mean of the
#' scores of the positions their tie occupies, so ties never need random
#' breaking and the scores of a complete ranking always sum to zero.
#'
#' @param ranks A numeric vector of ranks. Ties are coded as average ranks.
#'   Missing values stay missing and the remaining objects are scored as a
#'   ranking of their own length.
#' @param alpha Plotting-position constant: `3/8` (Blom), `0` (van der
#'   Waerden), `1/3` (Tukey) or `1/2` (rankit).
#'
#' @return A numeric vector of normal scores with the names of `ranks`.
#' @examples
#' blom_scores(1:6)
#' blom_scores(c(1, 2.5, 2.5, 4))
#' @export
blom_scores <- function(ranks, alpha = 3 / 8) {
  out <- rep(NA_real_, length(ranks))
  names(out) <- names(ranks)
  ok <- !is.na(ranks)
  n <- sum(ok)
  if (n == 0) return(out)
  r <- as.numeric(ranks[ok])
  if (abs(sum(r) - n * (n + 1) / 2) > 1e-8 || any(r < 1 | r > n)) {
    stop("`ranks` is not a ranking of ", n, " objects with average ranks for ties.", call. = FALSE)
  }
  pos <- n + 1 - r
  pscore <- function(i) stats::qnorm((i - alpha) / (n + 1 - 2 * alpha))
  z <- numeric(n)
  for (v in unique(pos)) {
    idx <- which(abs(pos - v) < 1e-9)
    t <- length(idx)
    lo <- v - (t - 1) / 2
    occupied <- lo + seq_len(t) - 1
    if (any(abs(occupied - round(occupied)) > 1e-8)) {
      stop("`ranks` holds an average rank that no tie block can produce.", call. = FALSE)
    }
    z[idx] <- mean(pscore(round(occupied)))
  }
  out[ok] <- z
  out
}

#' Ranks of ratings
#'
#' Turns ratings into ranks with 1 for the highest rating, either across all
#' items or separately within every block. Ties receive average ranks.
#'
#' @param ratings A numeric matrix with one row per respondent and one column
#'   per item.
#' @param blocks An optional vector with the block of every column. When
#'   `NULL`, the ranking runs over all columns.
#'
#' @return A numeric matrix of ranks with the dimensions of `ratings`.
#' @examples
#' ratings_to_ranks(matrix(c(7, 5, 5, 2), nrow = 1))
#' @export
ratings_to_ranks <- function(ratings, blocks = NULL) {
  ratings <- as.matrix(ratings)
  if (is.null(blocks)) blocks <- rep("all", ncol(ratings))
  out <- matrix(NA_real_, nrow(ratings), ncol(ratings), dimnames = dimnames(ratings))
  for (b in unique(blocks)) {
    idx <- which(blocks == b)
    for (r in seq_len(nrow(ratings))) {
      out[r, idx] <- rank(-ratings[r, idx], ties.method = "average", na.last = "keep")
    }
  }
  out
}

#' Normal scores of rankings
#'
#' Applies [blom_scores()] to every row of a ranking matrix, either within each
#' block or across all items.
#'
#' @param rankings A numeric matrix of ranks with one row per respondent and
#'   one column per item, with 1 for the highest priority.
#' @param blocks An optional vector with the block of every column. When
#'   `NULL`, every row is scored as one ranking of all items.
#' @inheritParams blom_scores
#'
#' @return A numeric matrix of normal scores with the dimensions of `rankings`.
#' @examples
#' d <- demo_design()
#' x <- simulate_experts(seed = 1)
#' z <- normal_scores(x$rankings, d$items$block)
#' round(z[1:2, 1:6], 3)
#' @export
normal_scores <- function(rankings, blocks = NULL, alpha = 3 / 8) {
  rankings <- as.matrix(rankings)
  if (is.null(blocks)) blocks <- rep("all", ncol(rankings))
  if (length(blocks) != ncol(rankings)) stop("`blocks` needs one entry per column.", call. = FALSE)
  out <- matrix(NA_real_, nrow(rankings), ncol(rankings), dimnames = dimnames(rankings))
  for (b in unique(blocks)) {
    idx <- which(blocks == b)
    for (r in seq_len(nrow(rankings))) {
      out[r, idx] <- blom_scores(rankings[r, idx], alpha = alpha)
    }
  }
  out
}

#' Normal scores of an expert panel or a stakeholder sample
#'
#' Returns the respondent-by-item normal scores of either data object. Expert
#' rankings are scored within blocks. Stakeholder ratings are first turned into
#' ranks, across all items (`scope = "global"`) or within blocks
#' (`scope = "block"`).
#'
#' @param x A `qmccm_experts` or `qmccm_stakeholders` object.
#' @param scope For stakeholders, `"global"` or `"block"`. Ignored for experts.
#' @inheritParams blom_scores
#'
#' @return A numeric matrix of normal scores.
#' @export
track_scores <- function(x, scope = c("global", "block"), alpha = 3 / 8) {
  scope <- match.arg(scope)
  blocks <- x$design$items$block
  if (inherits(x, "qmccm_experts")) return(normal_scores(x$rankings, blocks, alpha))
  if (!inherits(x, "qmccm_stakeholders")) stop("Unsupported object.", call. = FALSE)
  grp <- if (scope == "global") NULL else blocks
  normal_scores(ratings_to_ranks(x$ratings, grp), grp, alpha)
}
