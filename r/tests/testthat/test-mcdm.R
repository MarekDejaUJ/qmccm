fm_of <- function(m) {
  likert_tfn(m)[, , , drop = FALSE]
}

test_that("anchored TOPSIS scores do not depend on the other blocks", {
  m <- rbind(A = c(4, 5, 3), B = c(6, 6, 5), C = c(2, 3, 4))
  fm <- array(likert_tfn(m), c(3, 3, 3), dimnames = list(rownames(m), paste0("C", 1:3), c("l", "m", "u")))
  w <- c(0.5, 0.3, 0.2)
  s1 <- fuzzy_topsis(fm, w)$score
  fm2 <- fm[1:2, , , drop = FALSE]
  s2 <- fuzzy_topsis(fm2, w)$score
  expect_equal(s1[1:2], s2)
  ss1 <- fuzzy_topsis(fm, w, reference = "sample")$score
  ss2 <- fuzzy_topsis(fm2, w, reference = "sample")$score
  expect_false(isTRUE(all.equal(ss1[1:2], ss2)))
})

test_that("a block at the top of the scale is closest to the ideal", {
  m <- rbind(A = c(7, 7, 7), B = c(5, 6, 6), C = c(1, 1, 1))
  fm <- array(likert_tfn(m), c(3, 3, 3), dimnames = list(rownames(m), paste0("C", 1:3), c("l", "m", "u")))
  for (f in list(fuzzy_topsis, fuzzy_waspas)) {
    s <- f(fm, rep(1 / 3, 3))$score
    expect_equal(which.max(s), 1)
    expect_equal(which.min(s), 3)
  }
  v <- fuzzy_vikor(fm, rep(1 / 3, 3))
  expect_true(all(v$Q >= 0 & v$Q <= 1))
  expect_equal(which.max(v$score), 1)
})

test_that("PROMETHEE net flows sum to zero and lie in [-1, 1]", {
  x <- simulate_experts(seed = 4)
  fm <- fuzzy_matrix(x)
  p <- fuzzy_promethee(fm, rep(1 / 6, 6))
  expect_equal(sum(p$phi_net), 0, tolerance = 1e-12)
  expect_true(all(abs(p$phi_net) <= 1))
})

test_that("WASPAS with lambda one equals the weighted sum model", {
  x <- simulate_experts(seed = 5)
  fm <- fuzzy_matrix(x)
  r <- fuzzy_waspas(fm, rep(1 / 6, 6), lambda = 1)
  expect_equal(r$score, r$wsm)
})

test_that("proportional block weights keep the ratios of the scores", {
  s <- c(A = 0.4, B = 0.6, C = 0.5)
  w <- block_weights(s)
  expect_equal(w[["B"]] / w[["A"]], 1.5)
  ws <- block_weights(s, "shift")
  expect_equal(ws[["A"]], 0.01 / sum(s - 0.4 + 0.01))
})

test_that("mean aggregation does not widen with the panel and the envelope does", {
  x <- simulate_experts(n = c(P1 = 20, P2 = 20, P3 = 20), seed = 6)
  me <- fuzzy_matrix(x, "mean")
  en <- fuzzy_matrix(x, "envelope")
  expect_lt(mean(me[, , "u"] - me[, , "l"]), 2.01)
  expect_gt(mean(en[, , "u"] - en[, , "l"]), 4)
})
