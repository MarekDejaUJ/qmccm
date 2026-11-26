#' Define a Q-MCCM design
#'
#' A design fixes the metadata contract of a study before data collection: the
#' items and the block each item belongs to, the criteria on which blocks are
#' evaluated with their direction, optional categorical item variables used by
#' the dominance and preference analyses, and the bounds of the rating scale.
#'
#' @param items A data frame with columns `id` and `block`, and optionally
#'   `label`. Item identifiers must be unique.
#' @param criteria A data frame with columns `id` and `type`, where `type` is
#'   `"max"` for benefit criteria and `"min"` for cost criteria, and optionally
#'   `label`.
#' @param blocks An optional data frame with columns `id` and `label`. When
#'   omitted, blocks are taken from `items` in order of first appearance.
#' @param item_variables An optional data frame with a column `id` matching the
#'   item identifiers and one column per categorical item variable.
#' @param scale A numeric vector of length two with the lowest and highest
#'   point of the rating scale.
#'
#' @return An object of class `qmccm_design`.
#' @seealso [demo_design()]
#' @examples
#' items <- data.frame(id = c("a1", "a2", "b1", "b2"), block = c("A", "A", "B", "B"))
#' criteria <- data.frame(id = c("C1", "C2"), type = c("max", "max"))
#' qmccm_design(items, criteria)
#' @export
qmccm_design <- function(items, criteria, blocks = NULL, item_variables = NULL,
                         scale = c(1, 7)) {
  items <- as.data.frame(items, stringsAsFactors = FALSE)
  criteria <- as.data.frame(criteria, stringsAsFactors = FALSE)
  if (!all(c("id", "block") %in% names(items))) {
    stop("`items` needs the columns `id` and `block`.", call. = FALSE)
  }
  if (!all(c("id", "type") %in% names(criteria))) {
    stop("`criteria` needs the columns `id` and `type`.", call. = FALSE)
  }
  items$id <- as.character(items$id)
  items$block <- as.character(items$block)
  if (anyDuplicated(items$id)) stop("Item identifiers must be unique.", call. = FALSE)
  if (is.null(items$label)) items$label <- items$id
  criteria$id <- as.character(criteria$id)
  if (anyDuplicated(criteria$id)) stop("Criterion identifiers must be unique.", call. = FALSE)
  criteria$type <- tolower(as.character(criteria$type))
  if (!all(criteria$type %in% c("max", "min"))) {
    stop("Criterion `type` must be \"max\" or \"min\".", call. = FALSE)
  }
  if (is.null(criteria$label)) criteria$label <- criteria$id
  if (is.null(blocks)) {
    ids <- unique(items$block)
    blocks <- data.frame(id = ids, label = ids, stringsAsFactors = FALSE)
  } else {
    blocks <- as.data.frame(blocks, stringsAsFactors = FALSE)
    blocks$id <- as.character(blocks$id)
    if (is.null(blocks$label)) blocks$label <- blocks$id
    if (!setequal(blocks$id, unique(items$block))) {
      stop("Block identifiers in `blocks` and `items` differ.", call. = FALSE)
    }
  }
  if (any(table(items$block) < 2)) stop("Every block needs at least two items.", call. = FALSE)
  if (!is.null(item_variables)) {
    item_variables <- as.data.frame(item_variables, stringsAsFactors = FALSE)
    if (!"id" %in% names(item_variables)) {
      stop("`item_variables` needs a column `id`.", call. = FALSE)
    }
    item_variables$id <- as.character(item_variables$id)
    if (!setequal(item_variables$id, items$id)) {
      stop("`item_variables` must describe every item exactly once.", call. = FALSE)
    }
    item_variables <- item_variables[match(items$id, item_variables$id), , drop = FALSE]
    rownames(item_variables) <- NULL
  }
  if (length(scale) != 2 || !is.numeric(scale) || scale[1] >= scale[2]) {
    stop("`scale` must be two increasing numbers.", call. = FALSE)
  }
  blocks$n_items <- as.integer(table(factor(items$block, levels = blocks$id)))
  structure(
    list(items = items[, c("id", "block", "label")], blocks = blocks,
         criteria = criteria[, c("id", "label", "type")],
         item_variables = item_variables, scale = as.numeric(scale)),
    class = "qmccm_design"
  )
}

#' @export
print.qmccm_design <- function(x, ...) {
  cat("Q-MCCM design:", nrow(x$items), "items in", nrow(x$blocks), "blocks,",
      nrow(x$criteria), "criteria, rating scale", x$scale[1], "to", x$scale[2], "\n")
  cat("Block sizes:", paste0(x$blocks$id, "=", x$blocks$n_items, collapse = ", "), "\n")
  if (!is.null(x$item_variables)) {
    cat("Item variables:", paste(setdiff(names(x$item_variables), "id"), collapse = ", "), "\n")
  }
  invisible(x)
}

