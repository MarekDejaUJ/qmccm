#' Fuzzy TOPSIS scores of blocks
#'
#' Computes the closeness coefficient of every block with the vertex distance
#' between triangular fuzzy numbers (Chen 2000). With `reference = "scale"` the
#' ideal and the anti-ideal evaluations are the top and the bottom of the
#' rating scale, so the coefficient of a block does not depend on the other
#' blocks, as in the robust TOPSIS of Aires and Ferreira (2019). With
#' `reference = "sample"` they are the best and the worst observed evaluations.
#'
#' @param fm An array of blocks by criteria by three vertices, see
#'   [fuzzy_matrix()].
#' @param weights Criterion weights.
#' @param type A character vector with `"max"` or `"min"` for every criterion.
#' @param reference `"scale"` or `"sample"`.
#' @param scale The lowest and highest scale point.
#'
#' @return A data frame with the distances, the closeness coefficient `score`
#'   in `[0, 1]` and the `rank` of every block.
#' @examples
#' x <- simulate_experts(seed = 1)
#' fm <- fuzzy_matrix(x)
#' fuzzy_topsis(fm, rep(1 / 6, 6))
#' @export
fuzzy_topsis <- function(fm, weights, type = NULL, reference = c("scale", "sample"), scale = c(1, 7)) {
  reference <- match.arg(reference)
  .check_fm(fm, weights)
  B <- dim(fm)[1]
  J <- dim(fm)[2]
  type <- type %||% rep("max", J)
  w <- weights / sum(weights)
  lo <- scale[1]
  hi <- scale[2]
  nrm <- fm
  for (j in seq_len(J)) {
    x <- fm[, j, , drop = TRUE]
    if (is.null(dim(x))) x <- matrix(x, nrow = 1)
    if (type[j] == "max") {
      cs <- if (reference == "scale") hi else max(x[, 3])
      nrm[, j, ] <- x / cs
    } else {
      am <- if (reference == "scale") lo else min(x[, 1])
      nrm[, j, ] <- cbind(am / x[, 3], am / x[, 2], am / x[, 1])
    }
  }
  v <- sweep(nrm, 2, w, "*")
  dpos <- dneg <- numeric(B)
  for (j in seq_len(J)) {
    vj <- matrix(v[, j, ], nrow = B)
    if (reference == "scale") {
      ap <- rep(w[j], 3)
      an <- rep(w[j] * lo / hi, 3)
    } else {
      ap <- apply(vj, 2, max)
      an <- apply(vj, 2, min)
    }
    dpos <- dpos + sqrt(rowMeans(sweep(vj, 2, ap, "-")^2))
    dneg <- dneg + sqrt(rowMeans(sweep(vj, 2, an, "-")^2))
  }
  cc <- ifelse(dpos + dneg > 0, dneg / (dpos + dneg), 0.5)
  data.frame(block = dimnames(fm)[[1]], d_pos = dpos, d_neg = dneg, score = cc,
             rank = rank(-cc, ties.method = "min"), stringsAsFactors = FALSE)
}

