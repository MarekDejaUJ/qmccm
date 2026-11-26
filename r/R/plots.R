#' Greyscale theme of the package plots
#'
#' @param base_size Base font size.
#' @param base_family Base font family.
#' @return A ggplot2 theme.
#' @export
theme_qmccm <- function(base_size = 10, base_family = "") {
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_blank(),
                   strip.text = ggplot2::element_text(face = "bold"),
                   plot.title = ggplot2::element_text(face = "bold", size = base_size + 1),
                   legend.position = "bottom")
}

#' Q-grid of tier assignments
#'
#' Draws a forced distribution of items as a Q-grid: tiers run along the
#' horizontal axis and the items of a tier are stacked in its column, so a
#' symmetric distribution takes the shape of a pyramid. With
#' `orientation = "inverted"` the columns hang from the top, as on the sorting
#' grids handed to respondents. Cells are shaded by block, or by any numeric
#' item statistic, which turns the grid into a heat map.
#'
#' @param tiers A named integer vector of tier levels, for instance the `tiers`
#'   of a [qmccm()] result.
#' @param fill `NULL` to shade by block, or a named numeric vector of item
#'   values for a heat-map grid.
#' @param design Optional [qmccm_design()] used to find the block of every
#'   item.
#' @param order_by Optional named numeric vector ordering items within a tier,
#'   highest first.
#' @param orientation `"pyramid"` or `"inverted"`.
#' @param fill_label Legend title.
#' @param labels Logical; print item identifiers in the cells.
#'
#' @return A ggplot object.
#' @examples
#' x <- simulate_experts(seed = 101)
#' fit <- qmccm(x, simulate_stakeholders(seed = 202))
#' plot_qgrid(fit$tiers, design = fit$design)
#' plot_qgrid(fit$tiers, fill = fit$demand_position, fill_label = "Demand position")
#' @export
plot_qgrid <- function(tiers, fill = NULL, design = NULL, order_by = NULL, orientation = c("pyramid", "inverted"),
                       fill_label = NULL, labels = TRUE) {
  orientation <- match.arg(orientation)
  items <- names(tiers)
  tl <- as.integer(tiers)
  ob <- if (is.null(order_by)) -seq_along(items) else as.numeric(order_by[items])
  pos <- integer(length(items))
  for (lv in unique(tl)) {
    idx <- which(tl == lv)
    pos[idx[order(-ob[idx], items[idx])]] <- seq_along(idx)
  }
  df <- data.frame(item = items, tier = tl, pos = if (orientation == "pyramid") pos else -pos,
                   stringsAsFactors = FALSE)
  if (is.null(fill)) {
    blk <- if (!is.null(design)) design$items$block[match(items, design$items$id)] else sub("[0-9]+$", "", items)
    df$value <- factor(blk)
    nb <- nlevels(df$value)
    pal <- grDevices::grey.colors(nb, start = 0.25, end = 0.9)
    df$ink <- ifelse(as.integer(df$value) <= ceiling(nb / 2), "white", "black")
    scale <- ggplot2::scale_fill_manual(values = pal, name = fill_label %||% "Block")
  } else {
    df$value <- as.numeric(fill[items])
    r <- range(df$value, na.rm = TRUE)
    df$ink <- ifelse((df$value - r[1]) / max(diff(r), 1e-12) > 0.55, "white", "black")
    scale <- ggplot2::scale_fill_gradient(low = "grey95", high = "grey10", name = fill_label %||% "Value")
  }
  lv <- sort(unique(tl))
  p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$tier, y = .data$pos, fill = .data$value)) +
    ggplot2::geom_tile(colour = "white", linewidth = 0.6, width = 0.95, height = 0.92) +
    scale +
    ggplot2::scale_x_continuous(breaks = lv, labels = ifelse(lv > 0, paste0("+", lv), lv), name = "Tier") +
    ggplot2::scale_y_continuous(name = NULL, breaks = NULL) +
    theme_qmccm() +
    ggplot2::theme(panel.grid = ggplot2::element_blank())
  if (labels) {
    p <- p + ggplot2::geom_text(ggplot2::aes(label = .data$item, colour = .data$ink), size = 2.8) +
      ggplot2::scale_colour_identity()
  }
  p
}

