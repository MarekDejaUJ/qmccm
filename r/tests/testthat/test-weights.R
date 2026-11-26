test_that("null-anchored Blom weights have their closed-form values", {
  for (J in 3:9) {
    w <- rank_weights(seq_len(J), "blom")
    expect_equal(sum(w), 1)
    expect_equal(w[1], 2 / (J + 1))
    expect_true(all(w > 0))
    expect_true(all(diff(w) < 0))
    z0 <- blom_scores(seq_len(J + 1))[J + 1]
    expect_equal(w, (1 + blom_scores(c(seq_len(J), J + 1))[seq_len(J)] / abs(z0)) / (J + 1))
  }
  expect_equal(rank_weights(1:6, "blom")[4], 1 / 7)
})

test_that("surrogate weights match their definitions", {
  expect_equal(rank_weights(1:4, "rank_sum"), c(4, 3, 2, 1) / 10)
  expect_equal(rank_weights(1:4, "roc"), c(25, 13, 7, 3) / 48)
  rr <- 1 / (1:4)
  expect_equal(rank_weights(1:4, "rank_reciprocal"), rr / sum(rr))
  expect_equal(rank_weights(c(1, 2.5, 2.5, 4), "rank_sum"), c(4, 2.5, 2.5, 1) / 10)
})

test_that("geometric weights have the anchor as best-to-worst ratio", {
  w <- rank_weights(c(3, 1, 6, 2, 5, 4), "geometric", anchor = 9)
  expect_equal(max(w) / min(w), 9)
  expect_equal(which.max(w), 2)
  expect_equal(rank_weights(c(1, 1.5, 1.5)[c(2, 3, 1)] * 0 + 2, "geometric"), rep(1 / 3, 3))
})

test_that("geometric weights solve the Best-Worst Method exactly", {
  r <- c(CR1 = 2, CR2 = 5, CR3 = 1, CR4 = 6, CR5 = 3, CR6 = 4)
  v <- bwm_vectors(r)
  s <- bwm_solve(v$best_to_others, v$others_to_worst, v$best, v$worst)
  expect_lt(s$xi, 1e-8)
  expect_equal(s$weights, rank_weights(r, "geometric"), tolerance = 1e-7)
  expect_equal(unname(v$best_to_others * v$others_to_worst), rep(9, 6))
})

test_that("group aggregation follows the scale type", {
  R <- rbind(c(1, 2, 3), c(2, 1, 3), c(1, 3, 2))
  cw <- criterion_weights(R, "geometric")
  g <- exp(colMeans(log(cw$individual)))
  expect_equal(unname(cw$weights), unname(g / sum(g)))
  cb <- criterion_weights(R, "blom")
  expect_equal(unname(cb$weights), unname(colMeans(cb$individual)))
})

test_that("Kendall's W is one for identical rankings and has the tie correction", {
  expect_equal(kendall_w(rbind(1:5, 1:5, 1:5))$W, 1)
  R <- rbind(c(1, 2, 3, 4), c(4, 3, 2, 1))
  expect_equal(kendall_w(R)$W, 0)
  Rt <- rbind(c(1, 2.5, 2.5, 4), c(1, 2, 3, 4))
  S <- sum((colSums(Rt) - 2 * 5 / 2)^2)
  expect_equal(kendall_w(Rt)$W, 12 * S / (4 * 60 - 2 * 6))
})

test_that("objective weights are normalised and respect direction", {
  x <- matrix(c(5, 6, 3, 4, 7, 2, 6, 5, 4), 3)
  for (m in c("entropy", "critic", "merec", "sd", "variance", "gini", "angle", "equal")) {
    w <- objective_weights(x, m)
    expect_equal(sum(w), 1)
    expect_true(all(w >= 0))
  }
  expect_equal(objective_weights(matrix(c(1, 1, 1, 2, 3, 4), 3), "entropy")[1], 0)
})

test_that("combined weights multiply and renormalise", {
  expect_equal(combine_weights(c(0.5, 0.5), c(0.2, 0.8)), c(0.2, 0.8))
})

test_that("per-expert anchors give each expert the stated best-to-worst ratio", {
  x <- simulate_experts(seed = 3)
  R <- x$criteria_ranks
  a <- rep(c(9, 5, 7), length.out = nrow(R))
  cw <- criterion_weights(R, "geometric", anchor = a)
  for (i in seq_len(nrow(R))) {
    expect_equal(unname(cw$individual[i, ]), unname(rank_weights(R[i, ], "geometric", anchor = a[i])))
    expect_equal(max(cw$individual[i, ]) / min(cw$individual[i, ]), a[i])
  }
  expect_equal(criterion_weights(R, "geometric", anchor = 9)$weights,
               criterion_weights(R, "geometric", anchor = rep(9, nrow(R)))$weights)
  expect_error(criterion_weights(R, "geometric", anchor = c(9, 7)), "one value per expert")
})
