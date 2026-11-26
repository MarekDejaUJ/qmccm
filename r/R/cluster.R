#' Fuzzy c-means clustering of respondents
#'
#' Minimizes `sum_r sum_c u_rc^m ||x_r - mu_c||^2` subject to memberships in
#' `[0, 1]` that sum to one over clusters (Dunn 1973; Bezdek, Ehrlich and Full
#' 1984) by alternating the membership and centroid updates from several random
#' starts and keeping the start with the smallest objective. Clusters are
#' numbered by decreasing size of their hard assignment.
#'
#' @param x A numeric matrix with one row per respondent.
#' @param k Number of clusters.
#' @param m Fuzzifier, greater than one.
#' @param n_start Number of random starts.
#' @param max_iter Maximum number of iterations per start.
#' @param tol Convergence tolerance on the memberships.
#' @param init Optional starting membership matrix; overrides `n_start`.
#' @param seed Optional seed.
#'
#' @return A list with the `membership` matrix, `centers`, `objective`, hard
#'   `cluster` labels, normalized membership `entropy` and the
#'   `partition_coefficient`.
#' @examples
#' x <- simulate_experts(seed = 3)
#' fc <- fuzzy_cmeans(track_scores(x), k = 3, seed = 1)
#' table(fc$cluster)
#' @export
fuzzy_cmeans <- function(x, k, m = 2, n_start = 50, max_iter = 1000, tol = 1e-9, init = NULL, seed = NULL) {
  x <- as.matrix(x)
  n <- nrow(x)
  if (m <= 1) stop("`m` must exceed 1.", call. = FALSE)
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
    on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()))
    set.seed(seed)
  }
  starts <- if (!is.null(init)) list(as.matrix(init)) else lapply(seq_len(n_start), function(i) {
    u <- matrix(stats::runif(n * k), n, k)
    u / rowSums(u)
  })
  best <- NULL
  for (u in starts) {
    fit <- .fcm_run(x, u, m, max_iter, tol)
    if (is.null(best) || fit$objective < best$objective - 1e-12) best <- fit
  }
  u <- best$membership
  hard <- apply(u, 1, which.max)
  size <- tabulate(hard, k)
  first <- vapply(seq_len(k), function(c) if (any(hard == c)) min(which(hard == c)) else n + c, numeric(1))
  ord <- order(-size, first)
  u <- u[, ord, drop = FALSE]
  centers <- best$centers[ord, , drop = FALSE]
  colnames(u) <- paste0("C", seq_len(k))
  rownames(u) <- rownames(x)
  rownames(centers) <- colnames(u)
  list(membership = u, centers = centers, objective = best$objective, iterations = best$iterations,
       cluster = stats::setNames(colnames(u)[apply(u, 1, which.max)], rownames(x)),
       entropy = membership_entropy(u), partition_coefficient = mean(rowSums(u^2)), m = m)
}

.fcm_run <- function(x, u, m, max_iter, tol) {
  k <- ncol(u)
  it <- 0
  repeat {
    it <- it + 1
    um <- u^m
    centers <- crossprod(um, x) / colSums(um)
    d2 <- vapply(seq_len(k), function(c) rowSums(sweep(x, 2, centers[c, ], "-")^2), numeric(nrow(x)))
    d2 <- matrix(d2, nrow = nrow(x))
    unew <- matrix(0, nrow(x), k)
    zero <- d2 < 1e-300
    for (r in seq_len(nrow(x))) {
      if (any(zero[r, ])) {
        unew[r, zero[r, ]] <- 1 / sum(zero[r, ])
      } else {
        inv <- d2[r, ]^(-1 / (m - 1))
        unew[r, ] <- inv / sum(inv)
      }
    }
    delta <- max(abs(unew - u))
    u <- unew
    if (delta < tol || it >= max_iter) break
  }
  um <- u^m
  centers <- crossprod(um, x) / colSums(um)
  d2 <- vapply(seq_len(k), function(c) rowSums(sweep(x, 2, centers[c, ], "-")^2), numeric(nrow(x)))
  list(membership = u, centers = centers, objective = sum(um * matrix(d2, nrow = nrow(x))), iterations = it)
}

#' Normalized membership entropy
#'
#' Computes `H_r = -sum_c u_rc log(u_rc) / log(k)` for every row of a membership
#' matrix, with `0 log 0 = 0`. Values near one mark respondents whose membership
#' is spread over the clusters and values near zero mark clear exemplars.
#'
#' @param u A membership matrix with rows summing to one.
#' @return A numeric vector.
#' @examples
#' membership_entropy(rbind(c(1, 0, 0), c(1 / 3, 1 / 3, 1 / 3)))
#' @export
membership_entropy <- function(u) {
  u <- as.matrix(u)
  h <- -rowSums(ifelse(u > 0, u * log(u), 0)) / log(ncol(u))
  stats::setNames(h, rownames(u))
}

#' k-means clustering of respondents
#'
#' Runs [stats::kmeans()] with several starts and numbers the clusters by
#' decreasing size.
#'
#' @inheritParams fuzzy_cmeans
#' @return A named character vector of cluster labels.
#' @export
kmeans_clusters <- function(x, k, n_start = 50, seed = NULL) {
  x <- as.matrix(x)
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
    on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()))
    set.seed(seed)
  }
  km <- stats::kmeans(x, centers = k, nstart = n_start, iter.max = 100)
  size <- tabulate(km$cluster, k)
  first <- vapply(seq_len(k), function(c) min(which(km$cluster == c)), numeric(1))
  ord <- order(-size, first)
  lab <- match(km$cluster, ord)
  stats::setNames(paste0("K", lab), rownames(x))
}

#' Agreement of two partitions
#'
#' `adjusted_rand_index()` computes the adjusted Rand index of Hubert and Arabie
#' (1985), which is zero in expectation for independent random partitions with
#' fixed cluster sizes and one for identical partitions. `rand_index()` computes
#' the unadjusted index of Rand (1971). Respondents with a missing label in
#' either partition are left out.
#'
#' @param a,b Vectors of cluster labels of equal length.
#' @return A number.
#' @examples
#' adjusted_rand_index(c(1, 1, 2, 2, 3, 3), c("a", "a", "b", "b", "c", "c"))
#' @export
adjusted_rand_index <- function(a, b) {
  ok <- !is.na(a) & !is.na(b)
  tab <- table(a[ok], b[ok])
  n <- sum(tab)
  if (n < 2) return(NA_real_)
  sc <- sum(choose(tab, 2))
  ra <- sum(choose(rowSums(tab), 2))
  cb <- sum(choose(colSums(tab), 2))
  expected <- ra * cb / choose(n, 2)
  maxi <- (ra + cb) / 2
  if (abs(maxi - expected) < 1e-12) return(if (abs(sc - expected) < 1e-12) 1 else 0)
  (sc - expected) / (maxi - expected)
}

#' @rdname adjusted_rand_index
#' @export
rand_index <- function(a, b) {
  ok <- !is.na(a) & !is.na(b)
  tab <- table(a[ok], b[ok])
  n <- sum(tab)
  if (n < 2) return(NA_real_)
  same_both <- sum(choose(tab, 2))
  same_a <- sum(choose(rowSums(tab), 2))
  same_b <- sum(choose(colSums(tab), 2))
  (choose(n, 2) + 2 * same_both - same_a - same_b) / choose(n, 2)
}
