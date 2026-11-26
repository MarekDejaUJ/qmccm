test_that("the adjusted Rand index has its known values", {
  expect_equal(adjusted_rand_index(c(1, 1, 2, 2), c("x", "x", "y", "y")), 1)
  expect_equal(adjusted_rand_index(c(1, 1, 1, 2, 2, 2), c(1, 1, 2, 2, 3, 3)), 0.8 / 3.3)
  expect_equal(rand_index(c(1, 1, 1, 2, 2, 2), c(1, 1, 2, 2, 3, 3)), (15 + 4 - 6 - 3) / 15)
})

test_that("fuzzy memberships sum to one and entropy is bounded", {
  set.seed(3)
  x <- rbind(matrix(rnorm(40, 0), 20), matrix(rnorm(40, 6), 20))
  fc <- fuzzy_cmeans(x, 2, n_start = 5, seed = 1)
  expect_equal(unname(rowSums(fc$membership)), rep(1, 40))
  expect_true(all(fc$entropy >= 0 & fc$entropy <= 1))
  expect_equal(adjusted_rand_index(fc$cluster, rep(1:2, each = 20)), 1)
  expect_equal(unname(membership_entropy(rbind(c(1 / 3, 1 / 3, 1 / 3)))), 1)
})