#' Fuzzy VIKOR scores of blocks
#'
#' Computes the group utility `S`, the individual regret `R` and the compromise
#' index `Q` of every block from normalised fuzzy differences to the ideal
#' evaluation (Opricovic 2011), defuzzified by the graded mean integration
#' representation. With `reference = "scale"` the ideal and the anti-ideal are
#' the scale bounds and `Q = v S + (1 - v) R / max(w)`, which uses the
#' theoretical ranges `0 <= S <= 1` and `0 <= R <= max(w)`; with
#' `reference = "sample"` the classical range normalisation over the observed
#' blocks applies. The score is `1 - Q`.
#'
#' @inheritParams fuzzy_topsis
#' @param v Weight of the group utility in the compromise index.
#'
#' @return A data frame with `S`, `R`, `Q`, the `score` in `[0, 1]` and the
#'   `rank` of every block.
#' @export
fuzzy_vikor <- function(fm, weights, type = NULL, v = 0.5, reference = c("scale", "sample"), scale = c(1, 7)) {
  reference <- match.arg(reference)
  .check_fm(fm, weights)
  B <- dim(fm)[1]
  J <- dim(fm)[2]
  type <- type %||% rep("max", J)
  w <- weights / sum(weights)
  lo <- scale[1]
  hi <- scale[2]
  sw <- matrix(0, B, 3)
  rw <- matrix(0, B, 3)
  for (j in seq_len(J)) {
    x <- matrix(fm[, j, ], nrow = B)
    if (reference == "scale") {
      best <- if (type[j] == "max") rep(hi, 3) else rep(lo, 3)
      worst <- if (type[j] == "max") rep(lo, 3) else rep(hi, 3)
    } else {
      mx <- apply(x, 2, max)
      mn <- apply(x, 2, min)
      best <- if (type[j] == "max") mx else mn
      worst <- if (type[j] == "max") mn else mx
    }
    if (type[j] == "max") {
      den <- best[3] - worst[1]
      d <- cbind(best[1] - x[, 3], best[2] - x[, 2], best[3] - x[, 1]) / den
    } else {
      den <- worst[3] - best[1]
      d <- cbind(x[, 1] - best[3], x[, 2] - best[2], x[, 3] - best[1]) / den
    }
    if (!is.finite(den) || den <= 0) d[] <- 0
    sw <- sw + w[j] * d
    rw <- pmax(rw, w[j] * d)
  }
  S <- as.numeric(sw %*% c(1, 4, 1) / 6)
  R <- as.numeric(rw %*% c(1, 4, 1) / 6)
  if (reference == "scale") {
    Q <- v * S + (1 - v) * R / max(w)
  } else {
    ds <- max(S) - min(S)
    dr <- max(R) - min(R)
    Q <- v * (if (ds > 0) (S - min(S)) / ds else 0) + (1 - v) * (if (dr > 0) (R - min(R)) / dr else 0)
  }
  Q <- pmin(pmax(Q, 0), 1)
  data.frame(block = dimnames(fm)[[1]], S = S, R = R, Q = Q, score = 1 - Q,
             rank = rank(Q, ties.method = "min"), stringsAsFactors = FALSE)
}

#' Fuzzy WASPAS scores of blocks
#'
#' Defuzzifies the decision matrix and combines the weighted sum and the
#' weighted product models, `lambda * WSM + (1 - lambda) * WPM`
#' (Chakraborty and Zavadskas 2014). With `reference = "scale"` benefit values
#' are divided by the top of the scale and cost values divide the bottom of the
#' scale; with `reference = "sample"` the observed extremes are used.
#'
#' @inheritParams fuzzy_topsis
#' @param lambda Weight of the weighted sum model.
#'
#' @return A data frame with the two models, the `score` and the `rank` of every
#'   block.
#' @export
fuzzy_waspas <- function(fm, weights, type = NULL, lambda = 0.5, reference = c("scale", "sample"), scale = c(1, 7)) {
  reference <- match.arg(reference)
  .check_fm(fm, weights)
  J <- dim(fm)[2]
  type <- type %||% rep("max", J)
  w <- weights / sum(weights)
  x <- matrix(defuzzify(fm), nrow = dim(fm)[1])
  nx <- x
  for (j in seq_len(J)) {
    if (type[j] == "max") {
      nx[, j] <- x[, j] / (if (reference == "scale") scale[2] else max(x[, j]))
    } else {
      nx[, j] <- (if (reference == "scale") scale[1] else min(x[, j])) / x[, j]
    }
  }
  wsm <- as.numeric(nx %*% w)
  wpm <- apply(sweep(log(nx), 2, w, "*"), 1, function(r) exp(sum(r)))
  q <- lambda * wsm + (1 - lambda) * wpm
  data.frame(block = dimnames(fm)[[1]], wsm = wsm, wpm = wpm, score = q,
             rank = rank(-q, ties.method = "min"), stringsAsFactors = FALSE)
}