#' Design of the demonstration study
#'
#' The design used by the data-generating process of the package and by the
#' article that introduces Q-MCCM: 32 competency items of a training programme in
#' evidence synthesis, organized in five blocks (A to D with six items, E with
#' eight), six benefit criteria and three categorical item variables (knowledge
#' type, orientation and tool mediation).
#'
#' @return An object of class `qmccm_design`.
#' @examples
#' demo_design()
#' @export
demo_design <- function() {
  items <- data.frame(
    id = c(paste0("A", 1:6), paste0("B", 1:6), paste0("C", 1:6), paste0("D", 1:6), paste0("E", 1:8)),
    block = rep(c("A", "B", "C", "D", "E"), c(6, 6, 6, 6, 8)),
    label = c(
      "Central tendency and dispersion measures", "Data visualization and chart selection",
      "Exploratory data analysis workflow", "Missing data patterns and impact",
      "Distribution identification and normality", "Effect size calculation and interpretation",
      "Null hypothesis significance testing framework", "Confidence interval construction",
      "Parametric vs non-parametric test selection", "Multiple comparison correction methods",
      "Sample size and power analysis", "Type I/II error and decision theory",
      "Experimental vs observational design taxonomy", "Randomization and blinding procedures",
      "Confounding identification and control", "Internal and external validity assessment",
      "Directed acyclic graphs for causal reasoning", "Propensity score and matching methods",
      "Systematic search strategy formulation", "Risk of bias and quality appraisal tools",
      "Fixed vs random effects meta-analytic models", "Heterogeneity assessment (I-squared, Q)",
      "Publication bias detection methods", "GRADE framework for evidence certainty",
      "Prior specification and elicitation", "Posterior interpretation and credible intervals",
      "Bayesian model comparison and selection", "Hierarchical and multilevel modeling",
      "Network meta-analysis", "Individual participant data synthesis",
      "Sensitivity and subgroup analysis design", "Living systematic review methodology"
    ),
    stringsAsFactors = FALSE
  )
  blocks <- data.frame(
    id = c("A", "B", "C", "D", "E"),
    label = c("Descriptive & Exploratory Analysis", "Inferential Methods & Hypothesis Testing",
              "Study Design & Causal Reasoning", "Systematic Review & Meta-Analysis",
              "Bayesian & Advanced Synthesis"),
    stringsAsFactors = FALSE
  )
  criteria <- data.frame(
    id = paste0("CR", 1:6),
    label = c("Curricular urgency", "Prerequisite dependency", "Self-study difficulty",
              "Cross-disciplinary transfer", "Assessment feasibility", "Practice relevance"),
    type = "max", stringsAsFactors = FALSE
  )
  knowledge <- c("Declarative", "Procedural", "Procedural", "Procedural", "Procedural", "Declarative",
                 "Declarative", "Procedural", "Strategic", "Procedural", "Procedural", "Declarative",
                 "Declarative", "Procedural", "Strategic", "Strategic", "Declarative", "Procedural",
                 "Procedural", "Strategic", "Procedural", "Procedural", "Procedural", "Strategic",
                 "Procedural", "Declarative", "Strategic", "Procedural", "Procedural", "Procedural",
                 "Strategic", "Strategic")
  orientation <- c("Receptive", "Productive", "Productive", "Receptive", "Receptive", "Productive",
                   "Receptive", "Productive", "Receptive", "Productive", "Productive", "Receptive",
                   "Receptive", "Productive", "Receptive", "Receptive", "Receptive", "Productive",
                   "Productive", "Receptive", "Productive", "Productive", "Productive", "Receptive",
                   "Productive", "Receptive", "Receptive", "Productive", "Productive", "Productive",
                   "Productive", "Receptive")
  tool <- c("No", "Yes", "Yes", "Yes", "Yes", "No", "No", "No", "No", "Yes", "Yes", "No",
            "No", "No", "No", "No", "Yes", "Yes", "Yes", "No", "Yes", "Yes", "Yes", "No",
            "No", "No", "Yes", "Yes", "Yes", "Yes", "Yes", "No")
  item_variables <- data.frame(id = items$id, knowledge_type = knowledge,
                               orientation = orientation, tool_mediated = tool,
                               stringsAsFactors = FALSE)
  qmccm_design(items, criteria, blocks = blocks, item_variables = item_variables, scale = c(1, 7))
}

