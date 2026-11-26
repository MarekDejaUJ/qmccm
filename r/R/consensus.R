#' Dominance of item variables
#'
#' Measures how strongly each categorical item variable organizes the scores of
#' every respondent, following the logic of the dominance index of Gao and
#' Soranzo (2020) with level means in place of level sums, which keeps the index
#' comparable when the levels of a variable hold different numbers of items.
#' For respondent `r` and variable `v`, `D` is the largest difference between
#' two level means of the scores and `Dmax` is the largest difference the same
#' scores could produce, obtained by giving one level the highest and another
#' level the lowest scores. The weighted dominance `WD = D / Dmax` lies in
#' `[0, 1]`, and the proportions `PD` divide `WD` by its sum over variables.
#' With equally sized levels and a symmetric distribution of scores the index
#' equals the weighted dominance of Gao and Soranzo.
#'
#' @param scores A numeric matrix with one row per respondent and one column
#'   per item.
#' @param variables A data frame with one row per item and one column per
#'   categorical variable.
#'
#' @return A list with the matrices `WD` and `PD` (respondents by variables).
#' @examples
#' d <- demo_design()
#' x <- simulate_experts(seed = 1)
#' qd <- q_dominance(track_scores(x), d$item_variables[, -1])
#' round(colMeans(qd$PD), 3)
#' @export
q_dominance <- function(scores, variables) {
  S <- as.matrix(scores)
  V <- as.data.frame(variables, stringsAsFactors = FALSE)
  if (nrow(V) != ncol(S)) stop("`variables` needs one row per item.", call. = FALSE)
  WD <- matrix(NA_real_, nrow(S), ncol(V), dimnames = list(rownames(S), names(V)))
  for (v in seq_len(ncol(V))) {
    lev <- factor(V[[v]])
    sizes <- as.integer(table(lev))
    for (r in seq_len(nrow(S))) {
      s <- S[r, ]
      means <- tapply(s, lev, mean)
      d <- max(means) - min(means)
      desc <- sort(s, decreasing = TRUE)
      asc <- sort(s)
      dmax <- 0
      for (a in seq_along(sizes)) {
        for (b in seq_along(sizes)) {
          if (a != b) dmax <- max(dmax, mean(desc[seq_len(sizes[a])]) - mean(asc[seq_len(sizes[b])]))
        }
      }
      WD[r, v] <- if (dmax > 0) d / dmax else 0
    }
  }
  PD <- WD / rowSums(WD)
  PD[!is.finite(PD)] <- 0
  list(WD = WD, PD = PD)
}

