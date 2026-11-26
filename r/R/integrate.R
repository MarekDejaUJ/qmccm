#' Position of items on the probability scale
#'
#' Averages the normal scores of every item over the respondents and maps the
#' mean through the standard normal distribution function, `D_i = pnorm(mean
#' z_i)`. The result lies in `(0, 1)`, preserves the order of the mean normal
#' scores and is the quantity that enters the multiplicative integration, which
#' therefore never multiplies a negative demand by a block weight.
#'
#' @param z A numeric matrix of normal scores with one row per respondent and
#'   one column per item.
#'
#' @return A named numeric vector.
#' @examples
#' item_position(matrix(c(-1, 0, 1, -0.5, 0.2, 0.3), nrow = 2, byrow = TRUE,
#'   dimnames = list(NULL, c("a", "b", "c"))))
#' @export
item_position <- function(z) {
  stats::pnorm(colMeans(as.matrix(z), na.rm = TRUE))
}

#' Integrate demand and strategy
#'
#' Combines the demand position `D_i` of every item with the strategic weight
#' `W_b(i)` of its block, and optionally with the expert position `E_i`.
#'
#' * `"multiplicative"`: `S_i = D_i * W_b(i)` or `S_i = D_i * E_i * W_b(i)`. All
#'   factors are positive, the score increases in each factor, a weak block
#'   dampens every item it contains, and the ranking is unchanged when any
#'   factor is multiplied by a positive constant.
#' * `"geometric"`: `S_i = D_i^alpha * (W_b(i) / max W)^(1 - alpha)`, or the
#'   three-factor analogue with `(1 - alpha) / 2` on the strategic and the expert
#'   factor. With `alpha = 1/2` the ranking equals the multiplicative one.
#' * `"additive"`: `S_i = alpha * D_i + (1 - alpha) * W_b(i) / max W`, with the
#'   block weight rescaled to `[0, 1]` so that the two terms are commensurate.
#'   A high demand compensates for a weak block.
#'
#' @param demand A named numeric vector of demand positions in `(0, 1)`.
#' @param block_weight A named numeric vector of block weights.
#' @param item_block A character vector with the block of every item, in the
#'   order of `demand`.
#' @param expert An optional named numeric vector of expert positions in
#'   `(0, 1)`.
#' @param operator `"multiplicative"`, `"geometric"` or `"additive"`.
#' @param alpha Weight of demand in the geometric and additive operators.
#'
#' @return A data frame with one row per item and the columns `item`, `block`,
#'   `demand`, `expert`, `block_weight`, `score` and `rank`.
#' @examples
#' integrate_priorities(c(a = 0.6, b = 0.4, c = 0.7), c(A = 0.7, B = 0.3), c("A", "A", "B"))
#' @export
integrate_priorities <- function(demand, block_weight, item_block, expert = NULL,
                                 operator = c("multiplicative", "geometric", "additive"), alpha = 0.5) {
  operator <- match.arg(operator)
  if (length(item_block) != length(demand)) stop("`item_block` needs one entry per item.", call. = FALSE)
  wb <- as.numeric(block_weight[item_block])
  if (anyNA(wb)) stop("`block_weight` lacks some blocks of `item_block`.", call. = FALSE)
  wr <- wb / max(block_weight)
  e <- if (is.null(expert)) NULL else as.numeric(expert[names(demand)])
  d <- as.numeric(demand)
  s <- switch(operator,
    multiplicative = if (is.null(e)) d * wb else d * e * wb,
    geometric = if (is.null(e)) d^alpha * wr^(1 - alpha) else d^alpha * (wr * e)^((1 - alpha) / 2),
    additive = if (is.null(e)) alpha * d + (1 - alpha) * wr else alpha * d + (1 - alpha) * (wr + e) / 2
  )
  data.frame(item = names(demand), block = item_block, demand = d,
             expert = if (is.null(e)) NA_real_ else e, block_weight = wb, score = s,
             rank = rank(-s, ties.method = "first"), stringsAsFactors = FALSE)
}