#' Heat map of tier placements across respondents
#'
#' Shows, for every item, the share of respondents whose scores place it in
#' each tier of a forced distribution. Items are ordered by their mean tier and
#' the outlined cell marks the tier the item receives in `consensus`.
#'
#' @param z A numeric matrix of respondent scores, one row per respondent.
#' @param counts Tier sizes, see [qsort_preset()].
#' @param consensus Optional named integer vector of consensus tiers.
#'
#' @return A ggplot object.
#' @export
plot_tier_heatmap <- function(z, counts, consensus = NULL) {
  z <- as.matrix(z)
  tm <- t(apply(z, 1, function(v) assign_tiers(v, counts)))
  colnames(tm) <- colnames(z)
  lv <- sort(as.integer(names(counts)))
  share <- sapply(lv, function(l) colMeans(tm == l))
  share <- matrix(share, ncol = length(lv), dimnames = list(colnames(z), lv))
  ord <- order(colMeans(tm), decreasing = FALSE)
  df <- data.frame(item = rep(rownames(share), times = length(lv)), tier = rep(lv, each = nrow(share)),
                   share = as.vector(share), stringsAsFactors = FALSE)
  df$item <- factor(df$item, levels = rownames(share)[ord])
  p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$tier, y = .data$item, fill = .data$share)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::scale_fill_gradient(low = "white", high = "grey10", name = "Share of respondents", limits = c(0, 1)) +
    ggplot2::scale_x_continuous(breaks = lv, labels = ifelse(lv > 0, paste0("+", lv), lv), name = "Tier") +
    ggplot2::labs(y = NULL) + theme_qmccm()
  if (!is.null(consensus)) {
    cd <- data.frame(item = factor(names(consensus), levels = levels(df$item)), tier = as.integer(consensus))
    p <- p + ggplot2::geom_tile(data = cd, ggplot2::aes(x = .data$tier, y = .data$item), inherit.aes = FALSE,
                                fill = NA, colour = "black", linewidth = 0.5)
  }
  p
}

#' Consensus and divergence map of Q-factors
#'
#' Places every item by its mean factor score across factors and by the range
#' of its factor scores, and marks consensus and distinguishing items of
#' [q_factor()].
#'
#' @param q A `qmccm_qfactor` object.
#' @param labels Logical; label the items.
#' @return A ggplot object.
#' @export
plot_consensus_map <- function(q, labels = TRUE) {
  zs <- q$zscores[, colSums(is.na(q$zscores)) == 0, drop = FALSE]
  cat <- q$items$category
  cat[cat == ""] <- "other"
  cat[grepl("^distinguishing", cat)] <- "distinguishing"
  df <- data.frame(item = rownames(zs), mean = rowMeans(zs), range = apply(zs, 1, function(v) max(v) - min(v)),
                   category = factor(cat, levels = c("consensus", "distinguishing", "other")))
  p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$mean, y = .data$range, shape = .data$category)) +
    ggplot2::geom_point(size = 2.2, fill = "grey60") +
    ggplot2::scale_shape_manual(values = c(consensus = 21, distinguishing = 17, other = 1), name = NULL, drop = FALSE) +
    ggplot2::labs(x = "Mean factor score", y = "Range of factor scores") + theme_qmccm()
  if (labels) p <- p + ggplot2::geom_text(ggplot2::aes(label = .data$item), size = 2.6, vjust = -0.8, show.legend = FALSE)
  p
}

#' Block weights with intervals
#'
#' @param weights A named numeric vector of block weights or a matrix with one
#'   row per group and one column per block.
#' @param intervals Optional data frame with columns `id`, `lower` and `upper`.
#' @return A ggplot object.
#' @export
plot_block_weights <- function(weights, intervals = NULL) {
  if (is.null(dim(weights))) {
    df <- data.frame(block = names(weights), weight = as.numeric(weights), group = "all")
  } else {
    df <- data.frame(block = rep(colnames(weights), each = nrow(weights)),
                     weight = as.vector(weights), group = rep(rownames(weights), times = ncol(weights)))
  }
  p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$block, y = .data$weight, shape = .data$group)) +
    ggplot2::geom_point(size = 2.4, position = ggplot2::position_dodge(width = 0.5)) +
    ggplot2::labs(x = "Block", y = "Block weight", shape = NULL) + theme_qmccm()
  if (!is.null(intervals)) {
    p <- p + ggplot2::geom_errorbar(data = intervals, inherit.aes = FALSE, width = 0.15,
                                    ggplot2::aes(x = .data$id, ymin = .data$lower, ymax = .data$upper))
  }
  if (length(unique(df$group)) == 1) p <- p + ggplot2::theme(legend.position = "none")
  p
}