#' Rank-ordered logit of within-block rankings
#'
#' Fits the Plackett-Luce, or rank-ordered logit, model to rankings collected
#' within blocks (Plackett 1975; Beggs, Cardell and Hausman 1981). Every block
#' of every respondent is a choice set: the first-ranked item is chosen from all
#' items of the block, the second from the remaining items, and so on. The
#' utility of an item is linear in the dummy-coded item variables, so the
#' coefficients measure the preference for one level of a variable over its
#' reference level within blocks. With `group`, every coefficient interacts
#' with the group of the respondent. A block-level effect is constant within a
#' choice set and therefore not identified, which is a property of the
#' within-block design.
#'
#' @param rankings A numeric matrix of within-block ranks, one row per
#'   respondent.
#' @param blocks A vector with the block of every item.
#' @param variables A data frame with one row per item and one column per
#'   categorical variable.
#' @param group An optional vector with the group of every respondent.
#'
#' @return A list with the coefficient table `coef`, the log-likelihood, the
#'   likelihood-ratio tests of the variables in `tests` and, with `group`, the
#'   tests of the interactions.
#' @export
rank_ordered_logit <- function(rankings, blocks, variables, group = NULL) {
  R <- as.matrix(rankings)
  V <- as.data.frame(variables, stringsAsFactors = FALSE)
  V[] <- lapply(V, factor)
  X <- stats::model.matrix(~., V)[, -1, drop = FALSE]
  vmap <- attr(stats::model.matrix(~., V), "assign")[-1]
  vn <- names(V)
  keep <- if (is.null(group)) rep(TRUE, nrow(R)) else !is.na(group)
  R <- R[keep, , drop = FALSE]
  g <- if (is.null(group)) NULL else factor(group[keep])
  st <- .pl_stages(R, blocks)
  build <- function(cols, gi) {
    Xi <- X[st$item, cols, drop = FALSE]
    if (is.null(gi)) return(Xi)
    G <- stats::model.matrix(~g)[st$resp, -1, drop = FALSE]
    out <- lapply(seq_len(ncol(G)), function(k) Xi[, gi, drop = FALSE] * G[, k])
    cbind(Xi, do.call(cbind, out))
  }
  all_cols <- seq_len(ncol(X))
  full <- .pl_fit(build(all_cols, NULL), st)
  tests <- do.call(rbind, lapply(seq_along(vn), function(v) {
    cols <- which(vmap != v)
    red <- if (length(cols)) .pl_fit(build(cols, NULL), st) else list(loglik = .pl_loglik0(st))
    lr <- 2 * (full$loglik - red$loglik)
    df <- sum(vmap == v)
    data.frame(variable = vn[v], statistic = lr, df = df, p_value = stats::pchisq(lr, df, lower.tail = FALSE))
  }))
  coef <- data.frame(term = colnames(X), estimate = full$beta, se = full$se,
                     z = full$beta / full$se, p_value = 2 * stats::pnorm(-abs(full$beta / full$se)))
  out <- list(coef = coef, loglik = full$loglik, tests = tests, n_stages = max(st$stage))
  if (!is.null(g) && nlevels(g) > 1) {
    inter <- .pl_fit(build(all_cols, all_cols), st)
    lr <- 2 * (inter$loglik - full$loglik)
    df <- ncol(X) * (nlevels(g) - 1)
    by_var <- do.call(rbind, lapply(seq_along(vn), function(v) {
      red <- .pl_fit(build(all_cols, which(vmap != v)), st)
      l2 <- 2 * (inter$loglik - red$loglik)
      d2 <- sum(vmap == v) * (nlevels(g) - 1)
      data.frame(variable = vn[v], statistic = l2, df = d2, p_value = stats::pchisq(l2, d2, lower.tail = FALSE))
    }))
    out$interaction <- rbind(data.frame(variable = "all", statistic = lr, df = df,
                                        p_value = stats::pchisq(lr, df, lower.tail = FALSE)), by_var)
    out$interaction_loglik <- inter$loglik
  }
  out
}

.pl_stages <- function(R, blocks) {
  item <- resp <- stage <- chosen <- integer(0)
  s <- 0L
  for (r in seq_len(nrow(R))) {
    for (b in unique(blocks)) {
      idx <- which(blocks == b)
      rk <- R[r, idx]
      if (anyNA(rk)) next
      o <- idx[order(rk, idx)]
      for (k in seq_len(length(o) - 1)) {
        s <- s + 1L
        alt <- o[k:length(o)]
        item <- c(item, alt)
        resp <- c(resp, rep(r, length(alt)))
        stage <- c(stage, rep(s, length(alt)))
        chosen <- c(chosen, c(1L, rep(0L, length(alt) - 1)))
      }
    }
  }
  list(item = item, resp = resp, stage = stage, chosen = chosen)
}

.pl_loglik0 <- function(st) {
  -sum(log(tabulate(st$stage)))
}

