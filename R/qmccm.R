# 01_parse_expert_survey.R
# ─────────────────────────────────────────────────────────────────────
# Default metadata for evidence synthesis competency framework.
#
# Domain:  Evidence Synthesis Methods for Health Sciences Education
# Context: Structuring a training programme where experts (biostatisticians,
#          clinician-educators, methodologists) prioritise competency items
#          and students self-assess their learning needs.
#
# Multivariate item classification grounded in:
#   knowledge_type  – Declarative / Procedural / Strategic
#       Anderson & Krathwohl (2001) revised Bloom taxonomy;
#       Anderson (1982) ACT-R d# 01_parse_expert_survey.R
# ─────────────────────────────────────────────────────────────────────
# Default metadata for evidence synthesis competency framework.
#
# Domain:  Evidence Synthesis Methods for Health Sciences Education
# Context: Structuring a training programme where experts (biostatisticians,
#          clinician-educators, methodologists) prioritise competency items
#          and students self-assess their learning needs.
#
# Multivariate item classification grounded in:
#   knowledge_type  – Declarative / Procedural / Strategic
#       Anderson & Krathwohl (2001) revised Bloom taxonomy;
#       Anderson (1982) ACT-R declarative→procedural compilation;
#       Paris, Lipson & Wixson (1983) conditional/strategic knowledge.
#   orientation     – Receptive / Productive
#       Council of Europe (2001) CEFR receptive–productive distinction,
#       adapted to statistical literacy: interpreting vs conducting.
#   tool_mediated   – Yes / No
#       Vygotsky (1978) mediation; Engeström (1987) Activity Theory –
#       whether the skill requires computational software/tools.
# ─────────────────────────────────────────────────────────────────────
build_item_meta <- function() {
  tibble::tribble(
    ~id, ~block, ~label_en,
    # Block A: Descriptive & Exploratory Analysis
    "A1", "A", "Central tendency and dispersion measures",
    "A2", "A", "Data visualization and chart selection",
    "A3", "A", "Exploratory data analysis workflow",
    "A4", "A", "Missing data patterns and impact",
    "A5", "A", "Distribution identification and normality",
    "A6", "A", "Effect size calculation and interpretation",
    # Block B: Inferential Methods & Hypothesis Testing
    "B1", "B", "Null hypothesis significance testing framework",
    "B2", "B", "Confidence interval construction",
    "B3", "B", "Parametric vs non-parametric test selection",
    "B4", "B", "Multiple comparison correction methods",
    "B5", "B", "Sample size and power analysis",
    "B6", "B", "Type I/II error and decision theory",
    # Block C: Study Design & Causal Reasoning
    "C1", "C", "Experimental vs observational design taxonomy",
    "C2", "C", "Randomization and blinding procedures",
    "C3", "C", "Confounding identification and control",
    "C4", "C", "Internal and external validity assessment",
    "C5", "C", "Directed acyclic graphs for causal reasoning",
    "C6", "C", "Propensity score and matching methods",
    # Block D: Systematic Review & Meta-Analysis
    "D1", "D", "Systematic search strategy formulation",
    "D2", "D", "Risk of bias and quality appraisal tools",
    "D3", "D", "Fixed vs random effects meta-analytic models",
    "D4", "D", "Heterogeneity assessment (I-squared, Q)",
    "D5", "D", "Publication bias detection methods",
    "D6", "D", "GRADE framework for evidence certainty",
    # Block E: Bayesian & Advanced Synthesis
    "E1", "E", "Prior specification and elicitation",
    "E2", "E", "Posterior interpretation and credible intervals",
    "E3", "E", "Bayesian model comparison and selection",
    "E4", "E", "Hierarchical and multilevel modeling",
    "E5", "E", "Network meta-analysis",
    "E6", "E", "Individual participant data synthesis",
    "E7", "E", "Sensitivity and subgroup analysis design",
    "E8", "E", "Living systematic review methodology"
  )
}
build_criteria_meta <- function() {
  tibble::tribble(
    ~id, ~label_en, ~type,
    "CR1", "Curricular urgency",          "max",
    "CR2", "Prerequisite dependency",     "max",
    "CR3", "Self-study difficulty",       "max",
    "CR4", "Cross-disciplinary transfer", "max",
    "CR5", "Assessment feasibility",      "max",
    "CR6", "Practice relevance",          "max"
  )
}
build_block_meta <- function() {
  tibble::tribble(
    ~id, ~label_en, ~label_short, ~n_items,
    "A", "Descriptive & Exploratory Analysis",    "Descriptive",  6L,
    "B", "Inferential Methods & Hypothesis Testing", "Inferential", 6L,
    "C", "Study Design & Causal Reasoning",       "Causal",       6L,
    "D", "Systematic Review & Meta-Analysis",     "Meta-Analysis", 6L,
    "E", "Bayesian & Advanced Synthesis",         "Bayesian",     8L
  )
}
build_item_variables <- function() {
  # Grounded in Anderson & Krathwohl (2001), CEFR (2001), Engestrom (1987)
  tibble::tribble(
    ~id, ~knowledge_type, ~orientation, ~tool_mediated,
    "A1", "Declarative",  "Receptive",  "No",
    "A2", "Procedural",   "Productive", "Yes",
    "A3", "Procedural",   "Productive", "Yes",
    "A4", "Procedural",   "Receptive",  "Yes",
    "A5", "Procedural",   "Receptive",  "Yes",
    "A6", "Declarative",  "Productive", "No",
    "B1", "Declarative",  "Receptive",  "No",
    "B2", "Procedural",   "Productive", "No",
    "B3", "Strategic",    "Receptive",  "No",
    "B4", "Procedural",   "Productive", "Yes",
    "B5", "Procedural",   "Productive", "Yes",
    "B6", "Declarative",  "Receptive",  "No",
    "C1", "Declarative",  "Receptive",  "No",
    "C2", "Procedural",   "Productive", "No",
    "C3", "Strategic",    "Receptive",  "No",
    "C4", "Strategic",    "Receptive",  "No",
    "C5", "Declarative",  "Receptive",  "Yes",
    "C6", "Procedural",   "Productive", "Yes",
    "D1", "Procedural",   "Productive", "Yes",
    "D2", "Strategic",    "Receptive",  "No",
    "D3", "Procedural",   "Productive", "Yes",
    "D4", "Procedural",   "Productive", "Yes",
    "D5", "Procedural",   "Productive", "Yes",
    "D6", "Strategic",    "Receptive",  "No",
    "E1", "Procedural",   "Productive", "No",
    "E2", "Declarative",  "Receptive",  "No",
    "E3", "Strategic",    "Receptive",  "Yes",
    "E4", "Procedural",   "Productive", "Yes",
    "E5", "Procedural",   "Productive", "Yes",
    "E6", "Procedural",   "Productive", "Yes",
    "E7", "Strategic",    "Productive", "Yes",
    "E8", "Strategic",    "Receptive",  "No"
  )
}
#' @export
parse_expert_survey <- function(filepath,
                                sep = "\t",
                                skip_rows = 0,
                                block_cols = 1:5,
                                criteria_col = 6,
                                mcdm_cols = 7:36,
                                closing_cols = 37:40,
                                item_meta = NULL,
                                criteria_meta = NULL,
                                block_meta = NULL,
                                item_variables = NULL,
                                qsort_preset = "sym7_32") {
  if (is.null(item_meta)) item_meta <- build_item_meta()
  if (is.null(criteria_meta)) criteria_meta <- build_criteria_meta()
  if (is.null(block_meta)) block_meta <- build_block_meta()
  if (is.null(item_variables)) item_variables <- build_item_variables()
  raw <- read.delim(filepath, sep = sep, skip = skip_rows,
                    header = FALSE, stringsAsFactors = FALSE,
                    check.names = FALSE, fileEncoding = "UTF-8")
  n_resp <- nrow(raw)
  item_ids <- item_meta$id
  criteria_ids <- criteria_meta$id
  block_ids <- block_meta$id
  rankings_mat <- matrix(NA_integer_, nrow = n_resp, ncol = length(item_ids),
                         dimnames = list(paste0("R", seq_len(n_resp)), item_ids))
  for (r in seq_len(n_resp)) {
    all_ranks <- integer(0)
    blocks <- unique(item_meta$block)
    for (i in seq_along(blocks)) {
      block_items <- item_meta$id[item_meta$block == blocks[i]]
      ranking_str <- as.character(raw[r, block_cols[i]])
      ids <- trimws(strsplit(trimws(ranking_str), ";")[[1]])
      ids <- ids[ids != ""]
      # Try direct ID match first, then substring match on label
      matched_ids <- character(0)
      for (txt in ids) {
        if (txt %in% block_items) {
          matched_ids <- c(matched_ids, txt)
        } else {
          found <- FALSE
          for (j in seq_len(nrow(item_meta))) {
            if (item_meta$block[j] == blocks[i] && grepl(txt, item_meta$label_en[j], fixed = TRUE)) {
              matched_ids <- c(matched_ids, item_meta$id[j])
              found <- TRUE
              break
            }
          }
          if (!found) {
            warning("No match for: ", substr(txt, 1, 40))
            matched_ids <- c(matched_ids, NA_character_)
          }
        }
      }
      ranks <- setNames(seq_along(matched_ids), matched_ids)
      all_ranks <- c(all_ranks, ranks)
    }
    rankings_mat[r, names(all_ranks)] <- as.integer(all_ranks)
  }
  criteria_rank_mat <- matrix(NA_integer_, nrow = n_resp, ncol = length(criteria_ids),
                              dimnames = list(paste0("R", seq_len(n_resp)), criteria_ids))
  for (r in seq_len(n_resp)) {
    crit_str <- as.character(raw[r, criteria_col])
    cids <- trimws(strsplit(trimws(crit_str), ";")[[1]])
    cids <- cids[cids != ""]
    for (pos in seq_along(cids)) {
      if (cids[pos] %in% criteria_ids) criteria_rank_mat[r, cids[pos]] <- pos
    }
  }
  mcdm_raw <- as.matrix(raw[, mcdm_cols])
  mode(mcdm_raw) <- "integer"
  n_blocks <- length(block_ids)
  n_crit <- length(criteria_ids)
  mcdm_array <- array(NA_integer_,
                      dim = c(n_resp, n_blocks, n_crit),
                      dimnames = list(paste0("R", seq_len(n_resp)), block_ids, criteria_ids))
  for (cr in seq_len(n_crit)) {
    col_start <- (cr - 1) * n_blocks + 1
    col_end <- cr * n_blocks
    mcdm_array[, , cr] <- mcdm_raw[, col_start:col_end]
  }
  closing_df <- if (length(closing_cols) > 0 && max(closing_cols) <= ncol(raw)) {
    raw[, closing_cols, drop = FALSE]
  } else {
    data.frame(row.names = paste0("R", seq_len(n_resp)))
  }
  rownames(closing_df) <- paste0("R", seq_len(n_resp))
  qdata <- list(
    type = "ranking",
    meta = list(
      items = item_meta[, c("id", "block", "label_en")],
      criteria = criteria_meta[, c("id", "label_en", "type")],
      blocks = block_meta,
      item_variables = item_variables,
      qsort_preset = qsort_preset
    ),
    rankings = as.data.frame(rankings_mat),
    criteria_rank = as.data.frame(criteria_rank_mat),
    mcdm = mcdm_array,
    closing = closing_df
  )
  return(qdata)
}
# 02_parse_likert_survey.R
#' @export
parse_likert_survey <- function(data,
                                items_meta,
                                blocks_meta = NULL,
                                item_columns = NULL,
                                scale_range = c(1, 7),
                                direction = "high_is_important",
                                rank_scope = "global",
                                qsort_preset = "sym7_32",
                                respondent_ids = NULL,
                                closing_columns = NULL,
                                item_variables = NULL) {
  if (is.character(data) && length(data) == 1 && file.exists(data)) {
    data <- read.csv(data, stringsAsFactors = FALSE, check.names = FALSE)
  }
  data <- as.data.frame(data)
  item_ids <- items_meta$id
  n_items <- length(item_ids)
  if (is.null(item_columns)) {
    matched <- intersect(item_ids, colnames(data))
    if (length(matched) == n_items) {
      item_columns <- item_ids
    } else {
      stop("Cannot auto-detect item columns. Provide item_columns mapping.")
    }
  }
  if (is.character(item_columns) && !is.null(names(item_columns))) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- names(item_columns)
  } else if (is.character(item_columns)) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- item_ids
  } else if (is.numeric(item_columns)) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- item_ids
  }
  mode(item_mat) <- "numeric"
  n_resp <- nrow(item_mat)
  if (is.null(respondent_ids)) respondent_ids <- paste0("R", seq_len(n_resp))
  rownames(item_mat) <- respondent_ids
  val_range <- range(item_mat, na.rm = TRUE)
  if (val_range[1] < scale_range[1] || val_range[2] > scale_range[2]) {
    warning("Values outside declared scale_range detected.")
  }
  if (direction == "high_is_competent") {
    need_mat <- -item_mat
  } else {
    need_mat <- item_mat
  }
  set.seed(1)
  if (rank_scope == "global") {
    rank_mat <- t(apply(need_mat, 1, function(x) {
      r <- rep(NA_integer_, length(x))
      ok <- !is.na(x)
      x2 <- x[ok] + runif(sum(ok), -1e-6, 1e-6)
      r[ok] <- rank(-x2, ties.method = "first")
      r
    }))
  } else {
    blocks <- unique(items_meta$block)
    rank_mat <- matrix(NA_integer_, nrow = n_resp, ncol = n_items)
    for (b in blocks) {
      idx <- which(items_meta$block == b)
      for (r in seq_len(n_resp)) {
        vals <- need_mat[r, idx]
        ok <- !is.na(vals)
        if (sum(ok) > 0) {
          v2 <- vals[ok] + runif(sum(ok), -1e-6, 1e-6)
          rank_mat[r, idx[ok]] <- rank(-v2, ties.method = "first")
        }
      }
    }
  }
  colnames(rank_mat) <- item_ids
  rownames(rank_mat) <- respondent_ids
  closing_df <- data.frame(row.names = respondent_ids)
  if (!is.null(closing_columns)) {
    closing_df <- data[, closing_columns, drop = FALSE]
    rownames(closing_df) <- respondent_ids
  }
  if (is.null(blocks_meta)) {
    block_ids <- unique(items_meta$block)
    blocks_meta <- data.frame(
      id = block_ids,
      label_en = block_ids,
      n_items = as.integer(table(items_meta$block)[block_ids]),
      stringsAsFactors = FALSE
    )
  }
  qdata <- list(
    type = "rating",
    meta = list(
      items = items_meta[, intersect(c("id", "block", "label_en"), colnames(items_meta))],
      blocks = blocks_meta,
      item_variables = item_variables,
      qsort_preset = qsort_preset,
      scale_range = scale_range,
      direction = direction,
      rank_scope = rank_scope
    ),
    item_scores = item_mat,
    rankings = as.data.frame(rank_mat),
    closing = closing_df
  )
  return(qdata)
}
#' @export
likert_to_standardized <- function(item_scores, direction = "high_is_important") {
  if (direction == "high_is_competent") item_scores <- -item_scores
  t(apply(item_scores, 1, function(x) {
    ok <- !is.na(x)
    if (sum(ok) < 2) return(x)
    mu <- mean(x[ok])
    s <- sd(x[ok])
    if (s == 0) s <- 1
    x[ok] <- (x[ok] - mu) / s
    x
  }))
}
# 03_generate_test_data.R
# ─────────────────────────────────────────────────────────────────────
# Three test data generators for the Q-MCCM package.
#
# Domain: Evidence synthesis curriculum design.
# Expert profiles represent distinct stakeholder perspectives:
#   Biostatistician – values inference (B) and advanced methods (E)
#   Clinician_Educator – values study design (C) and systematic review (D)
#   Methodologist – values meta-analysis (D) and Bayesian methods (E)
#
# Student profiles represent perceived learning needs:
#   Novice – high need for basics (A, B)
#   Intermediate – balanced, recognises review importance (C, D)
#   Advanced – highest need for Bayesian/advanced (D, E)
# ─────────────────────────────────────────────────────────────────────
.default_items <- function() {
  build_item_meta()[, c("id", "block", "label_en")]
}
.default_criteria <- function() {
  tibble::tribble(
    ~id, ~label_en, ~type,
    "CR1", "Curricular urgency",          "max",
    "CR2", "Prerequisite dependency",     "max",
    "CR3", "Self-study difficulty",       "max",
    "CR4", "Cross-disciplinary transfer", "max",
    "CR5", "Assessment feasibility",      "max",
    "CR6", "Practice relevance",          "max"
  )
}
.default_blocks <- function() {
  tibble::tribble(
    ~id, ~label_en, ~n_items,
    "A", "Descriptive & Exploratory Analysis",       6L,
    "B", "Inferential Methods & Hypothesis Testing", 6L,
    "C", "Study Design & Causal Reasoning",          6L,
    "D", "Systematic Review & Meta-Analysis",        6L,
    "E", "Bayesian & Advanced Synthesis",            8L
  )
}
.default_item_variables <- function() {
  build_item_variables()
}
# MCDM baselines: 5 blocks x 6 criteria on 1-7 Likert
# Each row = block (A-E), each col = criterion (CR1-CR6)
.mcdm_baselines <- function() {
  list(
    # Biostatistician: inference (B) and Bayesian (E) important,
    # descriptive (A) less urgent, values technical rigour
    Biostatistician = matrix(c(
      4,3,3,5,5,4,  # A: moderate urgency, moderate relevance
      7,5,5,6,5,6,  # B: high urgency, high transfer, high relevance
      5,4,4,5,4,5,  # C: moderate
      5,5,5,6,4,6,  # D: high dependency, high relevance
      6,4,6,5,3,5   # E: high difficulty, moderate transfer
    ), nrow = 5, byrow = TRUE),
    # Clinician-Educator: study design (C) and systematic review (D) paramount,
    # Bayesian (E) less urgent, values practice applicability
    Clinician_Educator = matrix(c(
      5,3,2,4,6,5,  # A: feasible to assess, practice relevant
      5,4,4,5,5,6,  # B: needed for practice
      7,5,4,5,5,7,  # C: very urgent and practice relevant
      7,6,5,6,4,7,  # D: highest urgency and dependency
      3,3,6,4,3,3   # E: low urgency, hard to self-study
    ), nrow = 5, byrow = TRUE),
    # Methodologist: meta-analysis (D) and Bayesian (E) core,
    # descriptive (A) foundational but not urgent
    Methodologist = matrix(c(
      4,4,2,5,6,4,  # A: foundational, high feasibility
      5,5,4,6,5,5,  # B: broad transfer
      5,4,4,4,4,5,  # C: important but less urgent
      7,6,5,7,4,6,  # D: core - highest dependency and transfer
      7,5,6,6,3,6   # E: core - highest urgency and difficulty
    ), nrow = 5, byrow = TRUE)
  )
}
# Item-level importance baselines (1-7 Likert perceived importance)
.item_priority_baselines <- function() {
  list(
    Biostatistician = c(
      A1=4, A2=4, A3=5, A4=4, A5=5, A6=5,
      B1=6, B2=6, B3=5, B4=6, B5=7, B6=6,
      C1=4, C2=4, C3=5, C4=5, C5=5, C6=5,
      D1=5, D2=5, D3=6, D4=6, D5=6, D6=5,
      E1=6, E2=6, E3=6, E4=7, E5=6, E6=5, E7=6, E8=5
    ),
    Clinician_Educator = c(
      A1=5, A2=5, A3=4, A4=3, A5=4, A6=5,
      B1=5, B2=5, B3=5, B4=4, B5=5, B6=4,
      C1=6, C2=7, C3=6, C4=7, C5=4, C6=4,
      D1=7, D2=7, D3=6, D4=6, D5=5, D6=7,
      E1=3, E2=3, E3=3, E4=4, E5=4, E6=4, E7=5, E8=5
    ),
    Methodologist = c(
      A1=4, A2=4, A3=4, A4=4, A5=4, A6=5,
      B1=5, B2=5, B3=5, B4=5, B5=6, B6=5,
      C1=5, C2=5, C3=5, C4=5, C5=6, C6=6,
      D1=6, D2=6, D3=7, D4=7, D5=7, D6=6,
      E1=7, E2=6, E3=7, E4=7, E5=7, E6=6, E7=6, E8=6
    )
  )
}
# Student-perceived need baselines (1-7 Likert self-assessed need)
.student_need_baselines <- function() {
  list(
    Novice = c(
      A1=7, A2=6, A3=6, A4=5, A5=6, A6=5,
      B1=6, B2=6, B3=6, B4=5, B5=5, B6=5,
      C1=4, C2=4, C3=3, C4=4, C5=3, C6=3,
      D1=4, D2=4, D3=3, D4=3, D5=3, D6=3,
      E1=3, E2=3, E3=2, E4=3, E5=2, E6=2, E7=3, E8=3
    ),
    Intermediate = c(
      A1=4, A2=5, A3=5, A4=4, A5=5, A6=5,
      B1=5, B2=5, B3=5, B4=5, B5=6, B6=5,
      C1=5, C2=5, C3=5, C4=5, C5=4, C6=4,
      D1=6, D2=6, D3=5, D4=5, D5=5, D6=5,
      E1=4, E2=4, E3=4, E4=5, E5=5, E6=4, E7=5, E8=5
    ),
    Advanced = c(
      A1=3, A2=3, A3=3, A4=3, A5=3, A6=4,
      B1=3, B2=3, B3=4, B4=5, B5=5, B6=4,
      C1=5, C2=4, C3=5, C4=5, C5=6, C6=6,
      D1=6, D2=5, D3=6, D4=6, D5=6, D6=5,
      E1=7, E2=6, E3=7, E4=7, E5=7, E6=6, E7=6, E8=6
    )
  )
}
.noisy_likert <- function(base_val, sd = 0.9, lo = 1L, hi = 7L) {
  vals <- round(rnorm(length(base_val), base_val, sd))
  as.integer(pmin(pmax(vals, lo), hi))
}
.make_rank_vector <- function(x) {
  ok <- !is.na(x)
  r <- rep(NA_integer_, length(x))
  r[ok] <- rank(-x[ok], ties.method = "first")
  as.integer(r)
}
.make_within_block_ranks <- function(u, items) {
  out <- setNames(rep(NA_integer_, length(u)), names(u))
  for (blk in unique(items$block)) {
    ids <- items$id[items$block == blk]
    ord <- order(-u[ids], ids)
    out[ids[ord]] <- seq_along(ids)
  }
  out
}
.criteria_priority_baselines <- function(criteria_ids = paste0("CR", 1:6)) {
  bases <- .mcdm_baselines()
  lapply(bases, function(mat) {
    v <- colMeans(mat, na.rm = TRUE)
    v <- as.numeric(v)
    names(v) <- criteria_ids
    v
  })
}
.generate_criteria_rank <- function(profile, criteria_ids, sd_noise = 0.25) {
  base <- .criteria_priority_baselines(criteria_ids)[[profile]]
  if (is.null(base)) stop("No criteria baseline found for profile: ", profile)
  u <- as.numeric(base) + rnorm(length(base), 0, sd_noise)
  names(u) <- criteria_ids
  .make_rank_vector(u)
}
# Internal helper now handles the viewpoint injection automatically
.generate_expert_u <- function(profile, items,
                               sd_person = 0.4, sd_block = 0.6,
                               sd_item = 0.5, sd_noise = 0.8) {

  # 1. Define the strategic preference gradients (the "viewpoints")
  pref_order <- list(
    Biostatistician = list(
      A = 1:6, B = 1:6, C = 6:1, D = 6:1, E = 1:8
    ),
    Clinician_Educator = list(
      A = 1:6, B = 6:1, C = 1:6, D = 1:6, E = 8:1
    ),
    Methodologist = list( # Added a default for Methodologists
      A = 1:6, B = 1:6, C = 1:6, D = 1:6, E = 1:8
    )
  )

  # 2. Extract the base signal for this specific profile
  # We convert the 1:6 rank into a "utility" score (higher = more preferred)
  u_signal <- numeric(nrow(items))
  names(u_signal) <- items$id

  prof_prefs <- pref_order[[profile]]

  if (!is.null(prof_prefs)) {
    for (blk in names(prof_prefs)) {
      blk_ids <- items$id[items$block == blk]
      # We reverse the rank so that 1 (top) becomes the highest utility
      # This ensures .make_within_block_ranks works correctly later
      u_signal[blk_ids] <- -(prof_prefs[[blk]])
    }
  } else {
    # Fallback to your old baseline if profile is unknown
    u_signal <- .item_priority_baselines()[[profile]][items$id]
  }

  # 3. Add the stochastic layers (Noise)
  person_shift <- rnorm(1, 0, sd_person)
  block_shift  <- setNames(rnorm(length(unique(items$block)), 0, sd_block), unique(items$block))
  item_shift   <- rnorm(length(u_signal), 0, sd_item)

  # Combine signal + noise
  u <- u_signal + person_shift + block_shift[items$block] + item_shift + rnorm(length(u_signal), 0, sd_noise)

  names(u) <- items$id
  return(u)
}
.generate_student_scores <- function(profile, items, scale_range = c(1, 7),
                                     sd_person = 0.6, sd_block = 0.7,
                                     sd_item = 0.5, sd_noise = 0.8) {
  base <- .student_need_baselines()[[profile]][items$id]
  if (is.null(base)) stop("No student baseline found for profile: ", profile)
  person <- rnorm(1, 0, sd_person)
  block <- setNames(rnorm(length(unique(items$block)), 0, sd_block), unique(items$block))
  item  <- rnorm(length(base), 0, sd_item)
  x <- as.numeric(base) + person + block[items$block] + item + rnorm(length(base), 0, sd_noise)
  x <- as.integer(pmin(pmax(round(x), scale_range[1]), scale_range[2]))
  names(x) <- items$id
  x
}
# ─── Generator 1: Expert survey (Track A — ranking + MCDM) ──────────
#' @export
generate_expert_testdata <- function(n_resp = 22, seed = 42,
                                     profile_counts = c(Biostatistician = 9, Clinician_Educator = 8, Methodologist = 5),
                                     qsort_preset = "sym7_32",
                                     sd_mcdm = 0.9,
                                     sd_criteria = 0.25,
                                     sd_person = 0.4, sd_block = 0.6, sd_item = 0.5, sd_noise = 0.7) {
  set.seed(seed)
  items <- .default_items()
  criteria <- .default_criteria()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  mcdm_base <- .mcdm_baselines()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  rankings_df <- data.frame(matrix(NA_integer_, n_resp, nrow(items)), row.names = rids)
  colnames(rankings_df) <- items$id
  crit_rank_df <- data.frame(matrix(NA_integer_, n_resp, nrow(criteria)), row.names = rids)
  colnames(crit_rank_df) <- criteria$id
  mcdm_array <- array(NA_integer_, dim = c(n_resp, nrow(blocks), nrow(criteria)),
                      dimnames = list(rids, blocks$id, criteria$id))
  for (i in seq_len(n_resp)) {
    prof <- profiles[i]
    u <- .generate_expert_u(
      profile = prof, items = items,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
    rankings_df[i, ] <- .make_within_block_ranks(u, items)
    crit_rank_df[i, ] <- .generate_criteria_rank(prof, criteria$id, sd_noise = sd_criteria)
    bmat <- mcdm_base[[prof]]
    if (is.null(bmat)) stop("No MCDM baseline found for profile: ", prof)
    vals <- round(rnorm(length(bmat), mean = as.vector(bmat), sd = sd_mcdm))
    vals <- pmin(pmax(vals, 1L), 7L)
    mcdm_array[i, , ] <- matrix(as.integer(vals), nrow = nrow(blocks), ncol = nrow(criteria))
  }
  closing_df <- data.frame(
    expert_profile = profiles,
    department = sample(c("Biostatistics", "Epidemiology", "Clinical Medicine", "Public Health"),
                        n_resp, replace = TRUE, prob = c(.3, .25, .25, .2)),
    stringsAsFactors = FALSE, row.names = rids
  )
  list(
    type = "ranking",
    meta = list(
      items = items, criteria = criteria, blocks = blocks,
      item_variables = item_vars, qsort_preset = qsort_preset
    ),
    rankings = rankings_df,
    criteria_rank = crit_rank_df,
    mcdm = mcdm_array,
    closing = closing_df,
    .true_profiles = profiles
  )
}
# ─── Generator 2: Student survey (Track B — Likert ratings) ─────────
#' @export
generate_likert_testdata <- function(n_resp = 80, seed = 123,
                                     profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
                                     scale_range = c(1, 7),
                                     direction = "high_is_important",
                                     rank_scope = "global",
                                     qsort_preset = "sym7_32",
                                     sd_person = 0.6, sd_block = 0.7, sd_item = 0.5, sd_noise = 0.8) {
  set.seed(seed)
  items <- .default_items()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  item_mat <- matrix(NA_integer_, nrow = n_resp, ncol = nrow(items),
                     dimnames = list(rids, items$id))
  for (i in seq_len(n_resp)) {
    item_mat[i, ] <- .generate_student_scores(
      profile = profiles[i], items = items, scale_range = scale_range,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
  }
  closing_df <- data.frame(
    student_profile = profiles,
    year_of_study = sample(1:5, n_resp, replace = TRUE, prob = c(.25, .25, .2, .15, .15)),
    stringsAsFactors = FALSE, row.names = rids
  )
  raw_df <- as.data.frame(item_mat)
  raw_df <- cbind(raw_df, closing_df)
  qdata <- parse_likert_survey(
    data = raw_df,
    items_meta = items,
    blocks_meta = blocks,
    item_columns = items$id,
    scale_range = scale_range,
    direction = direction,
    rank_scope = rank_scope,
    qsort_preset = qsort_preset,
    respondent_ids = rids,
    closing_columns = c("student_profile", "year_of_study"),
    item_variables = item_vars
  )
  qdata$.true_profiles <- profiles
  qdata
}
# ─── Generator 3: Small expert panel (edge-case test) ────────────────
# Smaller sample, asymmetric preset, some missing data.
# Tests robustness of pipeline under non-ideal conditions.
#' @export
generate_edge_case_testdata <- function(n_resp = 10, seed = 999,
                                        profile_counts = c(Biostatistician = 4, Clinician_Educator = 4, Methodologist = 2),
                                        qsort_preset = "asym5_32",
                                        missing_rate = 0.05,
                                        sd_mcdm = 1.1,
                                        sd_criteria = 0.45,
                                        sd_person = 0.6, sd_block = 0.9, sd_item = 0.7, sd_noise = 1.0) {
  set.seed(seed)
  items <- .default_items()
  criteria <- .default_criteria()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  mcdm_base <- .mcdm_baselines()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  rankings_df <- data.frame(matrix(NA_integer_, n_resp, nrow(items)), row.names = rids)
  colnames(rankings_df) <- items$id
  crit_rank_df <- data.frame(matrix(NA_integer_, n_resp, nrow(criteria)), row.names = rids)
  colnames(crit_rank_df) <- criteria$id
  mcdm_array <- array(NA_integer_, dim = c(n_resp, nrow(blocks), nrow(criteria)),
                      dimnames = list(rids, blocks$id, criteria$id))
  for (i in seq_len(n_resp)) {
    prof <- profiles[i]
    u <- .generate_expert_u(
      profile = prof, items = items,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
    rankings_df[i, ] <- .make_within_block_ranks(u, items)
    crit_rank_df[i, ] <- .generate_criteria_rank(prof, criteria$id, sd_noise = sd_criteria)
    bmat <- mcdm_base[[prof]]
    vals <- round(rnorm(length(bmat), mean = as.vector(bmat), sd = sd_mcdm))
    vals <- pmin(pmax(vals, 1L), 7L)
    mcdm_array[i, , ] <- matrix(as.integer(vals), nrow = nrow(blocks), ncol = nrow(criteria))
  }
  if (missing_rate > 0) {
    n_cells <- prod(dim(mcdm_array))
    n_missing <- round(n_cells * missing_rate)
    miss_idx <- sample(n_cells, n_missing)
    mcdm_array[miss_idx] <- NA_integer_
  }
  closing_df <- data.frame(
    expert_profile = profiles,
    stringsAsFactors = FALSE, row.names = rids
  )
  list(
    type = "ranking",
    meta = list(
      items = items, criteria = criteria, blocks = blocks,
      item_variables = item_vars, qsort_preset = qsort_preset
    ),
    rankings = rankings_df,
    criteria_rank = crit_rank_df,
    mcdm = mcdm_array,
    closing = closing_df,
    .true_profiles = profiles
  )
}
# 04_blom_transform.R
#' @export
blom_transform <- function(rankings, items_meta) {
  stopifnot(ncol(rankings) == nrow(items_meta))
  stopifnot(all(c("id", "block") %in% colnames(items_meta)))
  n_resp <- nrow(rankings)
  n_items <- ncol(rankings)
  z_mat <- matrix(NA_real_, nrow = n_resp, ncol = n_items,
                  dimnames = list(rownames(rankings), items_meta$id))
  blocks <- unique(items_meta$block)
  for (b in blocks) {
    block_mask <- items_meta$block == b
    n_g <- sum(block_mask)
    for (r in seq_len(n_resp)) {
      ranks <- as.numeric(rankings[r, block_mask])
      if (all(is.na(ranks))) next
      inverted_ranks <- n_g + 1 - ranks
      p <- (inverted_ranks - 0.375) / (n_g + 0.25)
      p <- pmin(pmax(p, 1e-9), 1 - 1e-9)
      z_mat[r, block_mask] <- qnorm(p)
    }
  }
  return(z_mat)
}
#' @export
blom_within_block <- function(rankings, items_meta) {
  blom_transform(rankings, items_meta)
}
#' @export
blom_global <- function(rankings, items_meta) {
  meta_global <- items_meta
  meta_global$block <- "ALL"
  blom_transform(rankings, meta_global)
}
#' @export
blom_auto <- function(qdata) {
  if (qdata$type == "ranking") {
    return(blom_within_block(qdata$rankings, qdata$meta$items))
  }
  scope <- qdata$meta$rank_scope
  if (is.null(scope)) scope <- "global"
  if (scope == "global") {
    return(blom_global(qdata$rankings, qdata$meta$items))
  } else {
    return(blom_within_block(qdata$rankings, qdata$meta$items))
  }
}
# 05_q_core.R
# 1. ENVIRONMENT FIX: Use an environment for presets so it is mutable
.qsort_presets <- new.env(parent = emptyenv())
# Populate defaults
assign("sym7_32", c("-3" = 2L, "-2" = 4L, "-1" = 6L, "0" = 8L, "1" = 6L, "2" = 4L, "3" = 2L), envir = .qsort_presets)
assign("sym5_32", c("-2" = 4L, "-1" = 8L, "0" = 8L, "1" = 8L, "2" = 4L), envir = .qsort_presets)
assign("sym9_32", c("-4" = 1L, "-3" = 2L, "-2" = 4L, "-1" = 6L, "0" = 6L, "1" = 6L, "2" = 4L, "3" = 2L, "4" = 1L), envir = .qsort_presets)
assign("asym5_32", c("-2" = 3L, "-1" = 6L, "0" = 10L, "1" = 8L, "2" = 5L), envir = .qsort_presets)
#' @export
get_qsort_preset <- function(preset_name) {
  if (exists(preset_name, envir = .qsort_presets)) {
    return(get(preset_name, envir = .qsort_presets))
  }
  stop("Unknown preset: ", preset_name, ". Available: ", paste(ls(envir = .qsort_presets), collapse = ", "))
}
#' @export
register_qsort_preset <- function(name, counts) {
  stopifnot(is.numeric(counts))
  stopifnot(!is.null(names(counts)))
  # FIX: as.integer() strips names by default. We must restore them.
  counts_int <- setNames(as.integer(counts), names(counts))
  assign(name, counts_int, envir = .qsort_presets)
}
#' @export
is_symmetric_counts <- function(counts) {
  # Sort labels descending to check palindromic structure
  labels_num <- as.integer(names(counts))
  if (length(labels_num) == 0) return(FALSE)
  labels_sorted <- sort(labels_num, decreasing = TRUE)
  counts_sorted <- as.integer(counts[as.character(labels_sorted)])
  identical(counts_sorted, rev(counts_sorted))
}
#' @export
reconstruct_qsort <- function(scores, counts = NULL, preset = "sym7_32", force_symmetric = FALSE) {
  if (is.null(counts)) counts <- get_qsort_preset(preset)
  # Robustly sort labels descending (highest score -> highest label)
  labels_num <- as.integer(names(counts))
  # Safety check: if names are missing, fail fast instead of producing 0s
  if (length(labels_num) == 0) stop("Counts vector must have named levels (e.g., '2', '1').")
  labels_sorted <- sort(labels_num, decreasing = TRUE)
  counts_sorted <- counts[as.character(labels_sorted)]
  if (force_symmetric) {
    if (!identical(as.integer(counts_sorted), as.integer(rev(counts_sorted)))) {
      stop("force_symmetric=TRUE but counts are not palindromic: ", paste(counts_sorted, collapse = ","))
    }
  }
  # Determine type based on actual symmetry of the counts provided
  is_sym <- identical(as.integer(counts_sorted), as.integer(rev(counts_sorted)))
  assign_one <- function(x) {
    n <- length(x)
    if (sum(counts) != n) stop("sum(counts)=", sum(counts), " but length(scores)=", n)
    ids <- names(x)
    if (is.null(ids)) ids <- sprintf("I%02d", seq_len(n))
    # Deterministic tie-breaking: score desc, then ID asc
    ord <- order(-x, ids)
    q <- integer(n)
    names(q) <- ids
    pos <- 1L
    for (lv in labels_sorted) {
      k <- counts_sorted[as.character(lv)]
      if (k > 0) {
        idx <- ord[pos:(pos + k - 1L)]
        q[idx] <- lv
        pos <- pos + k
      }
    }
    q
  }
  if (is.matrix(scores) || is.data.frame(scores)) {
    scores <- as.matrix(scores)
    rn <- rownames(scores)
    cn <- colnames(scores)
    out <- t(apply(scores, 1, function(row) assign_one(setNames(row, cn))))
    colnames(out) <- cn
    if (!is.null(rn)) rownames(out) <- rn
    attr(out, "type") <- if (is_sym) "qgrid" else "priority_tiers"
    attr(out, "counts") <- counts
    return(out)
  } else {
    out <- assign_one(scores)
    attr(out, "type") <- if (is_sym) "qgrid" else "priority_tiers"
    attr(out, "counts") <- counts
    return(out)
  }
}
#' @export
q_dominance <- function(scores, variables, isfs = FALSE) {
  scores <- as.matrix(scores)
  variables <- as.data.frame(variables)
  if (nrow(variables) != nrow(scores)) stop("variables and scores must have same number of rows (items).")
  for (i in seq_len(ncol(variables))) variables[, i] <- as.numeric(as.factor(variables[, i]))
  n_vars <- ncol(variables)
  n_cols <- ncol(scores)
  PD <- matrix(0, nrow = n_vars, ncol = n_cols)
  WDv <- matrix(0, nrow = n_vars, ncol = n_cols)
  max_poss4var <- rep(0, n_vars)
  for (i in seq_len(n_cols)) {
    for (u in seq_len(n_vars)) {
      n_levels <- max(variables[, u])
      n_items_per_level <- nrow(variables) / n_levels
      temp_sum <- rep(0, n_levels)
      for (j in seq_len(nrow(variables))) {
        lev <- variables[j, u]
        temp_sum[lev] <- temp_sum[lev] + scores[j, i]
      }
      Dv <- max(abs(outer(temp_sum, temp_sum, "-")))
      sorted_scores <- sort(scores[, i])
      top_n <- tail(sorted_scores, as.integer(n_items_per_level))
      max_poss <- sum(abs(top_n)) * 2
      WDv[u, i] <- if (max_poss > 0) Dv / max_poss else 0
      max_poss4var[u] <- max_poss
    }
  }
  CSD <- WDv * mean(max_poss4var)
  col_sums <- colSums(WDv)
  for (i in seq_len(n_cols)) {
    if (col_sums[i] > 0) PD[, i] <- WDv[, i] / col_sums[i]
  }
  rownames(PD) <- colnames(variables)
  rownames(CSD) <- colnames(variables)
  if (isfs) return(list(ComparableScoreDifference = CSD, ProportionsOfDominance = PD))
  else return(t(PD))
}
#' @export
block_dominance <- function(z_scores, items_meta, additional_vars = NULL) {
  vars_df <- data.frame(block = items_meta$block, stringsAsFactors = FALSE)
  if (!is.null(additional_vars)) {
    stopifnot(nrow(additional_vars) == nrow(items_meta))
    vars_df <- cbind(vars_df, additional_vars)
  }
  scores_t <- t(z_scores)
  pd <- q_dominance(scores_t, vars_df, isfs = FALSE)
  result <- as.data.frame(pd)
  colnames(result) <- colnames(vars_df)
  rownames(result) <- rownames(z_scores)
  return(result)
}
#' @export
q_factor_analysis <- function(data, nfactors = 3, rotation = "varimax", input_type = "z") {
  if (!requireNamespace("qmethod", quietly = TRUE)) stop("Package 'qmethod' required.")
  if (input_type == "grid") {
    warning("input_type='grid' reduces information. Prefer input_type='z' for factor extraction.")
  }
  data_for_qmethod <- t(as.matrix(data))
  n_resp <- ncol(data_for_qmethod)
  # SMALL SAMPLE FIX
  if (nfactors >= n_resp) {
    new_n <- max(1, n_resp - 1)
    warning("Sample size (", n_resp, ") too small for ", nfactors, " factors. Reducing to ", new_n, ".")
    nfactors <- new_n
  }
  # EDGE CASE: N=1
  if (n_resp == 1 || nfactors < 1) {
    return(list(
      qmethod_out = NULL,
      loadings = matrix(1, nrow = 1, ncol = 1, dimnames = list(colnames(data_for_qmethod), "f1")),
      assignments = setNames(1, colnames(data_for_qmethod)),
      factor_scores = matrix(data_for_qmethod, ncol = 1, dimnames = list(rownames(data_for_qmethod), "f1"))
    ))
  }
  result <- qmethod::qmethod(data_for_qmethod, nfactors = nfactors, rotation = rotation)
  flagged <- result$flagged
  assignments <- rep(0L, nrow(flagged))
  for (i in seq_len(nrow(flagged))) {
    loaded_on <- which(flagged[i, ])
    if (length(loaded_on) == 1) assignments[i] <- loaded_on
  }
  names(assignments) <- rownames(flagged)
  return(list(
    qmethod_out = result,
    loadings = result$loa,
    assignments = assignments,
    factor_scores = result$zsc_n
  ))
}
#' @export
reconstruct_factor_arrays <- function(q_result, counts = NULL, preset = "sym7_32") {
  fs <- q_result$factor_scores
  n_factors <- ncol(fs)
  arrays <- list()
  for (k in seq_len(n_factors)) {
    v <- setNames(fs[, k], rownames(fs))
    arrays[[colnames(fs)[k]]] <- reconstruct_qsort(v, counts = counts, preset = preset, force_symmetric = FALSE)
  }
  return(arrays)
}
#' @export
test_overall_preference <- function(z_scores, items_meta, counts = NULL, preset = "sym7_32") {
  if (!requireNamespace("ordinal", quietly = TRUE)) stop("Package 'ordinal' required.")
  # Use force_symmetric=FALSE to allow running this on asymmetric grids if user insists
  qgrid <- reconstruct_qsort(z_scores, counts = counts, preset = preset, force_symmetric = FALSE)
  if (is.null(counts)) counts <- get_qsort_preset(preset)
  labels <- sort(as.integer(names(counts)), decreasing = FALSE)
  n_resp <- nrow(qgrid)
  long_data <- data.frame(
    respondent = rep(seq_len(n_resp), each = ncol(qgrid)),
    item = rep(items_meta$id, times = n_resp),
    block = rep(items_meta$block, times = n_resp),
    qsort_level = as.vector(t(qgrid)),
    stringsAsFactors = FALSE
  )
  long_data$Score_Ordinal <- ordered(long_data$qsort_level, levels = labels)
  long_data$block <- factor(long_data$block)
  # Robust CLM execution
  model <- tryCatch({
    ordinal::clm(Score_Ordinal ~ block, data = long_data)
  }, error = function(e) {
    warning("Ordinal regression (clm) failed: ", e$message, ". Returning NULL model.")
    return(NULL)
  })
  block_means <- tapply(long_data$qsort_level, long_data$block, mean)
  return(list(
    model = model,
    summary = if (!is.null(model)) summary(model) else NULL,
    anova = if (!is.null(model)) anova(model) else NULL,
    block_means = sort(block_means, decreasing = TRUE),
    long_data = long_data
  ))
}
# 06_q_mcdm_bridge.R
#' @export
rank_to_blom_weights <- function(rank_vector) {
  rv <- as.integer(rank_vector)
  n <- length(rv)
  inverted <- n + 1L - rv
  p <- (inverted - 0.375) / (n + 0.25)
  z <- stats::qnorm(pmin(pmax(p, 1e-9), 1 - 1e-9))
  z_shifted <- z - min(z, na.rm = TRUE) + 0.01
  w <- z_shifted / sum(z_shifted, na.rm = TRUE)
  names(w) <- names(rank_vector)
  w
}
#' @export
rank_to_bwm_vectors <- function(rank_vector) {
  rv <- as.integer(rank_vector)
  n <- length(rv)
  best_name <- names(which(rv == 1L))[1]
  worst_name <- names(which(rv == n))[1]
  inverted <- n + 1L - rv
  p <- (inverted - 0.375) / (n + 0.25)
  z <- stats::qnorm(pmin(pmax(p, 1e-9), 1 - 1e-9))
  z_range <- max(z, na.rm = TRUE) - min(z, na.rm = TRUE)
  if (isTRUE(all.equal(z_range, 0))) {
    bo <- rep(1L, n)
    ow <- rep(1L, n)
  } else {
    bo <- round(1 + 8 * (max(z, na.rm = TRUE) - z) / z_range)
    bo <- pmin(pmax(bo, 1), 9)
    ow <- round(1 + 8 * (z - min(z, na.rm = TRUE)) / z_range)
    ow <- pmin(pmax(ow, 1), 9)
  }
  names(bo) <- names(rank_vector)
  names(ow) <- names(rank_vector)
  list(
    best_criterion = best_name,
    worst_criterion = worst_name,
    best_to_others = as.integer(bo),
    others_to_worst = as.integer(ow),
    criteria_names = names(rank_vector)
  )
}
.get_objective_weights_from_name <- function(method, fuzzy_mat, criteria_types) {
  m <- tolower(method[1])
  if (m == "equal") return(weights_equal(fuzzy_mat))
  if (m == "entropy") return(weights_entropy(fuzzy_mat))
  if (m == "std") return(weights_std_dev(fuzzy_mat))
  if (m == "variance") return(weights_variance(fuzzy_mat))
  if (m == "critic") return(weights_critic(fuzzy_mat))
  if (m == "angle") return(weights_angle(fuzzy_mat))
  if (m == "gini") return(weights_gini(fuzzy_mat))
  if (m == "merec") return(weights_merec(fuzzy_mat, criteria_types))
  if (m == "cilos") return(weights_cilos(fuzzy_mat, criteria_types))
  if (m == "idocriw") return(weights_idocriw(fuzzy_mat, criteria_types))
  stop("Unknown objective weight method: ", method)
}
#' @export
normalize_criteria_types <- function(criteria_types) {
  x <- tolower(as.character(criteria_types))
  ifelse(grepl("min", x) & !grepl("max", x), "min", "max")
}
#' @export
get_criteria_weights <- function(criteria_rank_mat, criteria_meta, method = "blom", calculate_bwm_fn = NULL) {
  criteria_rank_mat <- as.matrix(criteria_rank_mat)
  criteria_names <- as.character(criteria_meta$id)
  n_resp <- nrow(criteria_rank_mat)
  n_crit <- ncol(criteria_rank_mat)
  method <- tolower(method[1])
  if (method == "equal") {
    w <- rep(1 / n_crit, n_crit)
    names(w) <- criteria_names
    return(w)
  }
  if (method == "blom") {
    all_w <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    for (r in seq_len(n_resp)) {
      rv <- setNames(as.integer(criteria_rank_mat[r, ]), criteria_names)
      all_w[r, ] <- rank_to_blom_weights(rv)
    }
    w <- colMeans(all_w, na.rm = TRUE)
    w <- w / sum(w, na.rm = TRUE)
    names(w) <- criteria_names
    return(w)
  }
  if (method == "bwm") {
    all_bo <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    all_ow <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    for (r in seq_len(n_resp)) {
      rv <- setNames(as.integer(criteria_rank_mat[r, ]), criteria_names)
      vecs <- rank_to_bwm_vectors(rv)
      all_bo[r, ] <- vecs$best_to_others
      all_ow[r, ] <- vecs$others_to_worst
    }
    agg_bo <- round(apply(all_bo, 2, stats::median, na.rm = TRUE))
    agg_ow <- round(apply(all_ow, 2, stats::median, na.rm = TRUE))
    agg_bo <- pmin(pmax(agg_bo, 1), 9)
    agg_ow <- pmin(pmax(agg_ow, 1), 9)
    agg_bo[which.min(agg_bo)] <- 1
    agg_ow[which.min(agg_ow)] <- 1
    if (is.null(calculate_bwm_fn)) {
      if (exists("calculate_bwm_weights", mode = "function")) {
        calculate_bwm_fn <- get("calculate_bwm_weights", mode = "function")
      } else {
        warning("BWM solver not available. Falling back to Blom weights.")
        return(get_criteria_weights(criteria_rank_mat, criteria_meta, method = "blom"))
      }
    }
    res <- calculate_bwm_fn(criteria_names, agg_bo, agg_ow)
    w <- as.numeric(res$criteriaWeights)
    names(w) <- criteria_names
    return(w / sum(w))
  }
  stop("Unknown criteria weighting method: ", method)
}
#' @export
compare_weight_methods <- function(criteria_rank_mat, criteria_meta, methods = c("blom", "equal"), calculate_bwm_fn = NULL) {
  out <- data.frame(criterion = criteria_meta$id, stringsAsFactors = FALSE)
  for (m in methods) {
    w <- tryCatch(
      get_criteria_weights(criteria_rank_mat, criteria_meta, method = m, calculate_bwm_fn = calculate_bwm_fn),
      error = function(e) rep(NA_real_, nrow(criteria_meta))
    )
    out[[m]] <- w
  }
  out
}
#' @export
compare_objective_weight_methods <- function(fuzzy_mat, criteria_types, criteria_meta = NULL,
                                             methods = c("entropy", "critic", "std", "gini")) {
  n_crit <- ncol(fuzzy_mat) / 3
  ids <- if (!is.null(criteria_meta)) criteria_meta$id else paste0("C", seq_len(n_crit))
  out <- data.frame(criterion = ids, stringsAsFactors = FALSE)
  for (m in methods) {
    w <- tryCatch({
      wv <- .get_objective_weights_from_name(m, fuzzy_mat, criteria_types)
      wv / sum(wv)
    }, error = function(e) rep(NA_real_, n_crit))
    out[[m]] <- w
  }
  out
}
#' @export
combine_weights <- function(w1, w2, method = "multiplicative") {
  stopifnot(length(w1) == length(w2))
  w1 <- as.numeric(w1); w2 <- as.numeric(w2)
  names(w1) <- names(w1) %||% names(w2)
  names(w2) <- names(w2) %||% names(w1)
  w <- switch(tolower(method[1]),
              multiplicative = { x <- w1 * w2; x / sum(x) },
              average = { x <- (w1 + w2) / 2; x / sum(x) },
              stop("Unknown combine method: ", method)
  )
  names(w) <- names(w1)
  w
}
#' @export
likert_to_tfn <- function(mcdm_array) {
  dims <- dim(mcdm_array)
  tfn_table <- matrix(c(1,1,2, 1,2,3, 2,3,4, 3,4,5, 4,5,6, 5,6,7, 6,7,7),
                      nrow = 7, ncol = 3, byrow = TRUE)
  result <- array(NA_real_, dim = c(dims[1], dims[2], dims[3], 3),
                  dimnames = c(dimnames(mcdm_array), list(lmu = c("l", "m", "u"))))
  for (r in seq_len(dims[1])) for (b in seq_len(dims[2])) for (cr in seq_len(dims[3])) {
    val <- mcdm_array[r, b, cr]
    if (!is.na(val) && val >= 1 && val <= 7) result[r, b, cr, ] <- tfn_table[val, ]
  }
  result
}
#' @export
aggregate_tfn <- function(tfn_array) {
  n_blocks <- dim(tfn_array)[2]
  n_crit <- dim(tfn_array)[3]
  block_names <- dimnames(tfn_array)[[2]]
  crit_names <- dimnames(tfn_array)[[3]]
  result <- matrix(NA_real_, nrow = n_blocks, ncol = n_crit * 3)
  col_names <- character(n_crit * 3)
  for (j in seq_len(n_crit)) {
    idx <- (j - 1) * 3 + 1
    cn <- if (!is.null(crit_names)) crit_names[j] else paste0("C", j)
    col_names[idx] <- paste0(cn, "_l")
    col_names[idx + 1] <- paste0(cn, "_m")
    col_names[idx + 2] <- paste0(cn, "_u")
    for (b in seq_len(n_blocks)) {
      l_vals <- tfn_array[, b, j, 1]; l_vals <- l_vals[!is.na(l_vals)]
      m_vals <- tfn_array[, b, j, 2]; m_vals <- m_vals[!is.na(m_vals)]
      u_vals <- tfn_array[, b, j, 3]; u_vals <- u_vals[!is.na(u_vals)]
      result[b, idx] <- if (length(l_vals)) min(l_vals) else NA_real_
      result[b, idx + 1] <- if (length(m_vals)) exp(mean(log(m_vals))) else NA_real_
      result[b, idx + 2] <- if (length(u_vals)) max(u_vals) else NA_real_
    }
  }
  rownames(result) <- block_names
  colnames(result) <- col_names
  attr(result, "criteria_names") <- crit_names
  result
}
#' @export
prepare_block_mcdm <- function(qdata) {
  stopifnot(!is.null(qdata$mcdm))
  tfn_4d <- likert_to_tfn(qdata$mcdm)
  aggregate_tfn(tfn_4d)
}
#' @export
scores_to_block_weights <- function(block_scores, invert = FALSE) {
  bs <- as.numeric(block_scores)
  if (invert) bs <- max(bs, na.rm = TRUE) - bs
  shifted <- bs - min(bs, na.rm = TRUE) + 0.01
  w <- shifted / sum(shifted, na.rm = TRUE)
  names(w) <- names(block_scores)
  w
}
#' @export
integrate_q_mcdm <- function(z_scores, block_weights, items_meta,
                             operator = "multiplicative", alpha = 0.5) {
  z_scores <- as.matrix(z_scores)
  stopifnot(!is.null(colnames(z_scores)))
  operator <- match.arg(operator, c("multiplicative", "additive"))
  bw <- block_weights
  out <- z_scores
  for (id in colnames(z_scores)) {
    bid <- items_meta$block[match(id, items_meta$id)]
    if (is.na(bid)) next
    if (!bid %in% names(bw)) stop("Block ", bid, " missing in block_weights.")
    if (operator == "multiplicative") {
      out[, id] <- z_scores[, id] * bw[[bid]]
    } else {
      out[, id] <- alpha * z_scores[, id] + (1 - alpha) * bw[[bid]]
    }
  }
  out
}
#' @export
mcdm_adapter_topsis <- function(fuzzy_mat, weights, criteria_types) {
  res <- fuzzy_topsis(fuzzy_mat, criteria_types, weights = weights)
  setNames(res$results$Score, res$results$Alternative)
}
#' @export
mcdm_adapter_vikor <- function(fuzzy_mat, weights, criteria_types, v = 0.5) {
  res <- fuzzy_vikor(fuzzy_mat, criteria_types, v = v, weights = weights)
  q_vals <- res$results$Q
  inv <- max(q_vals, na.rm = TRUE) - q_vals
  setNames(inv, res$results$Alternative)
}
#' @export
mcdm_adapter_waspas <- function(fuzzy_mat, weights, criteria_types, lambda = 0.5) {
  res <- fuzzy_waspas(fuzzy_mat, criteria_types, lambda = lambda, weights = weights)
  setNames(res$results$Score, res$results$Alternative)
}
#' @export
mcdm_adapter_promethee <- function(fuzzy_mat, weights, preference_params) {
  res <- fuzzy_promethee(fuzzy_mat, preference_params, weights = weights)
  setNames(res$results$Phi_Net, res$results$Alternative)
}
# Null-coalescing operator (define once; in package use 00_utils.R or rely on R >= 4.4 base)
`%||%` <- function(x, y) if (is.null(x)) y else x
# 07_group_mcdm.R
#' @export
assign_groups <- function(qdata, method = "qfactor",
                          nfactors = 3, demo_col = NULL,
                          k = 3, custom_groups = NULL,
                          cluster_on = "z_scores", m = 2.0,
                          q_result = NULL) {
  rankings <- qdata$rankings
  n_resp <- nrow(rankings)
  resp_ids <- rownames(rankings)
  if (is.null(resp_ids)) resp_ids <- paste0("R", seq_len(n_resp))
  switch(method,
         "qfactor" = {
           z_scores <- blom_auto(qdata)
           qfa <- q_factor_analysis(z_scores, nfactors = nfactors)
           assignments <- qfa$assignments
           groups <- ifelse(assignments == 0, NA_character_, paste0("QF", assignments))
           names(groups) <- names(assignments)
           attr(groups, "q_result") <- qfa
           return(groups)
         },
         "fcm" = {
           cluster_mat <- .get_cluster_matrix(qdata, cluster_on, q_result)
           if (!requireNamespace("e1071", quietly = TRUE)) stop("Package 'e1071' required for FCM.")
           fcm_res <- e1071::cmeans(cluster_mat, centers = k, m = m, iter.max = 200)
           hard_labels <- paste0("FC", fcm_res$cluster)
           names(hard_labels) <- resp_ids
           attr(hard_labels, "membership") <- fcm_res$membership
           attr(hard_labels, "centroids") <- fcm_res$centers
           attr(hard_labels, "fuzzifier") <- m
           attr(hard_labels, "cluster_on") <- cluster_on
           attr(hard_labels, "within_ss") <- fcm_res$withinerror
           return(hard_labels)
         },
         "kmeans" = {
           cluster_mat <- .get_cluster_matrix(qdata, cluster_on, q_result)
           km <- kmeans(cluster_mat, centers = k, nstart = 25)
           groups <- paste0("CL", km$cluster)
           names(groups) <- resp_ids
           attr(groups, "centers") <- km$centers
           return(groups)
         },
         "demographic" = {
           if (is.null(demo_col) || !demo_col %in% colnames(qdata$closing))
             stop("demo_col must be a valid column in qdata$closing")
           groups <- as.character(qdata$closing[[demo_col]])
           names(groups) <- resp_ids
           return(groups)
         },
         "custom" = {
           if (is.null(custom_groups)) stop("Provide custom_groups vector.")
           g <- custom_groups
           if (is.null(names(g))) names(g) <- resp_ids
           g <- g[resp_ids]
           if (is.numeric(g) || is.integer(g)) {
             g[g == 0] <- NA
             g <- ifelse(is.na(g), NA_character_, paste0("QF", as.integer(g)))
           } else {
             g <- as.character(g)
             g[g %in% c("0", "", "NA")] <- NA
           }
           names(g) <- resp_ids
           return(g)
         },
         stop(paste("Unknown method:", method))
  )
}
.get_cluster_matrix <- function(qdata, cluster_on, q_result = NULL) {
  resp_ids <- rownames(qdata$rankings)
  n_resp <- nrow(qdata$rankings)
  if (cluster_on == "z_scores") {
    mat <- blom_auto(qdata)
  } else if (cluster_on == "mcdm") {
    if (is.null(qdata$mcdm)) stop("cluster_on='mcdm' requires MCDM data (Track A only).")
    mat <- matrix(NA, nrow = n_resp, ncol = prod(dim(qdata$mcdm)[2:3]))
    for (r in seq_len(n_resp)) mat[r, ] <- as.vector(qdata$mcdm[r, , ])
    rownames(mat) <- resp_ids
  } else if (cluster_on == "loadings") {
    if (is.null(q_result)) stop("cluster_on='loadings' requires q_result from q_factor_analysis().")
    mat <- as.matrix(q_result$loadings)
  } else {
    stop("cluster_on must be 'z_scores', 'mcdm', or 'loadings'.")
  }
  for (j in seq_len(ncol(mat))) {
    nas <- is.na(mat[, j])
    if (any(nas)) mat[nas, j] <- median(mat[!nas, j], na.rm = TRUE)
  }
  return(mat)
}
#' @export
fcm_diagnostics <- function(groups) {
  membership <- attr(groups, "membership")
  if (is.null(membership)) stop("No membership matrix found. Use method='fcm' in assign_groups().")
  n_resp <- nrow(membership)
  k <- ncol(membership)
  entropy_raw <- -rowSums(membership * log(membership + 1e-15))
  entropy <- entropy_raw / log(k)
  max_membership <- apply(membership, 1, max)
  boundary <- which(entropy > 0.8)
  pc <- mean(rowSums(membership^2))
  pe <- -mean(rowSums(membership * log(membership + 1e-15)))
  return(list(
    membership = membership,
    entropy = entropy,
    entropy_raw = entropy_raw,
    max_membership = max_membership,
    boundary_respondents = names(groups)[boundary],
    n_boundary = length(boundary),
    partition_coefficient = pc,
    partition_entropy = pe,
    fuzzifier = attr(groups, "fuzzifier"),
    cluster_on = attr(groups, "cluster_on"),
    centroids = attr(groups, "centroids")
  ))
}
#' @export
fcm_vs_qfactor <- function(fcm_groups, qfactor_groups) {
  valid <- !is.na(fcm_groups) & !is.na(qfactor_groups)
  if (sum(valid) < 3) return(list(rand_index = NA, agreement = NA))
  f <- as.integer(as.factor(fcm_groups[valid]))
  q <- as.integer(as.factor(qfactor_groups[valid]))
  n <- length(f)
  a <- b <- c_val <- d <- 0
  for (i in 1:(n-1)) {
    for (j in (i+1):n) {
      same_f <- f[i] == f[j]
      same_q <- q[i] == q[j]
      if (same_f && same_q) a <- a + 1
      else if (!same_f && !same_q) d <- d + 1
      else if (same_f && !same_q) b <- b + 1
      else c_val <- c_val + 1
    }
  }
  rand <- (a + d) / (a + b + c_val + d)
  tab <- table(fcm_groups[valid], qfactor_groups[valid])
  return(list(
    rand_index = round(rand, 4),
    contingency_table = tab,
    agreement = round(sum(apply(tab, 1, max)) / sum(valid), 4)
  ))
}
#' @export
prepare_group_mcdm <- function(qdata, groups, structure = "full",
                               criteria_weights = NULL,
                               membership = NULL) {
  valid <- !is.na(groups)
  groups_valid <- groups[valid]
  mcdm_valid <- qdata$mcdm[valid, , , drop = FALSE]
  group_labels <- sort(unique(groups_valid))
  n_groups <- length(group_labels)
  use_weighted <- !is.null(membership)
  if (use_weighted) {
    membership <- membership[valid, , drop = FALSE]
    if (ncol(membership) != n_groups) {
      warning("Membership columns (", ncol(membership), ") != n_groups (", n_groups,
              "). Falling back to hard assignment.")
      use_weighted <- FALSE
    }
  }
  gmean <- function(x) {
    x <- x[!is.na(x) & x > 0]
    if (length(x) == 0) return(NA_real_)
    exp(mean(log(x)))
  }
  # Membership-weighted geometric mean: exp(sum(w*log(x)) / sum(w))
  wt_gmean <- function(x, w) {
    ok <- !is.na(x) & x > 0 & !is.na(w) & w > 0
    if (sum(ok) == 0) return(NA_real_)
    exp(sum(w[ok] * log(x[ok])) / sum(w[ok]))
  }
  # Membership-weighted quantile (linear interpolation)
  wt_quantile <- function(x, w, prob) {
    ok <- !is.na(x) & !is.na(w) & w > 0
    if (sum(ok) == 0) return(NA_real_)
    x <- x[ok]; w <- w[ok]
    ord <- order(x)
    x <- x[ord]; w <- w[ord]
    cum_w <- cumsum(w) / sum(w)
    approx(cum_w, x, xout = prob, rule = 2)$y
  }
  block_names <- dimnames(qdata$mcdm)[[2]]
  crit_names <- dimnames(qdata$mcdm)[[3]]
  n_blocks <- length(block_names); n_crit <- length(crit_names)
  tfn_table <- matrix(c(1,1,2, 1,2,3, 2,3,4, 3,4,5, 4,5,6, 5,6,7, 6,7,7),
                      nrow = 7, ncol = 3, byrow = TRUE)
  # Helper: aggregate one cell (block x criterion) into (l, m, u) TFN
  .agg_cell <- function(raw_vals, weights = NULL) {
    ok <- !is.na(raw_vals)
    if (sum(ok) == 0) return(c(NA_real_, NA_real_, NA_real_))
    vals <- raw_vals[ok]
    l_vals <- tfn_table[vals, 1]
    m_vals <- tfn_table[vals, 2]
    u_vals <- tfn_table[vals, 3]
    if (is.null(weights)) {
      c(min(l_vals), gmean(m_vals), max(u_vals))
    } else {
      w <- weights[ok]
      c(wt_quantile(l_vals, w, 0.05),
        wt_gmean(m_vals, w),
        wt_quantile(u_vals, w, 0.95))
    }
  }
  if (structure == "full") {
    n_cols <- n_blocks * n_crit
    col_labels <- character(n_cols)
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_cols * 3)
    idx <- 0
    for (b in seq_len(n_blocks)) {
      for (cr in seq_len(n_crit)) {
        idx <- idx + 1
        col_labels[idx] <- paste0(block_names[b], "_", crit_names[cr])
        for (g in seq_len(n_groups)) {
          if (use_weighted) {
            raw_vals <- mcdm_valid[, b, cr]
            wts <- membership[, g]
            triplet <- .agg_cell(raw_vals, weights = wts)
          } else {
            mask <- groups_valid == group_labels[g]
            raw_vals <- mcdm_valid[mask, b, cr]
            triplet <- .agg_cell(raw_vals)
          }
          cidx <- (idx - 1) * 3 + 1
          fuzzy_mat[g, cidx:(cidx + 2)] <- triplet
        }
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- col_labels
  } else if (structure == "criteria") {
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_crit * 3)
    for (cr in seq_len(n_crit)) {
      for (g in seq_len(n_groups)) {
        if (use_weighted) {
          raw_vals <- as.vector(mcdm_valid[, , cr])
          wts <- rep(membership[, g], times = n_blocks)
          triplet <- .agg_cell(raw_vals, weights = wts)
        } else {
          mask <- groups_valid == group_labels[g]
          raw_vals <- as.vector(mcdm_valid[mask, , cr])
          triplet <- .agg_cell(raw_vals)
        }
        cidx <- (cr - 1) * 3 + 1
        fuzzy_mat[g, cidx:(cidx + 2)] <- triplet
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- crit_names
  } else if (structure == "blocks") {
    if (is.null(criteria_weights)) criteria_weights <- rep(1/n_crit, n_crit)
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_blocks * 3)
    for (b in seq_len(n_blocks)) {
      for (g in seq_len(n_groups)) {
        l_agg <- m_agg <- u_agg <- numeric(n_crit)
        for (cr in seq_len(n_crit)) {
          if (use_weighted) {
            raw_vals <- mcdm_valid[, b, cr]
            wts <- membership[, g]
            triplet <- .agg_cell(raw_vals, weights = wts)
          } else {
            mask <- groups_valid == group_labels[g]
            raw_vals <- mcdm_valid[mask, b, cr]
            triplet <- .agg_cell(raw_vals)
          }
          l_agg[cr] <- triplet[1]; m_agg[cr] <- triplet[2]; u_agg[cr] <- triplet[3]
        }
        cidx <- (b - 1) * 3 + 1
        fuzzy_mat[g, cidx]     <- sum(l_agg * criteria_weights, na.rm = TRUE)
        fuzzy_mat[g, cidx + 1] <- sum(m_agg * criteria_weights, na.rm = TRUE)
        fuzzy_mat[g, cidx + 2] <- sum(u_agg * criteria_weights, na.rm = TRUE)
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- block_names
  } else {
    stop("structure must be 'full', 'criteria', or 'blocks'")
  }
  group_sizes <- table(groups_valid)[group_labels]
  attr(fuzzy_mat, "group_sizes") <- as.integer(group_sizes)
  attr(fuzzy_mat, "structure") <- structure
  attr(fuzzy_mat, "aggregation") <- if (use_weighted) "membership_weighted" else "hard"
  return(fuzzy_mat)
}
#' @export
group_profile_summary <- function(qdata, groups, z_scores = NULL) {
  valid <- !is.na(groups)
  groups_valid <- groups[valid]
  group_labels <- sort(unique(groups_valid))
  has_mcdm <- !is.null(qdata$mcdm)
  profiles <- list()
  for (grp in group_labels) {
    mask <- groups_valid == grp
    prof <- list(group = grp, n = sum(mask))
    if (has_mcdm) {
      mcdm_sub <- qdata$mcdm[valid, , , drop = FALSE][mask, , , drop = FALSE]
      mcdm_means <- apply(mcdm_sub, c(2, 3), mean, na.rm = TRUE)
      prof$mcdm_means <- mcdm_means
      prof$crit_means <- colMeans(mcdm_means, na.rm = TRUE)
      prof$block_means <- rowMeans(mcdm_means, na.rm = TRUE)
      prof$dominant_criterion <- names(which.max(prof$crit_means))
      prof$top_block <- names(which.max(prof$block_means))
      crit_rank_sub <- as.matrix(qdata$criteria_rank[valid, , drop = FALSE][mask, , drop = FALSE])
      prof$mean_criteria_ranking <- sort(colMeans(crit_rank_sub, na.rm = TRUE))
    }
    if (!is.null(z_scores)) {
      z_sub <- z_scores[valid, , drop = FALSE][mask, , drop = FALSE]
      prof$q_profile <- colMeans(z_sub, na.rm = TRUE)
    }
    profiles[[grp]] <- prof
  }
  return(profiles)
}
#' @export
group_pyramids <- function(qdata, groups, weight_method = "blom",
                           mcdm_fn = NULL, qsort_preset = NULL) {
  items_meta <- qdata$meta$items
  if (is.null(qsort_preset)) qsort_preset <- qdata$meta$qsort_preset %||% "sym7_32"
  valid <- !is.na(groups)
  group_labels <- sort(unique(groups[valid]))
  result <- list()
  has_mcdm <- !is.null(qdata$criteria_rank) && !is.null(qdata$mcdm)
  for (grp in group_labels) {
    mask <- which(valid & groups == grp)
    qdata_grp <- list(
      type = qdata$type,
      meta = qdata$meta,
      rankings = qdata$rankings[mask, , drop = FALSE],
      closing = qdata$closing[mask, , drop = FALSE]
    )
    if (has_mcdm) {
      qdata_grp$criteria_rank <- qdata$criteria_rank[mask, , drop = FALSE]
      qdata_grp$mcdm <- qdata$mcdm[mask, , , drop = FALSE]
    }
    if (!is.null(qdata$item_scores)) {
      qdata_grp$item_scores <- qdata$item_scores[mask, , drop = FALSE]
    }
    pipeline <- run_qmccm_pipeline(qdata_grp, criteria_weight_method = weight_method,
                                   qsort_preset = qsort_preset)
    mean_z <- colMeans(pipeline$z_scores, na.rm = TRUE)
    s_star_mean <- mean_z * pipeline$block_weights[items_meta$block]
    qgrid <- reconstruct_qsort(s_star_mean, preset = qsort_preset, force_symmetric = TRUE)
    result[[grp]] <- list(
      qgrid = qgrid,
      block_weights = pipeline$block_weights,
      criteria_weights = pipeline$criteria_weights,
      mean_z = mean_z,
      s_star = s_star_mean
    )
  }
  return(result)
}
#' @export
run_group_comparison <- function(qdata, group_method = "qfactor",
                                 group_params = list(nfactors = 3),
                                 weight_method = "blom", mcdm_fn = NULL,
                                 qsort_preset = NULL,
                                 fcm_assignment = "hard") {
  groups <- do.call(assign_groups, c(list(qdata = qdata, method = group_method), group_params))
  z_scores <- blom_auto(qdata)
  profiles <- group_profile_summary(qdata, groups, z_scores = z_scores)
  fuzzy_mat <- NULL
  if (!is.null(qdata$mcdm)) {
    mem <- NULL
    if (group_method == "fcm" && fcm_assignment == "weighted" && !is.null(attr(groups, "membership"))) {
      mem <- attr(groups, "membership")
    }
    fuzzy_mat <- prepare_group_mcdm(qdata, groups, structure = "full", membership = mem)
  }
  pyramids <- group_pyramids(qdata, groups, weight_method = weight_method,
                             mcdm_fn = mcdm_fn, qsort_preset = qsort_preset)
  group_labels <- names(pyramids)
  n_grp <- length(group_labels)
  divergence <- NULL
  if (n_grp >= 2) {
    pyr_mat <- sapply(pyramids, function(p) p$qgrid)
    item_var <- apply(pyr_mat, 1, var)
    divergence <- list(
      spearman = cor(pyr_mat, method = "spearman"),
      kendall = cor(pyr_mat, method = "kendall"),
      controversial_items = sort(item_var, decreasing = TRUE)[1:min(10, length(item_var))],
      consensus_items = sort(item_var)[1:min(10, length(item_var))]
    )
  }
  fcm_diag <- NULL
  if (group_method == "fcm" && !is.null(attr(groups, "membership"))) {
    fcm_diag <- fcm_diagnostics(groups)
  }
  return(list(
    groups = groups, group_labels = sort(unique(groups[!is.na(groups)])),
    fuzzy_matrix = fuzzy_mat, profiles = profiles,
    pyramids = pyramids, divergence = divergence,
    fcm_diagnostics = fcm_diag,
    fcm_assignment = if (group_method == "fcm") fcm_assignment else NULL
  ))
}
# 08_fuzzy_mcdm.R
.defuzzify_matrix <- function(decision_mat) {
  n_rows <- nrow(decision_mat)
  n_crit <- ncol(decision_mat) / 3
  crisp_mat <- matrix(0, nrow = n_rows, ncol = n_crit)
  for (j in 1:n_crit) {
    idx <- (j - 1) * 3 + 1
    crisp_mat[, j] <- (decision_mat[, idx] + 4 * decision_mat[, idx + 1] + decision_mat[, idx + 2]) / 6
  }
  if (!is.null(attr(decision_mat, "criteria_names")))
    colnames(crisp_mat) <- attr(decision_mat, "criteria_names")
  return(crisp_mat)
}
.normalize_matrix <- function(matrix, method_fun, criteria_types) {
  nmatrix <- matrix
  for (j in 1:ncol(matrix)) {
    ctype <- if (criteria_types[j] == "min" || identical(criteria_types[j], -1)) "min" else "max"
    nmatrix[, j] <- method_fun(matrix[, j], type = ctype)
  }
  return(nmatrix)
}
norm_minmax <- function(x, type = "max") {
  if (min(x) == max(x)) return(rep(1, length(x)))
  if (type == "min") return((max(x) - x) / (max(x) - min(x)))
  return((x - min(x)) / (max(x) - min(x)))
}
norm_sum <- function(x, type = "max") {
  if (type == "min") { inv_x <- 1 / x; return(inv_x / sum(inv_x)) }
  return(x / sum(x))
}
norm_vector <- function(x, type = "max") {
  denom <- sqrt(sum(x^2))
  if (type == "min") return(1 - (x / denom))
  return(x / denom)
}
#' @export
weights_equal <- function(decision_mat) rep(1 / (ncol(decision_mat) / 3), ncol(decision_mat) / 3)
#' @export
weights_std_dev <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); std <- apply(mat, 2, sd); std / sum(std)
}
#' @export
weights_variance <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_minmax, rep("max", ncol(mat)))
  vars <- apply(nmatrix, 2, var); vars / sum(vars)
}
#' @export
weights_entropy <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); m <- nrow(mat)
  nmatrix <- .normalize_matrix(mat, norm_sum, rep("max", ncol(mat)))
  k_const <- 1 / log(m)
  entropies <- numeric(ncol(mat))
  for (j in 1:ncol(mat)) {
    col <- nmatrix[, j]; col <- col[col > 0]
    entropies[j] <- if (length(col) == 0) 0 else -k_const * sum(col * log(col))
  }
  d <- 1 - entropies; d / sum(d)
}
#' @export
weights_critic <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_minmax, rep("max", ncol(mat)))
  std <- apply(nmatrix, 2, sd)
  cor_mat <- cor(nmatrix, method = "pearson")
  C <- std * colSums(1 - cor_mat); C / sum(C)
}
#' @export
weights_merec <- function(decision_mat, criteria_types) {
  mat <- .defuzzify_matrix(decision_mat); n <- nrow(mat); m <- ncol(mat)
  nij <- matrix(0, n, m)
  for (j in 1:m) {
    if (criteria_types[j] == "max") nij[, j] <- min(mat[, j]) / mat[, j]
    else nij[, j] <- mat[, j] / max(mat[, j])
  }
  term_inside <- abs(log(nij + 1e-9))
  S <- log(1 + (1/m * rowSums(term_inside)))
  Ej <- numeric(m)
  for (j in 1:m) {
    S_prim <- log(1 + (1/m * rowSums(term_inside[, -j, drop = FALSE])))
    Ej[j] <- sum(abs(S_prim - S))
  }
  Ej / sum(Ej)
}
#' @export
weights_angle <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_sum, rep("max", ncol(mat)))
  m <- ncol(mat); n <- nrow(mat)
  ref_vec <- rep(1/n, n); norm_ref <- sqrt(sum(ref_vec^2))
  un <- numeric(m)
  for (j in 1:m) {
    vec <- nmatrix[, j]
    un[j] <- acos(sum(vec * ref_vec) / (sqrt(sum(vec^2)) * norm_ref))
  }
  un / sum(un)
}
#' @export
weights_gini <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); n <- nrow(mat); m <- ncol(mat)
  weights <- numeric(m)
  for (i in 1:m) {
    col <- mat[, i]; mean_val <- mean(col)
    if (mean_val == 0) mean_val <- 1e-9
    gini_sum <- 0
    for (j in 1:n) gini_sum <- gini_sum + sum(abs(col[j] - col))
    weights[i] <- gini_sum / (2 * n^2 * mean_val)
  }
  weights / sum(weights)
}
#' @export
weights_cilos <- function(decision_mat, criteria_types) {
  mat <- .defuzzify_matrix(decision_mat)
  n_alt <- nrow(mat); n_crit <- ncol(mat)
  if (n_alt < n_crit) {
    warning(sprintf(
      "CILOS: only %d alternatives vs %d criteria. SVD null-space may be unstable. Consider entropy or CRITIC.",
      n_alt, n_crit
    ))
  }
  mat_c <- mat
  for (j in 1:n_crit) {
    if (criteria_types[j] == "min") mat_c[, j] <- min(mat[, j]) / mat[, j]
  }
  nmatrix <- .normalize_matrix(mat_c, norm_sum, rep("max", n_crit))
  max_indices <- apply(nmatrix, 2, which.max)
  A <- nmatrix[max_indices, ]
  P <- matrix(0, n_crit, n_crit)
  diag_A <- diag(A)
  for (j in 1:n_crit) P[, j] <- (diag_A[j] - A[, j]) / diag_A[j]
  F_mat <- P - diag(colSums(P))
  svd_res <- svd(F_mat)
  q <- svd_res$v[, ncol(svd_res$v)]
  abs(q) / sum(abs(q))
}
#' @export
weights_idocriw <- function(decision_mat, criteria_types) {
  w_ent <- weights_entropy(decision_mat)
  w_cil <- weights_cilos(decision_mat, criteria_types)
  comb <- w_ent * w_cil; comb / sum(comb)
}
#' @export
calculate_bwm_weights <- function(criteria_names, best_to_others, others_to_worst) {
  if (!requireNamespace("Rglpk", quietly = TRUE)) stop("Package 'Rglpk' required for BWM.")
  n_vars <- length(best_to_others) + 1
  ksi_idx <- n_vars
  best_idx <- match(1, best_to_others)
  worst_idx <- match(1, others_to_worst)
  rows <- list()
  rows[[1]] <- list(ind = 1:(n_vars - 1), val = rep(1, n_vars - 1), type = "==", rhs = 1)
  for (j in seq_along(best_to_others)) {
    if (j != best_idx) {
      rows[[length(rows) + 1]] <- list(ind = c(best_idx, j, ksi_idx), val = c(1, -best_to_others[j], -1), type = "<=", rhs = 0)
      rows[[length(rows) + 1]] <- list(ind = c(best_idx, j, ksi_idx), val = c(-1, best_to_others[j], -1), type = "<=", rhs = 0)
    }
  }
  for (j in seq_along(others_to_worst)) {
    if (j != worst_idx) {
      rows[[length(rows) + 1]] <- list(ind = c(j, worst_idx, ksi_idx), val = c(1, -others_to_worst[j], -1), type = "<=", rhs = 0)
      rows[[length(rows) + 1]] <- list(ind = c(j, worst_idx, ksi_idx), val = c(-1, others_to_worst[j], -1), type = "<=", rhs = 0)
    }
  }
  mat <- matrix(0, nrow = length(rows), ncol = n_vars)
  dir <- character(length(rows)); rhs <- numeric(length(rows))
  for (i in seq_along(rows)) {
    mat[i, rows[[i]]$ind] <- rows[[i]]$val
    dir[i] <- rows[[i]]$type; rhs[i] <- rows[[i]]$rhs
  }
  obj <- rep(0, n_vars); obj[ksi_idx] <- 1
  res <- Rglpk::Rglpk_solve_LP(obj, mat, dir, rhs, max = FALSE)
  list(criteriaWeights = res$solution[1:(n_vars - 1)], ksi = res$solution[n_vars])
}
#' @export
get_mcdm_weights <- function(decision_mat, weights = NULL, criteria_types,
                             bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  n_crit <- ncol(decision_mat) / 3
  if (is.numeric(weights) && length(weights) == n_crit) {
    return(rep(weights / sum(weights), each = 3))
  }
  if (is.numeric(weights) && length(weights) == ncol(decision_mat)) {
    return(weights)
  }
  if (!is.null(bwm_best) && !is.null(bwm_worst)) {
    bwm_res <- calculate_bwm_weights(bwm_criteria, bwm_best, bwm_worst)
    return(rep(bwm_res$criteriaWeights, each = 3))
  }
  method_name <- if (is.character(weights)) tolower(weights[1]) else "entropy"
  crisp_w <- switch(method_name,
                    "equal"    = weights_equal(decision_mat),
                    "entropy"  = weights_entropy(decision_mat),
                    "std"      = weights_std_dev(decision_mat),
                    "variance" = weights_variance(decision_mat),
                    "critic"   = weights_critic(decision_mat),
                    "angle"    = weights_angle(decision_mat),
                    "gini"     = weights_gini(decision_mat),
                    "merec"    = weights_merec(decision_mat, criteria_types),
                    "cilos"    = weights_cilos(decision_mat, criteria_types),
                    "idocriw"  = weights_idocriw(decision_mat, criteria_types),
                    stop("Unknown method: ", method_name)
  )
  return(rep(crisp_w, each = 3))
}
#' @export
fuzzy_topsis <- function(decision_mat, criteria_types, weights = NULL,
                         bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  if (!is.matrix(decision_mat)) stop("decision_mat must be a matrix.")
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  n_cols <- ncol(decision_mat); n_crit <- n_cols / 3; n_rows <- nrow(decision_mat)
  norm_mat <- matrix(0, nrow = n_rows, ncol = n_cols)
  for (j in 1:n_crit) {
    idx_l <- (j-1)*3 + 1; idx_m <- idx_l + 1; idx_u <- idx_l + 2
    c_l <- decision_mat[, idx_l]; c_m <- decision_mat[, idx_m]; c_u <- decision_mat[, idx_u]
    if (criteria_types[j] == "max") {
      c_star <- max(c_u)
      norm_mat[, idx_l] <- c_l / c_star; norm_mat[, idx_m] <- c_m / c_star; norm_mat[, idx_u] <- c_u / c_star
    } else {
      a_minus <- min(c_l)
      norm_mat[, idx_l] <- a_minus / c_u; norm_mat[, idx_m] <- a_minus / c_m; norm_mat[, idx_u] <- a_minus / c_l
    }
  }
  weighted_mat <- norm_mat %*% diag(final_w)
  fpis <- numeric(n_cols); fnis <- numeric(n_cols)
  for (j in 1:n_crit) {
    idx <- (j-1)*3 + 1
    fpis[idx]     <- max(weighted_mat[, idx])
    fpis[idx + 1] <- max(weighted_mat[, idx + 1])
    fpis[idx + 2] <- max(weighted_mat[, idx + 2])
    fnis[idx]     <- min(weighted_mat[, idx])
    fnis[idx + 1] <- min(weighted_mat[, idx + 1])
    fnis[idx + 2] <- min(weighted_mat[, idx + 2])
  }
  d_pos <- numeric(n_rows); d_neg <- numeric(n_rows)
  for (i in 1:n_rows) {
    for (j in 1:n_crit) {
      idx <- (j-1)*3 + 1
      tfn <- weighted_mat[i, idx:(idx+2)]
      d_pos[i] <- d_pos[i] + sqrt((1/3) * sum((tfn - fpis[idx:(idx+2)])^2))
      d_neg[i] <- d_neg[i] + sqrt((1/3) * sum((tfn - fnis[idx:(idx+2)])^2))
    }
  }
  cc <- d_neg / (d_pos + d_neg)
  list(
    results = data.frame(Alternative = rownames(decision_mat), Score = cc, Ranking = rank(-cc)),
    method = "TOPSIS (Chen 2000)"
  )
}
#' @export
fuzzy_vikor <- function(decision_mat, criteria_types, v = 0.5, weights = NULL,
                        bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  n_cols <- ncol(decision_mat); n_rows <- nrow(decision_mat)
  fuzzy_cb <- character(n_cols)
  k <- 1
  for (j in seq(1, n_cols, 3)) { fuzzy_cb[j:(j+2)] <- criteria_types[k]; k <- k + 1 }
  pos_ideal <- ifelse(fuzzy_cb == "max", apply(decision_mat, 2, max), apply(decision_mat, 2, min))
  neg_ideal <- ifelse(fuzzy_cb == "min", apply(decision_mat, 2, max), apply(decision_mat, 2, min))
  d_mat <- matrix(0, n_rows, n_cols)
  for (i in seq(1, n_cols, 3)) {
    denom <- abs(pos_ideal[i+2] - neg_ideal[i])
    if (denom == 0) denom <- 1e-9
    if (fuzzy_cb[i] == "max") {
      d_mat[, i]   <- (pos_ideal[i+2] - decision_mat[, i+2]) / denom
      d_mat[, i+1] <- (pos_ideal[i+1] - decision_mat[, i+1]) / denom
      d_mat[, i+2] <- (pos_ideal[i]   - decision_mat[, i])   / denom
    } else {
      d_mat[, i]   <- (decision_mat[, i]   - pos_ideal[i])   / denom
      d_mat[, i+1] <- (decision_mat[, i+1] - pos_ideal[i+1]) / denom
      d_mat[, i+2] <- (decision_mat[, i+2] - pos_ideal[i+2]) / denom
    }
  }
  weighted_d <- d_mat %*% diag(final_w)
  S_l <- rowSums(weighted_d[, seq(1, n_cols, 3)])
  S_m <- rowSums(weighted_d[, seq(2, n_cols, 3)])
  S_u <- rowSums(weighted_d[, seq(3, n_cols, 3)])
  def_S <- (S_l + 2*S_m + S_u) / 4
  R_l <- apply(weighted_d[, seq(1, n_cols, 3), drop=FALSE], 1, max)
  R_m <- apply(weighted_d[, seq(2, n_cols, 3), drop=FALSE], 1, max)
  R_u <- apply(weighted_d[, seq(3, n_cols, 3), drop=FALSE], 1, max)
  def_R <- (R_l + 2*R_m + R_u) / 4
  s_star <- min(def_S); s_minus <- max(def_S)
  r_star <- min(def_R); r_minus <- max(def_R)
  denom_s <- s_minus - s_star; if (denom_s == 0) denom_s <- 1
  denom_r <- r_minus - r_star; if (denom_r == 0) denom_r <- 1
  Q <- v * (def_S - s_star) / denom_s + (1-v) * (def_R - r_star) / denom_r
  list(
    results = data.frame(Alternative = rownames(decision_mat), S = def_S, R = def_R, Q = Q, Ranking = rank(Q)),
    method = "VIKOR"
  )
}
#' @export
fuzzy_waspas <- function(decision_mat, criteria_types, lambda = 0.5, weights = NULL,
                         bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  mat <- .defuzzify_matrix(decision_mat)
  nmat <- matrix(0, nrow(mat), ncol(mat))
  for (j in 1:ncol(mat)) {
    if (criteria_types[j] == "max") nmat[, j] <- mat[, j] / max(mat[, j])
    else nmat[, j] <- min(mat[, j]) / mat[, j]
  }
  w_crisp <- final_w[seq(1, length(final_w), 3)]
  wsm <- rowSums(nmat * matrix(w_crisp, nrow(nmat), ncol(nmat), byrow = TRUE))
  wpm <- apply(nmat ^ matrix(w_crisp, nrow(nmat), ncol(nmat), byrow = TRUE), 1, prod)
  Q <- lambda * wsm + (1 - lambda) * wpm
  list(
    results = data.frame(Alternative = rownames(decision_mat), Score = Q, Ranking = rank(-Q)),
    method = "WASPAS (crisp approx.)"
  )
}
.calc_neat_preference <- function(d1, d2, d3, d4, type, q, p, s) {
  apply_fun <- function(mat) {
    if (type == "usual")    return(ifelse(mat > 0, 1, 0))
    if (type == "u-shape")  return(ifelse(mat > q, 1, 0))
    if (type == "v-shape")  return(ifelse(mat > p, 1, ifelse(mat <= 0, 0, mat / p)))
    if (type == "level")    return(ifelse(mat > p, 1, ifelse(mat > q, 0.5, 0)))
    if (type == "linear")   return(ifelse(mat > p, 1, ifelse(mat <= q, 0, (mat - q) / (p - q))))
    if (type == "gaussian") return(ifelse(mat <= 0, 0, 1 - exp(-(mat^2) / (2 * s^2))))
    stop("Unknown preference function type: ", type)
  }
  P1 <- apply_fun(d1); P2 <- apply_fun(d2); P3 <- apply_fun(d3); P4 <- apply_fun(d4)
  if (type == "usual") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
    mask <- (d3 < 0 & 0 < d4) & ((-d4 / (d3 - d4)) > 0.5); P3[mask] <- 1
  } else if (type == "u-shape") {
    mask <- (d1 < q & q < d2) & ((q - d1) / (d2 - d1) > 0.5); P2[mask] <- 0
    mask <- (d3 < q & q < d4) & ((q - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type == "v-shape") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
    mask <- (d3 < p & p < d4) & ((p - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type %in% c("level", "linear")) {
    mask <- (d1 < q & q < d2) & ((q - d1) / (d2 - d1) > 0.5); P2[mask] <- 0
    mask <- (d3 < p & p < d4) & ((p - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type == "gaussian") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
  }
  list(P1 = P1, P2 = P2, P3 = P3, P4 = P4)
}
#' @export
fuzzy_promethee <- function(decision_mat, preference_params, weights = NULL,
                            bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  if (missing(preference_params)) stop("preference_params required for PROMETHEE")
  extracted_types <- preference_params$Role
  fuzzy_w <- get_mcdm_weights(decision_mat, weights, extracted_types, bwm_criteria, bwm_best, bwm_worst)
  n_crit <- ncol(decision_mat) / 3
  crisp_w <- numeric(n_crit)
  for (j in 1:n_crit) crisp_w[j] <- mean(fuzzy_w[((j-1)*3+1):((j-1)*3+3)])
  if (sum(crisp_w) == 0) crisp_w <- rep(1/n_crit, n_crit) else crisp_w <- crisp_w / sum(crisp_w)
  n_alt <- nrow(decision_mat)
  Pi_1 <- Pi_2 <- Pi_3 <- Pi_4 <- matrix(0, n_alt, n_alt)
  for (j in 1:n_crit) {
    p_type <- tolower(as.character(preference_params[j, 1]))
    q_val  <- as.numeric(preference_params[j, 2])
    p_val  <- as.numeric(preference_params[j, 3])
    s_val  <- as.numeric(preference_params[j, 4])
    role   <- as.character(preference_params[j, 5])
    col_l <- decision_mat[, (j-1)*3 + 1]
    col_m <- decision_mat[, (j-1)*3 + 2]
    col_u <- decision_mat[, (j-1)*3 + 3]
    if (role == "max") {
      d1 <- outer(col_l, col_u, "-"); d2 <- outer(col_m, col_m, "-")
      d3 <- outer(col_m, col_m, "-"); d4 <- outer(col_u, col_l, "-")
    } else {
      d1 <- -outer(col_u, col_l, "-"); d2 <- -outer(col_m, col_m, "-")
      d3 <- -outer(col_m, col_m, "-"); d4 <- -outer(col_l, col_u, "-")
    }
    P_list <- .calc_neat_preference(d1, d2, d3, d4, p_type, q_val, p_val, s_val)
    w <- crisp_w[j]
    Pi_1 <- Pi_1 + P_list$P1 * w; Pi_2 <- Pi_2 + P_list$P2 * w
    Pi_3 <- Pi_3 + P_list$P3 * w; Pi_4 <- Pi_4 + P_list$P4 * w
  }
  diag(Pi_1) <- 0; diag(Pi_2) <- 0; diag(Pi_3) <- 0; diag(Pi_4) <- 0
  Phi_plus  <- (rowSums(Pi_1) + rowSums(Pi_2) + rowSums(Pi_3) + rowSums(Pi_4)) / (4*(n_alt-1))
  Phi_minus <- (colSums(Pi_1) + colSums(Pi_2) + colSums(Pi_3) + colSums(Pi_4)) / (4*(n_alt-1))
  Phi_net <- Phi_plus - Phi_minus
  list(
    results = data.frame(Alternative = rownames(decision_mat), Phi_Net = Phi_net, Ranking = rank(-Phi_net)),
    method = "NEAT F-PROMETHEE II"
  )
}
# 09_syntax_and_output.R
#' @export
parse_qmccm_syntax <- function(model_string) {
  lines <- unlist(strsplit(model_string, "\n"))
  lines <- trimws(lines)
  lines <- lines[lines != "" & !grepl("^#", lines)]
  block_structure <- list()
  criteria_list <- list()
  group_spec <- NULL
  config <- list()
  for (line in lines) {
    line <- trimws(strsplit(line, "#")[[1]][1])
    if (line == "") next
    if (grepl("=~", line)) {
      parts <- unlist(strsplit(line, "=~"))
      block_name <- trimws(parts[1])
      items <- trimws(unlist(strsplit(parts[2], "\\+")))
      block_structure[[block_name]] <- items
    } else if (grepl(":=", line)) {
      parts <- unlist(strsplit(line, ":="))
      var_name <- trimws(parts[1])
      var_value <- trimws(parts[2])
      if (var_name == "groups") group_spec <- var_value
      else config[[var_name]] <- var_value
    } else if (grepl("\\|", line)) {
      parts <- trimws(unlist(strsplit(line, "\\|")))
      crit_id <- parts[1]
      direction <- parts[2]
      crit_data <- data.frame(id = crit_id, direction = direction, stringsAsFactors = FALSE)
      if (length(parts) >= 3) crit_data$pref_fn    <- parts[3]
      if (length(parts) >= 4) crit_data$q_threshold <- as.numeric(parts[4])
      if (length(parts) >= 5) crit_data$p_threshold <- as.numeric(parts[5])
      criteria_list[[crit_id]] <- crit_data
    }
  }
  criteria_spec <- if (length(criteria_list) > 0) do.call(rbind, criteria_list) else NULL
  if (!is.null(criteria_spec)) rownames(criteria_spec) <- NULL
  return(list(
    block_structure = block_structure,
    criteria_spec = criteria_spec,
    group_spec = group_spec,
    config = config
  ))
}
#' @export
extract_criteria_id <- function(syntax_id) {
  sub("^([^_]+)_.*$", "\\1", syntax_id)
}
#' @export
build_promethee_params <- function(criteria_spec, fuzzy_mat = NULL) {
  n_crit <- nrow(criteria_spec)
  params <- data.frame(
    Type = rep("v-shape", n_crit),
    q = rep(NA_real_, n_crit),
    p = rep(NA_real_, n_crit),
    s = rep(0, n_crit),
    Role = rep("max", n_crit),
    stringsAsFactors = FALSE
  )
  for (i in seq_len(n_crit)) {
    params$Role[i] <- criteria_spec$direction[i]
    if ("pref_fn" %in% colnames(criteria_spec) && !is.na(criteria_spec$pref_fn[i]))
      params$Type[i] <- tolower(criteria_spec$pref_fn[i])
    if ("q_threshold" %in% colnames(criteria_spec) && !is.na(criteria_spec$q_threshold[i]))
      params$q[i] <- criteria_spec$q_threshold[i]
    if ("p_threshold" %in% colnames(criteria_spec) && !is.na(criteria_spec$p_threshold[i]))
      params$p[i] <- criteria_spec$p_threshold[i]
  }
  if (any(is.na(params$q)) || any(is.na(params$p))) {
    if (!is.null(fuzzy_mat)) {
      params <- estimate_promethee_params(params, fuzzy_mat)
    } else {
      params$q[is.na(params$q)] <- 0.5
      params$p[is.na(params$p)] <- 2.0
    }
  }
  return(params)
}
#' @export
estimate_promethee_params <- function(params, fuzzy_mat) {
  n_crit <- nrow(params)
  for (j in seq_len(n_crit)) {
    if (is.na(params$q[j]) || is.na(params$p[j])) {
      idx <- (j - 1) * 3 + 1
      crisp_col <- (fuzzy_mat[, idx] + 4 * fuzzy_mat[, idx + 1] + fuzzy_mat[, idx + 2]) / 6
      col_range <- max(crisp_col) - min(crisp_col)
      if (col_range == 0) col_range <- 1
      if (is.na(params$q[j])) params$q[j] <- 0.1 * col_range
      if (is.na(params$p[j])) params$p[j] <- 0.3 * col_range
    }
  }
  return(params)
}
#' @export
validate_config <- function(config, qdata) {
  defined_items <- unlist(config$block_structure)
  actual_items <- qdata$meta$items$id
  missing_items <- setdiff(defined_items, actual_items)
  if (length(missing_items) > 0)
    stop("Items missing in data: ", paste(missing_items, collapse = ", "))
  if (!is.null(config$criteria_spec)) {
    defined_criteria <- config$criteria_spec$id
    short_ids <- extract_criteria_id(defined_criteria)
    actual_criteria <- qdata$meta$criteria$id
    missing_crit <- setdiff(short_ids, actual_criteria)
    if (length(missing_crit) > 0)
      warning("Criteria not found in data: ", paste(missing_crit, collapse = ", "))
    valid_dirs <- c("max", "min")
    bad_dirs <- setdiff(config$criteria_spec$direction, valid_dirs)
    if (length(bad_dirs) > 0)
      stop("Invalid direction values: ", paste(bad_dirs, collapse = ", "))
  }
  return(TRUE)
}
# 10_output_tables.R
#' @export
format_weight_comparison <- function(criteria_meta, weight_list) {
  df <- data.frame(
    Criterion = criteria_meta$label_en,
    ID = criteria_meta$id,
    Type = criteria_meta$type,
    stringsAsFactors = FALSE
  )
  for (nm in names(weight_list)) {
    w <- weight_list[[nm]]
    if (!is.null(names(w))) w <- w[criteria_meta$id]
    df[[nm]] <- round(as.numeric(w), 4)
  }
  df
}
#' @export
format_block_ranking <- function(block_meta, q_results = NULL, mcdm_results = NULL) {
  df <- data.frame(Block = block_meta$label_en, ID = block_meta$id, stringsAsFactors = FALSE)
  if (!is.null(q_results) && !is.null(q_results$block_means)) {
    z_means <- as.numeric(q_results$block_means[block_meta$id])
    df$Q_Score <- round(z_means, 3)
    df$Q_Rank <- rank(-z_means)
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$topsis)) {
    r <- mcdm_results$topsis$results
    df$TOPSIS_CC <- round(r$Score[match(block_meta$id, r$Alternative)], 3)
    df$TOPSIS_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$vikor)) {
    r <- mcdm_results$vikor$results
    df$VIKOR_Q <- round(r$Q[match(block_meta$id, r$Alternative)], 3)
    df$VIKOR_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$promethee)) {
    r <- mcdm_results$promethee$results
    df$PROM_Phi <- round(r$Phi_Net[match(block_meta$id, r$Alternative)], 3)
    df$PROM_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$waspas)) {
    r <- mcdm_results$waspas$results
    df$WASPAS_Score <- round(r$Score[match(block_meta$id, r$Alternative)], 3)
    df$WASPAS_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  df
}
#' @export
format_group_profiles <- function(profiles) {
  do.call(rbind, lapply(profiles, function(p) {
    top_item <- if (!is.null(p$q_profile)) names(which.max(p$q_profile)) else NA_character_
    data.frame(
      Group = p$group,
      N = p$n,
      Dominant_Crit = p$dominant_criterion %||% NA_character_,
      Top_Block = p$top_block %||% NA_character_,
      Top_Item = top_item,
      stringsAsFactors = FALSE
    )
  }))
}
#' @export
format_pyramid <- function(items_meta, mean_s_star, qgrid, preset = "sym7_32") {
  counts <- get_qsort_preset(preset)
  labels <- sort(as.integer(names(counts)), decreasing = TRUE)
  top_label <- max(labels)
  second_label <- sort(labels, decreasing = TRUE)[2]
  df <- data.frame(
    Item_ID = names(mean_s_star),
    Label = items_meta$label_en[match(names(mean_s_star), items_meta$id)],
    Block = items_meta$block[match(names(mean_s_star), items_meta$id)],
    Integrated_Score = round(as.numeric(mean_s_star), 4),
    Grid_Level = as.integer(qgrid[names(mean_s_star)]),
    stringsAsFactors = FALSE
  )
  df$Priority_Class <- ifelse(df$Grid_Level == top_label, "Core",
                              ifelse(df$Grid_Level == second_label, "High Priority",
                                     ifelse(df$Grid_Level == 0, "Medium", "Supplementary")))
  df <- df[order(-df$Integrated_Score), ]
  df$Rank <- seq_len(nrow(df))
  rownames(df) <- NULL
  df
}
#' @export
format_divergence <- function(divergence) {
  if (is.null(divergence)) return(NULL)
  list(
    correlation_matrix = round(divergence$spearman, 3),
    kendall_matrix = round(divergence$kendall, 3),
    controversial = data.frame(
      Item = names(divergence$controversial_items),
      Variance = round(divergence$controversial_items, 3),
      stringsAsFactors = FALSE
    ),
    consensus = data.frame(
      Item = names(divergence$consensus_items),
      Variance = round(divergence$consensus_items, 3),
      stringsAsFactors = FALSE
    )
  )
}
#' @export
format_sensitivity <- function(fuzzy_mat, base_weights, criteria_types,
                               criteria_names = NULL, mcdm_method = "topsis",
                               perturbation = 0.10) {
  if (is.null(criteria_names)) criteria_names <- paste0("C", seq_along(base_weights))
  base_weights <- as.numeric(base_weights)
  base_weights <- base_weights / sum(base_weights)
  base_res <- switch(tolower(mcdm_method[1]),
                     topsis = fuzzy_topsis(fuzzy_mat, criteria_types, weights = base_weights),
                     vikor  = fuzzy_vikor(fuzzy_mat, criteria_types, weights = base_weights),
                     waspas = fuzzy_waspas(fuzzy_mat, criteria_types, weights = base_weights),
                     stop("Unsupported mcdm_method: ", mcdm_method)
  )
  base_rank <- base_res$results$Ranking
  base_top <- as.character(base_res$results$Alternative[which.min(base_rank)])
  rows <- vector("list", length(base_weights))
  for (i in seq_along(base_weights)) {
    w <- base_weights
    w[i] <- w[i] * (1 + perturbation)
    w <- w / sum(w)
    pert_res <- switch(tolower(mcdm_method[1]),
                       topsis = fuzzy_topsis(fuzzy_mat, criteria_types, weights = w),
                       vikor  = fuzzy_vikor(fuzzy_mat, criteria_types, weights = w),
                       waspas = fuzzy_waspas(fuzzy_mat, criteria_types, weights = w)
    )
    pert_rank <- pert_res$results$Ranking
    pert_top <- as.character(pert_res$results$Alternative[which.min(pert_rank)])
    rho <- suppressWarnings(stats::cor(base_rank, pert_rank, method = "spearman"))
    rows[[i]] <- data.frame(
      Perturbed_Criterion = criteria_names[i],
      Change = paste0("+", perturbation * 100, "%"),
      Original_Top = base_top,
      New_Top = pert_top,
      Rank_Stable = (base_top == pert_top),
      Spearman_rho = round(rho, 3),
      stringsAsFactors = FALSE
    )
  }
  do.call(rbind, rows)
}
#' @export
format_dominance <- function(dom_result, metric = "PD") {
  dom_result <- as.data.frame(dom_result)
  df <- data.frame(
    Variable = colnames(dom_result),
    Mean = round(colMeans(dom_result, na.rm = TRUE), 4),
    SD = round(apply(dom_result, 2, stats::sd, na.rm = TRUE), 4),
    Min = round(apply(dom_result, 2, min, na.rm = TRUE), 4),
    Max = round(apply(dom_result, 2, max, na.rm = TRUE), 4),
    stringsAsFactors = FALSE
  )
  df$Metric <- metric
  df <- df[order(-df$Mean), ]
  rownames(df) <- NULL
  df
}
# 11_run_qmccm.R
# ─────────────────────────────────────────────────────────────────────
# UPGRADED: run_qmccm now accepts group_method, group_params,
# fcm_assignment so that grouping (FCM, k-means, demographic, etc.)
# can be run independently on Track A, Track B, or both within
# a single call.  The overall consensus is always computed first;
# group_analysis is attached alongside it (backward-compatible).
# ─────────────────────────────────────────────────────────────────────
.compute_item_vars_df <- function(qdata) {
  iv <- qdata$meta$item_variables
  if (is.null(iv)) return(NULL)
  iv <- as.data.frame(iv, stringsAsFactors = FALSE)
  if (!"id" %in% colnames(iv)) return(NULL)
  iv <- iv[match(qdata$meta$items$id, iv$id), , drop = FALSE]
  iv <- iv[, setdiff(colnames(iv), "id"), drop = FALSE]
  if (nrow(iv) != nrow(qdata$meta$items)) return(NULL)
  iv
}
.compute_q_track <- function(qdata, qsort_preset, qmethod_nfactors = 3, rotation = "varimax") {
  items_meta <- qdata$meta$items
  z_scores <- blom_auto(qdata)
  qfa <- q_factor_analysis(z_scores, nfactors = qmethod_nfactors, rotation = rotation, input_type = "z")
  add_vars <- .compute_item_vars_df(qdata)
  dom <- block_dominance(z_scores, items_meta, additional_vars = add_vars)
  # Only run ordinal preference model if grid is symmetric.
  # CLM often fails on asymmetric/sparse funnels anyway.
  counts <- get_qsort_preset(qsort_preset)
  sym <- is_symmetric_counts(counts)
  pref <- NULL
  if (sym) {
    pref <- test_overall_preference(z_scores, items_meta, preset = qsort_preset)
  }
  list(z_scores = z_scores, q_factor = qfa, dominance = dom, overall_preference = pref)
}
.compute_block_mcdm <- function(qdata, criteria_weight_method, objective_weight_method = NULL,
                                combine_method = "multiplicative",
                                mcdm_weights_source = c("subjective", "objective", "combined"),
                                mcdm_methods = c("topsis", "vikor", "promethee", "waspas"),
                                promethee_params = NULL,
                                vikor_v = 0.5, waspas_lambda = 0.5,
                                calculate_bwm_fn = NULL) {
  criteria_meta <- qdata$meta$criteria
  ct <- normalize_criteria_types(criteria_meta$type)
  w_subj <- get_criteria_weights(as.matrix(qdata$criteria_rank), criteria_meta, method = criteria_weight_method, calculate_bwm_fn = calculate_bwm_fn)
  fuzzy_mat <- prepare_block_mcdm(qdata)
  w_obj <- NULL
  if (!is.null(objective_weight_method)) {
    w_obj <- .get_objective_weights_from_name(objective_weight_method, fuzzy_mat, ct)
    names(w_obj) <- criteria_meta$id
    w_obj <- w_obj / sum(w_obj)
  }
  w_comb <- NULL
  if (!is.null(w_obj)) {
    w_comb <- combine_weights(w_subj, w_obj, method = combine_method)
    names(w_comb) <- criteria_meta$id
  }
  mcdm_weights_source <- match.arg(mcdm_weights_source)
  w_for_mcdm <- switch(mcdm_weights_source, subjective = w_subj, objective = w_obj %||% w_subj, combined = w_comb %||% w_subj)
  mcdm_results <- list()
  mm <- unique(tolower(mcdm_methods))
  if ("topsis" %in% mm) mcdm_results$topsis <- fuzzy_topsis(fuzzy_mat, ct, weights = w_for_mcdm)
  if ("vikor" %in% mm)  mcdm_results$vikor  <- fuzzy_vikor(fuzzy_mat, ct, v = vikor_v, weights = w_for_mcdm)
  if ("waspas" %in% mm) mcdm_results$waspas <- fuzzy_waspas(fuzzy_mat, ct, lambda = waspas_lambda, weights = w_for_mcdm)
  if ("promethee" %in% mm) {
    if (is.null(promethee_params)) {
      params <- data.frame(Type = rep("v-shape", length(ct)), q = rep(NA_real_, length(ct)),
                           p = rep(NA_real_, length(ct)), s = rep(0, length(ct)), Role = ct, stringsAsFactors = FALSE)
      params <- estimate_promethee_params(params, fuzzy_mat)
      promethee_params <- params
    }
    mcdm_results$promethee <- fuzzy_promethee(fuzzy_mat, promethee_params, weights = w_for_mcdm)
  }
  list(criteria_types = ct, criteria_weights_subjective = w_subj, criteria_weights_objective = w_obj,
       criteria_weights_combined = w_comb, criteria_weights_used = w_for_mcdm, fuzzy_matrix = fuzzy_mat,
       mcdm_results = mcdm_results, promethee_params = promethee_params)
}
.block_weights_from_method <- function(mcdm_results, method) {
  m <- tolower(method[1])
  if (m == "topsis") {
    r <- mcdm_results$topsis$results; s <- r$Score; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  if (m == "vikor") {
    r <- mcdm_results$vikor$results; q <- r$Q; names(q) <- r$Alternative
    return(scores_to_block_weights(q, invert = TRUE))
  }
  if (m == "promethee") {
    r <- mcdm_results$promethee$results; s <- r$Phi_Net; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  if (m == "waspas") {
    r <- mcdm_results$waspas$results; s <- r$Score; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  stop("Unknown integration method: ", method)
}
.integrate_track <- function(q_track, items_meta, block_weights, qsort_preset) {
  s_star <- integrate_q_mcdm(q_track$z_scores, block_weights, items_meta)
  mean_s <- colMeans(s_star, na.rm = TRUE)

  # Positivity shift: rescale to [0, 1] for managerial interpretability
  # while preserving rank ordering. Signed scores retained in mean_s
  # for divergence diagnostics where sign is substantively meaningful.
  s_min <- min(mean_s, na.rm = TRUE)
  s_max <- max(mean_s, na.rm = TRUE)
  mean_s_norm <- (mean_s - s_min) / (s_max - s_min + 1e-9)

  # Check symmetry
  counts <- get_qsort_preset(qsort_preset)
  sym <- is_symmetric_counts(counts)
  # Reconstruct from normalized scores (rank-preserving)
  tiers <- reconstruct_qsort(setNames(mean_s_norm, colnames(s_star)), preset = qsort_preset, force_symmetric = FALSE)
  out <- list(s_star = s_star, mean_s = mean_s, mean_s_norm = mean_s_norm)
  if (sym) {
    out$qgrid <- tiers
    out$priority_tiers <- NULL
  } else {
    out$qgrid <- NULL
    out$priority_tiers <- tiers
  }
  out
}
# ─── Internal: run group analysis on a single track ──────────────────
# Returns run_group_comparison() output stored alongside the track.
.compute_group_analysis <- function(qdata, group_method, group_params,
                                    weight_method, qsort_preset,
                                    fcm_assignment, mcdm_fn = NULL) {
  run_group_comparison(
    qdata         = qdata,
    group_method  = group_method,
    group_params  = group_params,
    weight_method = weight_method,
    mcdm_fn       = mcdm_fn,
    qsort_preset  = qsort_preset,
    fcm_assignment = fcm_assignment
  )
}
#' @export
run_qmccm <- function(qdata = NULL, track_a = NULL, track_b = NULL, qsort_preset = NULL,
                      qmethod_nfactors = 3, rotation = "varimax", criteria_weight_method = "blom",
                      objective_weight_method = NULL, combine_method = "multiplicative",
                      mcdm_weights_source = c("subjective", "objective", "combined"),
                      mcdm_methods = c("topsis", "vikor", "promethee"), promethee_params = NULL,
                      integration_method = "vikor", vikor_v = 0.5, waspas_lambda = 0.5,
                      calculate_bwm_fn = NULL,
                      # ── NEW: per-track grouping parameters ──
                      group_method = NULL,
                      group_params = list(),
                      fcm_assignment = "hard",
                      # Optional: apply grouping only to specific tracks
                      # NULL (default) = both tracks if group_method is set
                      # "a" = Track A only, "b" = Track B only, "both" = both
                      group_tracks = NULL) {
  if (!is.null(qdata)) track_a <- qdata
  if (is.null(track_a) && is.null(track_b)) stop("Provide track_a and/or track_b.")
  preset_a <- track_a$meta$qsort_preset %||% "sym7_32"
  preset_b <- track_b$meta$qsort_preset %||% preset_a
  if (is.null(qsort_preset)) qsort_preset <- preset_a %||% "sym7_32"
  # Determine which tracks get group analysis
  do_group <- !is.null(group_method)
  if (do_group && is.null(group_tracks)) group_tracks <- "both"
  group_track_a <- do_group && group_tracks %in% c("both", "a")
  group_track_b <- do_group && group_tracks %in% c("both", "b")
  res <- list(qsort_preset = qsort_preset)
  # ─── Track A ──────────────────────────────────────────────────────
  if (!is.null(track_a)) {
    res$track_a <- list()
    res$track_a$q <- .compute_q_track(track_a, qsort_preset, qmethod_nfactors, rotation)
    if (!is.null(track_a$mcdm)) {
      res$track_a$mcdm <- .compute_block_mcdm(
        track_a, criteria_weight_method, objective_weight_method, combine_method,
        mcdm_weights_source, mcdm_methods, promethee_params,
        vikor_v = vikor_v, waspas_lambda = waspas_lambda, calculate_bwm_fn = calculate_bwm_fn
      )
      bw <- .block_weights_from_method(res$track_a$mcdm$mcdm_results, integration_method)
      res$track_a$block_weights <- bw
      res$track_a$integration <- .integrate_track(res$track_a$q, track_a$meta$items, bw, qsort_preset)
    } else {
      bl <- unique(track_a$meta$items$block)
      bw <- setNames(rep(1 / length(bl), length(bl)), bl)
      res$track_a$block_weights <- bw
      res$track_a$integration <- .integrate_track(res$track_a$q, track_a$meta$items, bw, qsort_preset)
    }
    # Group analysis for Track A
    if (group_track_a) {
      res$track_a$group_analysis <- .compute_group_analysis(
        qdata          = track_a,
        group_method   = group_method,
        group_params   = group_params,
        weight_method  = criteria_weight_method,
        qsort_preset   = qsort_preset,
        fcm_assignment = fcm_assignment
      )
    }
  }
  # ─── Track B ──────────────────────────────────────────────────────
  if (!is.null(track_b)) {
    res$track_b <- list()
    res$track_b$q <- .compute_q_track(track_b, qsort_preset, qmethod_nfactors, rotation)
    bw_s <- if (!is.null(res$track_a$block_weights)) {
      res$track_a$block_weights
    } else {
      bl <- unique(track_b$meta$items$block)
      setNames(rep(1/length(bl), length(bl)), bl)
    }
    res$track_b$block_weights <- bw_s
    res$track_b$integration <- .integrate_track(res$track_b$q, track_b$meta$items, bw_s, qsort_preset)
    # Group analysis for Track B
    if (group_track_b) {
      res$track_b$group_analysis <- .compute_group_analysis(
        qdata          = track_b,
        group_method   = group_method,
        group_params   = group_params,
        weight_method  = criteria_weight_method,
        qsort_preset   = qsort_preset,
        fcm_assignment = fcm_assignment
      )
    }
  }
  class(res) <- "qmccm_result"
  return(res)
}
#' @export
run_qmccm_pipeline <- function(qdata, ...) {
  r <- run_qmccm(qdata = qdata, ...)
  out <- list()
  out$z_scores <- r$track_a$q$z_scores
  out$criteria_weights <- r$track_a$mcdm$criteria_weights_used %||% NULL
  out$fuzzy_matrix <- r$track_a$mcdm$fuzzy_matrix %||% NULL
  out$block_weights <- r$track_a$block_weights
  out$s_star <- r$track_a$integration$s_star
  out$consensus <- r$track_a$integration$qgrid %||% r$track_a$integration$priority_tiers
  # Pass through group analysis if present
  if (!is.null(r$track_a$group_analysis)) out$group_analysis <- r$track_a$group_analysis
  out
}
# 12_run_diagnostics.R
#' @export
run_diagnostics <- function(result,
                            checks = c("pyramid_shape", "dominance", "weights", "mcdm_convergence", "sensitivity", "fcm_membership"),
                            sensitivity_method = "topsis",
                            perturbation = 0.10,
                            groups = NULL) {
  if (!inherits(result, "qmccm_result")) stop("result must be qmccm_result.")
  checks <- unique(tolower(checks)); out <- list()
  if ("pyramid_shape" %in% checks) {
    shp <- list()
    if (!is.null(result$track_a$integration$qgrid)) {
      qg <- result$track_a$integration$qgrid; cnt <- attr(qg, "counts") %||% get_qsort_preset(result$qsort_preset)
      shp$track_a <- list(expected = cnt, observed = table(factor(qg, levels = as.integer(names(cnt)))))
    }
    if (!is.null(result$track_b$integration$qgrid)) {
      qg <- result$track_b$integration$qgrid; cnt <- attr(qg, "counts") %||% get_qsort_preset(result$qsort_preset)
      shp$track_b <- list(expected = cnt, observed = table(factor(qg, levels = as.integer(names(cnt)))))
    }
    out$pyramid_shape <- shp
  }
  if ("dominance" %in% checks) {
    dom <- list()
    if (!is.null(result$track_a$q$dominance)) dom$track_a <- format_dominance(result$track_a$q$dominance, metric = "PD")
    if (!is.null(result$track_b$q$dominance)) dom$track_b <- format_dominance(result$track_b$q$dominance, metric = "PD")
    out$dominance <- dom
  }
  if ("weights" %in% checks && !is.null(result$track_a$mcdm)) {
    cm <- result$track_a$mcdm; wl <- list(Used = cm$criteria_weights_used)
    if (!is.null(cm$criteria_weights_subjective)) wl$Subjective <- cm$criteria_weights_subjective
    if (!is.null(cm$criteria_weights_objective)) wl$Objective <- cm$criteria_weights_objective
    if (!is.null(cm$criteria_weights_combined)) wl$Combined <- cm$criteria_weights_combined
    meta <- data.frame(id = names(wl$Used), label_en = names(wl$Used), type = NA)
    out$weights <- format_weight_comparison(meta, wl)
  }
  if ("mcdm_convergence" %in% checks && !is.null(result$track_a$mcdm$mcdm_results)) {
    mr <- result$track_a$mcdm$mcdm_results; rnk <- list()
    if (!is.null(mr$topsis)) rnk$TOPSIS <- mr$topsis$results$Ranking
    if (!is.null(mr$vikor)) rnk$VIKOR <- mr$vikor$results$Ranking
    if (!is.null(mr$waspas)) rnk$WASPAS <- mr$waspas$results$Ranking
    if (!is.null(mr$promethee)) rnk$PROMETHEE <- mr$promethee$results$Ranking
    if (length(rnk) >= 2) out$mcdm_convergence <- round(stats::cor(as.data.frame(rnk), method = "spearman"), 3)
  }
  if ("sensitivity" %in% checks && !is.null(result$track_a$mcdm$fuzzy_matrix)) {
    out$sensitivity <- format_sensitivity(result$track_a$mcdm$fuzzy_matrix, result$track_a$mcdm$criteria_weights_used, result$track_a$mcdm$criteria_types, names(result$track_a$mcdm$criteria_weights_used), sensitivity_method, perturbation)
  }
  if ("fcm_membership" %in% checks) {
    fcm_out <- list()
    # Check embedded group analysis in Track A
    if (!is.null(result$track_a$group_analysis$fcm_diagnostics)) {
      fcm_out$track_a <- result$track_a$group_analysis$fcm_diagnostics
    }
    # Check embedded group analysis in Track B
    if (!is.null(result$track_b$group_analysis$fcm_diagnostics)) {
      fcm_out$track_b <- result$track_b$group_analysis$fcm_diagnostics
    }
    # Backward-compatible: also accept external 'groups' parameter
    if (length(fcm_out) == 0 && !is.null(groups)) {
      if (!is.null(groups$fcm_diagnostics)) {
        fcm_out$external <- groups$fcm_diagnostics
      } else if (!is.null(attr(groups, "membership"))) {
        fcm_out$external <- fcm_diagnostics(groups)
      }
    }
    if (length(fcm_out) > 0) {
      out$fcm_membership <- fcm_out
    } else if ("fcm_membership" %in% checks) {
      message("FCM diagnostics: no FCM group_analysis found. Use group_method='fcm' in run_qmccm() or pass groups externally.")
    }
  }
  return(out)
}
# 13_run_gao_soranzo.R
#' @export
run_gao_soranzo <- function(qdata, nfactors = 3, qsort_preset = NULL, rotation = "varimax", item_variables = NULL) {
  if (!requireNamespace("ordinal", quietly = TRUE)) stop("Package 'ordinal' required.")
  items_meta <- qdata$meta$items
  if (is.null(qsort_preset)) qsort_preset <- qdata$meta$qsort_preset %||% "sym7_32"
  z_scores <- blom_auto(qdata)
  # Ensure Respondent IDs exist early on
  if (is.null(rownames(z_scores)) || any(rownames(z_scores) == "")) {
    if (!is.null(rownames(qdata$rankings)) && !any(rownames(qdata$rankings) == "")) {
      rownames(z_scores) <- rownames(qdata$rankings)
    } else {
      rownames(z_scores) <- paste0("R", seq_len(nrow(z_scores)))
    }
  }
  qgrid_mat <- reconstruct_qsort(z_scores, preset = qsort_preset, force_symmetric = TRUE)
  n_resp <- nrow(qgrid_mat)
  n_items <- ncol(qgrid_mat)
  levs <- sort(as.integer(names(get_qsort_preset(qsort_preset))))
  # Analysis 1: Preference
  long_df <- data.frame(
    Respondent = rep(rownames(qgrid_mat), each = n_items),
    Item = rep(colnames(qgrid_mat), times = n_resp),
    Grid_Level = as.vector(t(qgrid_mat)),
    stringsAsFactors = FALSE
  )
  long_df$Block <- factor(items_meta$block[match(long_df$Item, items_meta$id)])
  long_df$Score_Ordinal <- ordered(long_df$Grid_Level, levels = levs)
  model_pref <- tryCatch(ordinal::clm(Score_Ordinal ~ Block, data = long_df), error = function(e) NULL)
  summ_pref <- stats::aggregate(as.numeric(as.character(long_df$Score_Ordinal)),
                                by = list(Block = long_df$Block), FUN = mean)
  names(summ_pref)[2] <- "Mean_Level"
  # Analysis 2: Dominance (Safe Metadata Alignment)
  vars_df <- data.frame(Block = items_meta$block, stringsAsFactors = FALSE)
  iv_raw <- item_variables %||% qdata$meta$item_variables
  if (!is.null(iv_raw)) {
    iv_df <- as.data.frame(iv_raw)
    if ("id" %in% colnames(iv_df)) {
      rownames(iv_df) <- iv_df$id
      iv_df <- iv_df[items_meta$id, , drop = FALSE]
      iv_clean <- iv_df[, setdiff(colnames(iv_df), "id"), drop = FALSE]
    } else {
      iv_clean <- iv_df
    }
    if (nrow(iv_clean) == nrow(vars_df)) vars_df <- cbind(vars_df, iv_clean)
  }
  dom_out <- q_dominance(t(z_scores), vars_df, isfs = TRUE)
  dom_csd <- dom_out$ComparableScoreDifference
  # Robust Long-Form Construction using as.table()
  if (is.matrix(dom_csd) && ncol(dom_csd) > 0) {
    if (is.null(colnames(dom_csd)) || length(colnames(dom_csd)) == 0) {
      colnames(dom_csd) <- rownames(z_scores)
    }
    # as.table preserves both row and column names during the melt
    dom_long <- as.data.frame(as.table(dom_csd), stringsAsFactors = FALSE)
    colnames(dom_long) <- c("Variable", "Respondent", "Dominance")
    model_dom <- stats::aov(Dominance ~ Variable, data = dom_long)
  } else {
    dom_long <- data.frame()
    model_dom <- NULL
  }
  # Analysis 3: Individual Differences
  q_res <- q_factor_analysis(z_scores, nfactors = nfactors, rotation = rotation, input_type = "z")
  assignments <- q_res$assignments
  if (is.null(names(assignments)) || any(names(assignments) == "")) {
    names(assignments) <- rownames(z_scores)
  }
  get_qf <- function(ids) {
    qf <- assignments[ids]
    factor(ifelse(is.na(qf) | qf == 0, NA, paste0("QF", qf)))
  }
  # Analysis 4 & 5: Interactions
  long_df$Q_Factor <- get_qf(long_df$Respondent)
  long_df_c <- long_df[!is.na(long_df$Q_Factor), , drop = FALSE]

  # ── Analysis 4: Block × Q_Factor ─────────────────────────────────────────
  # Data source depends on instrument type:
  #
  #   MCDM available (Track A / generate_expert_testdata):
  #     Use block-level criterion ratings (n_resp × n_blocks rows).
  #     Rationale: within-block ranking architecture means Q-sort z-scores
  #     carry no between-block signal — all blocks have the same within-block
  #     rank distribution, so block-level mean z-scores are structurally equal.
  #     Between-block strategic preferences live exclusively in qdata$mcdm.
  #
  #   MCDM unavailable (Track B / Likert):
  #     Fall back to Q-sort tier CLM with an informative warning.

  if (!is.null(qdata$mcdm) && nlevels(factor(long_df_c$Q_Factor)) >= 2) {
    mcdm_arr  <- qdata$mcdm                              # n_resp × n_blk × n_crit
    resp_ids  <- dimnames(mcdm_arr)[[1]]
    blk_ids   <- dimnames(mcdm_arr)[[2]]

    if (is.null(resp_ids))
      resp_ids <- paste0("R", seq_len(dim(mcdm_arr)[1]))
    if (is.null(blk_ids))
      blk_ids  <- unique(items_meta$block)

    mcdm_long_a4 <- do.call(rbind, lapply(seq_along(resp_ids), function(i) {
      do.call(rbind, lapply(seq_along(blk_ids), function(bi) {
        data.frame(
          Respondent  = resp_ids[i],
          Block       = blk_ids[bi],
          Block_Score = mean(mcdm_arr[i, bi, ], na.rm = TRUE),
          stringsAsFactors = FALSE
        )
      }))
    }))

    mcdm_long_a4$Q_Factor   <- get_qf(mcdm_long_a4$Respondent)
    mcdm_long_a4            <- mcdm_long_a4[!is.na(mcdm_long_a4$Q_Factor), ]
    mcdm_long_a4$Block      <- factor(mcdm_long_a4$Block)
    mcdm_long_a4$Q_Factor   <- factor(mcdm_long_a4$Q_Factor)
    mcdm_long_a4$Respondent <- factor(mcdm_long_a4$Respondent)

    # Repeated-measures split-plot ANOVA
    #   Between-respondents:           Q_Factor
    #   Within-respondents (over blk): Block, Block:Q_Factor  ← interaction of interest
    model_int_pref <- tryCatch(
      stats::aov(
        Block_Score ~ Block * Q_Factor + Error(Respondent / Block),
        data = mcdm_long_a4
      ),
      error = function(e) NULL
    )
    a4_source <- "mcdm"

  } else {
    # Fallback: Q-sort tier CLM (Track B only; see note above on structural limits)
    if (is.null(qdata$mcdm))
      message("Analysis 4: MCDM data absent; using Q-sort tier CLM (Track B fallback).")
    model_int_pref <- if (nlevels(factor(long_df_c$Q_Factor)) >= 2)
      tryCatch(
        ordinal::clm(Score_Ordinal ~ Block * Q_Factor, data = long_df_c),
        error = function(e) NULL
      ) else NULL
    a4_source <- "qsort"
  }

  # ── Analysis 5: Variable × Q_Factor (unchanged) ──────────────────────────
  if (nrow(dom_long) > 0) {
    dom_long$Q_Factor <- get_qf(dom_long$Respondent)
    dom_long_c <- dom_long[!is.na(dom_long$Q_Factor), , drop = FALSE]
    model_int_dom <- if (nlevels(dom_long_c$Q_Factor) >= 2)
      stats::aov(Dominance ~ Variable * Q_Factor, data = dom_long_c)
    else NULL
  } else {
    model_int_dom <- NULL
  }
  # Clean Consensus Summary
  fs <- as.data.frame(q_res$factor_scores)
  fs$Item <- rownames(fs)
  fs$Label <- items_meta$label_en[match(fs$Item, items_meta$id)]
  z_range <- apply(as.matrix(q_res$factor_scores), 1, function(x) max(x) - min(x))
  consensus <- data.frame(Item = fs$Item, Label = fs$Label, Z_Range = z_range, stringsAsFactors = FALSE)
  consensus <- consensus[order(consensus$Z_Range), ]
  list(
    analysis1_overall_preference = list(model = model_pref, anova = if (!is.null(model_pref)) anova(model_pref) else NULL, block_means = summ_pref),
    analysis2_overall_dominance = list(csd = dom_csd, anova = if (!is.null(model_dom)) summary(model_dom) else NULL),
    analysis3_individual_differences = list(loadings = q_res$loadings, assignments = assignments, factor_scores = fs, consensus = head(consensus, 10), distinguishing = tail(consensus, 10)),
    analysis4_interaction_preference = list(
      model  = model_int_pref,
      source = a4_source,      # "mcdm" | "qsort"
      anova  = if (!is.null(model_int_pref)) {
        if (a4_source == "mcdm") {
          # Extract Within stratum: Block and Block:Q_Factor terms
          sm <- summary(model_int_pref)
          # The within stratum is named "Error: Respondent:Block"
          within_key <- grep("Respondent.*Block|Block.*Respondent",
                             names(sm), value = TRUE)
          if (length(within_key) >= 1) sm[[within_key[1]]][[1]] else sm
        } else {
          anova(model_int_pref)
        }
      } else NULL
    ),    analysis5_interaction_dominance = list(model = model_int_dom, anova = if (!is.null(model_int_dom)) summary(model_int_dom) else NULL)
  )
}
# Declarative→procedural compilation;
#       Paris, Lipson & Wixson (1983) conditional/strategic knowledge.
#   orientation     – Receptive / Productive
#       Council of Europe (2001) CEFR receptive–productive distinction,
#       adapted to statistical literacy: interpreting vs conducting.
#   tool_mediated   – Yes / No
#       Vygotsky (1978) mediation; Engeström (1987) Activity Theory –
#       whether the skill requires computational software/tools.
# ─────────────────────────────────────────────────────────────────────
build_item_meta <- function() {
  tibble::tribble(
    ~id, ~block, ~label_en,
    # Block A: Descriptive & Exploratory Analysis
    "A1", "A", "Central tendency and dispersion measures",
    "A2", "A", "Data visualization and chart selection",
    "A3", "A", "Exploratory data analysis workflow",
    "A4", "A", "Missing data patterns and impact",
    "A5", "A", "Distribution identification and normality",
    "A6", "A", "Effect size calculation and interpretation",
    # Block B: Inferential Methods & Hypothesis Testing
    "B1", "B", "Null hypothesis significance testing framework",
    "B2", "B", "Confidence interval construction",
    "B3", "B", "Parametric vs non-parametric test selection",
    "B4", "B", "Multiple comparison correction methods",
    "B5", "B", "Sample size and power analysis",
    "B6", "B", "Type I/II error and decision theory",
    # Block C: Study Design & Causal Reasoning
    "C1", "C", "Experimental vs observational design taxonomy",
    "C2", "C", "Randomization and blinding procedures",
    "C3", "C", "Confounding identification and control",
    "C4", "C", "Internal and external validity assessment",
    "C5", "C", "Directed acyclic graphs for causal reasoning",
    "C6", "C", "Propensity score and matching methods",
    # Block D: Systematic Review & Meta-Analysis
    "D1", "D", "Systematic search strategy formulation",
    "D2", "D", "Risk of bias and quality appraisal tools",
    "D3", "D", "Fixed vs random effects meta-analytic models",
    "D4", "D", "Heterogeneity assessment (I-squared, Q)",
    "D5", "D", "Publication bias detection methods",
    "D6", "D", "GRADE framework for evidence certainty",
    # Block E: Bayesian & Advanced Synthesis
    "E1", "E", "Prior specification and elicitation",
    "E2", "E", "Posterior interpretation and credible intervals",
    "E3", "E", "Bayesian model comparison and selection",
    "E4", "E", "Hierarchical and multilevel modeling",
    "E5", "E", "Network meta-analysis",
    "E6", "E", "Individual participant data synthesis",
    "E7", "E", "Sensitivity and subgroup analysis design",
    "E8", "E", "Living systematic review methodology"
  )
}
build_criteria_meta <- function() {
  tibble::tribble(
    ~id, ~label_en, ~type,
    "CR1", "Curricular urgency",          "max",
    "CR2", "Prerequisite dependency",     "max",
    "CR3", "Self-study difficulty",       "max",
    "CR4", "Cross-disciplinary transfer", "max",
    "CR5", "Assessment feasibility",      "max",
    "CR6", "Practice relevance",          "max"
  )
}
build_block_meta <- function() {
  tibble::tribble(
    ~id, ~label_en, ~label_short, ~n_items,
    "A", "Descriptive & Exploratory Analysis",    "Descriptive",  6L,
    "B", "Inferential Methods & Hypothesis Testing", "Inferential", 6L,
    "C", "Study Design & Causal Reasoning",       "Causal",       6L,
    "D", "Systematic Review & Meta-Analysis",     "Meta-Analysis", 6L,
    "E", "Bayesian & Advanced Synthesis",         "Bayesian",     8L
  )
}
build_item_variables <- function() {
  # Grounded in Anderson & Krathwohl (2001), CEFR (2001), Engestrom (1987)
  tibble::tribble(
    ~id, ~knowledge_type, ~orientation, ~tool_mediated,
    "A1", "Declarative",  "Receptive",  "No",
    "A2", "Procedural",   "Productive", "Yes",
    "A3", "Procedural",   "Productive", "Yes",
    "A4", "Procedural",   "Receptive",  "Yes",
    "A5", "Procedural",   "Receptive",  "Yes",
    "A6", "Declarative",  "Productive", "No",
    "B1", "Declarative",  "Receptive",  "No",
    "B2", "Procedural",   "Productive", "No",
    "B3", "Strategic",    "Receptive",  "No",
    "B4", "Procedural",   "Productive", "Yes",
    "B5", "Procedural",   "Productive", "Yes",
    "B6", "Declarative",  "Receptive",  "No",
    "C1", "Declarative",  "Receptive",  "No",
    "C2", "Procedural",   "Productive", "No",
    "C3", "Strategic",    "Receptive",  "No",
    "C4", "Strategic",    "Receptive",  "No",
    "C5", "Declarative",  "Receptive",  "Yes",
    "C6", "Procedural",   "Productive", "Yes",
    "D1", "Procedural",   "Productive", "Yes",
    "D2", "Strategic",    "Receptive",  "No",
    "D3", "Procedural",   "Productive", "Yes",
    "D4", "Procedural",   "Productive", "Yes",
    "D5", "Procedural",   "Productive", "Yes",
    "D6", "Strategic",    "Receptive",  "No",
    "E1", "Procedural",   "Productive", "No",
    "E2", "Declarative",  "Receptive",  "No",
    "E3", "Strategic",    "Receptive",  "Yes",
    "E4", "Procedural",   "Productive", "Yes",
    "E5", "Procedural",   "Productive", "Yes",
    "E6", "Procedural",   "Productive", "Yes",
    "E7", "Strategic",    "Productive", "Yes",
    "E8", "Strategic",    "Receptive",  "No"
  )
}
#' @export
parse_expert_survey <- function(filepath,
                                sep = "\t",
                                skip_rows = 0,
                                block_cols = 1:5,
                                criteria_col = 6,
                                mcdm_cols = 7:36,
                                closing_cols = 37:40,
                                item_meta = NULL,
                                criteria_meta = NULL,
                                block_meta = NULL,
                                item_variables = NULL,
                                qsort_preset = "sym7_32") {
  if (is.null(item_meta)) item_meta <- build_item_meta()
  if (is.null(criteria_meta)) criteria_meta <- build_criteria_meta()
  if (is.null(block_meta)) block_meta <- build_block_meta()
  if (is.null(item_variables)) item_variables <- build_item_variables()
  raw <- read.delim(filepath, sep = sep, skip = skip_rows,
                    header = FALSE, stringsAsFactors = FALSE,
                    check.names = FALSE, fileEncoding = "UTF-8")
  n_resp <- nrow(raw)
  item_ids <- item_meta$id
  criteria_ids <- criteria_meta$id
  block_ids <- block_meta$id
  rankings_mat <- matrix(NA_integer_, nrow = n_resp, ncol = length(item_ids),
                         dimnames = list(paste0("R", seq_len(n_resp)), item_ids))
  for (r in seq_len(n_resp)) {
    all_ranks <- integer(0)
    blocks <- unique(item_meta$block)
    for (i in seq_along(blocks)) {
      block_items <- item_meta$id[item_meta$block == blocks[i]]
      ranking_str <- as.character(raw[r, block_cols[i]])
      ids <- trimws(strsplit(trimws(ranking_str), ";")[[1]])
      ids <- ids[ids != ""]
      # Try direct ID match first, then substring match on label
      matched_ids <- character(0)
      for (txt in ids) {
        if (txt %in% block_items) {
          matched_ids <- c(matched_ids, txt)
        } else {
          found <- FALSE
          for (j in seq_len(nrow(item_meta))) {
            if (item_meta$block[j] == blocks[i] && grepl(txt, item_meta$label_en[j], fixed = TRUE)) {
              matched_ids <- c(matched_ids, item_meta$id[j])
              found <- TRUE
              break
            }
          }
          if (!found) {
            warning("No match for: ", substr(txt, 1, 40))
            matched_ids <- c(matched_ids, NA_character_)
          }
        }
      }
      ranks <- setNames(seq_along(matched_ids), matched_ids)
      all_ranks <- c(all_ranks, ranks)
    }
    rankings_mat[r, names(all_ranks)] <- as.integer(all_ranks)
  }
  criteria_rank_mat <- matrix(NA_integer_, nrow = n_resp, ncol = length(criteria_ids),
                              dimnames = list(paste0("R", seq_len(n_resp)), criteria_ids))
  for (r in seq_len(n_resp)) {
    crit_str <- as.character(raw[r, criteria_col])
    cids <- trimws(strsplit(trimws(crit_str), ";")[[1]])
    cids <- cids[cids != ""]
    for (pos in seq_along(cids)) {
      if (cids[pos] %in% criteria_ids) criteria_rank_mat[r, cids[pos]] <- pos
    }
  }
  mcdm_raw <- as.matrix(raw[, mcdm_cols])
  mode(mcdm_raw) <- "integer"
  n_blocks <- length(block_ids)
  n_crit <- length(criteria_ids)
  mcdm_array <- array(NA_integer_,
                      dim = c(n_resp, n_blocks, n_crit),
                      dimnames = list(paste0("R", seq_len(n_resp)), block_ids, criteria_ids))
  for (cr in seq_len(n_crit)) {
    col_start <- (cr - 1) * n_blocks + 1
    col_end <- cr * n_blocks
    mcdm_array[, , cr] <- mcdm_raw[, col_start:col_end]
  }
  closing_df <- if (length(closing_cols) > 0 && max(closing_cols) <= ncol(raw)) {
    raw[, closing_cols, drop = FALSE]
  } else {
    data.frame(row.names = paste0("R", seq_len(n_resp)))
  }
  rownames(closing_df) <- paste0("R", seq_len(n_resp))
  qdata <- list(
    type = "ranking",
    meta = list(
      items = item_meta[, c("id", "block", "label_en")],
      criteria = criteria_meta[, c("id", "label_en", "type")],
      blocks = block_meta,
      item_variables = item_variables,
      qsort_preset = qsort_preset
    ),
    rankings = as.data.frame(rankings_mat),
    criteria_rank = as.data.frame(criteria_rank_mat),
    mcdm = mcdm_array,
    closing = closing_df
  )
  return(qdata)
}
# 02_parse_likert_survey.R
#' @export
parse_likert_survey <- function(data,
                                items_meta,
                                blocks_meta = NULL,
                                item_columns = NULL,
                                scale_range = c(1, 7),
                                direction = "high_is_important",
                                rank_scope = "global",
                                qsort_preset = "sym7_32",
                                respondent_ids = NULL,
                                closing_columns = NULL,
                                item_variables = NULL) {
  if (is.character(data) && length(data) == 1 && file.exists(data)) {
    data <- read.csv(data, stringsAsFactors = FALSE, check.names = FALSE)
  }
  data <- as.data.frame(data)
  item_ids <- items_meta$id
  n_items <- length(item_ids)
  if (is.null(item_columns)) {
    matched <- intersect(item_ids, colnames(data))
    if (length(matched) == n_items) {
      item_columns <- item_ids
    } else {
      stop("Cannot auto-detect item columns. Provide item_columns mapping.")
    }
  }
  if (is.character(item_columns) && !is.null(names(item_columns))) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- names(item_columns)
  } else if (is.character(item_columns)) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- item_ids
  } else if (is.numeric(item_columns)) {
    item_mat <- as.matrix(data[, item_columns, drop = FALSE])
    colnames(item_mat) <- item_ids
  }
  mode(item_mat) <- "numeric"
  n_resp <- nrow(item_mat)
  if (is.null(respondent_ids)) respondent_ids <- paste0("R", seq_len(n_resp))
  rownames(item_mat) <- respondent_ids
  val_range <- range(item_mat, na.rm = TRUE)
  if (val_range[1] < scale_range[1] || val_range[2] > scale_range[2]) {
    warning("Values outside declared scale_range detected.")
  }
  if (direction == "high_is_competent") {
    need_mat <- -item_mat
  } else {
    need_mat <- item_mat
  }
  set.seed(1)
  if (rank_scope == "global") {
    rank_mat <- t(apply(need_mat, 1, function(x) {
      r <- rep(NA_integer_, length(x))
      ok <- !is.na(x)
      x2 <- x[ok] + runif(sum(ok), -1e-6, 1e-6)
      r[ok] <- rank(-x2, ties.method = "first")
      r
    }))
  } else {
    blocks <- unique(items_meta$block)
    rank_mat <- matrix(NA_integer_, nrow = n_resp, ncol = n_items)
    for (b in blocks) {
      idx <- which(items_meta$block == b)
      for (r in seq_len(n_resp)) {
        vals <- need_mat[r, idx]
        ok <- !is.na(vals)
        if (sum(ok) > 0) {
          v2 <- vals[ok] + runif(sum(ok), -1e-6, 1e-6)
          rank_mat[r, idx[ok]] <- rank(-v2, ties.method = "first")
        }
      }
    }
  }
  colnames(rank_mat) <- item_ids
  rownames(rank_mat) <- respondent_ids
  closing_df <- data.frame(row.names = respondent_ids)
  if (!is.null(closing_columns)) {
    closing_df <- data[, closing_columns, drop = FALSE]
    rownames(closing_df) <- respondent_ids
  }
  if (is.null(blocks_meta)) {
    block_ids <- unique(items_meta$block)
    blocks_meta <- data.frame(
      id = block_ids,
      label_en = block_ids,
      n_items = as.integer(table(items_meta$block)[block_ids]),
      stringsAsFactors = FALSE
    )
  }
  qdata <- list(
    type = "rating",
    meta = list(
      items = items_meta[, intersect(c("id", "block", "label_en"), colnames(items_meta))],
      blocks = blocks_meta,
      item_variables = item_variables,
      qsort_preset = qsort_preset,
      scale_range = scale_range,
      direction = direction,
      rank_scope = rank_scope
    ),
    item_scores = item_mat,
    rankings = as.data.frame(rank_mat),
    closing = closing_df
  )
  return(qdata)
}
#' @export
likert_to_standardized <- function(item_scores, direction = "high_is_important") {
  warning(
    "likert_to_standardized() is deprecated. ",
    "Q-MCCM uses Blom rank-based normal scores via blom_auto(). ",
    "See Section 2.1.1 of the paper.",
    call. = FALSE
  )
  if (direction == "high_is_competent") item_scores <- -item_scores
  t(apply(item_scores, 1, function(x) {
    ok <- !is.na(x)
    if (sum(ok) < 2) return(x)
    mu <- mean(x[ok])
    s <- sd(x[ok])
    if (s == 0) s <- 1
    x[ok] <- (x[ok] - mu) / s
    x
  }))
}

# 03_generate_test_data.R
# ─────────────────────────────────────────────────────────────────────
# Three test data generators for the Q-MCCM package.
#
# Domain: Evidence synthesis curriculum design.
# Expert profiles represent distinct stakeholder perspectives:
#   Biostatistician – values inference (B) and advanced methods (E)
#   Clinician_Educator – values study design (C) and systematic review (D)
#   Methodologist – values meta-analysis (D) and Bayesian methods (E)
#
# Student profiles represent perceived learning needs:
#   Novice – high need for basics (A, B)
#   Intermediate – balanced, recognises review importance (C, D)
#   Advanced – highest need for Bayesian/advanced (D, E)
# ─────────────────────────────────────────────────────────────────────
.default_items <- function() {
  build_item_meta()[, c("id", "block", "label_en")]
}
.default_criteria <- function() {
  tibble::tribble(
    ~id, ~label_en, ~type,
    "CR1", "Curricular urgency",          "max",
    "CR2", "Prerequisite dependency",     "max",
    "CR3", "Self-study difficulty",       "max",
    "CR4", "Cross-disciplinary transfer", "max",
    "CR5", "Assessment feasibility",      "max",
    "CR6", "Practice relevance",          "max"
  )
}
.default_blocks <- function() {
  tibble::tribble(
    ~id, ~label_en, ~n_items,
    "A", "Descriptive & Exploratory Analysis",       6L,
    "B", "Inferential Methods & Hypothesis Testing", 6L,
    "C", "Study Design & Causal Reasoning",          6L,
    "D", "Systematic Review & Meta-Analysis",        6L,
    "E", "Bayesian & Advanced Synthesis",            8L
  )
}
.default_item_variables <- function() {
  build_item_variables()
}
# MCDM baselines: 5 blocks x 6 criteria on 1-7 Likert
# Each row = block (A-E), each col = criterion (CR1-CR6)
.mcdm_baselines <- function() {
  list(
    # Biostatistician: inference (B) and Bayesian (E) important,
    # descriptive (A) less urgent, values technical rigour
    Biostatistician = matrix(c(
      4,3,3,5,5,4,  # A: moderate urgency, moderate relevance
      7,5,5,6,5,6,  # B: high urgency, high transfer, high relevance
      5,4,4,5,4,5,  # C: moderate
      5,5,5,6,4,6,  # D: high dependency, high relevance
      6,4,6,5,3,5   # E: high difficulty, moderate transfer
    ), nrow = 5, byrow = TRUE),
    # Clinician-Educator: study design (C) and systematic review (D) paramount,
    # Bayesian (E) less urgent, values practice applicability
    Clinician_Educator = matrix(c(
      5,3,2,4,6,5,  # A: feasible to assess, practice relevant
      5,4,4,5,5,6,  # B: needed for practice
      7,5,4,5,5,7,  # C: very urgent and practice relevant
      7,6,5,6,4,7,  # D: highest urgency and dependency
      3,3,6,4,3,3   # E: low urgency, hard to self-study
    ), nrow = 5, byrow = TRUE),
    # Methodologist: meta-analysis (D) and Bayesian (E) core,
    # descriptive (A) foundational but not urgent
    Methodologist = matrix(c(
      4,4,2,5,6,4,  # A: foundational, high feasibility
      5,5,4,6,5,5,  # B: broad transfer
      5,4,4,4,4,5,  # C: important but less urgent
      7,6,5,7,4,6,  # D: core - highest dependency and transfer
      7,5,6,6,3,6   # E: core - highest urgency and difficulty
    ), nrow = 5, byrow = TRUE)
  )
}
# Item-level importance baselines (1-7 Likert perceived importance)
.item_priority_baselines <- function() {
  list(
    Biostatistician = c(
      A1=4, A2=4, A3=5, A4=4, A5=5, A6=5,
      B1=6, B2=6, B3=5, B4=6, B5=7, B6=6,
      C1=4, C2=4, C3=5, C4=5, C5=5, C6=5,
      D1=5, D2=5, D3=6, D4=6, D5=6, D6=5,
      E1=6, E2=6, E3=6, E4=7, E5=6, E6=5, E7=6, E8=5
    ),
    Clinician_Educator = c(
      A1=5, A2=5, A3=4, A4=3, A5=4, A6=5,
      B1=5, B2=5, B3=5, B4=4, B5=5, B6=4,
      C1=6, C2=7, C3=6, C4=7, C5=4, C6=4,
      D1=7, D2=7, D3=6, D4=6, D5=5, D6=7,
      E1=3, E2=3, E3=3, E4=4, E5=4, E6=4, E7=5, E8=5
    ),
    Methodologist = c(
      A1=4, A2=4, A3=4, A4=4, A5=4, A6=5,
      B1=5, B2=5, B3=5, B4=5, B5=6, B6=5,
      C1=5, C2=5, C3=5, C4=5, C5=6, C6=6,
      D1=6, D2=6, D3=7, D4=7, D5=7, D6=6,
      E1=7, E2=6, E3=7, E4=7, E5=7, E6=6, E7=6, E8=6
    )
  )
}
# Student-perceived need baselines (1-7 Likert self-assessed need)
.student_need_baselines <- function() {
  list(
    Novice = c(
      A1=7, A2=6, A3=6, A4=5, A5=6, A6=5,
      B1=6, B2=6, B3=6, B4=5, B5=5, B6=5,
      C1=4, C2=4, C3=3, C4=4, C5=3, C6=3,
      D1=4, D2=4, D3=3, D4=3, D5=3, D6=3,
      E1=3, E2=3, E3=2, E4=3, E5=2, E6=2, E7=3, E8=3
    ),
    Intermediate = c(
      A1=4, A2=5, A3=5, A4=4, A5=5, A6=5,
      B1=5, B2=5, B3=5, B4=5, B5=6, B6=5,
      C1=5, C2=5, C3=5, C4=5, C5=4, C6=4,
      D1=6, D2=6, D3=5, D4=5, D5=5, D6=5,
      E1=4, E2=4, E3=4, E4=5, E5=5, E6=4, E7=5, E8=5
    ),
    Advanced = c(
      A1=3, A2=3, A3=3, A4=3, A5=3, A6=4,
      B1=3, B2=3, B3=4, B4=5, B5=5, B6=4,
      C1=5, C2=4, C3=5, C4=5, C5=6, C6=6,
      D1=6, D2=5, D3=6, D4=6, D5=6, D6=5,
      E1=7, E2=6, E3=7, E4=7, E5=7, E6=6, E7=6, E8=6
    )
  )
}
.noisy_likert <- function(base_val, sd = 0.9, lo = 1L, hi = 7L) {
  vals <- round(rnorm(length(base_val), base_val, sd))
  as.integer(pmin(pmax(vals, lo), hi))
}
.make_rank_vector <- function(x) {
  ok <- !is.na(x)
  r <- rep(NA_integer_, length(x))
  r[ok] <- rank(-x[ok], ties.method = "first")
  as.integer(r)
}
.make_within_block_ranks <- function(u, items) {
  out <- setNames(rep(NA_integer_, length(u)), names(u))
  for (blk in unique(items$block)) {
    ids <- items$id[items$block == blk]
    ord <- order(-u[ids], ids)
    out[ids[ord]] <- seq_along(ids)
  }
  out
}
.criteria_priority_baselines <- function(criteria_ids = paste0("CR", 1:6)) {
  bases <- .mcdm_baselines()
  lapply(bases, function(mat) {
    v <- colMeans(mat, na.rm = TRUE)
    v <- as.numeric(v)
    names(v) <- criteria_ids
    v
  })
}
.generate_criteria_rank <- function(profile, criteria_ids, sd_noise = 0.25) {
  base <- .criteria_priority_baselines(criteria_ids)[[profile]]
  if (is.null(base)) stop("No criteria baseline found for profile: ", profile)
  u <- as.numeric(base) + rnorm(length(base), 0, sd_noise)
  names(u) <- criteria_ids
  .make_rank_vector(u)
}
# Internal helper now handles the viewpoint injection automatically
.generate_expert_u <- function(profile, items,
                               sd_person = 0.4, sd_block = 0.6,
                               sd_item = 0.5, sd_noise = 0.8) {

  # 1. Define the strategic preference gradients (the "viewpoints")
  pref_order <- list(
    Biostatistician = list(
      A = 1:6, B = 1:6, C = 6:1, D = 6:1, E = 1:8
    ),
    Clinician_Educator = list(
      A = 1:6, B = 6:1, C = 1:6, D = 1:6, E = 8:1
    ),
    Methodologist = list( # Added a default for Methodologists
      A = 1:6, B = 1:6, C = 1:6, D = 1:6, E = 1:8
    )
  )

  # 2. Extract the base signal for this specific profile
  # We convert the 1:6 rank into a "utility" score (higher = more preferred)
  u_signal <- numeric(nrow(items))
  names(u_signal) <- items$id

  prof_prefs <- pref_order[[profile]]

  if (!is.null(prof_prefs)) {
    for (blk in names(prof_prefs)) {
      blk_ids <- items$id[items$block == blk]
      # We reverse the rank so that 1 (top) becomes the highest utility
      # This ensures .make_within_block_ranks works correctly later
      u_signal[blk_ids] <- -(prof_prefs[[blk]])
    }
  } else {
    # Fallback to your old baseline if profile is unknown
    u_signal <- .item_priority_baselines()[[profile]][items$id]
  }

  # 3. Add the stochastic layers (Noise)
  person_shift <- rnorm(1, 0, sd_person)
  block_shift  <- setNames(rnorm(length(unique(items$block)), 0, sd_block), unique(items$block))
  item_shift   <- rnorm(length(u_signal), 0, sd_item)

  # Combine signal + noise
  u <- u_signal + person_shift + block_shift[items$block] + item_shift + rnorm(length(u_signal), 0, sd_noise)

  names(u) <- items$id
  return(u)
}
.generate_student_scores <- function(profile, items, scale_range = c(1, 7),
                                     sd_person = 0.6, sd_block = 0.7,
                                     sd_item = 0.5, sd_noise = 0.8) {
  base <- .student_need_baselines()[[profile]][items$id]
  if (is.null(base)) stop("No student baseline found for profile: ", profile)
  person <- rnorm(1, 0, sd_person)
  block <- setNames(rnorm(length(unique(items$block)), 0, sd_block), unique(items$block))
  item  <- rnorm(length(base), 0, sd_item)
  x <- as.numeric(base) + person + block[items$block] + item + rnorm(length(base), 0, sd_noise)
  x <- as.integer(pmin(pmax(round(x), scale_range[1]), scale_range[2]))
  names(x) <- items$id
  x
}
# ─── Generator 1: Expert survey (Track A — ranking + MCDM) ──────────
#' @export
generate_expert_testdata <- function(n_resp = 22, seed = 42,
                                     profile_counts = c(Biostatistician = 9, Clinician_Educator = 8, Methodologist = 5),
                                     qsort_preset = "sym7_32",
                                     sd_mcdm = 0.9,
                                     sd_criteria = 0.25,
                                     sd_person = 0.4, sd_block = 0.6, sd_item = 0.5, sd_noise = 0.7) {
  set.seed(seed)
  items <- .default_items()
  criteria <- .default_criteria()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  mcdm_base <- .mcdm_baselines()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  rankings_df <- data.frame(matrix(NA_integer_, n_resp, nrow(items)), row.names = rids)
  colnames(rankings_df) <- items$id
  crit_rank_df <- data.frame(matrix(NA_integer_, n_resp, nrow(criteria)), row.names = rids)
  colnames(crit_rank_df) <- criteria$id
  mcdm_array <- array(NA_integer_, dim = c(n_resp, nrow(blocks), nrow(criteria)),
                      dimnames = list(rids, blocks$id, criteria$id))
  for (i in seq_len(n_resp)) {
    prof <- profiles[i]
    u <- .generate_expert_u(
      profile = prof, items = items,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
    rankings_df[i, ] <- .make_within_block_ranks(u, items)
    crit_rank_df[i, ] <- .generate_criteria_rank(prof, criteria$id, sd_noise = sd_criteria)
    bmat <- mcdm_base[[prof]]
    if (is.null(bmat)) stop("No MCDM baseline found for profile: ", prof)
    vals <- round(rnorm(length(bmat), mean = as.vector(bmat), sd = sd_mcdm))
    vals <- pmin(pmax(vals, 1L), 7L)
    mcdm_array[i, , ] <- matrix(as.integer(vals), nrow = nrow(blocks), ncol = nrow(criteria))
  }
  closing_df <- data.frame(
    expert_profile = profiles,
    department = sample(c("Biostatistics", "Epidemiology", "Clinical Medicine", "Public Health"),
                        n_resp, replace = TRUE, prob = c(.3, .25, .25, .2)),
    stringsAsFactors = FALSE, row.names = rids
  )
  list(
    type = "ranking",
    meta = list(
      items = items, criteria = criteria, blocks = blocks,
      item_variables = item_vars, qsort_preset = qsort_preset
    ),
    rankings = rankings_df,
    criteria_rank = crit_rank_df,
    mcdm = mcdm_array,
    closing = closing_df,
    .true_profiles = profiles
  )
}
# ─── Generator 2: Student survey (Track B — Likert ratings) ─────────
#' @export
generate_likert_testdata <- function(n_resp = 80, seed = 123,
                                     profile_counts = c(Novice = 35, Intermediate = 28, Advanced = 17),
                                     scale_range = c(1, 7),
                                     direction = "high_is_important",
                                     rank_scope = "global",
                                     qsort_preset = "sym7_32",
                                     sd_person = 0.6, sd_block = 0.7, sd_item = 0.5, sd_noise = 0.8) {
  set.seed(seed)
  items <- .default_items()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  item_mat <- matrix(NA_integer_, nrow = n_resp, ncol = nrow(items),
                     dimnames = list(rids, items$id))
  for (i in seq_len(n_resp)) {
    item_mat[i, ] <- .generate_student_scores(
      profile = profiles[i], items = items, scale_range = scale_range,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
  }
  closing_df <- data.frame(
    student_profile = profiles,
    year_of_study = sample(1:5, n_resp, replace = TRUE, prob = c(.25, .25, .2, .15, .15)),
    stringsAsFactors = FALSE, row.names = rids
  )
  raw_df <- as.data.frame(item_mat)
  raw_df <- cbind(raw_df, closing_df)
  qdata <- parse_likert_survey(
    data = raw_df,
    items_meta = items,
    blocks_meta = blocks,
    item_columns = items$id,
    scale_range = scale_range,
    direction = direction,
    rank_scope = rank_scope,
    qsort_preset = qsort_preset,
    respondent_ids = rids,
    closing_columns = c("student_profile", "year_of_study"),
    item_variables = item_vars
  )
  qdata$.true_profiles <- profiles
  qdata
}
# ─── Generator 3: Small expert panel (edge-case test) ────────────────
# Smaller sample, asymmetric preset, some missing data.
# Tests robustness of pipeline under non-ideal conditions.
#' @export
generate_edge_case_testdata <- function(n_resp = 10, seed = 999,
                                        profile_counts = c(Biostatistician = 4, Clinician_Educator = 4, Methodologist = 2),
                                        qsort_preset = "asym5_32",
                                        missing_rate = 0.05,
                                        sd_mcdm = 1.1,
                                        sd_criteria = 0.45,
                                        sd_person = 0.6, sd_block = 0.9, sd_item = 0.7, sd_noise = 1.0) {
  set.seed(seed)
  items <- .default_items()
  criteria <- .default_criteria()
  blocks <- .default_blocks()
  item_vars <- .default_item_variables()
  mcdm_base <- .mcdm_baselines()
  profiles <- sample(rep(names(profile_counts), profile_counts))
  n_resp <- length(profiles)
  rids <- paste0("R", seq_len(n_resp))
  rankings_df <- data.frame(matrix(NA_integer_, n_resp, nrow(items)), row.names = rids)
  colnames(rankings_df) <- items$id
  crit_rank_df <- data.frame(matrix(NA_integer_, n_resp, nrow(criteria)), row.names = rids)
  colnames(crit_rank_df) <- criteria$id
  mcdm_array <- array(NA_integer_, dim = c(n_resp, nrow(blocks), nrow(criteria)),
                      dimnames = list(rids, blocks$id, criteria$id))
  for (i in seq_len(n_resp)) {
    prof <- profiles[i]
    u <- .generate_expert_u(
      profile = prof, items = items,
      sd_person = sd_person, sd_block = sd_block, sd_item = sd_item, sd_noise = sd_noise
    )
    rankings_df[i, ] <- .make_within_block_ranks(u, items)
    crit_rank_df[i, ] <- .generate_criteria_rank(prof, criteria$id, sd_noise = sd_criteria)
    bmat <- mcdm_base[[prof]]
    vals <- round(rnorm(length(bmat), mean = as.vector(bmat), sd = sd_mcdm))
    vals <- pmin(pmax(vals, 1L), 7L)
    mcdm_array[i, , ] <- matrix(as.integer(vals), nrow = nrow(blocks), ncol = nrow(criteria))
  }
  if (missing_rate > 0) {
    n_cells <- prod(dim(mcdm_array))
    n_missing <- round(n_cells * missing_rate)
    miss_idx <- sample(n_cells, n_missing)
    mcdm_array[miss_idx] <- NA_integer_
  }
  closing_df <- data.frame(
    expert_profile = profiles,
    stringsAsFactors = FALSE, row.names = rids
  )
  list(
    type = "ranking",
    meta = list(
      items = items, criteria = criteria, blocks = blocks,
      item_variables = item_vars, qsort_preset = qsort_preset
    ),
    rankings = rankings_df,
    criteria_rank = crit_rank_df,
    mcdm = mcdm_array,
    closing = closing_df,
    .true_profiles = profiles
  )
}
# 04_blom_transform.R
#' @export
blom_transform <- function(rankings, items_meta) {
  stopifnot(ncol(rankings) == nrow(items_meta))
  stopifnot(all(c("id", "block") %in% colnames(items_meta)))
  n_resp <- nrow(rankings)
  n_items <- ncol(rankings)
  z_mat <- matrix(NA_real_, nrow = n_resp, ncol = n_items,
                  dimnames = list(rownames(rankings), items_meta$id))
  blocks <- unique(items_meta$block)
  for (b in blocks) {
    block_mask <- items_meta$block == b
    n_g <- sum(block_mask)
    for (r in seq_len(n_resp)) {
      ranks <- as.numeric(rankings[r, block_mask])
      if (all(is.na(ranks))) next
      inverted_ranks <- n_g + 1 - ranks
      p <- (inverted_ranks - 0.375) / (n_g + 0.25)
      p <- pmin(pmax(p, 1e-9), 1 - 1e-9)
      z_mat[r, block_mask] <- qnorm(p)
    }
  }
  return(z_mat)
}
#' @export
blom_within_block <- function(rankings, items_meta) {
  blom_transform(rankings, items_meta)
}
#' @export
blom_global <- function(rankings, items_meta) {
  meta_global <- items_meta
  meta_global$block <- "ALL"
  blom_transform(rankings, meta_global)
}
#' @export
blom_auto <- function(qdata) {
  if (qdata$type == "ranking") {
    return(blom_within_block(qdata$rankings, qdata$meta$items))
  }
  scope <- qdata$meta$rank_scope
  if (is.null(scope)) scope <- "global"
  if (scope == "global") {
    return(blom_global(qdata$rankings, qdata$meta$items))
  } else {
    return(blom_within_block(qdata$rankings, qdata$meta$items))
  }
}
# 05_q_core.R
# 1. ENVIRONMENT FIX: Use an environment for presets so it is mutable
.qsort_presets <- new.env(parent = emptyenv())
# Populate defaults
assign("sym7_32", c("-3" = 2L, "-2" = 4L, "-1" = 6L, "0" = 8L, "1" = 6L, "2" = 4L, "3" = 2L), envir = .qsort_presets)
assign("sym5_32", c("-2" = 4L, "-1" = 8L, "0" = 8L, "1" = 8L, "2" = 4L), envir = .qsort_presets)
assign("sym9_32", c("-4" = 1L, "-3" = 2L, "-2" = 4L, "-1" = 6L, "0" = 6L, "1" = 6L, "2" = 4L, "3" = 2L, "4" = 1L), envir = .qsort_presets)
assign("asym5_32", c("-2" = 3L, "-1" = 6L, "0" = 10L, "1" = 8L, "2" = 5L), envir = .qsort_presets)
#' @export
get_qsort_preset <- function(preset_name) {
  if (exists(preset_name, envir = .qsort_presets)) {
    return(get(preset_name, envir = .qsort_presets))
  }
  stop("Unknown preset: ", preset_name, ". Available: ", paste(ls(envir = .qsort_presets), collapse = ", "))
}
#' @export
register_qsort_preset <- function(name, counts) {
  stopifnot(is.numeric(counts))
  stopifnot(!is.null(names(counts)))
  # FIX: as.integer() strips names by default. We must restore them.
  counts_int <- setNames(as.integer(counts), names(counts))
  assign(name, counts_int, envir = .qsort_presets)
}
#' @export
is_symmetric_counts <- function(counts) {
  # Sort labels descending to check palindromic structure
  labels_num <- as.integer(names(counts))
  if (length(labels_num) == 0) return(FALSE)
  labels_sorted <- sort(labels_num, decreasing = TRUE)
  counts_sorted <- as.integer(counts[as.character(labels_sorted)])
  identical(counts_sorted, rev(counts_sorted))
}
#' @export
reconstruct_qsort <- function(scores, counts = NULL, preset = "sym7_32", force_symmetric = FALSE) {
  if (is.null(counts)) counts <- get_qsort_preset(preset)
  # Robustly sort labels descending (highest score -> highest label)
  labels_num <- as.integer(names(counts))
  # Safety check: if names are missing, fail fast instead of producing 0s
  if (length(labels_num) == 0) stop("Counts vector must have named levels (e.g., '2', '1').")
  labels_sorted <- sort(labels_num, decreasing = TRUE)
  counts_sorted <- counts[as.character(labels_sorted)]
  if (force_symmetric) {
    if (!identical(as.integer(counts_sorted), as.integer(rev(counts_sorted)))) {
      stop("force_symmetric=TRUE but counts are not palindromic: ", paste(counts_sorted, collapse = ","))
    }
  }
  # Determine type based on actual symmetry of the counts provided
  is_sym <- identical(as.integer(counts_sorted), as.integer(rev(counts_sorted)))
  assign_one <- function(x) {
    n <- length(x)
    if (sum(counts) != n) stop("sum(counts)=", sum(counts), " but length(scores)=", n)
    ids <- names(x)
    if (is.null(ids)) ids <- sprintf("I%02d", seq_len(n))
    # Deterministic tie-breaking: score desc, then ID asc
    ord <- order(-x, ids)
    q <- integer(n)
    names(q) <- ids
    pos <- 1L
    for (lv in labels_sorted) {
      k <- counts_sorted[as.character(lv)]
      if (k > 0) {
        idx <- ord[pos:(pos + k - 1L)]
        q[idx] <- lv
        pos <- pos + k
      }
    }
    q
  }
  if (is.matrix(scores) || is.data.frame(scores)) {
    scores <- as.matrix(scores)
    rn <- rownames(scores)
    cn <- colnames(scores)
    out <- t(apply(scores, 1, function(row) assign_one(setNames(row, cn))))
    colnames(out) <- cn
    if (!is.null(rn)) rownames(out) <- rn
    attr(out, "type") <- if (is_sym) "qgrid" else "priority_tiers"
    attr(out, "counts") <- counts
    return(out)
  } else {
    out <- assign_one(scores)
    attr(out, "type") <- if (is_sym) "qgrid" else "priority_tiers"
    attr(out, "counts") <- counts
    return(out)
  }
}
#' @export
q_dominance <- function(scores, variables, isfs = FALSE) {
  scores <- as.matrix(scores)
  variables <- as.data.frame(variables)
  if (nrow(variables) != nrow(scores)) stop("variables and scores must have same number of rows (items).")
  for (i in seq_len(ncol(variables))) variables[, i] <- as.numeric(as.factor(variables[, i]))
  n_vars <- ncol(variables)
  n_cols <- ncol(scores)
  PD <- matrix(0, nrow = n_vars, ncol = n_cols)
  WDv <- matrix(0, nrow = n_vars, ncol = n_cols)
  max_poss4var <- rep(0, n_vars)
  for (i in seq_len(n_cols)) {
    for (u in seq_len(n_vars)) {
      n_levels <- max(variables[, u])
      n_items_per_level <- nrow(variables) / n_levels
      temp_sum <- rep(0, n_levels)
      for (j in seq_len(nrow(variables))) {
        lev <- variables[j, u]
        temp_sum[lev] <- temp_sum[lev] + scores[j, i]
      }
      Dv <- max(abs(outer(temp_sum, temp_sum, "-")))
      sorted_scores <- sort(scores[, i])
      top_n <- tail(sorted_scores, as.integer(n_items_per_level))
      max_poss <- sum(abs(top_n)) * 2
      WDv[u, i] <- if (max_poss > 0) Dv / max_poss else 0
      max_poss4var[u] <- max_poss
    }
  }
  CSD <- WDv * mean(max_poss4var)
  col_sums <- colSums(WDv)
  for (i in seq_len(n_cols)) {
    if (col_sums[i] > 0) PD[, i] <- WDv[, i] / col_sums[i]
  }
  rownames(PD) <- colnames(variables)
  rownames(CSD) <- colnames(variables)
  if (isfs) return(list(ComparableScoreDifference = CSD, ProportionsOfDominance = PD))
  else return(t(PD))
}
#' @export
block_dominance <- function(z_scores, items_meta, additional_vars = NULL) {
  vars_df <- data.frame(block = items_meta$block, stringsAsFactors = FALSE)
  if (!is.null(additional_vars)) {
    stopifnot(nrow(additional_vars) == nrow(items_meta))
    vars_df <- cbind(vars_df, additional_vars)
  }
  scores_t <- t(z_scores)
  pd <- q_dominance(scores_t, vars_df, isfs = FALSE)
  result <- as.data.frame(pd)
  colnames(result) <- colnames(vars_df)
  rownames(result) <- rownames(z_scores)
  return(result)
}
#' @export
q_factor_analysis <- function(data, nfactors = 3, rotation = "varimax", input_type = "z") {
  if (!requireNamespace("qmethod", quietly = TRUE)) stop("Package 'qmethod' required.")
  if (input_type == "grid") {
    warning("input_type='grid' reduces information. Prefer input_type='z' for factor extraction.")
  }
  data_for_qmethod <- t(as.matrix(data))
  n_resp <- ncol(data_for_qmethod)
  # SMALL SAMPLE FIX
  if (nfactors >= n_resp) {
    new_n <- max(1, n_resp - 1)
    warning("Sample size (", n_resp, ") too small for ", nfactors, " factors. Reducing to ", new_n, ".")
    nfactors <- new_n
  }
  # EDGE CASE: N=1
  if (n_resp == 1 || nfactors < 1) {
    return(list(
      qmethod_out = NULL,
      loadings = matrix(1, nrow = 1, ncol = 1, dimnames = list(colnames(data_for_qmethod), "f1")),
      assignments = setNames(1, colnames(data_for_qmethod)),
      factor_scores = matrix(data_for_qmethod, ncol = 1, dimnames = list(rownames(data_for_qmethod), "f1"))
    ))
  }
  result <- qmethod::qmethod(data_for_qmethod, nfactors = nfactors, rotation = rotation)
  flagged <- result$flagged
  assignments <- rep(0L, nrow(flagged))
  for (i in seq_len(nrow(flagged))) {
    loaded_on <- which(flagged[i, ])
    if (length(loaded_on) == 1) assignments[i] <- loaded_on
  }
  names(assignments) <- rownames(flagged)
  return(list(
    qmethod_out = result,
    loadings = result$loa,
    assignments = assignments,
    factor_scores = result$zsc_n
  ))
}
#' @export
reconstruct_factor_arrays <- function(q_result, counts = NULL, preset = "sym7_32") {
  fs <- q_result$factor_scores
  n_factors <- ncol(fs)
  arrays <- list()
  for (k in seq_len(n_factors)) {
    v <- setNames(fs[, k], rownames(fs))
    arrays[[colnames(fs)[k]]] <- reconstruct_qsort(v, counts = counts, preset = preset, force_symmetric = FALSE)
  }
  return(arrays)
}
#' @export
test_overall_preference <- function(z_scores, items_meta, counts = NULL, preset = "sym7_32") {
  if (!requireNamespace("ordinal", quietly = TRUE)) stop("Package 'ordinal' required.")
  # Use force_symmetric=FALSE to allow running this on asymmetric grids if user insists
  qgrid <- reconstruct_qsort(z_scores, counts = counts, preset = preset, force_symmetric = FALSE)
  if (is.null(counts)) counts <- get_qsort_preset(preset)
  labels <- sort(as.integer(names(counts)), decreasing = FALSE)
  n_resp <- nrow(qgrid)
  long_data <- data.frame(
    respondent = rep(seq_len(n_resp), each = ncol(qgrid)),
    item = rep(items_meta$id, times = n_resp),
    block = rep(items_meta$block, times = n_resp),
    qsort_level = as.vector(t(qgrid)),
    stringsAsFactors = FALSE
  )
  long_data$Score_Ordinal <- ordered(long_data$qsort_level, levels = labels)
  long_data$block <- factor(long_data$block)
  # Robust CLM execution
  model <- tryCatch({
    ordinal::clm(Score_Ordinal ~ block, data = long_data)
  }, error = function(e) {
    warning("Ordinal regression (clm) failed: ", e$message, ". Returning NULL model.")
    return(NULL)
  })
  block_means <- tapply(long_data$qsort_level, long_data$block, mean)
  return(list(
    model = model,
    summary = if (!is.null(model)) summary(model) else NULL,
    anova = if (!is.null(model)) anova(model) else NULL,
    block_means = sort(block_means, decreasing = TRUE),
    long_data = long_data
  ))
}
# 06_q_mcdm_bridge.R
#' @export
rank_to_blom_weights <- function(rank_vector) {
  rv <- as.integer(rank_vector)
  n <- length(rv)
  inverted <- n + 1L - rv
  p <- (inverted - 0.375) / (n + 0.25)
  z <- stats::qnorm(pmin(pmax(p, 1e-9), 1 - 1e-9))
  z_shifted <- z - min(z, na.rm = TRUE) + 0.01
  w <- z_shifted / sum(z_shifted, na.rm = TRUE)
  names(w) <- names(rank_vector)
  w
}
#' @export
rank_to_bwm_vectors <- function(rank_vector) {
  rv <- as.integer(rank_vector)
  n <- length(rv)
  best_name <- names(which(rv == 1L))[1]
  worst_name <- names(which(rv == n))[1]
  inverted <- n + 1L - rv
  p <- (inverted - 0.375) / (n + 0.25)
  z <- stats::qnorm(pmin(pmax(p, 1e-9), 1 - 1e-9))
  z_range <- max(z, na.rm = TRUE) - min(z, na.rm = TRUE)
  if (isTRUE(all.equal(z_range, 0))) {
    bo <- rep(1L, n)
    ow <- rep(1L, n)
  } else {
    bo <- round(1 + 8 * (max(z, na.rm = TRUE) - z) / z_range)
    bo <- pmin(pmax(bo, 1), 9)
    ow <- round(1 + 8 * (z - min(z, na.rm = TRUE)) / z_range)
    ow <- pmin(pmax(ow, 1), 9)
  }
  names(bo) <- names(rank_vector)
  names(ow) <- names(rank_vector)
  list(
    best_criterion = best_name,
    worst_criterion = worst_name,
    best_to_others = as.integer(bo),
    others_to_worst = as.integer(ow),
    criteria_names = names(rank_vector)
  )
}
.get_objective_weights_from_name <- function(method, fuzzy_mat, criteria_types) {
  m <- tolower(method[1])
  if (m == "equal") return(weights_equal(fuzzy_mat))
  if (m == "entropy") return(weights_entropy(fuzzy_mat))
  if (m == "std") return(weights_std_dev(fuzzy_mat))
  if (m == "variance") return(weights_variance(fuzzy_mat))
  if (m == "critic") return(weights_critic(fuzzy_mat))
  if (m == "angle") return(weights_angle(fuzzy_mat))
  if (m == "gini") return(weights_gini(fuzzy_mat))
  if (m == "merec") return(weights_merec(fuzzy_mat, criteria_types))
  if (m == "cilos") return(weights_cilos(fuzzy_mat, criteria_types))
  if (m == "idocriw") return(weights_idocriw(fuzzy_mat, criteria_types))
  stop("Unknown objective weight method: ", method)
}
#' @export
normalize_criteria_types <- function(criteria_types) {
  x <- tolower(as.character(criteria_types))
  ifelse(grepl("min", x) & !grepl("max", x), "min", "max")
}
#' @export
get_criteria_weights <- function(criteria_rank_mat, criteria_meta, method = "blom", calculate_bwm_fn = NULL) {
  criteria_rank_mat <- as.matrix(criteria_rank_mat)
  criteria_names <- as.character(criteria_meta$id)
  n_resp <- nrow(criteria_rank_mat)
  n_crit <- ncol(criteria_rank_mat)
  method <- tolower(method[1])
  if (method == "equal") {
    w <- rep(1 / n_crit, n_crit)
    names(w) <- criteria_names
    return(w)
  }
  if (method == "blom") {
    all_w <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    for (r in seq_len(n_resp)) {
      rv <- setNames(as.integer(criteria_rank_mat[r, ]), criteria_names)
      all_w[r, ] <- rank_to_blom_weights(rv)
    }
    w <- colMeans(all_w, na.rm = TRUE)
    w <- w / sum(w, na.rm = TRUE)
    names(w) <- criteria_names
    return(w)
  }
  if (method == "bwm") {
    all_bo <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    all_ow <- matrix(NA_real_, nrow = n_resp, ncol = n_crit, dimnames = list(NULL, criteria_names))
    for (r in seq_len(n_resp)) {
      rv <- setNames(as.integer(criteria_rank_mat[r, ]), criteria_names)
      vecs <- rank_to_bwm_vectors(rv)
      all_bo[r, ] <- vecs$best_to_others
      all_ow[r, ] <- vecs$others_to_worst
    }
    agg_bo <- round(apply(all_bo, 2, stats::median, na.rm = TRUE))
    agg_ow <- round(apply(all_ow, 2, stats::median, na.rm = TRUE))
    agg_bo <- pmin(pmax(agg_bo, 1), 9)
    agg_ow <- pmin(pmax(agg_ow, 1), 9)
    agg_bo[which.min(agg_bo)] <- 1
    agg_ow[which.min(agg_ow)] <- 1
    if (is.null(calculate_bwm_fn)) {
      if (exists("calculate_bwm_weights", mode = "function")) {
        calculate_bwm_fn <- get("calculate_bwm_weights", mode = "function")
      } else {
        warning("BWM solver not available. Falling back to Blom weights.")
        return(get_criteria_weights(criteria_rank_mat, criteria_meta, method = "blom"))
      }
    }
    res <- calculate_bwm_fn(criteria_names, agg_bo, agg_ow)
    w <- as.numeric(res$criteriaWeights)
    names(w) <- criteria_names
    return(w / sum(w))
  }
  stop("Unknown criteria weighting method: ", method)
}
#' @export
compare_weight_methods <- function(criteria_rank_mat, criteria_meta, methods = c("blom", "equal"), calculate_bwm_fn = NULL) {
  out <- data.frame(criterion = criteria_meta$id, stringsAsFactors = FALSE)
  for (m in methods) {
    w <- tryCatch(
      get_criteria_weights(criteria_rank_mat, criteria_meta, method = m, calculate_bwm_fn = calculate_bwm_fn),
      error = function(e) rep(NA_real_, nrow(criteria_meta))
    )
    out[[m]] <- w
  }
  out
}
#' @export
compare_objective_weight_methods <- function(fuzzy_mat, criteria_types, criteria_meta = NULL,
                                             methods = c("entropy", "critic", "std", "gini")) {
  n_crit <- ncol(fuzzy_mat) / 3
  ids <- if (!is.null(criteria_meta)) criteria_meta$id else paste0("C", seq_len(n_crit))
  out <- data.frame(criterion = ids, stringsAsFactors = FALSE)
  for (m in methods) {
    w <- tryCatch({
      wv <- .get_objective_weights_from_name(m, fuzzy_mat, criteria_types)
      wv / sum(wv)
    }, error = function(e) rep(NA_real_, n_crit))
    out[[m]] <- w
  }
  out
}
#' @export
combine_weights <- function(w1, w2, method = "multiplicative") {
  stopifnot(length(w1) == length(w2))
  w1 <- as.numeric(w1); w2 <- as.numeric(w2)
  names(w1) <- names(w1) %||% names(w2)
  names(w2) <- names(w2) %||% names(w1)
  w <- switch(tolower(method[1]),
              multiplicative = { x <- w1 * w2; x / sum(x) },
              average = { x <- (w1 + w2) / 2; x / sum(x) },
              stop("Unknown combine method: ", method)
  )
  names(w) <- names(w1)
  w
}
#' @export
likert_to_tfn <- function(mcdm_array) {
  dims <- dim(mcdm_array)
  tfn_table <- matrix(c(1,1,2, 1,2,3, 2,3,4, 3,4,5, 4,5,6, 5,6,7, 6,7,7),
                      nrow = 7, ncol = 3, byrow = TRUE)
  result <- array(NA_real_, dim = c(dims[1], dims[2], dims[3], 3),
                  dimnames = c(dimnames(mcdm_array), list(lmu = c("l", "m", "u"))))
  for (r in seq_len(dims[1])) for (b in seq_len(dims[2])) for (cr in seq_len(dims[3])) {
    val <- mcdm_array[r, b, cr]
    if (!is.na(val) && val >= 1 && val <= 7) result[r, b, cr, ] <- tfn_table[val, ]
  }
  result
}
#' @export
aggregate_tfn <- function(tfn_array) {
  n_blocks <- dim(tfn_array)[2]
  n_crit <- dim(tfn_array)[3]
  block_names <- dimnames(tfn_array)[[2]]
  crit_names <- dimnames(tfn_array)[[3]]
  result <- matrix(NA_real_, nrow = n_blocks, ncol = n_crit * 3)
  col_names <- character(n_crit * 3)
  for (j in seq_len(n_crit)) {
    idx <- (j - 1) * 3 + 1
    cn <- if (!is.null(crit_names)) crit_names[j] else paste0("C", j)
    col_names[idx] <- paste0(cn, "_l")
    col_names[idx + 1] <- paste0(cn, "_m")
    col_names[idx + 2] <- paste0(cn, "_u")
    for (b in seq_len(n_blocks)) {
      l_vals <- tfn_array[, b, j, 1]; l_vals <- l_vals[!is.na(l_vals)]
      m_vals <- tfn_array[, b, j, 2]; m_vals <- m_vals[!is.na(m_vals)]
      u_vals <- tfn_array[, b, j, 3]; u_vals <- u_vals[!is.na(u_vals)]
      result[b, idx] <- if (length(l_vals)) min(l_vals) else NA_real_
      result[b, idx + 1] <- if (length(m_vals)) exp(mean(log(m_vals))) else NA_real_
      result[b, idx + 2] <- if (length(u_vals)) max(u_vals) else NA_real_
    }
  }
  rownames(result) <- block_names
  colnames(result) <- col_names
  attr(result, "criteria_names") <- crit_names
  result
}
#' @export
prepare_block_mcdm <- function(qdata) {
  stopifnot(!is.null(qdata$mcdm))
  tfn_4d <- likert_to_tfn(qdata$mcdm)
  aggregate_tfn(tfn_4d)
}
#' @export
scores_to_block_weights <- function(block_scores, invert = FALSE) {
  bs <- as.numeric(block_scores)
  if (invert) bs <- max(bs, na.rm = TRUE) - bs
  shifted <- bs - min(bs, na.rm = TRUE) + 0.01
  w <- shifted / sum(shifted, na.rm = TRUE)
  names(w) <- names(block_scores)
  w
}
#' @export
integrate_q_mcdm <- function(z_scores, block_weights, items_meta,
                             operator = "multiplicative", alpha = 0.5) {
  # operator = "multiplicative" (default): S_i = z_i * W_b  [Eq. 15]
  #   Strategy gates demand; near-zero block weight suppresses high demand.
  # operator = "additive":  S_i = alpha * z_i + (1 - alpha) * W_b
  #   Softer reconciliation; demand is dampened but not suppressed.
  #   alpha in [0, 1] governs relative demand vs strategy influence.
  z_scores <- as.matrix(z_scores)
  stopifnot(!is.null(colnames(z_scores)))
  operator <- match.arg(operator, c("multiplicative", "additive"))
  bw <- block_weights
  out <- z_scores
  for (id in colnames(z_scores)) {
    bid <- items_meta$block[match(id, items_meta$id)]
    if (is.na(bid)) next
    if (!bid %in% names(bw)) stop("Block ", bid, " missing in block_weights.")
    if (operator == "multiplicative") {
      out[, id] <- z_scores[, id] * bw[[bid]]
    } else {
      out[, id] <- alpha * z_scores[, id] + (1 - alpha) * bw[[bid]]
    }
  }
  out
}
#' @export
mcdm_adapter_topsis <- function(fuzzy_mat, weights, criteria_types) {
  res <- fuzzy_topsis(fuzzy_mat, criteria_types, weights = weights)
  setNames(res$results$Score, res$results$Alternative)
}
#' @export
mcdm_adapter_vikor <- function(fuzzy_mat, weights, criteria_types, v = 0.5) {
  res <- fuzzy_vikor(fuzzy_mat, criteria_types, v = v, weights = weights)
  q_vals <- res$results$Q
  inv <- max(q_vals, na.rm = TRUE) - q_vals
  setNames(inv, res$results$Alternative)
}
#' @export
mcdm_adapter_waspas <- function(fuzzy_mat, weights, criteria_types, lambda = 0.5) {
  res <- fuzzy_waspas(fuzzy_mat, criteria_types, lambda = lambda, weights = weights)
  setNames(res$results$Score, res$results$Alternative)
}
#' @export
mcdm_adapter_promethee <- function(fuzzy_mat, weights, preference_params) {
  res <- fuzzy_promethee(fuzzy_mat, preference_params, weights = weights)
  setNames(res$results$Phi_Net, res$results$Alternative)
}
# Null-coalescing operator (define once; in package use 00_utils.R or rely on R >= 4.4 base)
`%||%` <- function(x, y) if (is.null(x)) y else x
# 07_group_mcdm.R
#' @export
assign_groups <- function(qdata, method = "qfactor",
                          nfactors = 3, demo_col = NULL,
                          k = 3, custom_groups = NULL,
                          cluster_on = "z_scores", m = 2.0,
                          q_result = NULL) {
  rankings <- qdata$rankings
  n_resp <- nrow(rankings)
  resp_ids <- rownames(rankings)
  if (is.null(resp_ids)) resp_ids <- paste0("R", seq_len(n_resp))
  switch(method,
         "qfactor" = {
           z_scores <- blom_auto(qdata)
           qfa <- q_factor_analysis(z_scores, nfactors = nfactors)
           assignments <- qfa$assignments
           groups <- ifelse(assignments == 0, NA_character_, paste0("QF", assignments))
           names(groups) <- names(assignments)
           attr(groups, "q_result") <- qfa
           return(groups)
         },
         "fcm" = {
           cluster_mat <- .get_cluster_matrix(qdata, cluster_on, q_result)
           if (!requireNamespace("e1071", quietly = TRUE)) stop("Package 'e1071' required for FCM.")
           fcm_res <- e1071::cmeans(cluster_mat, centers = k, m = m, iter.max = 200)
           hard_labels <- paste0("FC", fcm_res$cluster)
           names(hard_labels) <- resp_ids
           attr(hard_labels, "membership") <- fcm_res$membership
           attr(hard_labels, "centroids") <- fcm_res$centers
           attr(hard_labels, "fuzzifier") <- m
           attr(hard_labels, "cluster_on") <- cluster_on
           attr(hard_labels, "within_ss") <- fcm_res$withinerror
           return(hard_labels)
         },
         "kmeans" = {
           cluster_mat <- .get_cluster_matrix(qdata, cluster_on, q_result)
           km <- kmeans(cluster_mat, centers = k, nstart = 25)
           groups <- paste0("CL", km$cluster)
           names(groups) <- resp_ids
           attr(groups, "centers") <- km$centers
           return(groups)
         },
         "demographic" = {
           if (is.null(demo_col) || !demo_col %in% colnames(qdata$closing))
             stop("demo_col must be a valid column in qdata$closing")
           groups <- as.character(qdata$closing[[demo_col]])
           names(groups) <- resp_ids
           return(groups)
         },
         "custom" = {
           if (is.null(custom_groups)) stop("Provide custom_groups vector.")
           g <- custom_groups
           if (is.null(names(g))) names(g) <- resp_ids
           g <- g[resp_ids]
           if (is.numeric(g) || is.integer(g)) {
             g[g == 0] <- NA
             g <- ifelse(is.na(g), NA_character_, paste0("QF", as.integer(g)))
           } else {
             g <- as.character(g)
             g[g %in% c("0", "", "NA")] <- NA
           }
           names(g) <- resp_ids
           return(g)
         },
         stop(paste("Unknown method:", method))
  )
}
.get_cluster_matrix <- function(qdata, cluster_on, q_result = NULL) {
  resp_ids <- rownames(qdata$rankings)
  n_resp <- nrow(qdata$rankings)
  if (cluster_on == "z_scores") {
    mat <- blom_auto(qdata)
  } else if (cluster_on == "mcdm") {
    if (is.null(qdata$mcdm)) stop("cluster_on='mcdm' requires MCDM data (Track A only).")
    mat <- matrix(NA, nrow = n_resp, ncol = prod(dim(qdata$mcdm)[2:3]))
    for (r in seq_len(n_resp)) mat[r, ] <- as.vector(qdata$mcdm[r, , ])
    rownames(mat) <- resp_ids
  } else if (cluster_on == "loadings") {
    if (is.null(q_result)) stop("cluster_on='loadings' requires q_result from q_factor_analysis().")
    mat <- as.matrix(q_result$loadings)
  } else {
    stop("cluster_on must be 'z_scores', 'mcdm', or 'loadings'.")
  }
  for (j in seq_len(ncol(mat))) {
    nas <- is.na(mat[, j])
    if (any(nas)) mat[nas, j] <- median(mat[!nas, j], na.rm = TRUE)
  }
  return(mat)
}
#' @export
fcm_diagnostics <- function(groups) {
  membership <- attr(groups, "membership")
  if (is.null(membership)) stop("No membership matrix found. Use method='fcm' in assign_groups().")
  n_resp <- nrow(membership)
  k <- ncol(membership)
  entropy_raw <- -rowSums(membership * log(membership + 1e-15))
  entropy <- entropy_raw / log(k)
  max_membership <- apply(membership, 1, max)
  boundary <- which(entropy > 0.8)
  pc <- mean(rowSums(membership^2))
  pe <- -mean(rowSums(membership * log(membership + 1e-15)))
  return(list(
    membership = membership,
    entropy = entropy,
    entropy_raw = entropy_raw,
    max_membership = max_membership,
    boundary_respondents = names(groups)[boundary],
    n_boundary = length(boundary),
    partition_coefficient = pc,
    partition_entropy = pe,
    fuzzifier = attr(groups, "fuzzifier"),
    cluster_on = attr(groups, "cluster_on"),
    centroids = attr(groups, "centroids")
  ))
}
#' @export
fcm_vs_qfactor <- function(fcm_groups, qfactor_groups) {
  valid <- !is.na(fcm_groups) & !is.na(qfactor_groups)
  if (sum(valid) < 3) return(list(rand_index = NA, agreement = NA))
  f <- as.integer(as.factor(fcm_groups[valid]))
  q <- as.integer(as.factor(qfactor_groups[valid]))
  n <- length(f)
  a <- b <- c_val <- d <- 0
  for (i in 1:(n-1)) {
    for (j in (i+1):n) {
      same_f <- f[i] == f[j]
      same_q <- q[i] == q[j]
      if (same_f && same_q) a <- a + 1
      else if (!same_f && !same_q) d <- d + 1
      else if (same_f && !same_q) b <- b + 1
      else c_val <- c_val + 1
    }
  }
  rand <- (a + d) / (a + b + c_val + d)
  tab <- table(fcm_groups[valid], qfactor_groups[valid])
  return(list(
    rand_index = round(rand, 4),
    contingency_table = tab,
    agreement = round(sum(apply(tab, 1, max)) / sum(valid), 4)
  ))
}
#' @export
prepare_group_mcdm <- function(qdata, groups, structure = "full",
                               criteria_weights = NULL,
                               membership = NULL) {
  valid <- !is.na(groups)
  groups_valid <- groups[valid]
  mcdm_valid <- qdata$mcdm[valid, , , drop = FALSE]
  group_labels <- sort(unique(groups_valid))
  n_groups <- length(group_labels)
  use_weighted <- !is.null(membership)
  if (use_weighted) {
    membership <- membership[valid, , drop = FALSE]
    if (ncol(membership) != n_groups) {
      warning("Membership columns (", ncol(membership), ") != n_groups (", n_groups,
              "). Falling back to hard assignment.")
      use_weighted <- FALSE
    }
  }
  gmean <- function(x) {
    x <- x[!is.na(x) & x > 0]
    if (length(x) == 0) return(NA_real_)
    exp(mean(log(x)))
  }
  # Membership-weighted geometric mean: exp(sum(w*log(x)) / sum(w))
  wt_gmean <- function(x, w) {
    ok <- !is.na(x) & x > 0 & !is.na(w) & w > 0
    if (sum(ok) == 0) return(NA_real_)
    exp(sum(w[ok] * log(x[ok])) / sum(w[ok]))
  }
  # Membership-weighted quantile (linear interpolation)
  wt_quantile <- function(x, w, prob) {
    ok <- !is.na(x) & !is.na(w) & w > 0
    if (sum(ok) == 0) return(NA_real_)
    x <- x[ok]; w <- w[ok]
    ord <- order(x)
    x <- x[ord]; w <- w[ord]
    cum_w <- cumsum(w) / sum(w)
    approx(cum_w, x, xout = prob, rule = 2)$y
  }
  block_names <- dimnames(qdata$mcdm)[[2]]
  crit_names <- dimnames(qdata$mcdm)[[3]]
  n_blocks <- length(block_names); n_crit <- length(crit_names)
  tfn_table <- matrix(c(1,1,2, 1,2,3, 2,3,4, 3,4,5, 4,5,6, 5,6,7, 6,7,7),
                      nrow = 7, ncol = 3, byrow = TRUE)
  # Helper: aggregate one cell (block x criterion) into (l, m, u) TFN
  .agg_cell <- function(raw_vals, weights = NULL) {
    ok <- !is.na(raw_vals)
    if (sum(ok) == 0) return(c(NA_real_, NA_real_, NA_real_))
    vals <- raw_vals[ok]
    l_vals <- tfn_table[vals, 1]
    m_vals <- tfn_table[vals, 2]
    u_vals <- tfn_table[vals, 3]
    if (is.null(weights)) {
      c(min(l_vals), gmean(m_vals), max(u_vals))
    } else {
      w <- weights[ok]
      c(wt_quantile(l_vals, w, 0.05),
        wt_gmean(m_vals, w),
        wt_quantile(u_vals, w, 0.95))
    }
  }
  if (structure == "full") {
    n_cols <- n_blocks * n_crit
    col_labels <- character(n_cols)
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_cols * 3)
    idx <- 0
    for (b in seq_len(n_blocks)) {
      for (cr in seq_len(n_crit)) {
        idx <- idx + 1
        col_labels[idx] <- paste0(block_names[b], "_", crit_names[cr])
        for (g in seq_len(n_groups)) {
          if (use_weighted) {
            raw_vals <- mcdm_valid[, b, cr]
            wts <- membership[, g]
            triplet <- .agg_cell(raw_vals, weights = wts)
          } else {
            mask <- groups_valid == group_labels[g]
            raw_vals <- mcdm_valid[mask, b, cr]
            triplet <- .agg_cell(raw_vals)
          }
          cidx <- (idx - 1) * 3 + 1
          fuzzy_mat[g, cidx:(cidx + 2)] <- triplet
        }
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- col_labels
  } else if (structure == "criteria") {
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_crit * 3)
    for (cr in seq_len(n_crit)) {
      for (g in seq_len(n_groups)) {
        if (use_weighted) {
          raw_vals <- as.vector(mcdm_valid[, , cr])
          wts <- rep(membership[, g], times = n_blocks)
          triplet <- .agg_cell(raw_vals, weights = wts)
        } else {
          mask <- groups_valid == group_labels[g]
          raw_vals <- as.vector(mcdm_valid[mask, , cr])
          triplet <- .agg_cell(raw_vals)
        }
        cidx <- (cr - 1) * 3 + 1
        fuzzy_mat[g, cidx:(cidx + 2)] <- triplet
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- crit_names
  } else if (structure == "blocks") {
    if (is.null(criteria_weights)) criteria_weights <- rep(1/n_crit, n_crit)
    fuzzy_mat <- matrix(NA_real_, nrow = n_groups, ncol = n_blocks * 3)
    for (b in seq_len(n_blocks)) {
      for (g in seq_len(n_groups)) {
        l_agg <- m_agg <- u_agg <- numeric(n_crit)
        for (cr in seq_len(n_crit)) {
          if (use_weighted) {
            raw_vals <- mcdm_valid[, b, cr]
            wts <- membership[, g]
            triplet <- .agg_cell(raw_vals, weights = wts)
          } else {
            mask <- groups_valid == group_labels[g]
            raw_vals <- mcdm_valid[mask, b, cr]
            triplet <- .agg_cell(raw_vals)
          }
          l_agg[cr] <- triplet[1]; m_agg[cr] <- triplet[2]; u_agg[cr] <- triplet[3]
        }
        cidx <- (b - 1) * 3 + 1
        fuzzy_mat[g, cidx]     <- sum(l_agg * criteria_weights, na.rm = TRUE)
        fuzzy_mat[g, cidx + 1] <- sum(m_agg * criteria_weights, na.rm = TRUE)
        fuzzy_mat[g, cidx + 2] <- sum(u_agg * criteria_weights, na.rm = TRUE)
      }
    }
    rownames(fuzzy_mat) <- group_labels
    attr(fuzzy_mat, "criteria_names") <- block_names
  } else {
    stop("structure must be 'full', 'criteria', or 'blocks'")
  }
  group_sizes <- table(groups_valid)[group_labels]
  attr(fuzzy_mat, "group_sizes") <- as.integer(group_sizes)
  attr(fuzzy_mat, "structure") <- structure
  attr(fuzzy_mat, "aggregation") <- if (use_weighted) "membership_weighted" else "hard"
  return(fuzzy_mat)
}
#' @export
group_profile_summary <- function(qdata, groups, z_scores = NULL) {
  valid <- !is.na(groups)
  groups_valid <- groups[valid]
  group_labels <- sort(unique(groups_valid))
  has_mcdm <- !is.null(qdata$mcdm)
  profiles <- list()
  for (grp in group_labels) {
    mask <- groups_valid == grp
    prof <- list(group = grp, n = sum(mask))
    if (has_mcdm) {
      mcdm_sub <- qdata$mcdm[valid, , , drop = FALSE][mask, , , drop = FALSE]
      mcdm_means <- apply(mcdm_sub, c(2, 3), mean, na.rm = TRUE)
      prof$mcdm_means <- mcdm_means
      prof$crit_means <- colMeans(mcdm_means, na.rm = TRUE)
      prof$block_means <- rowMeans(mcdm_means, na.rm = TRUE)
      prof$dominant_criterion <- names(which.max(prof$crit_means))
      prof$top_block <- names(which.max(prof$block_means))
      crit_rank_sub <- as.matrix(qdata$criteria_rank[valid, , drop = FALSE][mask, , drop = FALSE])
      prof$mean_criteria_ranking <- sort(colMeans(crit_rank_sub, na.rm = TRUE))
    }
    if (!is.null(z_scores)) {
      z_sub <- z_scores[valid, , drop = FALSE][mask, , drop = FALSE]
      prof$q_profile <- colMeans(z_sub, na.rm = TRUE)
    }
    profiles[[grp]] <- prof
  }
  return(profiles)
}
#' @export
group_pyramids <- function(qdata, groups, weight_method = "blom",
                           mcdm_fn = NULL, qsort_preset = NULL) {
  items_meta <- qdata$meta$items
  if (is.null(qsort_preset)) qsort_preset <- qdata$meta$qsort_preset %||% "sym7_32"
  valid <- !is.na(groups)
  group_labels <- sort(unique(groups[valid]))
  result <- list()
  has_mcdm <- !is.null(qdata$criteria_rank) && !is.null(qdata$mcdm)
  for (grp in group_labels) {
    mask <- which(valid & groups == grp)
    qdata_grp <- list(
      type = qdata$type,
      meta = qdata$meta,
      rankings = qdata$rankings[mask, , drop = FALSE],
      closing = qdata$closing[mask, , drop = FALSE]
    )
    if (has_mcdm) {
      qdata_grp$criteria_rank <- qdata$criteria_rank[mask, , drop = FALSE]
      qdata_grp$mcdm <- qdata$mcdm[mask, , , drop = FALSE]
    }
    if (!is.null(qdata$item_scores)) {
      qdata_grp$item_scores <- qdata$item_scores[mask, , drop = FALSE]
    }
    pipeline <- run_qmccm_pipeline(qdata_grp, criteria_weight_method = weight_method,
                                   qsort_preset = qsort_preset)
    mean_z <- colMeans(pipeline$z_scores, na.rm = TRUE)
    s_star_mean <- mean_z * pipeline$block_weights[items_meta$block]
    qgrid <- reconstruct_qsort(s_star_mean, preset = qsort_preset, force_symmetric = TRUE)
    result[[grp]] <- list(
      qgrid = qgrid,
      block_weights = pipeline$block_weights,
      criteria_weights = pipeline$criteria_weights,
      mean_z = mean_z,
      s_star = s_star_mean
    )
  }
  return(result)
}
#' @export
run_group_comparison <- function(qdata, group_method = "qfactor",
                                 group_params = list(nfactors = 3),
                                 weight_method = "blom", mcdm_fn = NULL,
                                 qsort_preset = NULL,
                                 fcm_assignment = "hard") {
  groups <- do.call(assign_groups, c(list(qdata = qdata, method = group_method), group_params))
  z_scores <- blom_auto(qdata)
  profiles <- group_profile_summary(qdata, groups, z_scores = z_scores)
  fuzzy_mat <- NULL
  if (!is.null(qdata$mcdm)) {
    mem <- NULL
    if (group_method == "fcm" && fcm_assignment == "weighted" && !is.null(attr(groups, "membership"))) {
      mem <- attr(groups, "membership")
    }
    fuzzy_mat <- prepare_group_mcdm(qdata, groups, structure = "full", membership = mem)
  }
  pyramids <- group_pyramids(qdata, groups, weight_method = weight_method,
                             mcdm_fn = mcdm_fn, qsort_preset = qsort_preset)
  group_labels <- names(pyramids)
  n_grp <- length(group_labels)
  divergence <- NULL
  if (n_grp >= 2) {
    pyr_mat <- sapply(pyramids, function(p) p$qgrid)
    item_var <- apply(pyr_mat, 1, var)
    divergence <- list(
      spearman = cor(pyr_mat, method = "spearman"),
      kendall = cor(pyr_mat, method = "kendall"),
      controversial_items = sort(item_var, decreasing = TRUE)[1:min(10, length(item_var))],
      consensus_items = sort(item_var)[1:min(10, length(item_var))]
    )
  }
  fcm_diag <- NULL
  if (group_method == "fcm" && !is.null(attr(groups, "membership"))) {
    fcm_diag <- fcm_diagnostics(groups)
  }
  return(list(
    groups = groups, group_labels = sort(unique(groups[!is.na(groups)])),
    fuzzy_matrix = fuzzy_mat, profiles = profiles,
    pyramids = pyramids, divergence = divergence,
    fcm_diagnostics = fcm_diag,
    fcm_assignment = if (group_method == "fcm") fcm_assignment else NULL
  ))
}
# 08_fuzzy_mcdm.R
.defuzzify_matrix <- function(decision_mat) {
  n_rows <- nrow(decision_mat)
  n_crit <- ncol(decision_mat) / 3
  crisp_mat <- matrix(0, nrow = n_rows, ncol = n_crit)
  for (j in 1:n_crit) {
    idx <- (j - 1) * 3 + 1
    crisp_mat[, j] <- (decision_mat[, idx] + 4 * decision_mat[, idx + 1] + decision_mat[, idx + 2]) / 6
  }
  if (!is.null(attr(decision_mat, "criteria_names")))
    colnames(crisp_mat) <- attr(decision_mat, "criteria_names")
  return(crisp_mat)
}
.normalize_matrix <- function(matrix, method_fun, criteria_types) {
  nmatrix <- matrix
  for (j in 1:ncol(matrix)) {
    ctype <- if (criteria_types[j] == "min" || identical(criteria_types[j], -1)) "min" else "max"
    nmatrix[, j] <- method_fun(matrix[, j], type = ctype)
  }
  return(nmatrix)
}
norm_minmax <- function(x, type = "max") {
  if (min(x) == max(x)) return(rep(1, length(x)))
  if (type == "min") return((max(x) - x) / (max(x) - min(x)))
  return((x - min(x)) / (max(x) - min(x)))
}
norm_sum <- function(x, type = "max") {
  if (type == "min") { inv_x <- 1 / x; return(inv_x / sum(inv_x)) }
  return(x / sum(x))
}
norm_vector <- function(x, type = "max") {
  denom <- sqrt(sum(x^2))
  if (type == "min") return(1 - (x / denom))
  return(x / denom)
}
#' @export
weights_equal <- function(decision_mat) rep(1 / (ncol(decision_mat) / 3), ncol(decision_mat) / 3)
#' @export
weights_std_dev <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); std <- apply(mat, 2, sd); std / sum(std)
}
#' @export
weights_variance <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_minmax, rep("max", ncol(mat)))
  vars <- apply(nmatrix, 2, var); vars / sum(vars)
}
#' @export
weights_entropy <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); m <- nrow(mat)
  nmatrix <- .normalize_matrix(mat, norm_sum, rep("max", ncol(mat)))
  k_const <- 1 / log(m)
  entropies <- numeric(ncol(mat))
  for (j in 1:ncol(mat)) {
    col <- nmatrix[, j]; col <- col[col > 0]
    entropies[j] <- if (length(col) == 0) 0 else -k_const * sum(col * log(col))
  }
  d <- 1 - entropies; d / sum(d)
}
#' @export
weights_critic <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_minmax, rep("max", ncol(mat)))
  std <- apply(nmatrix, 2, sd)
  cor_mat <- cor(nmatrix, method = "pearson")
  C <- std * colSums(1 - cor_mat); C / sum(C)
}
#' @export
weights_merec <- function(decision_mat, criteria_types) {
  mat <- .defuzzify_matrix(decision_mat); n <- nrow(mat); m <- ncol(mat)
  nij <- matrix(0, n, m)
  for (j in 1:m) {
    if (criteria_types[j] == "max") nij[, j] <- min(mat[, j]) / mat[, j]
    else nij[, j] <- mat[, j] / max(mat[, j])
  }
  term_inside <- abs(log(nij + 1e-9))
  S <- log(1 + (1/m * rowSums(term_inside)))
  Ej <- numeric(m)
  for (j in 1:m) {
    S_prim <- log(1 + (1/m * rowSums(term_inside[, -j, drop = FALSE])))
    Ej[j] <- sum(abs(S_prim - S))
  }
  Ej / sum(Ej)
}
#' @export
weights_angle <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat)
  nmatrix <- .normalize_matrix(mat, norm_sum, rep("max", ncol(mat)))
  m <- ncol(mat); n <- nrow(mat)
  ref_vec <- rep(1/n, n); norm_ref <- sqrt(sum(ref_vec^2))
  un <- numeric(m)
  for (j in 1:m) {
    vec <- nmatrix[, j]
    un[j] <- acos(sum(vec * ref_vec) / (sqrt(sum(vec^2)) * norm_ref))
  }
  un / sum(un)
}
#' @export
weights_gini <- function(decision_mat) {
  mat <- .defuzzify_matrix(decision_mat); n <- nrow(mat); m <- ncol(mat)
  weights <- numeric(m)
  for (i in 1:m) {
    col <- mat[, i]; mean_val <- mean(col)
    if (mean_val == 0) mean_val <- 1e-9
    gini_sum <- 0
    for (j in 1:n) gini_sum <- gini_sum + sum(abs(col[j] - col))
    weights[i] <- gini_sum / (2 * n^2 * mean_val)
  }
  weights / sum(weights)
}
#' @export
weights_cilos <- function(decision_mat, criteria_types) {
  mat <- .defuzzify_matrix(decision_mat)
  n_alt <- nrow(mat); n_crit <- ncol(mat)
  if (n_alt < n_crit) {
    warning(sprintf(
      "CILOS: only %d alternatives vs %d criteria. SVD null-space may be unstable. Consider entropy or CRITIC.",
      n_alt, n_crit
    ))
  }
  mat_c <- mat
  for (j in 1:n_crit) {
    if (criteria_types[j] == "min") mat_c[, j] <- min(mat[, j]) / mat[, j]
  }
  nmatrix <- .normalize_matrix(mat_c, norm_sum, rep("max", n_crit))
  max_indices <- apply(nmatrix, 2, which.max)
  A <- nmatrix[max_indices, ]
  P <- matrix(0, n_crit, n_crit)
  diag_A <- diag(A)
  for (j in 1:n_crit) P[, j] <- (diag_A[j] - A[, j]) / diag_A[j]
  F_mat <- P - diag(colSums(P))
  svd_res <- svd(F_mat)
  q <- svd_res$v[, ncol(svd_res$v)]
  abs(q) / sum(abs(q))
}
#' @export
weights_idocriw <- function(decision_mat, criteria_types) {
  w_ent <- weights_entropy(decision_mat)
  w_cil <- weights_cilos(decision_mat, criteria_types)
  comb <- w_ent * w_cil; comb / sum(comb)
}
#' @export
calculate_bwm_weights <- function(criteria_names, best_to_others, others_to_worst) {
  if (!requireNamespace("Rglpk", quietly = TRUE)) stop("Package 'Rglpk' required for BWM.")
  n_vars <- length(best_to_others) + 1
  ksi_idx <- n_vars
  best_idx <- match(1, best_to_others)
  worst_idx <- match(1, others_to_worst)
  rows <- list()
  rows[[1]] <- list(ind = 1:(n_vars - 1), val = rep(1, n_vars - 1), type = "==", rhs = 1)
  for (j in seq_along(best_to_others)) {
    if (j != best_idx) {
      rows[[length(rows) + 1]] <- list(ind = c(best_idx, j, ksi_idx), val = c(1, -best_to_others[j], -1), type = "<=", rhs = 0)
      rows[[length(rows) + 1]] <- list(ind = c(best_idx, j, ksi_idx), val = c(-1, best_to_others[j], -1), type = "<=", rhs = 0)
    }
  }
  for (j in seq_along(others_to_worst)) {
    if (j != worst_idx) {
      rows[[length(rows) + 1]] <- list(ind = c(j, worst_idx, ksi_idx), val = c(1, -others_to_worst[j], -1), type = "<=", rhs = 0)
      rows[[length(rows) + 1]] <- list(ind = c(j, worst_idx, ksi_idx), val = c(-1, others_to_worst[j], -1), type = "<=", rhs = 0)
    }
  }
  mat <- matrix(0, nrow = length(rows), ncol = n_vars)
  dir <- character(length(rows)); rhs <- numeric(length(rows))
  for (i in seq_along(rows)) {
    mat[i, rows[[i]]$ind] <- rows[[i]]$val
    dir[i] <- rows[[i]]$type; rhs[i] <- rows[[i]]$rhs
  }
  obj <- rep(0, n_vars); obj[ksi_idx] <- 1
  res <- Rglpk::Rglpk_solve_LP(obj, mat, dir, rhs, max = FALSE)
  list(criteriaWeights = res$solution[1:(n_vars - 1)], ksi = res$solution[n_vars])
}
#' @export
get_mcdm_weights <- function(decision_mat, weights = NULL, criteria_types,
                             bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  n_crit <- ncol(decision_mat) / 3
  if (is.numeric(weights) && length(weights) == n_crit) {
    return(rep(weights / sum(weights), each = 3))
  }
  if (is.numeric(weights) && length(weights) == ncol(decision_mat)) {
    return(weights)
  }
  if (!is.null(bwm_best) && !is.null(bwm_worst)) {
    bwm_res <- calculate_bwm_weights(bwm_criteria, bwm_best, bwm_worst)
    return(rep(bwm_res$criteriaWeights, each = 3))
  }
  method_name <- if (is.character(weights)) tolower(weights[1]) else "entropy"
  crisp_w <- switch(method_name,
                    "equal"    = weights_equal(decision_mat),
                    "entropy"  = weights_entropy(decision_mat),
                    "std"      = weights_std_dev(decision_mat),
                    "variance" = weights_variance(decision_mat),
                    "critic"   = weights_critic(decision_mat),
                    "angle"    = weights_angle(decision_mat),
                    "gini"     = weights_gini(decision_mat),
                    "merec"    = weights_merec(decision_mat, criteria_types),
                    "cilos"    = weights_cilos(decision_mat, criteria_types),
                    "idocriw"  = weights_idocriw(decision_mat, criteria_types),
                    stop("Unknown method: ", method_name)
  )
  return(rep(crisp_w, each = 3))
}
#' @export
fuzzy_topsis <- function(decision_mat, criteria_types, weights = NULL,
                         bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  if (!is.matrix(decision_mat)) stop("decision_mat must be a matrix.")
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  n_cols <- ncol(decision_mat); n_crit <- n_cols / 3; n_rows <- nrow(decision_mat)
  norm_mat <- matrix(0, nrow = n_rows, ncol = n_cols)
  for (j in 1:n_crit) {
    idx_l <- (j-1)*3 + 1; idx_m <- idx_l + 1; idx_u <- idx_l + 2
    c_l <- decision_mat[, idx_l]; c_m <- decision_mat[, idx_m]; c_u <- decision_mat[, idx_u]
    if (criteria_types[j] == "max") {
      c_star <- max(c_u)
      norm_mat[, idx_l] <- c_l / c_star; norm_mat[, idx_m] <- c_m / c_star; norm_mat[, idx_u] <- c_u / c_star
    } else {
      a_minus <- min(c_l)
      norm_mat[, idx_l] <- a_minus / c_u; norm_mat[, idx_m] <- a_minus / c_m; norm_mat[, idx_u] <- a_minus / c_l
    }
  }
  weighted_mat <- norm_mat %*% diag(final_w)
  fpis <- numeric(n_cols); fnis <- numeric(n_cols)
  for (j in 1:n_crit) {
    idx <- (j-1)*3 + 1
    fpis[idx]     <- max(weighted_mat[, idx])
    fpis[idx + 1] <- max(weighted_mat[, idx + 1])
    fpis[idx + 2] <- max(weighted_mat[, idx + 2])
    fnis[idx]     <- min(weighted_mat[, idx])
    fnis[idx + 1] <- min(weighted_mat[, idx + 1])
    fnis[idx + 2] <- min(weighted_mat[, idx + 2])
  }
  d_pos <- numeric(n_rows); d_neg <- numeric(n_rows)
  for (i in 1:n_rows) {
    for (j in 1:n_crit) {
      idx <- (j-1)*3 + 1
      tfn <- weighted_mat[i, idx:(idx+2)]
      d_pos[i] <- d_pos[i] + sqrt((1/3) * sum((tfn - fpis[idx:(idx+2)])^2))
      d_neg[i] <- d_neg[i] + sqrt((1/3) * sum((tfn - fnis[idx:(idx+2)])^2))
    }
  }
  cc <- d_neg / (d_pos + d_neg)
  list(
    results = data.frame(Alternative = rownames(decision_mat), Score = cc, Ranking = rank(-cc)),
    method = "TOPSIS (Chen 2000)"
  )
}
#' @export
fuzzy_vikor <- function(decision_mat, criteria_types, v = 0.5, weights = NULL,
                        bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  n_cols <- ncol(decision_mat); n_rows <- nrow(decision_mat)
  fuzzy_cb <- character(n_cols)
  k <- 1
  for (j in seq(1, n_cols, 3)) { fuzzy_cb[j:(j+2)] <- criteria_types[k]; k <- k + 1 }
  pos_ideal <- ifelse(fuzzy_cb == "max", apply(decision_mat, 2, max), apply(decision_mat, 2, min))
  neg_ideal <- ifelse(fuzzy_cb == "min", apply(decision_mat, 2, max), apply(decision_mat, 2, min))
  d_mat <- matrix(0, n_rows, n_cols)
  for (i in seq(1, n_cols, 3)) {
    denom <- abs(pos_ideal[i+2] - neg_ideal[i])
    if (denom == 0) denom <- 1e-9
    if (fuzzy_cb[i] == "max") {
      d_mat[, i]   <- (pos_ideal[i+2] - decision_mat[, i+2]) / denom
      d_mat[, i+1] <- (pos_ideal[i+1] - decision_mat[, i+1]) / denom
      d_mat[, i+2] <- (pos_ideal[i]   - decision_mat[, i])   / denom
    } else {
      d_mat[, i]   <- (decision_mat[, i]   - pos_ideal[i])   / denom
      d_mat[, i+1] <- (decision_mat[, i+1] - pos_ideal[i+1]) / denom
      d_mat[, i+2] <- (decision_mat[, i+2] - pos_ideal[i+2]) / denom
    }
  }
  weighted_d <- d_mat %*% diag(final_w)
  S_l <- rowSums(weighted_d[, seq(1, n_cols, 3)])
  S_m <- rowSums(weighted_d[, seq(2, n_cols, 3)])
  S_u <- rowSums(weighted_d[, seq(3, n_cols, 3)])
  def_S <- (S_l + 2*S_m + S_u) / 4
  R_l <- apply(weighted_d[, seq(1, n_cols, 3), drop=FALSE], 1, max)
  R_m <- apply(weighted_d[, seq(2, n_cols, 3), drop=FALSE], 1, max)
  R_u <- apply(weighted_d[, seq(3, n_cols, 3), drop=FALSE], 1, max)
  def_R <- (R_l + 2*R_m + R_u) / 4
  s_star <- min(def_S); s_minus <- max(def_S)
  r_star <- min(def_R); r_minus <- max(def_R)
  denom_s <- s_minus - s_star; if (denom_s == 0) denom_s <- 1
  denom_r <- r_minus - r_star; if (denom_r == 0) denom_r <- 1
  Q <- v * (def_S - s_star) / denom_s + (1-v) * (def_R - r_star) / denom_r
  list(
    results = data.frame(Alternative = rownames(decision_mat), S = def_S, R = def_R, Q = Q, Ranking = rank(Q)),
    method = "VIKOR"
  )
}
#' @export
fuzzy_waspas <- function(decision_mat, criteria_types, lambda = 0.5, weights = NULL,
                         bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  final_w <- get_mcdm_weights(decision_mat, weights, criteria_types, bwm_criteria, bwm_best, bwm_worst)
  mat <- .defuzzify_matrix(decision_mat)
  nmat <- matrix(0, nrow(mat), ncol(mat))
  for (j in 1:ncol(mat)) {
    if (criteria_types[j] == "max") nmat[, j] <- mat[, j] / max(mat[, j])
    else nmat[, j] <- min(mat[, j]) / mat[, j]
  }
  w_crisp <- final_w[seq(1, length(final_w), 3)]
  wsm <- rowSums(nmat * matrix(w_crisp, nrow(nmat), ncol(nmat), byrow = TRUE))
  wpm <- apply(nmat ^ matrix(w_crisp, nrow(nmat), ncol(nmat), byrow = TRUE), 1, prod)
  Q <- lambda * wsm + (1 - lambda) * wpm
  list(
    results = data.frame(Alternative = rownames(decision_mat), Score = Q, Ranking = rank(-Q)),
    method = "WASPAS (crisp approx.)"
  )
}
.calc_neat_preference <- function(d1, d2, d3, d4, type, q, p, s) {
  apply_fun <- function(mat) {
    if (type == "usual")    return(ifelse(mat > 0, 1, 0))
    if (type == "u-shape")  return(ifelse(mat > q, 1, 0))
    if (type == "v-shape")  return(ifelse(mat > p, 1, ifelse(mat <= 0, 0, mat / p)))
    if (type == "level")    return(ifelse(mat > p, 1, ifelse(mat > q, 0.5, 0)))
    if (type == "linear")   return(ifelse(mat > p, 1, ifelse(mat <= q, 0, (mat - q) / (p - q))))
    if (type == "gaussian") return(ifelse(mat <= 0, 0, 1 - exp(-(mat^2) / (2 * s^2))))
    stop("Unknown preference function type: ", type)
  }
  P1 <- apply_fun(d1); P2 <- apply_fun(d2); P3 <- apply_fun(d3); P4 <- apply_fun(d4)
  if (type == "usual") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
    mask <- (d3 < 0 & 0 < d4) & ((-d4 / (d3 - d4)) > 0.5); P3[mask] <- 1
  } else if (type == "u-shape") {
    mask <- (d1 < q & q < d2) & ((q - d1) / (d2 - d1) > 0.5); P2[mask] <- 0
    mask <- (d3 < q & q < d4) & ((q - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type == "v-shape") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
    mask <- (d3 < p & p < d4) & ((p - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type %in% c("level", "linear")) {
    mask <- (d1 < q & q < d2) & ((q - d1) / (d2 - d1) > 0.5); P2[mask] <- 0
    mask <- (d3 < p & p < d4) & ((p - d4) / (d3 - d4) > 0.5); P3[mask] <- 1
  } else if (type == "gaussian") {
    mask <- (d1 < 0 & 0 < d2) & ((-d1 / (d2 - d1)) > 0.5); P2[mask] <- 0
  }
  list(P1 = P1, P2 = P2, P3 = P3, P4 = P4)
}
#' @export
fuzzy_promethee <- function(decision_mat, preference_params, weights = NULL,
                            bwm_criteria = NULL, bwm_best = NULL, bwm_worst = NULL) {
  if (missing(preference_params)) stop("preference_params required for PROMETHEE")
  extracted_types <- preference_params$Role
  fuzzy_w <- get_mcdm_weights(decision_mat, weights, extracted_types, bwm_criteria, bwm_best, bwm_worst)
  n_crit <- ncol(decision_mat) / 3
  crisp_w <- numeric(n_crit)
  for (j in 1:n_crit) crisp_w[j] <- mean(fuzzy_w[((j-1)*3+1):((j-1)*3+3)])
  if (sum(crisp_w) == 0) crisp_w <- rep(1/n_crit, n_crit) else crisp_w <- crisp_w / sum(crisp_w)
  n_alt <- nrow(decision_mat)
  Pi_1 <- Pi_2 <- Pi_3 <- Pi_4 <- matrix(0, n_alt, n_alt)
  for (j in 1:n_crit) {
    p_type <- tolower(as.character(preference_params[j, 1]))
    q_val  <- as.numeric(preference_params[j, 2])
    p_val  <- as.numeric(preference_params[j, 3])
    s_val  <- as.numeric(preference_params[j, 4])
    role   <- as.character(preference_params[j, 5])
    col_l <- decision_mat[, (j-1)*3 + 1]
    col_m <- decision_mat[, (j-1)*3 + 2]
    col_u <- decision_mat[, (j-1)*3 + 3]
    if (role == "max") {
      d1 <- outer(col_l, col_u, "-"); d2 <- outer(col_m, col_m, "-")
      d3 <- outer(col_m, col_m, "-"); d4 <- outer(col_u, col_l, "-")
    } else {
      d1 <- -outer(col_u, col_l, "-"); d2 <- -outer(col_m, col_m, "-")
      d3 <- -outer(col_m, col_m, "-"); d4 <- -outer(col_l, col_u, "-")
    }
    P_list <- .calc_neat_preference(d1, d2, d3, d4, p_type, q_val, p_val, s_val)
    w <- crisp_w[j]
    Pi_1 <- Pi_1 + P_list$P1 * w; Pi_2 <- Pi_2 + P_list$P2 * w
    Pi_3 <- Pi_3 + P_list$P3 * w; Pi_4 <- Pi_4 + P_list$P4 * w
  }
  diag(Pi_1) <- 0; diag(Pi_2) <- 0; diag(Pi_3) <- 0; diag(Pi_4) <- 0
  Phi_plus  <- (rowSums(Pi_1) + rowSums(Pi_2) + rowSums(Pi_3) + rowSums(Pi_4)) / (4*(n_alt-1))
  Phi_minus <- (colSums(Pi_1) + colSums(Pi_2) + colSums(Pi_3) + colSums(Pi_4)) / (4*(n_alt-1))
  Phi_net <- Phi_plus - Phi_minus
  list(
    results = data.frame(Alternative = rownames(decision_mat), Phi_Net = Phi_net, Ranking = rank(-Phi_net)),
    method = "NEAT F-PROMETHEE II"
  )
}
# 09_syntax_and_output.R
#' @export
parse_qmccm_syntax <- function(model_string) {
  lines <- unlist(strsplit(model_string, "\n"))
  lines <- trimws(lines)
  lines <- lines[lines != "" & !grepl("^#", lines)]
  block_structure <- list()
  criteria_list <- list()
  group_spec <- NULL
  config <- list()
  for (line in lines) {
    line <- trimws(strsplit(line, "#")[[1]][1])
    if (line == "") next
    if (grepl("=~", line)) {
      parts <- unlist(strsplit(line, "=~"))
      block_name <- trimws(parts[1])
      items <- trimws(unlist(strsplit(parts[2], "\\+")))
      block_structure[[block_name]] <- items
    } else if (grepl(":=", line)) {
      parts <- unlist(strsplit(line, ":="))
      var_name <- trimws(parts[1])
      var_value <- trimws(parts[2])
      if (var_name == "groups") group_spec <- var_value
      else config[[var_name]] <- var_value
    } else if (grepl("\\|", line)) {
      parts <- trimws(unlist(strsplit(line, "\\|")))
      crit_id <- parts[1]
      direction <- parts[2]
      crit_data <- data.frame(id = crit_id, direction = direction, stringsAsFactors = FALSE)
      if (length(parts) >= 3) crit_data$pref_fn    <- parts[3]
      if (length(parts) >= 4) crit_data$q_threshold <- as.numeric(parts[4])
      if (length(parts) >= 5) crit_data$p_threshold <- as.numeric(parts[5])
      criteria_list[[crit_id]] <- crit_data
    }
  }
  criteria_spec <- if (length(criteria_list) > 0) do.call(rbind, criteria_list) else NULL
  if (!is.null(criteria_spec)) rownames(criteria_spec) <- NULL
  return(list(
    block_structure = block_structure,
    criteria_spec = criteria_spec,
    group_spec = group_spec,
    config = config
  ))
}
#' @export
extract_criteria_id <- function(syntax_id) {
  sub("^([^_]+)_.*$", "\\1", syntax_id)
}
#' @export
build_promethee_params <- function(criteria_spec, fuzzy_mat = NULL) {
  n_crit <- nrow(criteria_spec)
  params <- data.frame(
    Type = rep("v-shape", n_crit),
    q = rep(NA_real_, n_crit),
    p = rep(NA_real_, n_crit),
    s = rep(0, n_crit),
    Role = rep("max", n_crit),
    stringsAsFactors = FALSE
  )
  for (i in seq_len(n_crit)) {
    params$Role[i] <- criteria_spec$direction[i]
    if ("pref_fn" %in% colnames(criteria_spec) && !is.na(criteria_spec$pref_fn[i]))
      params$Type[i] <- tolower(criteria_spec$pref_fn[i])
    if ("q_threshold" %in% colnames(criteria_spec) && !is.na(criteria_spec$q_threshold[i]))
      params$q[i] <- criteria_spec$q_threshold[i]
    if ("p_threshold" %in% colnames(criteria_spec) && !is.na(criteria_spec$p_threshold[i]))
      params$p[i] <- criteria_spec$p_threshold[i]
  }
  if (any(is.na(params$q)) || any(is.na(params$p))) {
    if (!is.null(fuzzy_mat)) {
      params <- estimate_promethee_params(params, fuzzy_mat)
    } else {
      params$q[is.na(params$q)] <- 0.5
      params$p[is.na(params$p)] <- 2.0
    }
  }
  return(params)
}
#' @export
estimate_promethee_params <- function(params, fuzzy_mat) {
  n_crit <- nrow(params)
  for (j in seq_len(n_crit)) {
    if (is.na(params$q[j]) || is.na(params$p[j])) {
      idx <- (j - 1) * 3 + 1
      crisp_col <- (fuzzy_mat[, idx] + 4 * fuzzy_mat[, idx + 1] + fuzzy_mat[, idx + 2]) / 6
      col_range <- max(crisp_col) - min(crisp_col)
      if (col_range == 0) col_range <- 1
      if (is.na(params$q[j])) params$q[j] <- 0.1 * col_range
      if (is.na(params$p[j])) params$p[j] <- 0.3 * col_range
    }
  }
  return(params)
}
#' @export
validate_config <- function(config, qdata) {
  defined_items <- unlist(config$block_structure)
  actual_items <- qdata$meta$items$id
  missing_items <- setdiff(defined_items, actual_items)
  if (length(missing_items) > 0)
    stop("Items missing in data: ", paste(missing_items, collapse = ", "))
  if (!is.null(config$criteria_spec)) {
    defined_criteria <- config$criteria_spec$id
    short_ids <- extract_criteria_id(defined_criteria)
    actual_criteria <- qdata$meta$criteria$id
    missing_crit <- setdiff(short_ids, actual_criteria)
    if (length(missing_crit) > 0)
      warning("Criteria not found in data: ", paste(missing_crit, collapse = ", "))
    valid_dirs <- c("max", "min")
    bad_dirs <- setdiff(config$criteria_spec$direction, valid_dirs)
    if (length(bad_dirs) > 0)
      stop("Invalid direction values: ", paste(bad_dirs, collapse = ", "))
  }
  return(TRUE)
}
# 10_output_tables.R
#' @export
format_weight_comparison <- function(criteria_meta, weight_list) {
  df <- data.frame(
    Criterion = criteria_meta$label_en,
    ID = criteria_meta$id,
    Type = criteria_meta$type,
    stringsAsFactors = FALSE
  )
  for (nm in names(weight_list)) {
    w <- weight_list[[nm]]
    if (!is.null(names(w))) w <- w[criteria_meta$id]
    df[[nm]] <- round(as.numeric(w), 4)
  }
  df
}
#' @export
format_block_ranking <- function(block_meta, q_results = NULL, mcdm_results = NULL) {
  df <- data.frame(Block = block_meta$label_en, ID = block_meta$id, stringsAsFactors = FALSE)
  if (!is.null(q_results) && !is.null(q_results$block_means)) {
    z_means <- as.numeric(q_results$block_means[block_meta$id])
    df$Q_Score <- round(z_means, 3)
    df$Q_Rank <- rank(-z_means)
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$topsis)) {
    r <- mcdm_results$topsis$results
    df$TOPSIS_CC <- round(r$Score[match(block_meta$id, r$Alternative)], 3)
    df$TOPSIS_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$vikor)) {
    r <- mcdm_results$vikor$results
    df$VIKOR_Q <- round(r$Q[match(block_meta$id, r$Alternative)], 3)
    df$VIKOR_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$promethee)) {
    r <- mcdm_results$promethee$results
    df$PROM_Phi <- round(r$Phi_Net[match(block_meta$id, r$Alternative)], 3)
    df$PROM_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  if (!is.null(mcdm_results) && !is.null(mcdm_results$waspas)) {
    r <- mcdm_results$waspas$results
    df$WASPAS_Score <- round(r$Score[match(block_meta$id, r$Alternative)], 3)
    df$WASPAS_Rank <- r$Ranking[match(block_meta$id, r$Alternative)]
  }
  df
}
#' @export
format_group_profiles <- function(profiles) {
  do.call(rbind, lapply(profiles, function(p) {
    top_item <- if (!is.null(p$q_profile)) names(which.max(p$q_profile)) else NA_character_
    data.frame(
      Group = p$group,
      N = p$n,
      Dominant_Crit = p$dominant_criterion %||% NA_character_,
      Top_Block = p$top_block %||% NA_character_,
      Top_Item = top_item,
      stringsAsFactors = FALSE
    )
  }))
}
#' @export
format_pyramid <- function(items_meta, mean_s_star, qgrid, preset = "sym7_32") {
  counts <- get_qsort_preset(preset)
  labels <- sort(as.integer(names(counts)), decreasing = TRUE)
  top_label <- max(labels)
  second_label <- sort(labels, decreasing = TRUE)[2]
  df <- data.frame(
    Item_ID = names(mean_s_star),
    Label = items_meta$label_en[match(names(mean_s_star), items_meta$id)],
    Block = items_meta$block[match(names(mean_s_star), items_meta$id)],
    Integrated_Score = round(as.numeric(mean_s_star), 4),
    Grid_Level = as.integer(qgrid[names(mean_s_star)]),
    stringsAsFactors = FALSE
  )
  df$Priority_Class <- ifelse(df$Grid_Level == top_label, "Core",
                              ifelse(df$Grid_Level == second_label, "High Priority",
                                     ifelse(df$Grid_Level == 0, "Medium", "Supplementary")))
  df <- df[order(-df$Integrated_Score), ]
  df$Rank <- seq_len(nrow(df))
  rownames(df) <- NULL
  df
}
#' @export
format_divergence <- function(divergence) {
  if (is.null(divergence)) return(NULL)
  list(
    correlation_matrix = round(divergence$spearman, 3),
    kendall_matrix = round(divergence$kendall, 3),
    controversial = data.frame(
      Item = names(divergence$controversial_items),
      Variance = round(divergence$controversial_items, 3),
      stringsAsFactors = FALSE
    ),
    consensus = data.frame(
      Item = names(divergence$consensus_items),
      Variance = round(divergence$consensus_items, 3),
      stringsAsFactors = FALSE
    )
  )
}
#' @export
format_sensitivity <- function(fuzzy_mat, base_weights, criteria_types,
                               criteria_names = NULL, mcdm_method = "topsis",
                               perturbation = 0.10) {
  if (is.null(criteria_names)) criteria_names <- paste0("C", seq_along(base_weights))
  base_weights <- as.numeric(base_weights)
  base_weights <- base_weights / sum(base_weights)
  base_res <- switch(tolower(mcdm_method[1]),
                     topsis = fuzzy_topsis(fuzzy_mat, criteria_types, weights = base_weights),
                     vikor  = fuzzy_vikor(fuzzy_mat, criteria_types, weights = base_weights),
                     waspas = fuzzy_waspas(fuzzy_mat, criteria_types, weights = base_weights),
                     stop("Unsupported mcdm_method: ", mcdm_method)
  )
  base_rank <- base_res$results$Ranking
  base_top <- as.character(base_res$results$Alternative[which.min(base_rank)])
  rows <- vector("list", length(base_weights))
  for (i in seq_along(base_weights)) {
    w <- base_weights
    w[i] <- w[i] * (1 + perturbation)
    w <- w / sum(w)
    pert_res <- switch(tolower(mcdm_method[1]),
                       topsis = fuzzy_topsis(fuzzy_mat, criteria_types, weights = w),
                       vikor  = fuzzy_vikor(fuzzy_mat, criteria_types, weights = w),
                       waspas = fuzzy_waspas(fuzzy_mat, criteria_types, weights = w)
    )
    pert_rank <- pert_res$results$Ranking
    pert_top <- as.character(pert_res$results$Alternative[which.min(pert_rank)])
    rho <- suppressWarnings(stats::cor(base_rank, pert_rank, method = "spearman"))
    rows[[i]] <- data.frame(
      Perturbed_Criterion = criteria_names[i],
      Change = paste0("+", perturbation * 100, "%"),
      Original_Top = base_top,
      New_Top = pert_top,
      Rank_Stable = (base_top == pert_top),
      Spearman_rho = round(rho, 3),
      stringsAsFactors = FALSE
    )
  }
  do.call(rbind, rows)
}
#' @export
format_dominance <- function(dom_result, metric = "PD") {
  dom_result <- as.data.frame(dom_result)
  df <- data.frame(
    Variable = colnames(dom_result),
    Mean = round(colMeans(dom_result, na.rm = TRUE), 4),
    SD = round(apply(dom_result, 2, stats::sd, na.rm = TRUE), 4),
    Min = round(apply(dom_result, 2, min, na.rm = TRUE), 4),
    Max = round(apply(dom_result, 2, max, na.rm = TRUE), 4),
    stringsAsFactors = FALSE
  )
  df$Metric <- metric
  df <- df[order(-df$Mean), ]
  rownames(df) <- NULL
  df
}
# 11_run_qmccm.R
# ─────────────────────────────────────────────────────────────────────
# UPGRADED: run_qmccm now accepts group_method, group_params,
# fcm_assignment so that grouping (FCM, k-means, demographic, etc.)
# can be run independently on Track A, Track B, or both within
# a single call.  The overall consensus is always computed first;
# group_analysis is attached alongside it (backward-compatible).
# ─────────────────────────────────────────────────────────────────────
.compute_item_vars_df <- function(qdata) {
  iv <- qdata$meta$item_variables
  if (is.null(iv)) return(NULL)
  iv <- as.data.frame(iv, stringsAsFactors = FALSE)
  if (!"id" %in% colnames(iv)) return(NULL)
  iv <- iv[match(qdata$meta$items$id, iv$id), , drop = FALSE]
  iv <- iv[, setdiff(colnames(iv), "id"), drop = FALSE]
  if (nrow(iv) != nrow(qdata$meta$items)) return(NULL)
  iv
}
.compute_q_track <- function(qdata, qsort_preset, qmethod_nfactors = 3, rotation = "varimax") {
  items_meta <- qdata$meta$items
  z_scores <- blom_auto(qdata)
  qfa <- q_factor_analysis(z_scores, nfactors = qmethod_nfactors, rotation = rotation, input_type = "z")
  add_vars <- .compute_item_vars_df(qdata)
  dom <- block_dominance(z_scores, items_meta, additional_vars = add_vars)
  # Only run ordinal preference model if grid is symmetric.
  # CLM often fails on asymmetric/sparse funnels anyway.
  counts <- get_qsort_preset(qsort_preset)
  sym <- is_symmetric_counts(counts)
  pref <- NULL
  if (sym) {
    pref <- test_overall_preference(z_scores, items_meta, preset = qsort_preset)
  }
  list(z_scores = z_scores, q_factor = qfa, dominance = dom, overall_preference = pref)
}
.compute_block_mcdm <- function(qdata, criteria_weight_method, objective_weight_method = NULL,
                                combine_method = "multiplicative",
                                mcdm_weights_source = c("subjective", "objective", "combined"),
                                mcdm_methods = c("topsis", "vikor", "promethee", "waspas"),
                                promethee_params = NULL,
                                vikor_v = 0.5, waspas_lambda = 0.5,
                                calculate_bwm_fn = NULL) {
  criteria_meta <- qdata$meta$criteria
  ct <- normalize_criteria_types(criteria_meta$type)
  w_subj <- get_criteria_weights(as.matrix(qdata$criteria_rank), criteria_meta, method = criteria_weight_method, calculate_bwm_fn = calculate_bwm_fn)
  fuzzy_mat <- prepare_block_mcdm(qdata)
  w_obj <- NULL
  if (!is.null(objective_weight_method)) {
    w_obj <- .get_objective_weights_from_name(objective_weight_method, fuzzy_mat, ct)
    names(w_obj) <- criteria_meta$id
    w_obj <- w_obj / sum(w_obj)
  }
  w_comb <- NULL
  if (!is.null(w_obj)) {
    w_comb <- combine_weights(w_subj, w_obj, method = combine_method)
    names(w_comb) <- criteria_meta$id
  }
  mcdm_weights_source <- match.arg(mcdm_weights_source)
  w_for_mcdm <- switch(mcdm_weights_source, subjective = w_subj, objective = w_obj %||% w_subj, combined = w_comb %||% w_subj)
  mcdm_results <- list()
  mm <- unique(tolower(mcdm_methods))
  if ("topsis" %in% mm) mcdm_results$topsis <- fuzzy_topsis(fuzzy_mat, ct, weights = w_for_mcdm)
  if ("vikor" %in% mm)  mcdm_results$vikor  <- fuzzy_vikor(fuzzy_mat, ct, v = vikor_v, weights = w_for_mcdm)
  if ("waspas" %in% mm) mcdm_results$waspas <- fuzzy_waspas(fuzzy_mat, ct, lambda = waspas_lambda, weights = w_for_mcdm)
  if ("promethee" %in% mm) {
    if (is.null(promethee_params)) {
      params <- data.frame(Type = rep("v-shape", length(ct)), q = rep(NA_real_, length(ct)),
                           p = rep(NA_real_, length(ct)), s = rep(0, length(ct)), Role = ct, stringsAsFactors = FALSE)
      params <- estimate_promethee_params(params, fuzzy_mat)
      promethee_params <- params
    }
    mcdm_results$promethee <- fuzzy_promethee(fuzzy_mat, promethee_params, weights = w_for_mcdm)
  }
  list(criteria_types = ct, criteria_weights_subjective = w_subj, criteria_weights_objective = w_obj,
       criteria_weights_combined = w_comb, criteria_weights_used = w_for_mcdm, fuzzy_matrix = fuzzy_mat,
       mcdm_results = mcdm_results, promethee_params = promethee_params)
}
.block_weights_from_method <- function(mcdm_results, method) {
  m <- tolower(method[1])
  if (m == "topsis") {
    r <- mcdm_results$topsis$results; s <- r$Score; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  if (m == "vikor") {
    r <- mcdm_results$vikor$results; q <- r$Q; names(q) <- r$Alternative
    return(scores_to_block_weights(q, invert = TRUE))
  }
  if (m == "promethee") {
    r <- mcdm_results$promethee$results; s <- r$Phi_Net; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  if (m == "waspas") {
    r <- mcdm_results$waspas$results; s <- r$Score; names(s) <- r$Alternative
    return(scores_to_block_weights(s, invert = FALSE))
  }
  stop("Unknown integration method: ", method)
}
.integrate_track <- function(q_track, items_meta, block_weights, qsort_preset,
                             operator = "multiplicative", alpha = 0.5) {
  s_star <- integrate_q_mcdm(q_track$z_scores, block_weights, items_meta,
                             operator = operator, alpha = alpha)
  mean_s <- colMeans(s_star, na.rm = TRUE)
  # Check symmetry
  counts <- get_qsort_preset(qsort_preset)
  sym <- is_symmetric_counts(counts)
  # Do not force symmetry in reconstruction
  tiers <- reconstruct_qsort(setNames(mean_s, colnames(s_star)), preset = qsort_preset, force_symmetric = FALSE)
  out <- list(s_star = s_star, mean_s = mean_s)
  if (sym) {
    out$qgrid <- tiers
    out$priority_tiers <- NULL
  } else {
    out$qgrid <- NULL
    out$priority_tiers <- tiers
  }
  out
}
# ─── Internal: run group analysis on a single track ──────────────────
# Returns run_group_comparison() output stored alongside the track.
.compute_group_analysis <- function(qdata, group_method, group_params,
                                    weight_method, qsort_preset,
                                    fcm_assignment, mcdm_fn = NULL) {
  run_group_comparison(
    qdata         = qdata,
    group_method  = group_method,
    group_params  = group_params,
    weight_method = weight_method,
    mcdm_fn       = mcdm_fn,
    qsort_preset  = qsort_preset,
    fcm_assignment = fcm_assignment
  )
}
#' @export
run_qmccm <- function(qdata = NULL, track_a = NULL, track_b = NULL, qsort_preset = NULL,
                      qmethod_nfactors = 3, rotation = "varimax", criteria_weight_method = "blom",
                      objective_weight_method = NULL, combine_method = "multiplicative",
                      mcdm_weights_source = c("subjective", "objective", "combined"),
                      mcdm_methods = c("topsis", "vikor", "promethee"), promethee_params = NULL,
                      integration_method = "vikor", vikor_v = 0.5, waspas_lambda = 0.5,
                      calculate_bwm_fn = NULL,
                      # ── NEW: per-track grouping parameters ──
                      group_method = NULL,
                      group_params = list(),
                      fcm_assignment = "hard",
                      # Optional: apply grouping only to specific tracks
                      # NULL (default) = both tracks if group_method is set
                      # "a" = Track A only, "b" = Track B only, "both" = both
                      group_tracks = NULL) {
  if (!is.null(qdata)) track_a <- qdata
  if (is.null(track_a) && is.null(track_b)) stop("Provide track_a and/or track_b.")
  preset_a <- track_a$meta$qsort_preset %||% "sym7_32"
  preset_b <- track_b$meta$qsort_preset %||% preset_a
  if (is.null(qsort_preset)) qsort_preset <- preset_a %||% "sym7_32"
  # Determine which tracks get group analysis
  do_group <- !is.null(group_method)
  if (do_group && is.null(group_tracks)) group_tracks <- "both"
  group_track_a <- do_group && group_tracks %in% c("both", "a")
  group_track_b <- do_group && group_tracks %in% c("both", "b")
  res <- list(qsort_preset = qsort_preset)
  # ─── Track A ──────────────────────────────────────────────────────
  if (!is.null(track_a)) {
    res$track_a <- list()
    res$track_a$q <- .compute_q_track(track_a, qsort_preset, qmethod_nfactors, rotation)
    if (!is.null(track_a$mcdm)) {
      res$track_a$mcdm <- .compute_block_mcdm(
        track_a, criteria_weight_method, objective_weight_method, combine_method,
        mcdm_weights_source, mcdm_methods, promethee_params,
        vikor_v = vikor_v, waspas_lambda = waspas_lambda, calculate_bwm_fn = calculate_bwm_fn
      )
      bw <- .block_weights_from_method(res$track_a$mcdm$mcdm_results, integration_method)
      res$track_a$block_weights <- bw
      res$track_a$integration <- .integrate_track(res$track_a$q, track_a$meta$items, bw, qsort_preset)
    } else {
      bl <- unique(track_a$meta$items$block)
      bw <- setNames(rep(1 / length(bl), length(bl)), bl)
      res$track_a$block_weights <- bw
      res$track_a$integration <- .integrate_track(res$track_a$q, track_a$meta$items, bw, qsort_preset)
    }
    # Group analysis for Track A
    if (group_track_a) {
      res$track_a$group_analysis <- .compute_group_analysis(
        qdata          = track_a,
        group_method   = group_method,
        group_params   = group_params,
        weight_method  = criteria_weight_method,
        qsort_preset   = qsort_preset,
        fcm_assignment = fcm_assignment
      )
    }
  }
  # ─── Track B ──────────────────────────────────────────────────────
  if (!is.null(track_b)) {
    res$track_b <- list()
    res$track_b$q <- .compute_q_track(track_b, qsort_preset, qmethod_nfactors, rotation)
    bw_s <- if (!is.null(res$track_a$block_weights)) {
      res$track_a$block_weights
    } else {
      bl <- unique(track_b$meta$items$block)
      setNames(rep(1/length(bl), length(bl)), bl)
    }
    res$track_b$block_weights <- bw_s
    res$track_b$integration <- .integrate_track(res$track_b$q, track_b$meta$items, bw_s, qsort_preset)
    if (!is.null(res$track_a$q$z_scores)) {
      items_a <- colnames(res$track_a$q$z_scores)
      items_b <- colnames(res$track_b$q$z_scores)
      shared  <- intersect(items_a, items_b)
      if (length(shared) == length(items_a) && length(shared) == length(items_b)) {
        mean_z_E <- colMeans(res$track_a$q$z_scores[, shared, drop = FALSE], na.rm = TRUE)
        mean_z_U <- colMeans(res$track_b$q$z_scores[, shared, drop = FALSE], na.rm = TRUE)
        bw_vec   <- bw_s[track_b$meta$items$block[match(shared, track_b$meta$items$id)]]
        s_double_star <- mean_z_U * mean_z_E * bw_vec
        names(s_double_star) <- shared
        res$cross_track <- list(
          s_double_star = s_double_star,
          # Positivity-shifted version for reporting
          s_double_star_norm = {
            ss_min <- min(s_double_star, na.rm = TRUE)
            ss_max <- max(s_double_star, na.rm = TRUE)
            (s_double_star - ss_min) / (ss_max - ss_min + 1e-9)
          },
          mean_z_expert = mean_z_E,
          mean_z_user   = mean_z_U
        )
      }
    }
    # Group analysis for Track B
    if (group_track_b) {
      res$track_b$group_analysis <- .compute_group_analysis(
        qdata          = track_b,
        group_method   = group_method,
        group_params   = group_params,
        weight_method  = criteria_weight_method,
        qsort_preset   = qsort_preset,
        fcm_assignment = fcm_assignment
      )
    }
  }
  class(res) <- "qmccm_result"
  return(res)
}
#' @export
run_qmccm_pipeline <- function(qdata, ...) {
  r <- run_qmccm(qdata = qdata, ...)
  out <- list()
  out$z_scores <- r$track_a$q$z_scores
  out$criteria_weights <- r$track_a$mcdm$criteria_weights_used %||% NULL
  out$fuzzy_matrix <- r$track_a$mcdm$fuzzy_matrix %||% NULL
  out$block_weights <- r$track_a$block_weights
  out$s_star <- r$track_a$integration$s_star
  out$consensus <- r$track_a$integration$qgrid %||% r$track_a$integration$priority_tiers
  # Pass through group analysis if present
  if (!is.null(r$track_a$group_analysis)) out$group_analysis <- r$track_a$group_analysis
  out
}
# 12_run_diagnostics.R
#' @export
run_diagnostics <- function(result,
                            checks = c("pyramid_shape", "dominance", "weights", "mcdm_convergence", "sensitivity", "fcm_membership"),
                            sensitivity_method = "topsis",
                            perturbation = 0.10,
                            groups = NULL) {
  if (!inherits(result, "qmccm_result")) stop("result must be qmccm_result.")
  checks <- unique(tolower(checks)); out <- list()
  if ("pyramid_shape" %in% checks) {
    shp <- list()
    # Helper: extract tiers from either qgrid (symmetric) or priority_tiers (asymmetric)
    .get_tiers <- function(integration, preset) {
      qg <- integration$qgrid %||% integration$priority_tiers
      if (is.null(qg)) return(NULL)
      cnt <- attr(qg, "counts") %||% get_qsort_preset(preset)
      list(
        expected = cnt,
        observed = table(factor(qg, levels = as.integer(names(cnt)))),
        type     = if (!is.null(integration$qgrid)) "qgrid" else "priority_tiers"
      )
    }
    if (!is.null(result$track_a$integration))
      shp$track_a <- .get_tiers(result$track_a$integration, result$qsort_preset)
    if (!is.null(result$track_b$integration))
      shp$track_b <- .get_tiers(result$track_b$integration, result$qsort_preset)
    out$pyramid_shape <- shp
  }
  if ("dominance" %in% checks) {
    dom <- list()
    if (!is.null(result$track_a$q$dominance)) dom$track_a <- format_dominance(result$track_a$q$dominance, metric = "PD")
    if (!is.null(result$track_b$q$dominance)) dom$track_b <- format_dominance(result$track_b$q$dominance, metric = "PD")
    out$dominance <- dom
  }
  if ("weights" %in% checks && !is.null(result$track_a$mcdm)) {
    cm <- result$track_a$mcdm; wl <- list(Used = cm$criteria_weights_used)
    if (!is.null(cm$criteria_weights_subjective)) wl$Subjective <- cm$criteria_weights_subjective
    if (!is.null(cm$criteria_weights_objective)) wl$Objective <- cm$criteria_weights_objective
    if (!is.null(cm$criteria_weights_combined)) wl$Combined <- cm$criteria_weights_combined
    meta <- data.frame(id = names(wl$Used), label_en = names(wl$Used), type = NA)
    out$weights <- format_weight_comparison(meta, wl)
  }
  if ("mcdm_convergence" %in% checks && !is.null(result$track_a$mcdm$mcdm_results)) {
    mr <- result$track_a$mcdm$mcdm_results; rnk <- list()
    if (!is.null(mr$topsis)) rnk$TOPSIS <- mr$topsis$results$Ranking
    if (!is.null(mr$vikor)) rnk$VIKOR <- mr$vikor$results$Ranking
    if (!is.null(mr$waspas)) rnk$WASPAS <- mr$waspas$results$Ranking
    if (!is.null(mr$promethee)) rnk$PROMETHEE <- mr$promethee$results$Ranking
    if (length(rnk) >= 2) out$mcdm_convergence <- round(stats::cor(as.data.frame(rnk), method = "spearman"), 3)
  }
  if ("sensitivity" %in% checks && !is.null(result$track_a$mcdm$fuzzy_matrix)) {
    out$sensitivity <- format_sensitivity(result$track_a$mcdm$fuzzy_matrix, result$track_a$mcdm$criteria_weights_used, result$track_a$mcdm$criteria_types, names(result$track_a$mcdm$criteria_weights_used), sensitivity_method, perturbation)
  }
  if ("fcm_membership" %in% checks) {
    fcm_out <- list()
    # Check embedded group analysis in Track A
    if (!is.null(result$track_a$group_analysis$fcm_diagnostics)) {
      fcm_out$track_a <- result$track_a$group_analysis$fcm_diagnostics
    }
    # Check embedded group analysis in Track B
    if (!is.null(result$track_b$group_analysis$fcm_diagnostics)) {
      fcm_out$track_b <- result$track_b$group_analysis$fcm_diagnostics
    }
    # Backward-compatible: also accept external 'groups' parameter
    if (length(fcm_out) == 0 && !is.null(groups)) {
      if (!is.null(groups$fcm_diagnostics)) {
        fcm_out$external <- groups$fcm_diagnostics
      } else if (!is.null(attr(groups, "membership"))) {
        fcm_out$external <- fcm_diagnostics(groups)
      }
    }
    if (length(fcm_out) > 0) {
      out$fcm_membership <- fcm_out
    } else if ("fcm_membership" %in% checks) {
      message("FCM diagnostics: no FCM group_analysis found. Use group_method='fcm' in run_qmccm() or pass groups externally.")
    }
  }
  return(out)
}
# 13_run_gao_soranzo.R
#' @export
run_gao_soranzo <- function(qdata, nfactors = 3, qsort_preset = NULL, rotation = "varimax", item_variables = NULL) {
  if (!requireNamespace("ordinal", quietly = TRUE)) stop("Package 'ordinal' required.")
  items_meta <- qdata$meta$items
  if (is.null(qsort_preset)) qsort_preset <- qdata$meta$qsort_preset %||% "sym7_32"
  z_scores <- blom_auto(qdata)
  # Ensure Respondent IDs exist early on
  if (is.null(rownames(z_scores)) || any(rownames(z_scores) == "")) {
    if (!is.null(rownames(qdata$rankings)) && !any(rownames(qdata$rankings) == "")) {
      rownames(z_scores) <- rownames(qdata$rankings)
    } else {
      rownames(z_scores) <- paste0("R", seq_len(nrow(z_scores)))
    }
  }
  qgrid_mat <- reconstruct_qsort(z_scores, preset = qsort_preset, force_symmetric = TRUE)
  n_resp <- nrow(qgrid_mat)
  n_items <- ncol(qgrid_mat)
  levs <- sort(as.integer(names(get_qsort_preset(qsort_preset))))
  # Analysis 1: Preference
  long_df <- data.frame(
    Respondent = rep(rownames(qgrid_mat), each = n_items),
    Item = rep(colnames(qgrid_mat), times = n_resp),
    Grid_Level = as.vector(t(qgrid_mat)),
    stringsAsFactors = FALSE
  )
  long_df$Block <- factor(items_meta$block[match(long_df$Item, items_meta$id)])
  long_df$Score_Ordinal <- ordered(long_df$Grid_Level, levels = levs)
  model_pref <- tryCatch(ordinal::clm(Score_Ordinal ~ Block, data = long_df), error = function(e) NULL)
  summ_pref <- stats::aggregate(as.numeric(as.character(long_df$Score_Ordinal)),
                                by = list(Block = long_df$Block), FUN = mean)
  names(summ_pref)[2] <- "Mean_Level"
  # Analysis 2: Dominance (Safe Metadata Alignment)
  vars_df <- data.frame(Block = items_meta$block, stringsAsFactors = FALSE)
  iv_raw <- item_variables %||% qdata$meta$item_variables
  if (!is.null(iv_raw)) {
    iv_df <- as.data.frame(iv_raw)
    if ("id" %in% colnames(iv_df)) {
      rownames(iv_df) <- iv_df$id
      iv_df <- iv_df[items_meta$id, , drop = FALSE]
      iv_clean <- iv_df[, setdiff(colnames(iv_df), "id"), drop = FALSE]
    } else {
      iv_clean <- iv_df
    }
    if (nrow(iv_clean) == nrow(vars_df)) vars_df <- cbind(vars_df, iv_clean)
  }
  dom_out <- q_dominance(t(z_scores), vars_df, isfs = TRUE)
  dom_csd <- dom_out$ComparableScoreDifference
  # Robust Long-Form Construction using as.table()
  if (is.matrix(dom_csd) && ncol(dom_csd) > 0) {
    if (is.null(colnames(dom_csd)) || length(colnames(dom_csd)) == 0) {
      colnames(dom_csd) <- rownames(z_scores)
    }
    # as.table preserves both row and column names during the melt
    dom_long <- as.data.frame(as.table(dom_csd), stringsAsFactors = FALSE)
    colnames(dom_long) <- c("Variable", "Respondent", "Dominance")
    model_dom <- stats::aov(Dominance ~ Variable, data = dom_long)
  } else {
    dom_long <- data.frame()
    model_dom <- NULL
  }
  # Analysis 3: Individual Differences
  q_res <- q_factor_analysis(z_scores, nfactors = nfactors, rotation = rotation, input_type = "z")
  assignments <- q_res$assignments
  if (is.null(names(assignments)) || any(names(assignments) == "")) {
    names(assignments) <- rownames(z_scores)
  }
  get_qf <- function(ids) {
    qf <- assignments[ids]
    factor(ifelse(is.na(qf) | qf == 0, NA, paste0("QF", qf)))
  }
  # Analysis 4 & 5: Interactions
  long_df$Q_Factor <- get_qf(long_df$Respondent)
  long_df_c <- long_df[!is.na(long_df$Q_Factor), , drop = FALSE]

  # ── Analysis 4: Block × Q_Factor ─────────────────────────────────────────
  # Data source depends on instrument type:
  #
  #   MCDM available (Track A / generate_expert_testdata):
  #     Use block-level criterion ratings (n_resp × n_blocks rows).
  #     Rationale: within-block ranking architecture means Q-sort z-scores
  #     carry no between-block signal — all blocks have the same within-block
  #     rank distribution, so block-level mean z-scores are structurally equal.
  #     Between-block strategic preferences live exclusively in qdata$mcdm.
  #
  #   MCDM unavailable (Track B / Likert):
  #     Fall back to Q-sort tier CLM with an informative warning.

  if (!is.null(qdata$mcdm) && nlevels(factor(long_df_c$Q_Factor)) >= 2) {
    mcdm_arr  <- qdata$mcdm                              # n_resp × n_blk × n_crit
    resp_ids  <- dimnames(mcdm_arr)[[1]]
    blk_ids   <- dimnames(mcdm_arr)[[2]]

    if (is.null(resp_ids))
      resp_ids <- paste0("R", seq_len(dim(mcdm_arr)[1]))
    if (is.null(blk_ids))
      blk_ids  <- unique(items_meta$block)

    mcdm_long_a4 <- do.call(rbind, lapply(seq_along(resp_ids), function(i) {
      do.call(rbind, lapply(seq_along(blk_ids), function(bi) {
        data.frame(
          Respondent  = resp_ids[i],
          Block       = blk_ids[bi],
          Block_Score = mean(mcdm_arr[i, bi, ], na.rm = TRUE),
          stringsAsFactors = FALSE
        )
      }))
    }))

    mcdm_long_a4$Q_Factor   <- get_qf(mcdm_long_a4$Respondent)
    mcdm_long_a4            <- mcdm_long_a4[!is.na(mcdm_long_a4$Q_Factor), ]
    mcdm_long_a4$Block      <- factor(mcdm_long_a4$Block)
    mcdm_long_a4$Q_Factor   <- factor(mcdm_long_a4$Q_Factor)
    mcdm_long_a4$Respondent <- factor(mcdm_long_a4$Respondent)

    # Repeated-measures split-plot ANOVA
    #   Between-respondents:           Q_Factor
    #   Within-respondents (over blk): Block, Block:Q_Factor  ← interaction of interest
    model_int_pref <- tryCatch(
      stats::aov(
        Block_Score ~ Block * Q_Factor + Error(Respondent / Block),
        data = mcdm_long_a4
      ),
      error = function(e) NULL
    )
    a4_source <- "mcdm"

  } else {
    # Fallback: Q-sort tier CLM (Track B only; see note above on structural limits)
    if (is.null(qdata$mcdm))
      message("Analysis 4: MCDM data absent; using Q-sort tier CLM (Track B fallback).")
    model_int_pref <- if (nlevels(factor(long_df_c$Q_Factor)) >= 2)
      tryCatch(
        ordinal::clm(Score_Ordinal ~ Block * Q_Factor, data = long_df_c),
        error = function(e) NULL
      ) else NULL
    a4_source <- "qsort"
  }

  # ── Analysis 5: Variable × Q_Factor (unchanged) ──────────────────────────
  if (nrow(dom_long) > 0) {
    dom_long$Q_Factor <- get_qf(dom_long$Respondent)
    dom_long_c <- dom_long[!is.na(dom_long$Q_Factor), , drop = FALSE]
    model_int_dom <- if (nlevels(dom_long_c$Q_Factor) >= 2)
      stats::aov(Dominance ~ Variable * Q_Factor, data = dom_long_c)
    else NULL
  } else {
    model_int_dom <- NULL
  }
  # Clean Consensus Summary
  fs <- as.data.frame(q_res$factor_scores)
  fs$Item <- rownames(fs)
  fs$Label <- items_meta$label_en[match(fs$Item, items_meta$id)]
  z_range <- apply(as.matrix(q_res$factor_scores), 1, function(x) max(x) - min(x))
  consensus <- data.frame(Item = fs$Item, Label = fs$Label, Z_Range = z_range, stringsAsFactors = FALSE)
  consensus <- consensus[order(consensus$Z_Range), ]
  list(
    analysis1_overall_preference = list(model = model_pref, anova = if (!is.null(model_pref)) anova(model_pref) else NULL, block_means = summ_pref),
    analysis2_overall_dominance = list(csd = dom_csd, anova = if (!is.null(model_dom)) summary(model_dom) else NULL),
    analysis3_individual_differences = list(loadings = q_res$loadings, assignments = assignments, factor_scores = fs, consensus = head(consensus, 10), distinguishing = tail(consensus, 10)),
    analysis4_interaction_preference = list(
      model  = model_int_pref,
      source = a4_source,      # "mcdm" | "qsort"
      anova  = if (!is.null(model_int_pref)) {
        if (a4_source == "mcdm") {
          # Extract Within stratum: Block and Block:Q_Factor terms
          sm <- summary(model_int_pref)
          # The within stratum is named "Error: Respondent:Block"
          within_key <- grep("Respondent.*Block|Block.*Respondent",
                             names(sm), value = TRUE)
          if (length(within_key) >= 1) sm[[within_key[1]]][[1]] else sm
        } else {
          anova(model_int_pref)
        }
      } else NULL
    ),    analysis5_interaction_dominance = list(model = model_int_dom, anova = if (!is.null(model_int_dom)) summary(model_int_dom) else NULL)
  )
}
