#' Q-factor analysis of respondents
#'
#' Correlates respondents over items, extracts principal components of the
#' by-person correlation matrix, rotates them with varimax and flags the
#' respondents who define every factor (Brown 1980): a respondent is flagged on
#' a factor when the squared loading exceeds the sum of the squared loadings on
#' the other factors and the absolute loading exceeds `1.96 / sqrt(m)` for `m`
#' items. Factor scores are weighted averages of the flagged profiles with
#' weights `l / (1 - l^2)`, standardised over items. When `blocks` is given, the
#' factor arrays are within-block rankings of the factor scores expressed as
#' Blom scores, the form in which the respondents answered.
#'
#' The number of factors follows Horn's parallel analysis unless `nfactors` is
#' given: every simulated data set permutes the scores of each respondent within
#' each block, which keeps the within-block design and removes all agreement
#' among respondents, and a factor is retained while its eigenvalue exceeds the
#' chosen quantile of the simulated eigenvalues of the same order.
#'
#' Items whose factor scores differ significantly between every pair of
#' factors, or between one factor and all others, are reported with the
#' standard error of differences of Brown (1980), computed from the
#' reliability `0.8 n / (1 + 0.8 (n - 1))` of a factor defined by `n`
#' respondents.
#'
#' @param z A numeric matrix of normal scores with one row per respondent and
#'   one column per item.
#' @param nfactors Number of factors, or `NULL` for parallel analysis.
#' @param blocks Optional vector with the block of every item.
#' @param rotation `"varimax"` or `"none"`.
#' @param n_parallel Number of permuted data sets of the parallel analysis.
#' @param quantile Quantile of the simulated eigenvalues used as threshold.
#' @param seed Optional seed of the parallel analysis.
#'
#' @return An object of class `qmccm_qfactor`.
#' @examples
#' x <- simulate_experts(n = c(P1 = 6, P2 = 6, P3 = 6), seed = 2)
#' z <- track_scores(x)
#' qf <- q_factor(z, blocks = x$design$items$block, n_parallel = 100, seed = 1)
#' qf
#' @export
q_factor <- function(z, nfactors = NULL, blocks = NULL, rotation = c("varimax", "none"),
                     n_parallel = 500, quantile = 0.95, seed = NULL) {
  rotation <- match.arg(rotation)
  z <- as.matrix(z)
  n <- nrow(z)
  m <- ncol(z)
  if (n < 3) stop("Q-factor analysis needs at least three respondents.", call. = FALSE)
  if (is.null(rownames(z))) rownames(z) <- paste0("R", seq_len(n))
  R <- stats::cor(t(z))
  ev <- eigen(R, symmetric = TRUE)
  values <- ev$values
  threshold <- if (n_parallel > 0) .q_parallel(z, blocks, n_parallel, quantile, seed) else rep(NA_real_, n)
  if (is.null(nfactors)) {
    above <- values > threshold
    nfactors <- if (isTRUE(above[1])) max(which(cumprod(above) == 1)) else 1
  }
  nfactors <- max(1, min(nfactors, n - 1))
  L <- ev$vectors[, seq_len(nfactors), drop = FALSE] %*% diag(sqrt(values[seq_len(nfactors)]), nfactors)
  if (rotation == "varimax" && nfactors > 1) L <- unclass(stats::varimax(L, normalize = TRUE, eps = 1e-10)$loadings)
  sg <- sign(colSums(L))
  sg[sg == 0] <- 1
  L <- sweep(L, 2, sg, "*")
  L <- L[, order(colSums(L^2), decreasing = TRUE), drop = FALSE]
  fn <- paste0("F", seq_len(nfactors))
  dimnames(L) <- list(rownames(z), fn)
  h2 <- rowSums(L^2)
  crit <- 1.96 / sqrt(m)
  flags <- (L^2 > h2 - L^2) & (abs(L) > crit)
  assignment <- apply(flags, 1, function(f) if (sum(f) == 1) fn[which(f)] else NA_character_)
  zsc <- matrix(NA_real_, m, nfactors, dimnames = list(colnames(z), fn))
  for (k in seq_len(nfactors)) {
    idx <- which(flags[, k])
    if (length(idx) == 0) next
    wts <- L[idx, k] / (1 - L[idx, k]^2)
    s <- colSums(z[idx, , drop = FALSE] * wts)
    zsc[, k] <- (s - mean(s)) / stats::sd(s)
  }
  nk <- colSums(flags)
  rel <- 0.8 * nk / (1 + (nk - 1) * 0.8)
  se <- sqrt(1 - rel)
  sed <- sqrt(outer(se^2, se^2, "+"))
  dimnames(sed) <- list(fn, fn)
  arrays <- NULL
  if (!is.null(blocks)) {
    arrays <- matrix(NA_real_, m, nfactors, dimnames = list(colnames(z), fn))
    for (k in seq_len(nfactors)) {
      if (anyNA(zsc[, k])) next
      for (b in unique(blocks)) {
        idx <- which(blocks == b)
        arrays[idx, k] <- blom_scores(rank(-zsc[idx, k], ties.method = "average"))
      }
    }
  }
  dc <- .distinguishing(zsc, sed)
  structure(list(values = values, threshold = threshold, nfactors = nfactors,
                 kaiser = sum(values > 1), loadings = L, communality = h2, flags = flags,
                 assignment = assignment, n_defining = nk, zscores = zsc, arrays = arrays,
                 reliability = rel, se = se, sed = sed, items = dc,
                 explained = 100 * colSums(L^2) / n),
            class = "qmccm_qfactor")
}

