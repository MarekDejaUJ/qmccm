test_that("multiplicative integration is positive and increasing in both factors", {
  d <- c(a = 0.2, b = 0.8, c = 0.5, d = 0.5)
  w <- c(X = 0.3, Y = 0.7)
  r <- integrate_priorities(d, w, c("X", "X", "Y", "X"))
  expect_true(all(r$score > 0))
  expect_gt(r$score[r$item == "c"], r$score[r$item == "d"])
  expect_gt(r$score[r$item == "b"], r$score[r$item == "d"])
})

test_that("the equally weighted geometric operator ranks as the product", {
  set.seed(1)
  d <- stats::setNames(runif(20), paste0("i", 1:20))
  w <- c(A = 0.1, B = 0.2, C = 0.3, D = 0.4)
  blk <- rep(c("A", "B", "C", "D"), 5)
  m <- integrate_priorities(d, w, blk, operator = "multiplicative")$rank
  g <- integrate_priorities(d, w, blk, operator = "geometric", alpha = 0.5)$rank
  expect_equal(m, g)
})

test_that("item positions lie in (0, 1)", {
  x <- simulate_experts(seed = 2)
  e <- item_position(track_scores(x))
  expect_true(all(e > 0 & e < 1))
})

test_that("tiers follow the forced distribution", {
  s <- stats::setNames(rnorm(32), paste0("i", 1:32))
  for (p in qsort_presets()) {
    t <- assign_tiers(s, qsort_preset(p))
    tab <- table(factor(t, levels = names(qsort_preset(p))))
    expect_equal(as.integer(tab), as.integer(qsort_preset(p)))
  }
  expect_true(is_symmetric_preset(qsort_preset("sym7_32")))
  expect_false(is_symmetric_preset(qsort_preset("asym5_32")))
})
