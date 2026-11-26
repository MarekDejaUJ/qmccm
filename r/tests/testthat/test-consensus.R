test_that("dominance equals the Gao-Soranzo index for balanced levels", {
  set.seed(11)
  scores <- matrix(sample(c(-2, -1, -1, 0, 0, 0, 1, 1, 2, 0, 0, 0)), nrow = 1)
  v <- data.frame(a = rep(c("x", "y"), 6), b = rep(c("p", "q", "r"), each = 4))
  qd <- q_dominance(scores, v)
  gs <- sapply(v, function(f) {
    s <- tapply(scores[1, ], f, sum)
    nl <- length(scores) / nlevels(factor(f))
    (max(s) - min(s)) / (2 * sum(sort(scores[1, ], decreasing = TRUE)[seq_len(nl)]))
  })
  expect_equal(unname(qd$WD[1, ]), unname(gs))
})

test_that("the rank-ordered logit recovers planted preferences", {
  set.seed(12)
  items <- data.frame(level = rep(c("low", "high"), 6), block = rep(c("A", "B", "C"), each = 4))
  beta <- -1
  R <- t(replicate(400, {
    u <- ifelse(items$level == "low", beta, 0) - log(-log(runif(12)))
    unlist(lapply(split(seq_len(12), items$block), function(i) rank(-u[i])))
  }))
  fit <- rank_ordered_logit(R, items$block, items["level"])
  expect_equal(fit$coef$estimate, beta, tolerance = 0.15)
  expect_lt(fit$tests$p_value, 1e-6)
})

test_that("the split-plot analysis matches aov with an error stratum", {
  set.seed(13)
  y <- matrix(rnorm(40, rep(c(0, 0.5, 1, 1.5), each = 10)), 10)
  g <- rep(c("a", "b"), each = 5)
  sp <- split_plot_anova(y, g)
  long <- data.frame(y = as.vector(y), s = factor(rep(1:10, 4)), w = factor(rep(1:4, each = 10)), g = factor(rep(g, 4)))
  av <- summary(aov(y ~ w * g + Error(s / w), data = long))
  within <- av[["Error: s:w"]][[1]]
  expect_equal(sp$F[sp$effect == "within"], within[["F value"]][1], tolerance = 1e-8)
  expect_equal(sp$F[sp$effect == "within:group"], within[["F value"]][2], tolerance = 1e-8)
  expect_equal(sp$F[sp$effect == "group"], av[["Error: s"]][[1]][["F value"]][1], tolerance = 1e-8)
})

test_that("the Gao-Soranzo protocol returns all analyses", {
  x <- simulate_experts(n = c(P1 = 8, P2 = 8), separation = 2, seed = 14)
  gs <- gao_soranzo(x, n_parallel = 50, seed = 1)
  expect_s3_class(gs, "qmccm_gao_soranzo")
  expect_true(all(c(1, 2, 4, 5) %in% gs$summary$analysis))
})
