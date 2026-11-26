#' Simulate an expert panel
#'
#' Generates expert data from the hierarchical latent-utility model of the
#' package. For expert `i` of archetype `p(i)` and item `j` in block `b(j)`,
#' `u_ij = s * (mu_p(i)j - 4) + alpha_i + beta_i,b(j) + gamma_j + epsilon_ij`,
#' with archetype baselines `mu` on the seven-point scale, separation `s`,
#' expert shifts `alpha_i ~ N(0, sd_person)`, expert-specific block shifts
#' `beta ~ N(0, sd_block)`, item displacements `gamma_j ~ N(0, sd_item)` shared
#' by all experts of the panel, and noise `epsilon ~ N(0, sd_noise)`. Rankings
#' within blocks order the utilities, so expert and block shifts leave them
#' unchanged; the global rankings order all utilities at once. Criterion ranks
#' order the mean of the archetype rating baseline of every criterion plus
#' `N(0, sd_criteria)` noise. Block ratings are
#' `round(4 + rating_separation * (mu^M_p(i)bk - 4) + N(0, sd_rating))`, clamped
#' to the scale.
#'
#' @param n A named integer vector with the number of experts of every
#'   archetype. The archetypes of [demo_design()] are `P1`, `P2` and `P3`.
#' @param separation Multiplier of the archetype signal of the item utilities.
#' @param rating_separation Multiplier of the archetype signal of the block
#'   ratings.
#' @param sd_person,sd_block,sd_item,sd_noise Standard deviations of the
#'   utility components.
#' @param sd_rating Standard deviation of the rating noise.
#' @param sd_criteria Standard deviation of the criterion utility noise.
#' @param design A [qmccm_design()] object.
#' @param item_baseline Optional matrix of archetypes by items with utility
#'   baselines on the rating scale; defaults to the baselines of the
#'   demonstration design.
#' @param rating_baseline Optional named list of blocks-by-criteria baseline
#'   matrices, one per archetype.
#' @param seed Optional seed.
#'
#' @return A `qmccm_experts` object whose `group` holds the archetypes, with the
#'   additional components `utility` and `global_rankings`.
#' @examples
#' x <- simulate_experts(seed = 1)
#' x
#' table(x$group)
#' @export
simulate_experts <- function(n = c(P1 = 5, P2 = 5, P3 = 5), separation = 1, rating_separation = 1,
                             sd_person = 0.4, sd_block = 0.6, sd_item = 0.5, sd_noise = 0.7,
                             sd_rating = 0.9, sd_criteria = 0.25, design = demo_design(),
                             item_baseline = NULL, rating_baseline = NULL, seed = NULL) {
  base <- .demo_baselines()
  ib <- item_baseline %||% base$item
  rb <- rating_baseline %||% base$rating
  if (!all(names(n) %in% rownames(ib)) || !all(names(n) %in% names(rb))) {
    stop("Every archetype in `n` needs an item and a rating baseline.", call. = FALSE)
  }
  .with_seed(seed, {
    items <- design$items
    blocks <- design$blocks$id
    crit <- design$criteria$id
    lo <- design$scale[1]
    hi <- design$scale[2]
    mid <- (lo + hi) / 2
    prof <- sample(rep(names(n), n))
    N <- length(prof)
    m <- nrow(items)
    gamma <- stats::rnorm(m, 0, sd_item)
    U <- matrix(NA_real_, N, m, dimnames = list(paste0("R", seq_len(N)), items$id))
    CR <- matrix(NA_real_, N, length(crit), dimnames = list(rownames(U), crit))
    RT <- array(NA_real_, c(N, length(blocks), length(crit)), dimnames = list(rownames(U), blocks, crit))
    for (i in seq_len(N)) {
      p <- prof[i]
      bshift <- stats::setNames(stats::rnorm(length(blocks), 0, sd_block), blocks)
      U[i, ] <- separation * (ib[p, items$id] - mid) + stats::rnorm(1, 0, sd_person) +
        bshift[items$block] + gamma + stats::rnorm(m, 0, sd_noise)
      cu <- colMeans(rb[[p]]) + stats::rnorm(length(crit), 0, sd_criteria)
      CR[i, ] <- rank(-cu, ties.method = "first")
      mu <- mid + rating_separation * (rb[[p]] - mid)
      RT[i, , ] <- pmin(pmax(round(mu + stats::rnorm(length(mu), 0, sd_rating)), lo), hi)
    }
    RK <- U
    for (b in blocks) {
      idx <- which(items$block == b)
      RK[, idx] <- t(apply(U[, idx, drop = FALSE], 1, function(v) rank(-v, ties.method = "first")))
    }
    GR <- t(apply(U, 1, function(v) rank(-v, ties.method = "first")))
    dimnames(GR) <- dimnames(U)
    out <- expert_data(RK, CR, RT, design, group = prof)
    out$utility <- U
    out$global_rankings <- GR
    out
  })
}