.pl_fit <- function(Xa, st, max_iter = 100, tol = 1e-10) {
  p <- ncol(Xa)
  beta <- rep(0, p)
  ll_old <- -Inf
  for (it in seq_len(max_iter)) {
    eta <- as.numeric(Xa %*% beta)
    mx <- stats::ave(eta, st$stage, FUN = max)
    ex <- exp(eta - mx)
    den <- as.numeric(rowsum(ex, st$stage))
    pr <- ex / den[st$stage]
    ll <- sum(eta[st$chosen == 1]) - sum(log(den) + as.numeric(tapply(mx, st$stage, `[`, 1)))
    xc <- colSums(Xa[st$chosen == 1, , drop = FALSE])
    xbar <- rowsum(Xa * pr, st$stage)
    grad <- xc - colSums(xbar)
    H <- -(crossprod(Xa * sqrt(pr)) - crossprod(xbar))
    step <- tryCatch(solve(-H, grad), error = function(e) .ginv(-H) %*% grad)
    beta <- beta + as.numeric(step)
    if (abs(ll - ll_old) < tol) break
    ll_old <- ll
  }
  eta <- as.numeric(Xa %*% beta)
  mx <- stats::ave(eta, st$stage, FUN = max)
  ex <- exp(eta - mx)
  den <- as.numeric(rowsum(ex, st$stage))
  pr <- ex / den[st$stage]
  ll <- sum(eta[st$chosen == 1]) - sum(log(den) + as.numeric(tapply(mx, st$stage, `[`, 1)))
  xbar <- rowsum(Xa * pr, st$stage)
  info <- crossprod(Xa * sqrt(pr)) - crossprod(xbar)
  vc <- tryCatch(solve(info), error = function(e) .ginv(info))
  list(beta = stats::setNames(beta, colnames(Xa)), se = sqrt(pmax(diag(vc), 0)), loglik = ll)
}

.ginv <- function(A) {
  s <- svd(A)
  pos <- s$d > max(dim(A)) * max(s$d) * .Machine$double.eps
  s$v[, pos, drop = FALSE] %*% (t(s$u[, pos, drop = FALSE]) / s$d[pos])
}

#' Split-plot analysis of variance
#'
#' Analyses a respondent-by-condition matrix with the conditions as a
#' within-respondent factor and an optional between-respondent group, as in a
#' mixed-design analysis of variance. The within-respondent tests are reported
#' with the Greenhouse-Geisser correction of the degrees of freedom
#' (Greenhouse and Geisser 1959).
#'
#' @param y A numeric matrix with one row per respondent and one column per
#'   level of the within-respondent factor. Rows with missing values are
#'   dropped.
#' @param group An optional vector with the group of every respondent.
#'
#' @return A data frame with sums of squares, degrees of freedom, F statistics,
#'   uncorrected p-values, the Greenhouse-Geisser `epsilon` and corrected
#'   p-values.
#' @examples
#' y <- matrix(c(5, 6, 4, 6, 7, 5, 4, 6, 3, 5, 5, 4), ncol = 3, byrow = TRUE)
#' split_plot_anova(y, group = c("a", "a", "b", "b"))
#' @export
split_plot_anova <- function(y, group = NULL) {
  y <- as.matrix(y)
  ok <- stats::complete.cases(y) & (if (is.null(group)) TRUE else !is.na(group))
  y <- y[ok, , drop = FALSE]
  g <- if (is.null(group)) factor(rep("all", nrow(y))) else factor(group[ok])
  n <- nrow(y)
  k <- ncol(y)
  G <- nlevels(g)
  mu <- mean(y)
  sub <- rowMeans(y)
  lev <- colMeans(y)
  ss_sub <- k * sum((sub - mu)^2)
  gm <- tapply(sub, g, mean)
  ng <- as.numeric(table(g))
  ss_group <- k * sum(ng * (gm - mu)^2)
  ss_err_b <- ss_sub - ss_group
  ss_within <- n * sum((lev - mu)^2)
  cell <- rowsum(y, g) / ng
  ss_int <- sum(sapply(seq_len(G), function(i) ng[i] * sum((cell[i, ] - gm[i] - lev + mu)^2)))
  ss_tot <- sum((y - mu)^2)
  ss_err_w <- ss_tot - ss_sub - ss_within - ss_int
  df_w <- k - 1
  df_int <- (G - 1) * (k - 1)
  df_err_w <- (n - G) * (k - 1)
  df_g <- G - 1
  df_err_b <- n - G
  ms_err_w <- ss_err_w / df_err_w
  resid <- y - cell[as.integer(g), , drop = FALSE]
  S <- crossprod(resid) / df_err_b
  C <- qr.Q(qr(stats::contr.helmert(k)))
  M <- t(C) %*% S %*% C
  eps <- sum(diag(M))^2 / ((k - 1) * sum(M * M))
  eps <- max(1 / (k - 1), min(1, eps))
  rows <- list(data.frame(effect = "within", ss = ss_within, df = df_w, F = (ss_within / df_w) / ms_err_w))
  if (G > 1) {
    rows <- c(list(data.frame(effect = "group", ss = ss_group, df = df_g,
                              F = (ss_group / df_g) / (ss_err_b / df_err_b))),
              rows,
              list(data.frame(effect = "within:group", ss = ss_int, df = df_int, F = (ss_int / df_int) / ms_err_w)))
  }
  tab <- do.call(rbind, rows)
  tab$df_error <- ifelse(tab$effect == "group", df_err_b, df_err_w)
  tab$p_value <- stats::pf(tab$F, tab$df, tab$df_error, lower.tail = FALSE)
  tab$epsilon <- ifelse(tab$effect == "group", NA_real_, eps)
  tab$p_gg <- ifelse(tab$effect == "group", tab$p_value,
                     stats::pf(tab$F, tab$df * eps, tab$df_error * eps, lower.tail = FALSE))
  rownames(tab) <- NULL
  tab
}

