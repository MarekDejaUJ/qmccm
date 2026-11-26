"""Designs and data containers of the Q-Multi-Criteria Consensus Model."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Optional, Sequence

import numpy as np
import pandas as pd


@dataclass
class Design:
    """Metadata contract of a Q-MCCM study.

    Attributes
    ----------
    items : pandas.DataFrame
        Columns ``id``, ``block`` and ``label``.
    blocks : pandas.DataFrame
        Columns ``id``, ``label`` and ``n_items``.
    criteria : pandas.DataFrame
        Columns ``id``, ``label`` and ``type`` (``"max"`` or ``"min"``).
    item_variables : pandas.DataFrame or None
        Column ``id`` and one column per categorical item variable.
    scale : tuple of float
        Lowest and highest point of the rating scale.
    """

    items: pd.DataFrame
    blocks: pd.DataFrame
    criteria: pd.DataFrame
    item_variables: Optional[pd.DataFrame] = None
    scale: tuple = (1.0, 7.0)

    @property
    def item_ids(self) -> list:
        return list(self.items["id"])

    @property
    def item_blocks(self) -> np.ndarray:
        return self.items["block"].to_numpy()

    @property
    def block_ids(self) -> list:
        return list(self.blocks["id"])

    @property
    def criterion_ids(self) -> list:
        return list(self.criteria["id"])

    @property
    def criterion_types(self) -> list:
        return list(self.criteria["type"])

    def __repr__(self) -> str:
        sizes = ", ".join(f"{b}={n}" for b, n in zip(self.blocks["id"], self.blocks["n_items"]))
        return (f"Design({len(self.items)} items in {len(self.blocks)} blocks, {len(self.criteria)} criteria, "
                f"scale {self.scale[0]:g} to {self.scale[1]:g}; blocks {sizes})")


def qmccm_design(items, criteria, blocks=None, item_variables=None, scale=(1, 7)) -> Design:
    """Define a Q-MCCM design.

    Parameters
    ----------
    items : DataFrame
        Columns ``id`` and ``block``, optionally ``label``. Item identifiers
        must be unique and every block needs at least two items.
    criteria : DataFrame
        Columns ``id`` and ``type`` (``"max"`` for benefit, ``"min"`` for cost
        criteria), optionally ``label``.
    blocks : DataFrame, optional
        Columns ``id`` and ``label``. Taken from ``items`` when omitted.
    item_variables : DataFrame, optional
        Column ``id`` matching the items and one column per categorical item
        variable.
    scale : tuple
        Lowest and highest point of the rating scale.

    Returns
    -------
    Design
    """
    items = pd.DataFrame(items).copy()
    criteria = pd.DataFrame(criteria).copy()
    if not {"id", "block"} <= set(items.columns):
        raise ValueError("`items` needs the columns `id` and `block`.")
    if not {"id", "type"} <= set(criteria.columns):
        raise ValueError("`criteria` needs the columns `id` and `type`.")
    items["id"] = items["id"].astype(str)
    items["block"] = items["block"].astype(str)
    if items["id"].duplicated().any():
        raise ValueError("Item identifiers must be unique.")
    if "label" not in items:
        items["label"] = items["id"]
    criteria["id"] = criteria["id"].astype(str)
    criteria["type"] = criteria["type"].str.lower()
    if not criteria["type"].isin(["max", "min"]).all():
        raise ValueError('Criterion `type` must be "max" or "min".')
    if "label" not in criteria:
        criteria["label"] = criteria["id"]
    order = list(dict.fromkeys(items["block"]))
    if blocks is None:
        blocks = pd.DataFrame({"id": order, "label": order})
    else:
        blocks = pd.DataFrame(blocks).copy()
        blocks["id"] = blocks["id"].astype(str)
        if "label" not in blocks:
            blocks["label"] = blocks["id"]
        if set(blocks["id"]) != set(order):
            raise ValueError("Block identifiers in `blocks` and `items` differ.")
    counts = items["block"].value_counts()
    if (counts < 2).any():
        raise ValueError("Every block needs at least two items.")
    blocks["n_items"] = [int(counts[b]) for b in blocks["id"]]
    if item_variables is not None:
        iv = pd.DataFrame(item_variables).copy()
        if "id" not in iv:
            raise ValueError("`item_variables` needs a column `id`.")
        iv["id"] = iv["id"].astype(str)
        if set(iv["id"]) != set(items["id"]) or iv["id"].duplicated().any():
            raise ValueError("`item_variables` must describe every item exactly once.")
        item_variables = iv.set_index("id").loc[items["id"]].reset_index()
    if len(scale) != 2 or scale[0] >= scale[1]:
        raise ValueError("`scale` must be two increasing numbers.")
    return Design(items[["id", "block", "label"]].reset_index(drop=True), blocks.reset_index(drop=True),
                  criteria[["id", "label", "type"]].reset_index(drop=True), item_variables,
                  (float(scale[0]), float(scale[1])))


def demo_design() -> Design:
    """Design of the demonstration study.

    Thirty-two competency items of a training programme in evidence synthesis
    in five blocks (A to D with six items, E with eight), six benefit criteria
    and three item variables: knowledge type, orientation and tool mediation.

    Returns
    -------
    Design
    """
    ids = [f"{b}{k}" for b, n in zip("ABCDE", (6, 6, 6, 6, 8)) for k in range(1, n + 1)]
    labels = [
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
        "Sensitivity and subgroup analysis design", "Living systematic review methodology",
    ]
    items = pd.DataFrame({"id": ids, "block": [i[0] for i in ids], "label": labels})
    blocks = pd.DataFrame({"id": list("ABCDE"), "label": [
        "Descriptive & Exploratory Analysis", "Inferential Methods & Hypothesis Testing",
        "Study Design & Causal Reasoning", "Systematic Review & Meta-Analysis", "Bayesian & Advanced Synthesis"]})
    criteria = pd.DataFrame({"id": [f"CR{k}" for k in range(1, 7)], "label": [
        "Curricular urgency", "Prerequisite dependency", "Self-study difficulty", "Cross-disciplinary transfer",
        "Assessment feasibility", "Practice relevance"], "type": "max"})
    kt = ["Declarative", "Procedural", "Procedural", "Procedural", "Procedural", "Declarative",
          "Declarative", "Procedural", "Strategic", "Procedural", "Procedural", "Declarative",
          "Declarative", "Procedural", "Strategic", "Strategic", "Declarative", "Procedural",
          "Procedural", "Strategic", "Procedural", "Procedural", "Procedural", "Strategic",
          "Procedural", "Declarative", "Strategic", "Procedural", "Procedural", "Procedural",
          "Strategic", "Strategic"]
    ori = ["Receptive", "Productive", "Productive", "Receptive", "Receptive", "Productive",
           "Receptive", "Productive", "Receptive", "Productive", "Productive", "Receptive",
           "Receptive", "Productive", "Receptive", "Receptive", "Receptive", "Productive",
           "Productive", "Receptive", "Productive", "Productive", "Productive", "Receptive",
           "Productive", "Receptive", "Receptive", "Productive", "Productive", "Productive",
           "Productive", "Receptive"]
    tool = ["No", "Yes", "Yes", "Yes", "Yes", "No", "No", "No", "No", "Yes", "Yes", "No",
            "No", "No", "No", "No", "Yes", "Yes", "Yes", "No", "Yes", "Yes", "Yes", "No",
            "No", "No", "Yes", "Yes", "Yes", "Yes", "Yes", "No"]
    iv = pd.DataFrame({"id": ids, "knowledge_type": kt, "orientation": ori, "tool_mediated": tool})
    return qmccm_design(items, criteria, blocks=blocks, item_variables=iv, scale=(1, 7))


@dataclass
class ExpertData:
    """Data of the expert path.

    Attributes
    ----------
    rankings : numpy.ndarray
        Experts by items, within-block ranks with 1 for the highest priority.
    criteria_ranks : numpy.ndarray
        Experts by criteria, with 1 for the most important criterion.
    ratings : numpy.ndarray
        Experts by blocks by criteria, ratings on the design scale.
    design : Design
    respondents : list of str
    group : numpy.ndarray or None
    utility, global_rankings : numpy.ndarray or None
        Latent utilities and global rankings of simulated panels.
    """

    rankings: np.ndarray
    criteria_ranks: np.ndarray
    ratings: np.ndarray
    design: Design
    respondents: list
    group: Optional[np.ndarray] = None
    utility: Optional[np.ndarray] = None
    global_rankings: Optional[np.ndarray] = None

    def __repr__(self) -> str:
        return (f"ExpertData({self.rankings.shape[0]} experts, {self.rankings.shape[1]} items, "
                f"{self.criteria_ranks.shape[1]} criteria)")


@dataclass
class StakeholderData:
    """Item ratings of the stakeholder path.

    Attributes
    ----------
    ratings : numpy.ndarray
        Stakeholders by items, higher values for higher demand.
    design : Design
    respondents : list of str
    group : numpy.ndarray or None
    """

    ratings: np.ndarray
    design: Design
    respondents: list
    group: Optional[np.ndarray] = None

    def __repr__(self) -> str:
        return f"StakeholderData({self.ratings.shape[0]} stakeholders, {self.ratings.shape[1]} items)"


def _as_matrix(x, ids, what):
    if isinstance(x, pd.DataFrame):
        missing = [i for i in ids if i not in x.columns]
        if missing:
            raise ValueError(f"`{what}` lacks columns for: {', '.join(missing)}")
        return x[ids].to_numpy(dtype=float), [str(r) for r in x.index]
    a = np.asarray(x, dtype=float)
    if a.ndim != 2 or a.shape[1] != len(ids):
        raise ValueError(f"`{what}` has the wrong number of columns.")
    return a, [f"R{k + 1}" for k in range(a.shape[0])]


def expert_data(rankings, criteria_ranks, ratings, design: Design, group: Optional[Sequence] = None) -> ExpertData:
    """Collect the three data objects of the expert path.

    Parameters
    ----------
    rankings : DataFrame or array
        Experts by items, within-block ranks.
    criteria_ranks : DataFrame or array
        Experts by criteria.
    ratings : array
        Experts by blocks by criteria.
    design : Design
    group : sequence, optional
        Known group label of every expert.

    Returns
    -------
    ExpertData
    """
    rk, resp = _as_matrix(rankings, design.item_ids, "rankings")
    cr, _ = _as_matrix(criteria_ranks, design.criterion_ids, "criteria_ranks")
    rt = np.asarray(ratings, dtype=float)
    if rt.shape != (rk.shape[0], len(design.block_ids), len(design.criterion_ids)):
        raise ValueError("`ratings` must have dimensions experts x blocks x criteria.")
    lo, hi = design.scale
    if np.any((rt < lo) | (rt > hi)):
        raise ValueError("`ratings` contain values outside the design scale.")
    blocks = design.item_blocks
    for b in design.block_ids:
        sub = rk[:, blocks == b]
        n = sub.shape[1]
        ok = np.isnan(sub) | ((sub >= 1) & (sub <= n))
        if not ok.all():
            raise ValueError(f"Ranks in block {b} must lie between 1 and the block size.")
    g = None if group is None else np.asarray(group)
    return ExpertData(rk, cr, rt, design, resp, g)


def stakeholder_data(ratings, design: Design, group: Optional[Sequence] = None) -> StakeholderData:
    """Collect the item ratings of the stakeholder path.

    Parameters
    ----------
    ratings : DataFrame or array
        Stakeholders by items on the design scale.
    design : Design
    group : sequence, optional

    Returns
    -------
    StakeholderData
    """
    x, resp = _as_matrix(ratings, design.item_ids, "ratings")
    lo, hi = design.scale
    if np.any((x < lo) | (x > hi)):
        raise ValueError("`ratings` contain values outside the design scale.")
    g = None if group is None else np.asarray(group)
    return StakeholderData(x, design, resp, g)
