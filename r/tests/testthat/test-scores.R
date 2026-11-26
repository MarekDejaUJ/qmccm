test_that("Blom scores follow the plotting-position formula", {
  z <- blom_scores(1:6)
  expect_equal(z, qnorm(((6 + 1 - 1:6) - 3 / 8) / (6 + 1 / 4)))
  expect_equal(sum(z), 0, tolerance = 1e-12)
  expect_equal(z, -rev(z))
})

test_that("tied ranks receive the mean score of the positions they occupy", {
  z <- blom_scores(c(1, 2.5, 2.5, 4))
  full <- blom_scores(1:4)
  expect_equal(z[2], mean(full[2:3]))
  expect_equal(z[2], z[3])
  expect_equal(sum(z), 0, tolerance = 1e-12)
})

test_that("other plotting positions are available", {
  expect_equal(blom_scores(1:3, alpha = 0), qnorm(c(3, 2, 1) / 4))
  expect_equal(blom_scores(1:4, alpha = 0.5), qnorm((c(4, 3, 2, 1) - 0.5) / 4))
})

test_that("invalid rankings are rejected", {
  expect_error(blom_scores(c(1, 1, 2)))
  expect_error(blom_scores(c(1, 2, 5)))
})

test_that("ratings become average ranks within blocks", {
  r <- ratings_to_ranks(matrix(c(7, 5, 5, 2, 1, 6), nrow = 1), blocks = c("a", "a", "a", "b", "b", "b"))
  expect_equal(as.numeric(r), c(1, 2.5, 2.5, 2, 3, 1))
})

test_that("normal scores of a design sum to zero within every block", {
  x <- simulate_experts(seed = 9)
  z <- track_scores(x)
  for (b in unique(x$design$items$block)) {
    expect_equal(unname(rowSums(z[, x$design$items$block == b])), rep(0, nrow(z)), tolerance = 1e-12)
  }
})