#' Fuzzy PROMETHEE II net flows of blocks
#'
#' Computes NEAT fuzzy PROMETHEE II net flows (Ziemba 2018). A triangular fuzzy
#' number `(l, m, u)` is treated as the trapezoid `(l, m, m, u)`, the fuzzy
#' difference of two blocks is mapped through the preference function of every
#' criterion, and the defuzzified net flow lies in `[-1, 1]`. Thresholds are
#' given in scale units and are fixed before the analysis; the default V-shape
#' function reaches full preference at a difference of one third of the scale
#' range. The score is `(1 + net flow) / 2`.
#'
#' @inheritParams fuzzy_topsis
#' @param pref Preference function: `"usual"`, `"u-shape"`, `"v-shape"`,
#'   `"level"`, `"linear"` or `"gaussian"`.
#' @param q Indifference threshold in scale units.
#' @param p Preference threshold in scale units; `NULL` for one third of the
#'   scale range.
#' @param s Gaussian parameter in scale units; `NULL` for `p / 2`.
#'
#' @return A data frame with the positive, negative and net flows, the `score`
#'   and the `rank` of every block.
#' @export
fuzzy_promethee <- function(fm, weights, type = NULL, pref = "v-shape", q = 0, p = NULL, s = NULL,
                            scale = c(1, 7)) {
  .check_fm(fm, weights)
  B <- dim(fm)[1]
  J <- dim(fm)[2]
  if (B < 2) stop("PROMETHEE needs at least two blocks.", call. = FALSE)
  type <- type %||% rep("max", J)
  p <- p %||% ((scale[2] - scale[1]) / 3)
  s <- s %||% (p / 2)
  pref <- rep(pref, length.out = J)
  q <- rep(q, length.out = J)
  p <- rep(p, length.out = J)
  s <- rep(s, length.out = J)
  w <- weights / sum(weights)
  pi <- array(0, c(B, B, 4))
  for (j in seq_len(J)) {
    l <- fm[, j, 1]
    m <- fm[, j, 2]
    u <- fm[, j, 3]
    if (type[j] == "max") {
      d <- list(outer(l, u, "-"), outer(m, m, "-"), outer(m, m, "-"), outer(u, l, "-"))
    } else {
      d <- list(-outer(u, l, "-"), -outer(m, m, "-"), -outer(m, m, "-"), -outer(l, u, "-"))
    }
    pr <- .neat_preference(d, pref[j], q[j], p[j], s[j])
    for (k in 1:4) pi[, , k] <- pi[, , k] + w[j] * pr[[k]]
  }
  for (k in 1:4) diag(pi[, , k]) <- 0
  fplus <- apply(pi, 1, sum) / (4 * (B - 1))
  fminus <- apply(pi, 2, sum) / (4 * (B - 1))
  net <- fplus - fminus
  data.frame(block = dimnames(fm)[[1]], phi_plus = fplus, phi_minus = fminus, phi_net = net,
             score = (1 + net) / 2, rank = rank(-net, ties.method = "min"), stringsAsFactors = FALSE)
}

.neat_preference <- function(d, type, q, p, s) {
  f <- function(x) {
    switch(type,
      "usual" = ifelse(x > 0, 1, 0),
      "u-shape" = ifelse(x > q, 1, 0),
      "v-shape" = ifelse(x > p, 1, ifelse(x <= 0, 0, x / p)),
      "level" = ifelse(x > p, 1, ifelse(x > q, 0.5, 0)),
      "linear" = ifelse(x > p, 1, ifelse(x <= q, 0, (x - q) / (p - q))),
      "gaussian" = ifelse(x <= 0, 0, 1 - exp(-(x^2) / (2 * s^2))),
      stop("Unknown preference function: ", type, call. = FALSE)
    )
  }
  P <- lapply(d, f)
  d1 <- d[[1]]
  d2 <- d[[2]]
  d3 <- d[[3]]
  d4 <- d[[4]]
  lower <- switch(type, "usual" = , "v-shape" = , "gaussian" = 0, q)
  upper <- switch(type, "usual" = 0, "u-shape" = q, "gaussian" = NA, p)
  m2 <- (d1 < lower & lower < d2) & ((lower - d1) / (d2 - d1) > 0.5)
  P[[2]][m2] <- 0
  if (!is.na(upper)) {
    m3 <- (d3 < upper & upper < d4) & ((upper - d4) / (d3 - d4) > 0.5)
    P[[3]][m3] <- 1
  }
  P
}

