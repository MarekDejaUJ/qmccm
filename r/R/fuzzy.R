#' Triangular fuzzy numbers of ratings
#'
#' Represents a rating `x` on a bounded scale by the triangular fuzzy number
#' `(x - spread, x, x + spread)`, truncated at the scale bounds. On a seven-point
#' scale with `spread = 1` the rating 1 becomes `(1, 1, 2)` and 7 becomes
#' `(6, 7, 7)`.
#'
#' @param x A numeric vector, matrix or array of ratings.
#' @param scale The lowest and highest scale point.
#' @param spread Half-width of the triangle in scale units.
#'
#' @return An array with the dimensions of `x` and a last dimension of length
#'   three holding the vertices `l`, `m` and `u`.
#' @examples
#' likert_tfn(c(1, 4, 7))
#' @export
likert_tfn <- function(x, scale = c(1, 7), spread = 1) {
  a <- if (is.null(dim(x))) array(x, dim = length(x), dimnames = list(names(x))) else as.array(x)
  d <- dim(a)
  dn <- dimnames(a)
  if (is.null(dn)) dn <- rep(list(NULL), length(d))
  l <- pmax(a - spread, scale[1])
  u <- pmin(a + spread, scale[2])
  array(c(l, a, u), dim = c(d, 3), dimnames = c(dn, list(c("l", "m", "u"))))
}

#' Aggregate fuzzy evaluations of a panel
#'
#' Aggregates the triangular fuzzy evaluations of the respondents into one fuzzy
#' number per block and criterion. `method = "mean"` averages every vertex over
#' the respondents (Chen 2000); the spread of the result reflects the typical
#' uncertainty of a single judgement and does not depend on the size of the
#' panel. `method = "envelope"` takes the minimum lower vertex, the geometric
#' mean of the modal values and the maximum upper vertex; its spread grows with
#' the panel until it covers the whole scale.
#'
#' @param tfn An array of respondents by blocks by criteria by three vertices,
#'   as returned by [likert_tfn()].
#' @param method `"mean"` or `"envelope"`.
#'
#' @return An array of blocks by criteria by three vertices.
#' @export
aggregate_tfn <- function(tfn, method = c("mean", "envelope")) {
  method <- match.arg(method)
  if (length(dim(tfn)) != 4) stop("`tfn` must have four dimensions.", call. = FALSE)
  out <- array(NA_real_, dim = dim(tfn)[2:4], dimnames = dimnames(tfn)[2:4])
  for (b in seq_len(dim(tfn)[2])) {
    for (j in seq_len(dim(tfn)[3])) {
      v <- tfn[, b, j, , drop = TRUE]
      v <- v[stats::complete.cases(v), , drop = FALSE]
      if (nrow(v) == 0) next
      out[b, j, ] <- if (method == "mean") colMeans(v) else
        c(min(v[, 1]), exp(mean(log(v[, 2]))), max(v[, 3]))
    }
  }
  out
}

#' Defuzzify triangular fuzzy numbers
#'
#' @param fm An array whose last dimension holds the vertices `l`, `m`, `u`.
#' @param method `"gmir"` for the graded mean integration representation
#'   `(l + 4m + u) / 6` or `"centroid"` for `(l + m + u) / 3`.
#'
#' @return An array without the last dimension.
#' @examples
#' defuzzify(likert_tfn(c(1, 4, 7)))
#' @export
defuzzify <- function(fm, method = c("gmir", "centroid")) {
  method <- match.arg(method)
  d <- dim(fm)
  k <- length(d)
  wt <- if (method == "gmir") c(1, 4, 1) / 6 else c(1, 1, 1) / 3
  out <- apply(fm, seq_len(k - 1), function(v) sum(v * wt))
  if (k == 2) out <- as.numeric(out)
  out
}

#' Fuzzy decision matrix of an expert panel
#'
#' Converts the block ratings of the experts into triangular fuzzy numbers and
#' aggregates them.
#'
#' @param experts A `qmccm_experts` object.
#' @param aggregation `"mean"` or `"envelope"`, see [aggregate_tfn()].
#' @param spread Half-width of the rating triangles.
#' @param subset Optional logical or index vector selecting experts.
#'
#' @return An array of blocks by criteria by three vertices.
#' @examples
#' x <- simulate_experts(seed = 1)
#' fm <- fuzzy_matrix(x)
#' round(fm[, , "m"], 2)
#' @export
fuzzy_matrix <- function(experts, aggregation = c("mean", "envelope"), spread = 1, subset = NULL) {
  aggregation <- match.arg(aggregation)
  r <- experts$ratings
  if (!is.null(subset)) r <- r[subset, , , drop = FALSE]
  aggregate_tfn(likert_tfn(r, experts$design$scale, spread), aggregation)
}