#' Rank acceptability heat map
#'
#' @param ra A result of [rank_acceptability()].
#' @return A ggplot object.
#' @export
plot_rank_acceptability <- function(ra) {
  a <- ra$acceptability
  df <- data.frame(block = rep(rownames(a), times = ncol(a)), rank = rep(seq_len(ncol(a)), each = nrow(a)),
                   share = as.vector(a))
  ggplot2::ggplot(df, ggplot2::aes(x = .data$rank, y = .data$block, fill = .data$share)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%.2f", .data$share),
                                    colour = ifelse(.data$share > 0.55, "white", "black")), size = 2.8) +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_fill_gradient(low = "white", high = "grey10", limits = c(0, 1), name = "Acceptability") +
    ggplot2::scale_x_continuous(breaks = seq_len(ncol(a)), name = "Rank") +
    ggplot2::labs(y = "Block") + theme_qmccm()
}

#' Fuzzy memberships of respondents
#'
#' For three clusters, places every respondent in the membership simplex; for
#' other numbers of clusters, draws stacked membership bars ordered by the
#' membership entropy.
#'
#' @param fcm A result of [fuzzy_cmeans()].
#' @param group Optional vector of known groups used for the point shapes.
#' @return A ggplot object.
#' @export
plot_memberships <- function(fcm, group = NULL) {
  u <- fcm$membership
  k <- ncol(u)
  if (k == 3) {
    df <- data.frame(x = u[, 2] + u[, 3] / 2, y = u[, 3] * sqrt(3) / 2, entropy = fcm$entropy,
                     group = if (is.null(group)) "respondent" else as.character(group))
    tri <- data.frame(x = c(0, 1, 0.5, 0), y = c(0, 0, sqrt(3) / 2, 0))
    lab <- data.frame(x = c(-0.04, 1.04, 0.5), y = c(-0.04, -0.04, sqrt(3) / 2 + 0.05), text = colnames(u))
    ggplot2::ggplot(df, ggplot2::aes(x = .data$x, y = .data$y)) +
      ggplot2::geom_path(data = tri, colour = "grey40") +
      ggplot2::geom_point(ggplot2::aes(shape = .data$group, fill = .data$entropy), size = 2.4) +
      ggplot2::scale_shape_manual(values = c(21, 24, 22, 23, 25)[seq_along(unique(df$group))], name = NULL) +
      ggplot2::scale_fill_gradient(low = "white", high = "grey10", limits = c(0, 1), name = "Entropy") +
      ggplot2::geom_text(data = lab, ggplot2::aes(label = .data$text), size = 3.2) +
      ggplot2::coord_equal() + ggplot2::theme_void(base_size = 10) +
      ggplot2::theme(legend.position = "bottom")
  } else {
    ord <- order(fcm$entropy)
    df <- data.frame(resp = factor(rep(rownames(u), times = k), levels = rownames(u)[ord]),
                     cluster = rep(colnames(u), each = nrow(u)), u = as.vector(u))
    ggplot2::ggplot(df, ggplot2::aes(x = .data$resp, y = .data$u, fill = .data$cluster)) +
      ggplot2::geom_col(width = 0.9) +
      ggplot2::scale_fill_grey(start = 0.2, end = 0.85, name = "Cluster") +
      ggplot2::labs(x = "Respondent (ordered by entropy)", y = "Membership") + theme_qmccm() +
      ggplot2::theme(axis.text.x = ggplot2::element_blank())
  }
}

#' Criterion weights of several schemes
#'
#' @param weights A named list of named weight vectors.
#' @return A ggplot object.
#' @export
plot_criterion_weights <- function(weights) {
  df <- do.call(rbind, lapply(names(weights), function(n) {
    data.frame(scheme = n, criterion = names(weights[[n]]), weight = as.numeric(weights[[n]]))
  }))
  ggplot2::ggplot(df, ggplot2::aes(x = .data$criterion, y = .data$weight, shape = .data$scheme)) +
    ggplot2::geom_point(size = 2.3, position = ggplot2::position_dodge(width = 0.6)) +
    ggplot2::labs(x = "Criterion", y = "Weight", shape = NULL) + theme_qmccm()
}

#' Agreement matrix
#'
#' @param agreement A square correlation matrix, for instance the
#'   `item_agreement` of a [qmccm()] result.
#' @return A ggplot object.
#' @export
plot_agreement <- function(agreement) {
  n <- rownames(agreement)
  df <- data.frame(a = factor(rep(n, times = length(n)), levels = n), b = factor(rep(n, each = length(n)), levels = rev(n)),
                   r = as.vector(agreement))
  ggplot2::ggplot(df, ggplot2::aes(x = .data$a, y = .data$b, fill = .data$r)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%.2f", .data$r),
                                    colour = ifelse(.data$r > 0.6, "white", "black")), size = 3) +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_fill_gradient(low = "white", high = "grey10", limits = c(-1, 1), name = "Spearman") +
    ggplot2::labs(x = NULL, y = NULL) + theme_qmccm()
}