.q_parallel <- function(z, blocks, n_parallel, quantile, seed) {
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
    on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()))
    set.seed(seed)
  }
  n <- nrow(z)
  grp <- if (is.null(blocks)) rep(1, ncol(z)) else blocks
  idx <- split(seq_len(ncol(z)), grp)
  sims <- matrix(NA_real_, n_parallel, n)
  for (s in seq_len(n_parallel)) {
    zp <- z
    for (r in seq_len(n)) {
      for (g in idx) zp[r, g] <- z[r, g][sample.int(length(g))]
    }
    sims[s, ] <- eigen(stats::cor(t(zp)), symmetric = TRUE, only.values = TRUE)$values
  }
  apply(sims, 2, stats::quantile, probs = quantile, names = FALSE)
}

.distinguishing <- function(zsc, sed) {
  ok <- which(colSums(is.na(zsc)) == 0)
  m <- nrow(zsc)
  out <- data.frame(item = rownames(zsc), category = "", stringsAsFactors = FALSE)
  if (length(ok) < 2) return(out)
  pairs <- utils::combn(ok, 2, simplify = FALSE)
  sig <- sapply(pairs, function(p) abs(zsc[, p[1]] - zsc[, p[2]]) > 1.96 * sed[p[1], p[2]])
  sig <- matrix(sig, nrow = m)
  colnames(sig) <- vapply(pairs, function(p) paste(colnames(zsc)[p], collapse = "_"), character(1))
  cat <- ifelse(rowSums(sig) == 0, "consensus", "")
  for (k in ok) {
    cols <- which(vapply(pairs, function(p) k %in% p, logical(1)))
    dist <- rowSums(sig[, cols, drop = FALSE]) == length(cols)
    if (length(ok) == 2) cat[dist] <- "distinguishing" else cat[dist & cat == ""] <- paste0("distinguishing ", colnames(zsc)[k])
  }
  out$category <- cat
  out$max_difference <- apply(zsc[, ok, drop = FALSE], 1, function(v) max(v) - min(v))
  cbind(out, as.data.frame(sig))
}

#' @export
print.qmccm_qfactor <- function(x, ...) {
  cat("Q-factor analysis:", x$nfactors, "factor(s); Kaiser criterion", x$kaiser, "\n")
  cat("Eigenvalues:", paste(round(x$values[seq_len(min(6, length(x$values)))], 2), collapse = " "), "\n")
  if (!all(is.na(x$threshold))) {
    cat("Parallel thresholds:", paste(round(x$threshold[seq_len(min(6, length(x$threshold)))], 2), collapse = " "), "\n")
  }
  cat("Defining respondents:", paste(names(x$n_defining), x$n_defining, sep = "=", collapse = ", "), "\n")
  cat("Explained variance (%):", paste(round(x$explained, 1), collapse = " "), "\n")
  cat("Consensus items:", sum(x$items$category == "consensus"), "\n")
  invisible(x)
}
