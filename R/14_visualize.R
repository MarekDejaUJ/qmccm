# 14_visualize.R
# ─────────────────────────────────────────────────────────────────────
# Publication-ready visualizations for Q-MCCM outputs.
#
# All functions return ggplot objects — composable, theme-able,
# and exportable via ggsave(). Default aesthetics target Omega's
# submission guidelines (grayscale-safe, clean typography, minimal
# decoration).
#
# Dependencies: ggplot2 (>= 3.4.0)
# Suggested:    patchwork (multi-panel assembly)
# ─────────────────────────────────────────────────────────────────────

#' Clean publication theme for Q-MCCM figures
#' @param base_size Numeric. Base font size (default 11).
#' @param base_family Character. Font family.
#' @return A ggplot2 theme object.
#' @export
theme_qmccm <- function(base_size = 11, base_family = "") {
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      panel.grid.major.x = ggplot2::element_blank(),
      panel.grid.minor   = ggplot2::element_blank(),
      strip.text         = ggplot2::element_text(face = "bold", size = base_size),
      plot.title         = ggplot2::element_text(face = "bold", size = base_size + 2),
      plot.subtitle      = ggplot2::element_text(size = base_size - 1, color = "grey40"),
      legend.position    = "bottom",
      legend.title       = ggplot2::element_text(face = "bold", size = base_size - 1),
      axis.title         = ggplot2::element_text(size = base_size),
      axis.text          = ggplot2::element_text(size = base_size - 1)
    )
}

# ─── Block color palette (colorblind-safe, grayscale-distinguishable) ─

