test_that("loadings and flags agree with qmethod", {
  skip_if_not_installed("qmethod")
  data("lipset", package = "qmethod", envir = environment())
  ds <- lipset[[1]]
  qm <- suppressWarnings(qmethod::qmethod(ds, nfactors = 3, rotation = "varimax", silent = TRUE))
  qf <- q_factor(t(as.matrix(ds)), nfactors = 3, n_parallel = 0)
  a <- abs(unclass(as.matrix(qm$loa)))
  b <- abs(qf$loadings)
  ord <- sapply(seq_len(3), function(k) which.max(abs(cor(a[, k], b))))
  expect_equal(unname(a), unname(b[, ord]), tolerance = 1e-3)
  expect_equal(unname(as.matrix(qm$flagged)), unname(qf$flags[, ord]))
})

test_that("parallel analysis retains the planted viewpoints", {
  x <- simulate_experts(n = c(P1 = 10, P2 = 10), separation = 3, seed = 7)
  qf <- q_factor(track_scores(x), blocks = x$design$items$block, n_parallel = 100, seed = 1)
  expect_gte(qf$nfactors, 2)
  expect_equal(adjusted_rand_index(qf$assignment, x$group), 1)
})

test_that("within-block factor arrays are within-block rankings", {
  x <- simulate_experts(seed = 8)
  qf <- q_factor(track_scores(x), nfactors = 2, blocks = x$design$items$block, n_parallel = 0)
  for (b in unique(x$design$items$block)) {
    idx <- x$design$items$block == b
    expect_equal(unname(sort(qf$arrays[idx, 1])), sort(blom_scores(seq_len(sum(idx)))))
  }
})