#' Multivariate Q protocol of Gao and Soranzo
#'
#' Runs the five analyses of Gao and Soranzo (2020) for a within-block design.
#'
#' 1. Overall preference: the item variables are tested with the rank-ordered
#'    logit of the within-block rankings, [rank_ordered_logit()]; the blocks are
#'    tested on the block ratings, averaged over criteria, with a split-plot
#'    analysis of variance, because within-block rankings carry no information
#'    on the preference between blocks.
#' 2. Overall dominance: the proportions of dominance of [q_dominance()] are
#'    compared across variables within respondents.
#' 3. Individual differences: [q_factor()] with distinguishing and consensus
#'    items.
#' 4. Preference by factor: the interactions of the item variables with the
#'    Q-factor groups in the rank-ordered logit, and the block-by-factor
#'    interaction of the block ratings.
#' 5. Dominance by factor: the variable-by-factor interaction of the
#'    proportions of dominance.
#'
#' @param experts A `qmccm_experts` object whose design has item variables.
#' @param q An optional [q_factor()] result; computed when `NULL`.
#' @param ... Arguments passed to [q_factor()] when `q` is `NULL`.
#'
#' @return An object of class `qmccm_gao_soranzo` with every analysis and a
#'   `summary` table.
#' @export
gao_soranzo <- function(experts, q = NULL, ...) {
  d <- experts$design
  if (is.null(d$item_variables)) stop("The design has no item variables.", call. = FALSE)
  blocks <- d$items$block
  V <- d$item_variables[, setdiff(names(d$item_variables), "id"), drop = FALSE]
  z <- track_scores(experts)
  if (is.null(q)) q <- q_factor(z, blocks = blocks, ...)
  grp <- q$assignment
  bs <- apply(experts$ratings, c(1, 2), mean, na.rm = TRUE)
  a1_items <- rank_ordered_logit(experts$rankings, blocks, V)
  a1_blocks <- split_plot_anova(bs)
  dom <- q_dominance(z, V)
  a2 <- split_plot_anova(dom$PD)
  multi <- sum(!is.na(grp)) > 2 && length(unique(grp[!is.na(grp)])) > 1
  a4_items <- if (multi) rank_ordered_logit(experts$rankings, blocks, V, group = grp) else NULL
  a4_blocks <- if (multi) split_plot_anova(bs, grp) else NULL
  a5 <- if (multi) split_plot_anova(dom$PD, grp) else NULL
  row <- function(analysis, target, stat, df1, df2, p) {
    data.frame(analysis = analysis, target = target, statistic = stat, df1 = df1, df2 = df2, p_value = p,
               stringsAsFactors = FALSE)
  }
  tab <- rbind(
    do.call(rbind, lapply(seq_len(nrow(a1_items$tests)), function(i) {
      t <- a1_items$tests[i, ]
      row(1, paste("Preference:", t$variable), t$statistic, t$df, NA, t$p_value)
    })),
    with(a1_blocks[a1_blocks$effect == "within", ], row(1, "Preference: block (ratings)", F, df, df_error, p_gg)),
    with(a2[a2$effect == "within", ], row(2, "Dominance: variable", F, df, df_error, p_gg))
  )
  if (multi) {
    it <- a4_items$interaction
    tab <- rbind(tab,
      do.call(rbind, lapply(seq_len(nrow(it)), function(i) {
        row(4, paste("Preference x factor:", it$variable[i]), it$statistic[i], it$df[i], NA, it$p_value[i])
      })),
      with(a4_blocks[a4_blocks$effect == "within:group", ], row(4, "Preference x factor: block (ratings)", F, df, df_error, p_gg)),
      with(a5[a5$effect == "within:group", ], row(5, "Dominance x factor", F, df, df_error, p_gg))
    )
  }
  structure(list(analysis1 = list(items = a1_items, blocks = a1_blocks, block_means = colMeans(bs)),
                 analysis2 = list(dominance = dom, anova = a2, mean_pd = colMeans(dom$PD)),
                 analysis3 = q,
                 analysis4 = list(items = a4_items, blocks = a4_blocks),
                 analysis5 = a5, summary = tab), class = "qmccm_gao_soranzo")
}