.block_palette <- function(block_ids = LETTERS[1:5]) {
  # Tol's qualitative palette — safe for CVD, print, photocopy

  pal <- c(
    A = "#4477AA",
    B = "#EE6677",
    C = "#228833",
    D = "#CCBB44",
    E = "#AA3377",
    F = "#66CCEE",
    G = "#BBBBBB",
    H = "#EE8866"
  )
  pal[block_ids]
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 1: CONSENSUS PYRAMID
# ═════════════════════════════════════════════════════════════════════
#
# Displays the forced-distribution tier structure as a pyramid.
# Items arranged within tiers by integrated score, color-coded by
# block. The visual shape directly encodes the prespecified resource
# envelope. Supports Section 4.2 (Track A) and Section 4.4 (S*).
# ═════════════════════════════════════════════════════════════════════

#' Plot the Q-MCCM consensus pyramid
#'
#' @param qgrid Named integer vector of tier assignments (from
#'   result$track_a$integration$qgrid or $priority_tiers).
#' @param scores Optional named numeric vector used to sort items
#'   within tiers (e.g., mean_s or s_star). If NULL, items are
#'   sorted alphabetically within tier.
#' @param items_meta Data frame with columns id, block, label_en.
#'   If NULL, block is inferred from item ID prefix.
#' @param title Plot title.
#' @param show_labels Logical. Show item IDs inside tiles.
#' @param label_style "id" (default), "label", or "both".
#' @param highlight_items Character vector of item IDs to highlight.
#' @return A ggplot object.
#' @export
plot_pyramid <- function(qgrid,
                         scores = NULL,
                         items_meta = NULL,
                         title = "Q-MCCM Consensus Pyramid",
                         show_labels = TRUE,
                         label_style = "id",
                         highlight_items = NULL) {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required for plot_pyramid().")

  item_ids <- names(qgrid)
  tiers    <- as.integer(qgrid)

  # ── Build data frame ───────────────────────────────────────────────
  df <- data.frame(
    item  = item_ids,
    tier  = tiers,
    score = if (!is.null(scores)) as.numeric(scores[item_ids]) else as.numeric(tiers),
    stringsAsFactors = FALSE
  )

  # Block membership

  if (!is.null(items_meta)) {
    df$block <- items_meta$block[match(df$item, items_meta$id)]
    df$label <- items_meta$label_en[match(df$item, items_meta$id)]
  } else {
    df$block <- gsub("[0-9]+$", "", df$item)
    df$label <- df$item
  }

  df$display_label <- switch(label_style,
                             id    = df$item,
                             label = df$label,
                             both  = paste0(df$item, "\n", df$label),
                             df$item
  )

  # ── Compute x positions within each tier (centered at 0) ──────────
  df <- df[order(df$tier, -df$score, df$item), ]
  tier_levels <- sort(unique(df$tier), decreasing = TRUE)

  df$x_pos <- NA_real_
  for (lv in tier_levels) {
    mask <- df$tier == lv
    n_in <- sum(mask)
    df$x_pos[mask] <- seq_len(n_in) - (n_in + 1) / 2
  }

  # ── Highlight logic ────────────────────────────────────────────────
  df$highlighted <- if (!is.null(highlight_items)) {
    df$item %in% highlight_items
  } else {
    rep(FALSE, nrow(df))
  }

  # ── Plot ───────────────────────────────────────────────────────────
  block_colors <- .block_palette(sort(unique(df$block)))

  p <- ggplot2::ggplot(df, ggplot2::aes(x = x_pos, y = tier)) +
    ggplot2::geom_tile(
      ggplot2::aes(fill = block),
      color = "white", linewidth = 0.6,
      width = 0.92, height = 0.85
    ) +
    ggplot2::scale_fill_manual(values = block_colors, name = "Block") +
    ggplot2::scale_y_continuous(
      breaks = tier_levels,
      labels = ifelse(tier_levels > 0,
                      paste0("+", tier_levels),
                      as.character(tier_levels)),
      name = "Tier level"
    ) +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.05)) +
    theme_qmccm() +
    ggplot2::theme(
      axis.text.x  = ggplot2::element_blank(),
      axis.title.x = ggplot2::element_blank(),
      axis.ticks.x = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_line(
        color = "grey90", linewidth = 0.3
      )
    )

  if (show_labels) {
    label_col <- ifelse(df$highlighted, "#CC0000", "white")
    label_face <- ifelse(df$highlighted, "bold", "plain")

    p <- p + ggplot2::geom_text(
      ggplot2::aes(label = display_label),
      color = label_col,
      fontface = label_face,
      size = if (label_style == "id") 3.2 else 2.2,
      lineheight = 0.85
    )
  }

  if (any(df$highlighted)) {
    p <- p + ggplot2::geom_tile(
      data = df[df$highlighted, ],
      ggplot2::aes(x = x_pos, y = tier),
      fill = NA, color = "#CC0000", linewidth = 1.2,
      width = 0.92, height = 0.85
    )
  }

  p <- p + ggplot2::labs(title = title)
  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 1b: SIDE-BY-SIDE PYRAMID COMPARISON
# ═════════════════════════════════════════════════════════════════════
#
# Compares two pyramids (e.g., demand-only vs integrated S*, or
# subgroup F1 vs F2). Items that changed tier are highlighted.
# Supports Section 4.4 (strategic filtering effect).
# ═════════════════════════════════════════════════════════════════════