#' Block weights from method scores
#'
#' Turns method scores into strategic block weights. `"proportional"` divides
#' every score in `[0, 1]` by the sum of the scores, so the ratio of two block
#' weights equals the ratio of their scores and no block receives a weight of
#' zero unless its score is zero. `"shift"` subtracts the smallest observed
#' score before normalising, which gives the lowest block an almost null weight
#' whatever its score.
#'
#' @param score A named numeric vector of block scores in `[0, 1]`.
#' @param method `"proportional"` or `"shift"`.
#'
#' @return A named numeric vector of block weights summing to one.
#' @examples
#' block_weights(c(A = 0.45, B = 0.62, C = 0.58))
#' @export
block_weights <- function(score, method = c("proportional", "shift")) {
  method <- match.arg(method)
  s <- as.numeric(score)
  w <- if (method == "proportional") s / sum(s) else (s - min(s) + 0.01) / sum(s - min(s) + 0.01)
  names(w) <- names(score)
  w
}

#' Scores of blocks under several MCDA methods
#'
#' Runs the fuzzy methods on the same decision matrix and weights, converts the
#' scores into block weights and measures the agreement of the block rankings.
#'
#' @inheritParams fuzzy_topsis
#' @param methods Any of `"topsis"`, `"vikor"`, `"promethee"`, `"waspas"`.
#' @param vikor_v,waspas_lambda Parameters of VIKOR and WASPAS.
#' @param promethee A list of arguments passed to [fuzzy_promethee()].
#' @param normalization See [block_weights()].
#'
#' @return A list with the `results` of every method, the matrices `score`,
#'   `weight` and `rank` (blocks by methods) and the Spearman correlations of
#'   the block rankings in `agreement`.
#' @examples
#' x <- simulate_experts(seed = 1)
#' res <- mcdm_scores(fuzzy_matrix(x), rep(1 / 6, 6))
#' round(res$weight, 3)
#' @export
mcdm_scores <- function(fm, weights, type = NULL, methods = c("topsis", "vikor", "promethee", "waspas"),
                        reference = c("scale", "sample"), scale = c(1, 7), vikor_v = 0.5,
                        waspas_lambda = 0.5, promethee = list(), normalization = c("proportional", "shift")) {
  reference <- match.arg(reference)
  normalization <- match.arg(normalization)
  methods <- match.arg(methods, several.ok = TRUE)
  res <- list()
  for (m in methods) {
    res[[m]] <- switch(m,
      topsis = fuzzy_topsis(fm, weights, type, reference, scale),
      vikor = fuzzy_vikor(fm, weights, type, vikor_v, reference, scale),
      waspas = fuzzy_waspas(fm, weights, type, waspas_lambda, reference, scale),
      promethee = do.call(fuzzy_promethee, c(list(fm = fm, weights = weights, type = type, scale = scale), promethee))
    )
  }
  blocks <- dimnames(fm)[[1]]
  score <- sapply(res, function(r) r$score)
  rownames(score) <- blocks
  score <- matrix(score, nrow = length(blocks), dimnames = list(blocks, methods))
  weight <- apply(score, 2, function(s) block_weights(stats::setNames(s, blocks), normalization))
  weight <- matrix(weight, nrow = length(blocks), dimnames = list(blocks, methods))
  rk <- apply(score, 2, function(s) rank(-s, ties.method = "average"))
  rk <- matrix(rk, nrow = length(blocks), dimnames = list(blocks, methods))
  agreement <- if (length(methods) > 1) suppressWarnings(stats::cor(rk, method = "spearman")) else NULL
  list(results = res, score = score, weight = weight, rank = rk, agreement = agreement,
       reference = reference, normalization = normalization)
}

.check_fm <- function(fm, weights) {
  if (length(dim(fm)) != 3 || dim(fm)[3] != 3) stop("`fm` must be blocks x criteria x 3.", call. = FALSE)
  if (length(weights) != dim(fm)[2]) stop("`weights` needs one value per criterion.", call. = FALSE)
  if (anyNA(fm)) stop("`fm` contains missing values.", call. = FALSE)
  invisible(TRUE)
}