.qsort_store <- new.env(parent = emptyenv())
assign("sym7_32", c(`-3` = 2L, `-2` = 4L, `-1` = 6L, `0` = 8L, `1` = 6L, `2` = 4L, `3` = 2L), envir = .qsort_store)
assign("sym5_32", c(`-2` = 4L, `-1` = 8L, `0` = 8L, `1` = 8L, `2` = 4L), envir = .qsort_store)
assign("sym9_32", c(`-4` = 1L, `-3` = 2L, `-2` = 4L, `-1` = 6L, `0` = 6L, `1` = 6L, `2` = 4L, `3` = 2L, `4` = 1L), envir = .qsort_store)
assign("asym5_32", c(`-2` = 3L, `-1` = 6L, `0` = 10L, `1` = 8L, `2` = 5L), envir = .qsort_store)
assign("funnel_32", c(`-2` = 10L, `-1` = 8L, `0` = 6L, `1` = 4L, `2` = 4L), envir = .qsort_store)

#' Forced distributions of tiers
#'
#' A forced distribution fixes how many items every tier holds. It is declared
#' before the analysis as the allocation envelope of the decision. Five
#' distributions for 32 items ship with the package: `sym7_32`, `sym5_32`,
#' `sym9_32`, `asym5_32` and `funnel_32`.
#'
#' @param name Name of a registered distribution.
#' @param counts A named integer vector of tier sizes; the names are the tier
#'   levels.
#'
#' @return `qsort_preset()` returns the counts of a distribution,
#'   `qsort_presets()` the names of all distributions, and
#'   `register_qsort_preset()` the counts invisibly.
#' @examples
#' qsort_preset("sym7_32")
#' register_qsort_preset("flat5_10", c(`-2` = 2, `-1` = 2, `0` = 2, `1` = 2, `2` = 2))
#' @export
qsort_preset <- function(name) {
  if (!exists(name, envir = .qsort_store, inherits = FALSE)) {
    stop("Unknown distribution `", name, "`. Available: ", paste(qsort_presets(), collapse = ", "), call. = FALSE)
  }
  get(name, envir = .qsort_store)
}

#' @rdname qsort_preset
#' @export
qsort_presets <- function() sort(ls(envir = .qsort_store))

#' @rdname qsort_preset
#' @export
register_qsort_preset <- function(name, counts) {
  if (is.null(names(counts)) || anyNA(suppressWarnings(as.integer(names(counts))))) {
    stop("`counts` needs integer tier levels as names.", call. = FALSE)
  }
  counts <- stats::setNames(as.integer(counts), names(counts))
  assign(name, counts, envir = .qsort_store)
  invisible(counts)
}

#' Assign items to tiers
#'
#' Orders the items by score and fills the tiers of a forced distribution from
#' the highest level down. Ties in score are broken by the order of the items.
#'
#' @param scores A named numeric vector of item scores.
#' @param counts A named integer vector of tier sizes, see [qsort_preset()].
#'
#' @return A named integer vector of tier levels with the attribute `counts`.
#' @examples
#' s <- stats::setNames(seq(0.1, 3.2, by = 0.1), paste0("i", 1:32))
#' table(assign_tiers(s, qsort_preset("sym7_32")))
#' @export
assign_tiers <- function(scores, counts) {
  if (sum(counts) != length(scores)) {
    stop("The distribution holds ", sum(counts), " items but `scores` has ", length(scores), ".", call. = FALSE)
  }
  lev <- as.integer(names(counts))
  o <- order(lev, decreasing = TRUE)
  lev <- lev[o]
  cnt <- as.integer(counts)[o]
  ord <- order(-scores, seq_along(scores))
  tiers <- integer(length(scores))
  tiers[ord] <- rep(lev, cnt)
  names(tiers) <- names(scores)
  attr(tiers, "counts") <- counts
  tiers
}

#' Is a distribution symmetric
#'
#' @param counts A named integer vector of tier sizes.
#' @return `TRUE` when the counts read the same from both ends.
#' @export
is_symmetric_preset <- function(counts) {
  lev <- as.integer(names(counts))
  cnt <- as.integer(counts)[order(lev)]
  identical(cnt, rev(cnt)) && isTRUE(all.equal(sort(lev), -rev(sort(lev))))
}
