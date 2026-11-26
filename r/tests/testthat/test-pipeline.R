test_that("the pipeline returns weights, scores and tiers", {
  x <- simulate_experts(seed = 101)
  s <- simulate_stakeholders(seed = 202)
  fit <- qmccm(x, s)
  expect_s3_class(fit, "qmccm")
  expect_equal(sum(fit$block_weights), 1)
  expect_equal(sum(fit$weights), 1)
  expect_equal(as.integer(table(factor(fit$tiers, levels = names(qsort_preset("sym7_32"))))),
               as.integer(qsort_preset("sym7_32")))
  fit2 <- qmccm(x, s, qmccm_control(criterion_mode = "geometric", primary = "vikor", operator = "additive"))
  expect_equal(sum(fit2$block_weights), 1)
  expect_true(all(fit$integration$score > 0))
})

test_that("the simulation is reproducible and valid", {
  a <- simulate_experts(seed = 5)
  b <- simulate_experts(seed = 5)
  expect_identical(a$rankings, b$rankings)
  expect_true(all(a$ratings >= 1 & a$ratings <= 7))
  s <- simulate_stakeholders(n = c(Novice = 3, Advanced = 2), seed = 1)
  expect_equal(nrow(s$ratings), 5)
})

test_that("sensitivity tools run", {
  x <- simulate_experts(seed = 15)
  fm <- fuzzy_matrix(x)
  w <- criterion_weights(x$criteria_ranks)$weights
  o <- oat_sensitivity(fm, w)
  expect_true(all(o$spearman <= 1))
  ra <- rank_acceptability(fm, w, n_draws = 100, seed = 1)
  expect_equal(unname(rowSums(ra$acceptability)), rep(1, 5))
  bt <- bootstrap_weights(x, n_boot = 20, seed = 1)
  expect_equal(nrow(bt$block_weights), 20)
  jk <- jackknife_weights(x)
  expect_equal(nrow(jk), 15)
})
