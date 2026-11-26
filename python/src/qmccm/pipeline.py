"""The Q-MCCM pipeline and its settings."""

from __future__ import annotations

from dataclasses import dataclass, field

import numpy as np
import pandas as pd

from .fuzzy import defuzzify, fuzzy_matrix
from .integrate import assign_tiers, integrate_priorities, item_position, qsort_preset
from .mcdm import mcdm_scores
from .scores import track_scores
from .weights import combine_weights, criterion_weights, objective_weights


@dataclass
class QmccmControl:
    """Settings fixed before the analysis.

    Attributes mirror ``qmccm_control()`` of the R package.
    """

    criterion_mode: str = "blom"
    anchor: float | tuple = 9
    alpha: float = 3 / 8
    aggregation: str = "mean"
    spread: float = 1.0
    reference: str = "scale"
    methods: tuple = ("topsis", "vikor", "promethee", "waspas")
    primary: str = "topsis"
    vikor_v: float = 0.5
    waspas_lambda: float = 0.5
    promethee: dict = field(default_factory=lambda: {"pref": "v-shape", "q": 0.0, "p": None})
    normalization: str = "proportional"
    objective: str | None = None
    combine: str = "multiplicative"
    weights_source: str = "subjective"
    operator: str = "multiplicative"
    integration_alpha: float = 0.5
    expert_factor: bool = False
    scope: str = "global"
    preset: str = "sym7_32"

    def __post_init__(self):
        if self.primary not in self.methods:
            self.methods = (self.primary,) + tuple(self.methods)
        if self.weights_source != "subjective" and self.objective is None:
            raise ValueError('`objective` is needed when `weights_source` is not "subjective".')


def qmccm_control(**kwargs) -> QmccmControl:
    """Settings of a Q-MCCM analysis; see :class:`QmccmControl`."""
    return QmccmControl(**kwargs)


@dataclass
class QmccmResult:
    """Result of :func:`qmccm`."""

    design: object
    control: QmccmControl
    criterion_weights: object
    weights: np.ndarray
    objective_weights: np.ndarray | None
    fuzzy_matrix: np.ndarray
    mcdm: dict
    block_weights: pd.Series
    expert_scores: np.ndarray
    stakeholder_scores: np.ndarray | None
    expert_position: np.ndarray
    demand_position: np.ndarray | None
    integration: pd.DataFrame
    tiers: pd.Series
    item_scores: pd.DataFrame
    item_agreement: pd.DataFrame | None
    filter_agreement: float
    unfiltered_score: pd.Series

    def __repr__(self) -> str:
        top = self.integration.sort_values("rank").head(5)
        return ("QmccmResult(block weights "
                + " ".join(f"{b}={w:.3f}" for b, w in self.block_weights.items())
                + "; top " + ", ".join(top["item"]) + f"; rho unfiltered {self.filter_agreement:.3f})")


def qmccm(experts, stakeholders=None, control: QmccmControl | None = None) -> QmccmResult:
    """Run the Q-Multi-Criteria Consensus Model.

    Parameters
    ----------
    experts : ExpertData
    stakeholders : StakeholderData, optional
    control : QmccmControl, optional

    Returns
    -------
    QmccmResult
    """
    ctl = control or QmccmControl()
    d = experts.design
    if stakeholders is not None and stakeholders.design.item_ids != d.item_ids:
        raise ValueError("Experts and stakeholders must share the items of one design.")
    blocks = d.item_blocks
    types = d.criterion_types
    zE = track_scores(experts, alpha=ctl.alpha)
    cw = criterion_weights(experts.criteria_ranks, ctl.criterion_mode, ctl.anchor, ctl.alpha, names=d.criterion_ids)
    fm = fuzzy_matrix(experts, ctl.aggregation, ctl.spread)
    wo = None if ctl.objective is None else objective_weights(defuzzify(fm), ctl.objective, types)
    if ctl.weights_source == "subjective":
        w = cw.weights
    elif ctl.weights_source == "objective":
        w = wo
    else:
        w = combine_weights(cw.weights, wo, ctl.combine)
    ms = mcdm_scores(fm, w, types, ctl.methods, ctl.reference, d.scale, ctl.vikor_v, ctl.waspas_lambda,
                     ctl.promethee, ctl.normalization, blocks=d.block_ids)
    W = ms["weight"][ctl.primary]
    E = item_position(zE)
    zU = None if stakeholders is None else track_scores(stakeholders, ctl.scope, ctl.alpha)
    D = None if zU is None else item_position(zU)
    signal = E if D is None else D
    ex = E if (ctl.expert_factor and D is not None) else None
    integ = integrate_priorities(signal, W.to_dict(), blocks, ex, ctl.operator, ctl.integration_alpha, d.item_ids)
    tiers = pd.Series(assign_tiers(integ["score"].to_numpy(), qsort_preset(ctl.preset)), index=d.item_ids)
    by_method = pd.DataFrame({m: integrate_priorities(signal, ms["weight"][m].to_dict(), blocks, ex, ctl.operator,
                                                      ctl.integration_alpha, d.item_ids)["score"].to_numpy()
                              for m in ctl.methods}, index=d.item_ids)
    eq = {b: 1 / len(d.block_ids) for b in d.block_ids}
    base = integrate_priorities(signal, eq, blocks, ex, ctl.operator, ctl.integration_alpha, d.item_ids)["score"]
    rho = pd.Series(integ["score"].to_numpy()).corr(pd.Series(base.to_numpy()), method="spearman")
    return QmccmResult(d, ctl, cw, w, wo, fm, ms, W, zE, zU, E, D, integ, tiers, by_method,
                       by_method.corr(method="spearman") if by_method.shape[1] > 1 else None, float(rho),
                       pd.Series(base.to_numpy(), index=d.item_ids))