#' Expert panel data
#'
#' Collects the three data objects of the expert path: within-block rankings of
#' the items, rankings of the criteria and ratings of every block on every
#' criterion.
#'
#' @param rankings A numeric matrix or data frame with one row per expert and
#'   one column per item, named by item identifier. Entries are ranks within
#'   the block of the item, with 1 for the highest priority.
#' @param criteria_ranks A numeric matrix or data frame with one row per expert
#'   and one column per criterion, named by criterion identifier, with 1 for
#'   the most important criterion.
#' @param ratings A numeric array with dimensions experts by blocks by criteria
#'   holding ratings on the design scale. Missing ratings are `NA`.
#' @param design A [qmccm_design()] object.
#' @param group An optional vector with a known group label for every expert,
#'   for instance the archetype of a simulated expert.
#'
#' @return An object of class `qmccm_experts`.
#' @export
expert_data <- function(rankings, criteria_ranks, ratings, design, group = NULL) {
  stopifnot(inherits(design, "qmccm_design"))
  rankings <- .as_named_matrix(rankings, design$items$id, "rankings")
  criteria_ranks <- .as_named_matrix(criteria_ranks, design$criteria$id, "criteria_ranks")
  if (nrow(criteria_ranks) != nrow(rankings)) {
    stop("`rankings` and `criteria_ranks` need one row per expert.", call. = FALSE)
  }
  ratings <- as.array(ratings)
  if (length(dim(ratings)) != 3 || dim(ratings)[1] != nrow(rankings) ||
      dim(ratings)[2] != nrow(design$blocks) || dim(ratings)[3] != nrow(design$criteria)) {
    stop("`ratings` must have dimensions experts x blocks x criteria.", call. = FALSE)
  }
  dimnames(ratings) <- list(rownames(rankings), design$blocks$id, design$criteria$id)
  if (any(ratings < design$scale[1] | ratings > design$scale[2], na.rm = TRUE)) {
    stop("`ratings` contain values outside the design scale.", call. = FALSE)
  }
  for (b in design$blocks$id) {
    idx <- design$items$id[design$items$block == b]
    ok <- apply(rankings[, idx, drop = FALSE], 1, function(r) {
      r <- r[!is.na(r)]
      length(r) == 0 || all(r >= 1 & r <= length(idx))
    })
    if (!all(ok)) stop("Ranks in block ", b, " must lie between 1 and the block size.", call. = FALSE)
  }
  if (!is.null(group) && length(group) != nrow(rankings)) {
    stop("`group` needs one label per expert.", call. = FALSE)
  }
  structure(list(rankings = rankings, criteria_ranks = criteria_ranks, ratings = ratings,
                 design = design, group = group), class = "qmccm_experts")
}

#' Stakeholder data
#'
#' Collects the item ratings of the stakeholder path.
#'
#' @param ratings A numeric matrix or data frame with one row per stakeholder
#'   and one column per item, named by item identifier, on the design scale.
#'   Higher values mean higher demand.
#' @param design A [qmccm_design()] object.
#' @param group An optional vector with a known group label for every
#'   stakeholder.
#'
#' @return An object of class `qmccm_stakeholders`.
#' @export
stakeholder_data <- function(ratings, design, group = NULL) {
  stopifnot(inherits(design, "qmccm_design"))
  ratings <- .as_named_matrix(ratings, design$items$id, "ratings")
  if (any(ratings < design$scale[1] | ratings > design$scale[2], na.rm = TRUE)) {
    stop("`ratings` contain values outside the design scale.", call. = FALSE)
  }
  if (!is.null(group) && length(group) != nrow(ratings)) {
    stop("`group` needs one label per stakeholder.", call. = FALSE)
  }
  structure(list(ratings = ratings, design = design, group = group), class = "qmccm_stakeholders")
}

#' @export
print.qmccm_experts <- function(x, ...) {
  cat("Q-MCCM expert data:", nrow(x$rankings), "experts,", ncol(x$rankings), "items,",
      ncol(x$criteria_ranks), "criteria\n")
  invisible(x)
}

#' @export
print.qmccm_stakeholders <- function(x, ...) {
  cat("Q-MCCM stakeholder data:", nrow(x$ratings), "stakeholders,", ncol(x$ratings), "items\n")
  invisible(x)
}

.as_named_matrix <- function(x, ids, what) {
  x <- as.matrix(x)
  storage.mode(x) <- "double"
  if (is.null(colnames(x))) {
    if (ncol(x) != length(ids)) stop("`", what, "` has the wrong number of columns.", call. = FALSE)
    colnames(x) <- ids
  }
  if (!all(ids %in% colnames(x))) {
    stop("`", what, "` lacks columns for: ", paste(setdiff(ids, colnames(x)), collapse = ", "), call. = FALSE)
  }
  x <- x[, ids, drop = FALSE]
  if (is.null(rownames(x))) rownames(x) <- paste0("R", seq_len(nrow(x)))
  x
}