#' Simulate a stakeholder sample
#'
#' Generates item ratings from
#' `x_ij = round(mu_p(i)j + alpha_i + beta_i,b(j) + gamma_j + epsilon_ij)`,
#' clamped to the scale, where the demand baselines `mu` of the archetypes of
#' the demonstration design describe novice, intermediate and advanced
#' learners.
#'
#' @param n A named integer vector with the number of stakeholders of every
#'   archetype: `Novice`, `Intermediate` and `Advanced` for the demonstration
#'   design.
#' @param baseline Optional matrix of archetypes by items with demand
#'   baselines.
#' @inheritParams simulate_experts
#'
#' @return A `qmccm_stakeholders` object whose `group` holds the archetypes.
#' @examples
#' s <- simulate_stakeholders(seed = 1)
#' s
#' @export
simulate_stakeholders <- function(n = c(Novice = 35, Intermediate = 28, Advanced = 17), sd_person = 0.6,
                                  sd_block = 0.7, sd_item = 0.5, sd_noise = 0.8, design = demo_design(),
                                  baseline = NULL, seed = NULL) {
  bl <- baseline %||% .demo_baselines()$demand
  if (!all(names(n) %in% rownames(bl))) stop("Every archetype in `n` needs a baseline.", call. = FALSE)
  .with_seed(seed, {
    items <- design$items
    blocks <- design$blocks$id
    prof <- sample(rep(names(n), n))
    N <- length(prof)
    m <- nrow(items)
    gamma <- stats::rnorm(m, 0, sd_item)
    X <- matrix(NA_real_, N, m, dimnames = list(paste0("S", seq_len(N)), items$id))
    for (i in seq_len(N)) {
      bshift <- stats::setNames(stats::rnorm(length(blocks), 0, sd_block), blocks)
      v <- bl[prof[i], items$id] + stats::rnorm(1, 0, sd_person) + bshift[items$block] + gamma +
        stats::rnorm(m, 0, sd_noise)
      X[i, ] <- pmin(pmax(round(v), design$scale[1]), design$scale[2])
    }
    stakeholder_data(X, design, group = prof)
  })
}

.with_seed <- function(seed, code) {
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) get(".Random.seed", envir = globalenv()) else NULL
    on.exit(if (is.null(old)) {
      if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
    } else assign(".Random.seed", old, envir = globalenv()))
    set.seed(seed)
  }
  code
}

.demo_baselines <- function() {
  ids <- demo_design()$items$id
  item <- rbind(
    P1 = c(4, 4, 5, 4, 5, 5, 6, 6, 5, 6, 7, 6, 4, 4, 5, 5, 5, 5, 5, 5, 6, 6, 6, 5, 6, 6, 6, 7, 6, 5, 6, 5),
    P2 = c(5, 5, 4, 3, 4, 5, 5, 5, 5, 4, 5, 4, 6, 7, 6, 7, 4, 4, 7, 7, 6, 6, 5, 7, 3, 3, 3, 4, 4, 4, 5, 5),
    P3 = c(4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 5, 5, 5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 6, 7, 6, 7, 7, 7, 6, 6, 6)
  )
  colnames(item) <- ids
  mk <- function(v) matrix(v, nrow = 5, byrow = TRUE,
                           dimnames = list(c("A", "B", "C", "D", "E"), paste0("CR", 1:6)))
  rating <- list(
    P1 = mk(c(4, 3, 3, 5, 5, 4, 7, 5, 5, 6, 5, 6, 5, 4, 4, 5, 4, 5, 5, 5, 5, 6, 4, 6, 6, 4, 6, 5, 3, 5)),
    P2 = mk(c(5, 3, 2, 4, 6, 5, 5, 4, 4, 5, 5, 6, 7, 5, 4, 5, 5, 7, 7, 6, 5, 6, 4, 7, 3, 3, 6, 4, 3, 3)),
    P3 = mk(c(4, 4, 2, 5, 6, 4, 5, 5, 4, 6, 5, 5, 5, 4, 4, 4, 4, 5, 7, 6, 5, 7, 4, 6, 7, 5, 6, 6, 3, 6))
  )
  demand <- rbind(
    Novice = c(7, 6, 6, 5, 6, 5, 6, 6, 6, 5, 5, 5, 4, 4, 3, 4, 3, 3, 4, 4, 3, 3, 3, 3, 3, 3, 2, 3, 2, 2, 3, 3),
    Intermediate = c(4, 5, 5, 4, 5, 5, 5, 5, 5, 5, 6, 5, 5, 5, 5, 5, 4, 4, 6, 6, 5, 5, 5, 5, 4, 4, 4, 5, 5, 4, 5, 5),
    Advanced = c(3, 3, 3, 3, 3, 4, 3, 3, 4, 5, 5, 4, 5, 4, 5, 5, 6, 6, 6, 5, 6, 6, 6, 5, 7, 6, 7, 7, 7, 6, 6, 6)
  )
  colnames(demand) <- ids
  list(item = item, rating = rating, demand = demand)
}
