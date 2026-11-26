reference_weights <- function(x, idx, anchor) {
  w <- criterion_weights(x$criteria_ranks[idx, , drop = FALSE], "geometric", anchor)$weights
  fm <- fuzzy_matrix(x, subset = idx)
  list(criteria = w, blocks = mcdm_scores(fm, w, x$design$criteria$type, "topsis")$weight[, 1])
}

test_that("bootstrap resamples keep the stated anchor of every drawn expert", {
  x <- simulate_experts(seed = 3)
  a <- rep(c(2, 9, 5), each = 5)
  b <- bootstrap_weights(x, qmccm_control(criterion_mode = "geometric", anchor = a), n_boot = 3, seed = 11)
  set.seed(11)
  for (r in 1:3) {
    idx <- sample.int(15, 15, replace = TRUE)
    ref <- reference_weights(x, idx, a[idx])
    expect_equal(unname(b$criterion_weights[r, ]), unname(ref$criteria))
    expect_equal(unname(b$block_weights[r, ]), unname(ref$blocks))
  }
})

test_that("jackknife and subgroup weights run with one anchor per expert", {
  x <- simulate_experts(seed = 3)
  a <- rep(c(2, 9, 5), each = 5)
  ctl <- qmccm_control(criterion_mode = "geometric", anchor = a)
  full <- reference_weights(x, 1:15, a)$blocks
  jk <- jackknife_weights(x, ctl)
  expect_equal(nrow(jk), 15)
  for (i in c(1, 8, 15)) {
    keep <- setdiff(1:15, i)
    expect_equal(jk$max_change[i], max(abs(reference_weights(x, keep, a[keep])$blocks - full)))
  }
  sg <- subgroup_weights(x, x$group, ctl)
  for (g in unique(x$group)) {
    sel <- which(x$group == g)
    ref <- reference_weights(x, sel, a[sel])
    expect_equal(unname(sg$criterion_weights[g, ]), unname(ref$criteria))
    expect_equal(unname(sg$weights[g, ]), unname(ref$blocks))
  }
})

test_that("a panel anchor gives the resampling results of a fixed anchor", {
  x <- simulate_experts(seed = 4)
  b <- bootstrap_weights(x, qmccm_control(criterion_mode = "geometric", anchor = 7), n_boot = 2, seed = 5)
  set.seed(5)
  idx <- sample.int(15, 15, replace = TRUE)
  expect_equal(unname(b$criterion_weights[1, ]), unname(reference_weights(x, idx, 7)$criteria))
  sg <- subgroup_weights(x, x$group, qmccm_control(criterion_mode = "geometric", anchor = 7))
  sel <- which(x$group == "P1")
  expect_equal(unname(sg$weights["P1", ]), unname(reference_weights(x, sel, 7)$blocks))
})

test_that("anchors and groups of the wrong length stop with an error", {
  x <- simulate_experts(seed = 3)
  ctl <- qmccm_control(criterion_mode = "geometric", anchor = c(2, 3, 4))
  expect_error(bootstrap_weights(x, ctl, n_boot = 2), "one value per expert")
  expect_error(jackknife_weights(x, ctl), "one value per expert")
  expect_error(subgroup_weights(x, x$group, ctl), "one value per expert")
  expect_error(subgroup_weights(x, x$group[-1]), "one entry per expert")
})

test_that("resampling uses the criterion weights the control sets", {
  x <- simulate_experts(seed = 3)
  a <- rep(c(2, 9, 5), each = 5)
  panel <- function(idx) {
    rk <- x$rankings[idx, , drop = FALSE]
    cr <- x$criteria_ranks[idx, , drop = FALSE]
    rownames(rk) <- rownames(cr) <- paste0("E", seq_along(idx))
    expert_data(rk, cr, x$ratings[idx, , , drop = FALSE], x$design)
  }
  for (src in c("subjective", "objective", "combined")) {
    ctl_for <- function(idx) qmccm_control(criterion_mode = "geometric", anchor = a[idx], objective = "entropy",
                                           weights_source = src)
    ctl <- ctl_for(1:15)
    fit <- qmccm(x, NULL, ctl)
    sg <- subgroup_weights(x, rep("all", 15), ctl)
    expect_equal(unname(sg$weights["all", ]), unname(fit$block_weights))
    expect_equal(unname(sg$criterion_weights["all", ]), unname(fit$weights))
    jk <- jackknife_weights(x, ctl)
    expect_equal(jk$max_change[1], max(abs(qmccm(panel(2:15), NULL, ctl_for(2:15))$block_weights - fit$block_weights)))
    b <- bootstrap_weights(x, ctl, n_boot = 1, seed = 9)
    set.seed(9)
    idx <- sample.int(15, 15, replace = TRUE)
    fs <- qmccm(panel(idx), NULL, ctl_for(idx))
    expect_equal(unname(b$criterion_weights[1, ]), unname(fs$weights))
    expect_equal(unname(b$block_weights[1, ]), unname(fs$block_weights))
  }
})