#' Compare two pyramids side by side
#'
#' @param tiers_left Named integer vector (left panel).
#' @param tiers_right Named integer vector (right panel).
#' @param items_meta Optional data frame with id, block, label_en.
#' @param scores_left,scores_right Optional score vectors for
#'   within-tier ordering.
#' @param title_left,title_right Panel labels.
#' @param title Overall figure title.
#' @param highlight_movers Logical. Highlight items that changed tier.
#' @return A ggplot object.
#' @export
plot_pyramid_comparison <- function(tiers_left,
                                    tiers_right,
                                    items_meta = NULL,
                                    scores_left = NULL,
                                    scores_right = NULL,
                                    title_left = "Demand-only",
                                    title_right = "Integrated S*",
                                    title = "Strategic Filtering Effect",
                                    highlight_movers = TRUE) {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required.")

  .build_panel <- function(tiers, scores, panel_label) {
    ids <- names(tiers)
    df <- data.frame(
      item  = ids,
      tier  = as.integer(tiers),
      score = if (!is.null(scores)) as.numeric(scores[ids]) else as.numeric(tiers),
      panel = panel_label,
      stringsAsFactors = FALSE
    )
    if (!is.null(items_meta)) {
      df$block <- items_meta$block[match(df$item, items_meta$id)]
    } else {
      df$block <- gsub("[0-9]+$", "", df$item)
    }
    df <- df[order(df$tier, -df$score, df$item), ]
    df$x_pos <- NA_real_
    for (lv in unique(df$tier)) {
      mask <- df$tier == lv
      n <- sum(mask)
      df$x_pos[mask] <- seq_len(n) - (n + 1) / 2
    }
    df
  }

  df_l <- .build_panel(tiers_left, scores_left, title_left)
  df_r <- .build_panel(tiers_right, scores_right, title_right)

  # Identify tier-movers
  shared <- intersect(names(tiers_left), names(tiers_right))
  movers <- if (highlight_movers) {
    shared[as.integer(tiers_left[shared]) != as.integer(tiers_right[shared])]
  } else {
    character(0)
  }
  df_l$moved <- df_l$item %in% movers
  df_r$moved <- df_r$item %in% movers

  df_all <- rbind(df_l, df_r)
  df_all$panel <- factor(df_all$panel, levels = c(title_left, title_right))

  block_colors <- .block_palette(sort(unique(df_all$block)))
  tier_levels <- sort(unique(df_all$tier), decreasing = TRUE)

  p <- ggplot2::ggplot(df_all, ggplot2::aes(x = x_pos, y = tier)) +
    ggplot2::geom_tile(
      ggplot2::aes(fill = block),
      color = "white", linewidth = 0.5,
      width = 0.9, height = 0.82
    ) +
    ggplot2::geom_text(
      ggplot2::aes(label = item),
      color = ifelse(df_all$moved, "#CC0000", "white"),
      fontface = ifelse(df_all$moved, "bold", "plain"),
      size = 2.8
    ) +
    ggplot2::scale_fill_manual(values = block_colors, name = "Block") +
    ggplot2::scale_y_continuous(
      breaks = tier_levels,
      labels = ifelse(tier_levels > 0,
                      paste0("+", tier_levels),
                      as.character(tier_levels)),
      name = "Tier level"
    ) +
    ggplot2::facet_wrap(~ panel) +
    theme_qmccm() +
    ggplot2::theme(
      axis.text.x  = ggplot2::element_blank(),
      axis.title.x = ggplot2::element_blank(),
      axis.ticks.x = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_line(
        color = "grey90", linewidth = 0.3
      )
    ) +
    ggplot2::labs(
      title = title,
      subtitle = if (length(movers) > 0) {
        paste0(length(movers), " items changed tier (red)")
      } else NULL
    )

  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 2: DIVERGENCE MAP
# ═════════════════════════════════════════════════════════════════════
#
# Dot plot showing each item's factor z-score across Q-factor
# subgroups, ordered by Z_Range (disagreement). Consensus items
# at top (compact dots), contested items at bottom (spread dots).
# Supports Table 8 and the Section 4.7.1 "negotiated fiction"
# argument.
# ═════════════════════════════════════════════════════════════════════

#' Plot the consensus-vs-contested divergence map
#'
#' @param factor_scores Data frame from
#'   run_gao_soranzo()$analysis3_individual_differences$factor_scores.
#'   Must contain columns: Item, Z_Range, and fsc_f1, fsc_f2, ...
#' @param items_meta Optional data frame with id, block, label_en.
#' @param n_top If not NULL, show only the top n consensus and top n
#'   distinguishing items (reduces clutter for large item sets).
#' @param title Plot title.
#' @param show_range_band Logical. Draw horizontal segment spanning
#'   min–max factor score per item.
#' @return A ggplot object.
#' @export
plot_divergence_map <- function(factor_scores,
                                items_meta = NULL,
                                n_top = NULL,
                                title = "Divergence Map: Consensus vs Contested Items",
                                show_range_band = TRUE) {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required.")

  fs <- as.data.frame(factor_scores)
  stopifnot("Item" %in% colnames(fs), "Z_Range" %in% colnames(fs))

  fac_cols <- grep("^fsc_", colnames(fs), value = TRUE)
  if (length(fac_cols) == 0L)
    stop("No factor score columns (fsc_f1, fsc_f2, ...) found.")

  # Block membership
  if (!is.null(items_meta)) {
    fs$block <- items_meta$block[match(fs$Item, items_meta$id)]
  } else {
    fs$block <- gsub("[0-9]+$", "", fs$Item)
  }

  # Order by Z_Range ascending (consensus at top)
  fs <- fs[order(fs$Z_Range), ]

  # Optional trimming: top n consensus + top n distinguishing
  if (!is.null(n_top) && n_top < nrow(fs)) {
    n_show <- min(n_top, floor(nrow(fs) / 2))
    keep <- c(seq_len(n_show), seq(nrow(fs) - n_show + 1, nrow(fs)))
    fs <- fs[unique(keep), ]
  }

  fs$item_ordered <- factor(fs$Item, levels = fs$Item)

  # Reshape to long
  long <- do.call(rbind, lapply(fac_cols, function(fc) {
    data.frame(
      item         = fs$Item,
      item_ordered = fs$item_ordered,
      block        = fs$block,
      z_range      = fs$Z_Range,
      factor       = gsub("fsc_", "F", fc),
      z_score      = fs[[fc]],
      stringsAsFactors = FALSE
    )
  }))
  long$factor <- factor(long$factor)

  block_colors <- .block_palette(sort(unique(long$block)))
  n_fac <- length(fac_cols)
  fac_shapes <- c(16, 17, 15, 18, 3, 4, 8)[seq_len(n_fac)]

  p <- ggplot2::ggplot(long, ggplot2::aes(x = z_score, y = item_ordered))

  # Range band (segment min–max per item)
  if (show_range_band) {
    range_df <- do.call(rbind, lapply(split(long, long$item), function(d) {
      data.frame(
        item_ordered = d$item_ordered[1],
        z_min        = min(d$z_score, na.rm = TRUE),
        z_max        = max(d$z_score, na.rm = TRUE),
        stringsAsFactors = FALSE
      )
    }))

    p <- p + ggplot2::geom_segment(
      data = range_df,
      ggplot2::aes(x = z_min, xend = z_max,
                   y = item_ordered, yend = item_ordered),
      color = "grey70", linewidth = 0.8, lineend = "round"
    )
  }

  p <- p +
    ggplot2::geom_point(
      ggplot2::aes(color = block, shape = factor),
      size = 2.8, stroke = 0.5
    ) +
    ggplot2::scale_color_manual(values = block_colors, name = "Block") +
    ggplot2::scale_shape_manual(values = fac_shapes, name = "Q-Factor") +
    ggplot2::scale_x_continuous(name = "Factor z-score") +
    ggplot2::scale_y_discrete(name = NULL) +
    theme_qmccm() +
    ggplot2::theme(
      panel.grid.major.y = ggplot2::element_line(
        color = "grey95", linewidth = 0.3
      ),
      panel.grid.major.x = ggplot2::element_line(
        color = "grey90", linewidth = 0.3
      )
    ) +
    ggplot2::labs(
      title    = title,
      subtitle = paste0(
        "Ordered by Z_Range: consensus (top) ",
        "\u2192 contested (bottom)"
      )
    )

  # Consensus zone shading (top items)
  n_items <- length(unique(long$item))
  if (n_items >= 10) {
    p <- p +
      ggplot2::annotate(
        "rect",
        xmin = -Inf, xmax = Inf,
        ymin = 0.5, ymax = min(5.5, n_items * 0.2),
        fill = "#228833", alpha = 0.04
      ) +
      ggplot2::annotate(
        "text",
        x = max(long$z_score, na.rm = TRUE) * 0.95,
        y = 1.5,
        label = "Consensus",
        color = "#228833", fontface = "italic", size = 3, hjust = 1
      )
  }

  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 3: BLOCK WEIGHT COMPARISON
# ═════════════════════════════════════════════════════════════════════
#
# Grouped bar chart comparing block weights across conditions
# (pooled vs subgroup, or different weighting modes).
# Supports Table 2, Table 4, Table 10.
# ═════════════════════════════════════════════════════════════════════

#' Compare block weight vectors
#'
#' @param weights_list Named list of named numeric vectors.
#'   Example: list(Pooled = c(A=0.05, ...), F1 = c(...)).
#' @param block_meta Optional data frame with id, label_short.
#' @param title Plot title.
#' @param style "bar" (default) or "dot" (Cleveland dot plot).
#' @return A ggplot object.
#' @export
plot_block_weights <- function(weights_list,
                               block_meta = NULL,
                               title = "Block Weight Comparison",
                               style = "bar") {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required.")

  df_list <- lapply(names(weights_list), function(nm) {
    w <- weights_list[[nm]]
    data.frame(
      block  = names(w),
      weight = as.numeric(w),
      source = nm,
      stringsAsFactors = FALSE
    )
  })
  df <- do.call(rbind, df_list)

  if (!is.null(block_meta)) {
    lbl <- block_meta$label_short[match(df$block, block_meta$id)]
    if (all(is.na(lbl)))
      lbl <- block_meta$label_en[match(df$block, block_meta$id)]
    df$block_label <- lbl
  } else {
    df$block_label <- paste0("Block ", df$block)
  }

  df$block_label <- factor(df$block_label, levels = unique(df$block_label))
  df$source <- factor(df$source, levels = names(weights_list))
  block_colors <- .block_palette(sort(unique(df$block)))

  if (style == "bar") {
    p <- ggplot2::ggplot(df,
                         ggplot2::aes(x = block_label, y = weight, fill = block)
    ) +
      ggplot2::geom_col(
        ggplot2::aes(group = source),
        position = ggplot2::position_dodge(width = 0.75),
        width = 0.65, color = "white", linewidth = 0.3
      ) +
      ggplot2::geom_text(
        ggplot2::aes(label = sprintf("%.3f", weight), group = source),
        position = ggplot2::position_dodge(width = 0.75),
        vjust = -0.4, size = 2.8
      ) +
      ggplot2::scale_fill_manual(values = block_colors, guide = "none") +
      ggplot2::facet_wrap(~ source, nrow = 1) +
      ggplot2::scale_y_continuous(
        name = expression(W[b]),
        expand = ggplot2::expansion(mult = c(0, 0.15))
      ) +
      ggplot2::scale_x_discrete(name = NULL)
  } else {
    p <- ggplot2::ggplot(df,
                         ggplot2::aes(x = weight, y = block_label, color = source)
    ) +
      ggplot2::geom_point(size = 3.5) +
      ggplot2::geom_segment(
        ggplot2::aes(x = 0, xend = weight,
                     y = block_label, yend = block_label),
        linewidth = 0.5
      ) +
      ggplot2::scale_x_continuous(
        name = expression(W[b]),
        expand = ggplot2::expansion(mult = c(0, 0.1))
      ) +
      ggplot2::scale_y_discrete(name = NULL) +
      ggplot2::scale_color_brewer(palette = "Set2", name = "Source")
  }

  p <- p + theme_qmccm() + ggplot2::labs(title = title)
  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 4: FCM BOUNDARY DIAGNOSTIC
# ═════════════════════════════════════════════════════════════════════
#
# Histogram of normalized membership entropy H_r with the 0.8
# boundary threshold marked. Shows concentrated vs diffuse
# membership. Supports Section 4.6 and Table 6.
# ═════════════════════════════════════════════════════════════════════

#' Plot FCM membership entropy distribution
#'
#' @param fcm_diag List from run_group_comparison()$fcm_diagnostics,
#'   must contain an 'entropy' named numeric vector.
#' @param threshold Numeric. Boundary threshold (default 0.8).
#' @param title Plot title.
#' @return A ggplot object.
#' @export
plot_fcm_boundary <- function(fcm_diag,
                              threshold = 0.8,
                              title = "FCM Membership Entropy") {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required.")

  entropy <- fcm_diag$entropy
  if (is.null(entropy)) stop("fcm_diag must contain an 'entropy' vector.")

  df <- data.frame(
    respondent = names(entropy),
    H_r        = as.numeric(entropy),
    stringsAsFactors = FALSE
  )
  df$boundary <- df$H_r > threshold
  n_boundary  <- sum(df$boundary)
  n_total     <- nrow(df)
  pct         <- round(100 * n_boundary / n_total)

  p <- ggplot2::ggplot(df, ggplot2::aes(x = H_r)) +
    ggplot2::geom_histogram(
      ggplot2::aes(fill = boundary),
      binwidth = 0.05, color = "white", linewidth = 0.3,
      boundary = 0
    ) +
    ggplot2::geom_vline(
      xintercept = threshold,
      linetype = "dashed", color = "#CC0000", linewidth = 0.7
    ) +
    ggplot2::annotate(
      "text",
      x = threshold + 0.02, y = Inf,
      label = paste0(
        "Boundary: ", n_boundary, "/", n_total,
        " (", pct, "%)"
      ),
      hjust = 0, vjust = 1.5,
      color = "#CC0000", fontface = "italic", size = 3.5
    ) +
    ggplot2::scale_fill_manual(
      values = c("FALSE" = "#4477AA", "TRUE" = "#EE6677"),
      labels = c("Concentrated", "Diffuse"),
      name   = "Membership"
    ) +
    ggplot2::scale_x_continuous(
      name   = expression(H[r] ~ "(normalized membership entropy)"),
      limits = c(0, 1),
      breaks = seq(0, 1, 0.2)
    ) +
    ggplot2::scale_y_continuous(
      name   = "Count",
      expand = ggplot2::expansion(mult = c(0, 0.1))
    ) +
    theme_qmccm() +
    ggplot2::labs(title = title)

  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# VISUALIZATION 5: CRITERIA WEIGHT PROFILES
# ═════════════════════════════════════════════════════════════════════
#
# Parallel coordinate plot comparing criterion weights across
# elicitation modes. Supports Table 5 (Section 4.5).
# ═════════════════════════════════════════════════════════════════════

#' Compare criterion weight profiles across methods
#'
#' @param weights_df Data frame. First column = criterion IDs,
#'   remaining columns = weights per method (as in Table 5).
#' @param title Plot title.
#' @param style "parallel" (default) or "bar".
#' @return A ggplot object.
#' @export
plot_criteria_weights <- function(weights_df,
                                  title = "Criterion Weight Profiles",
                                  style = "parallel") {

  if (!requireNamespace("ggplot2", quietly = TRUE))
    stop("Package 'ggplot2' required.")

  id_col      <- colnames(weights_df)[1]
  method_cols <- setdiff(colnames(weights_df), id_col)

  long <- do.call(rbind, lapply(method_cols, function(mc) {
    data.frame(
      criterion = weights_df[[id_col]],
      method    = mc,
      weight    = as.numeric(weights_df[[mc]]),
      stringsAsFactors = FALSE
    )
  }))

  long$criterion <- factor(long$criterion, levels = weights_df[[id_col]])
  long$method    <- factor(long$method, levels = method_cols)

  if (style == "parallel") {
    p <- ggplot2::ggplot(long,
                         ggplot2::aes(x = criterion, y = weight,
                                      group = method, color = method)
    ) +
      ggplot2::geom_line(linewidth = 0.8) +
      ggplot2::geom_point(size = 2.5) +
      ggplot2::scale_y_continuous(
        name   = "Weight",
        limits = c(0, NA),
        expand = ggplot2::expansion(mult = c(0, 0.05))
      ) +
      ggplot2::scale_x_discrete(name = NULL) +
      ggplot2::scale_color_brewer(palette = "Set2", name = "Method")
  } else {
    p <- ggplot2::ggplot(long,
                         ggplot2::aes(x = criterion, y = weight, fill = method)
    ) +
      ggplot2::geom_col(
        position = ggplot2::position_dodge(width = 0.75),
        width    = 0.65
      ) +
      ggplot2::scale_y_continuous(
        name   = "Weight",
        expand = ggplot2::expansion(mult = c(0, 0.05))
      ) +
      ggplot2::scale_x_discrete(name = NULL) +
      ggplot2::scale_fill_brewer(palette = "Set2", name = "Method")
  }

  p <- p + theme_qmccm() + ggplot2::labs(title = title)
  return(p)
}


# ═════════════════════════════════════════════════════════════════════
# CONVENIENCE: SAVE PUBLICATION FIGURE
# ═════════════════════════════════════════════════════════════════════

#' Save a Q-MCCM plot with publication defaults
#'
#' @param plot A ggplot object.
#' @param filename Output file path (extension determines format).
#' @param width,height Dimensions in inches.
#' @param dpi Resolution (default 300).
#' @param ... Passed to ggplot2::ggsave().
#' @export
save_qmccm_plot <- function(plot, filename,
                            width = 7, height = 5,
                            dpi = 300, ...) {
  ggplot2::ggsave(
    filename = filename,
    plot     = plot,
    width    = width,
    height   = height,
    dpi      = dpi,
    units    = "in",
    ...
  )
}


# ═════════════════════════════════════════════════════════════════════
# USAGE EXAMPLES (not exported — run interactively or in test script)
# ═════════════════════════════════════════════════════════════════════
#
# # After running the validation script:
#
# items_meta <- qmccm:::build_item_meta()
#
# # --- Figure 1: Consensus pyramid (Section 4.2) ---
# p1 <- plot_pyramid(
#   qgrid      = results_A_std$track_a$integration$qgrid,
#   scores     = colMeans(results_A_std$track_a$integration$s_star),
#   items_meta = items_meta,
#   title      = "Track A Consensus Pyramid (sym7_32; VIKOR; n = 15)"
# )
# save_qmccm_plot(p1, "fig_pyramid_trackA.pdf", width = 8, height = 5)
#
# # --- Figure 2: Strategic filtering comparison (Section 4.4) ---
# p2 <- plot_pyramid_comparison(
#   tiers_left   = results_B_global$track_b$integration$qgrid,
#   tiers_right  = results_dual$track_b$integration$qgrid,
#   items_meta   = items_meta,
#   scores_left  = colMeans(results_B_global$track_b$integration$s_star),
#   scores_right = colMeans(results_dual$track_b$integration$s_star),
#   title_left   = "Demand-only (equal W)",
#   title_right  = "Integrated S* (expert W)",
#   title        = "Strategic Filtering: Demand vs Integrated Ranking"
# )
# save_qmccm_plot(p2, "fig_filtering.pdf", width = 12, height = 5)
#
# # --- Figure 3: Divergence map (Section 4.7.1) ---
# p3 <- plot_divergence_map(
#   factor_scores = gs_std$analysis3_individual_differences$factor_scores,
#   items_meta    = items_meta,
#   title         = "Consensus vs Contested Items (Balanced Panel)"
# )
# save_qmccm_plot(p3, "fig_divergence.pdf", width = 8, height = 9)
#
# # --- Figure 4: Block weights by subgroup (Table 10) ---
# p4 <- plot_block_weights(
#   weights_list = list(
#     "F1 (Biostatistician)"    = c(A=0.078, B=0.312, C=0.121, D=0.245, E=0.244),
#     "F2 (Clinician_Educator)" = c(A=0.089, B=0.156, C=0.298, D=0.351, E=0.106)
#   ),
#   title = "Subgroup Block Weights (Polarized Panel)"
# )
# save_qmccm_plot(p4, "fig_subgroup_weights.pdf", width = 9, height = 4)
#
# # --- Figure 5: FCM boundary diagnostic (Section 4.6) ---
# p5 <- plot_fcm_boundary(
#   fcm_diag = grp_fcm$fcm_diagnostics,
#   title    = "FCM Membership Entropy (n = 30; G = 3)"
# )
# save_qmccm_plot(p5, "fig_fcm_boundary.pdf", width = 6, height = 4)
#
# # --- Figure 6: Criterion weight profiles (Table 5) ---
# p6 <- plot_criteria_weights(
#   weights_df = weights_table,  # from test script
#   title      = "Criterion Weight Profiles Across Elicitation Modes"
# )
# save_qmccm_plot(p6, "fig_criteria_weights.pdf", width = 8, height = 5)