#' @export
print.qmccm_gao_soranzo <- function(x, ...) {
  s <- x$summary
  s$statistic <- round(s$statistic, 2)
  s$p_value <- signif(s$p_value, 3)
  print(s, row.names = FALSE)
  invisible(x)
}

#' Block weights of subgroups
#'
#' Repeats the derivation of criterion and block weights within every subgroup
#' of experts, for instance the Q-factor groups, so that a strategic divergence
#' can be reported as subgroup-specific weights.
#'
#' @param experts A `qmccm_experts` object.
#' @param groups A vector with the group of every expert; `NA` leaves an expert
#'   out.
#' @param control A [qmccm_control()] object. When the control holds one
#'   anchor per expert, every subgroup uses the anchors of its own experts.
#'
#' @return A list with the matrix of block `weights` (groups by blocks), the
#'   criterion weights of every group, subjective, objective or combined as
#'   `weights_source` of the control sets them, and the Spearman correlations
#'   of the block weights between groups.
#' @export
subgroup_weights <- function(experts, groups, control = qmccm_control()) {
  n <- nrow(experts$criteria_ranks)
  if (length(groups) != n) stop("`groups` needs one entry per expert.", call. = FALSE)
  .anchor_subset(control$anchor, seq_len(n), n)
  lv <- sort(unique(stats::na.omit(groups)))
  bw <- cw <- list()
  for (g in lv) {
    sel <- which(groups == g)
    fm <- fuzzy_matrix(experts, control$aggregation, control$spread, subset = sel)
    w <- .panel_weights(experts, sel, control, fm)
    ms <- mcdm_scores(fm, w, experts$design$criteria$type, control$primary, control$reference,
                      experts$design$scale, control$vikor_v, control$waspas_lambda, control$promethee,
                      control$normalization)
    bw[[g]] <- ms$weight[, 1]
    cw[[g]] <- w
  }
  W <- do.call(rbind, bw)
  rownames(W) <- lv
  list(weights = W, criterion_weights = do.call(rbind, cw),
       agreement = if (nrow(W) > 1) stats::cor(t(W), method = "spearman") else NULL)
}
