test_that("the linear map is inconsistent by construction and the geometric map is not", {
  r <- 1:6
  g <- bwm_vectors(r, map = "geometric")
  l <- bwm_vectors(r, map = "linear")
  expect_equal(bwm_consistency(g$best_to_others, g$others_to_worst, g$best, g$worst)$ratio, 0, tolerance = 1e-12)
  z <- blom_scores(r)
  t <- (max(z) - z) / (max(z) - min(z))
  expect_equal(bwm_consistency(l$best_to_others, l$others_to_worst, l$best, l$worst)$ratio, max(64 * t * (1 - t) / 72))
})

test_that("the linear model returns weights on the simplex", {
  bo <- c(a = 1, b = 2, c = 4, d = 8)
  ow <- c(a = 8, b = 4, c = 3, d = 1)
  s <- bwm_solve(bo, ow, "a", "d")
  expect_equal(sum(s$weights), 1)
  expect_true(all(s$weights >= 0))
  expect_gt(s$xi, 0)
})

test_that("rounded vectors stay on the comparison scale", {
  v <- bwm_vectors(c(4, 1, 3, 2), round = TRUE)
  expect_true(all(v$best_to_others %in% 1:9))
})
