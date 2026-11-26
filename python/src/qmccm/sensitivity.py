"""Weight sensitivity, rank acceptability and resampling of the expert panel."""

from __future__ import annotations

import numpy as np
import pandas as pd
from scipy.stats import kendalltau, spearmanr

from .fuzzy import defuzzify, fuzzy_matrix
from .mcdm import mcdm_scores
from .pipeline import QmccmControl
from .weights import combine_weights, criterion_weights, objective_weights


def _scores(fm, w, types, method, **kw):
    return mcdm_scores(fm, w, types, methods=(method,), **kw)["score"][method].to_numpy()


def oat_sensitivity(fm, weights, types=None, method: str = "topsis",
                    delta=(-0.5, -0.3, -0.1, 0.1, 0.3, 0.5), blocks=None, names=None, **kw) -> pd.DataFrame:
    """One-at-a-time perturbation ``w_j (1 + delta)`` with renormalization."""
    w0 = np.asarray(weights, dtype=float)
    blocks = list(blocks) if blocks is not None else [f"B{k + 1}" for k in range(np.shape(fm)[0])]
    names = list(names) if names is not None else [f"C{k + 1}" for k in range(len(w0))]
    base = _scores(fm, w0, types, method, **kw)
    top0 = blocks[int(np.argmax(base))]
    rows = []
    for j in range(len(w0)):
        for dlt in delta:
            w = w0.copy()
            w[j] *= 1 + dlt
            w /= w.sum()
            s = _scores(fm, w, types, method, **kw)
            top = blocks[int(np.argmax(s))]
            rows.append({"criterion": names[j], "delta": dlt, "top": top, "top_unchanged": top == top0,
                         "spearman": spearmanr(base, s)[0], "kendall": kendalltau(base, s)[0]})
    return pd.DataFrame(rows)


def rank_acceptability(fm, weights, types=None, method: str = "topsis", n_draws: int = 2000,
                       concentration: float = 100, seed=None, blocks=None, **kw) -> dict:
    """Rank acceptability of blocks under ``Dirichlet(concentration * w)`` weights."""
    w0 = np.asarray(weights, dtype=float)
    w0 = w0 / w0.sum()
    B = np.shape(fm)[0]
    blocks = list(blocks) if blocks is not None else [f"B{k + 1}" for k in range(B)]
    base = _scores(fm, w0, types, method, **kw)
    rng = np.random.default_rng(seed)
    ranks = np.empty((n_draws, B), dtype=int)
    rho = np.empty(n_draws)
    for s in range(n_draws):
        g = rng.gamma(concentration * w0)
        w = g / g.sum()
        sc = _scores(fm, w, types, method, **kw)
        ranks[s] = np.argsort(np.argsort(-sc, kind="stable"), kind="stable") + 1
        rho[s] = spearmanr(base, sc)[0]
    acc = np.array([np.bincount(ranks[:, b] - 1, minlength=B) / n_draws for b in range(B)])
    acc = pd.DataFrame(acc, index=blocks, columns=[f"rank{k + 1}" for k in range(B)])
    return {"acceptability": acc, "first": acc["rank1"], "mean_rank": pd.Series(ranks.mean(axis=0), index=blocks),
            "mean_spearman": float(np.nanmean(rho)), "concentration": concentration, "method": method}


def _anchor_subset(anchor, idx, n):
    a = np.atleast_1d(np.asarray(anchor, dtype=float))
    if a.size == 1:
        return anchor
    if a.size != n:
        raise ValueError("`anchor` needs one value for the panel or one value per expert.")
    return a[np.asarray(idx)]


def _panel_weights(experts, idx, ctl, fm):
    n = experts.criteria_ranks.shape[0]
    w = criterion_weights(experts.criteria_ranks[idx], ctl.criterion_mode, _anchor_subset(ctl.anchor, idx, n),
                          ctl.alpha).weights
    if ctl.weights_source == "subjective":
        return w
    wo = objective_weights(defuzzify(fm), ctl.objective, experts.design.criterion_types)
    return wo if ctl.weights_source == "objective" else combine_weights(w, wo, ctl.combine)


def _block_weight_vector(experts, idx, ctl):
    fm = fuzzy_matrix(experts, ctl.aggregation, ctl.spread, subset=idx)
    w = _panel_weights(experts, idx, ctl, fm)
    d = experts.design
    return mcdm_scores(fm, w, d.criterion_types, (ctl.primary,), ctl.reference, d.scale, ctl.vikor_v,
                       ctl.waspas_lambda, ctl.promethee, ctl.normalization, blocks=d.block_ids)["weight"][ctl.primary], w


def bootstrap_weights(experts, control: QmccmControl | None = None, n_boot: int = 1000, level: float = 0.95,
                      seed=None) -> dict:
    """Percentile intervals of criterion and block weights over resampled experts.

    When the control holds one anchor per expert, the anchors follow the experts into every resample. The criterion
    weights are the weights that enter the block scores: subjective, objective or combined, as ``weights_source``
    of the control sets them in :func:`qmccm`.
    """
    ctl = control or QmccmControl()
    n = experts.rankings.shape[0]
    _anchor_subset(ctl.anchor, np.arange(n), n)
    rng = np.random.default_rng(seed)
    bw, cw = [], []
    for _ in range(n_boot):
        idx = rng.integers(0, n, n)
        b, w = _block_weight_vector(experts, idx, ctl)
        bw.append(b.to_numpy())
        cw.append(w)
    d = experts.design
    bw = pd.DataFrame(bw, columns=d.block_ids)
    cw = pd.DataFrame(cw, columns=d.criterion_ids)
    a = (1 - level) / 2

    def ci(M):
        return pd.DataFrame({"id": M.columns, "mean": M.mean().to_numpy(), "lower": M.quantile(a).to_numpy(),
                             "upper": M.quantile(1 - a).to_numpy()})

    top = bw.idxmax(axis=1).value_counts().reindex(d.block_ids, fill_value=0) / n_boot
    return {"block_weights": bw, "criterion_weights": cw, "block_intervals": ci(bw), "criterion_intervals": ci(cw),
            "top_probability": top, "level": level}


def jackknife_weights(experts, control: QmccmControl | None = None) -> pd.DataFrame:
    """Leave-one-expert-out change of the primary block weights.

    When the control holds one anchor per expert, every reduced panel keeps the anchors of its experts.
    """
    ctl = control or QmccmControl()
    n = experts.rankings.shape[0]
    full, _ = _block_weight_vector(experts, np.arange(n), ctl)
    rows = []
    for i in range(n):
        w, _ = _block_weight_vector(experts, np.delete(np.arange(n), i), ctl)
        rows.append({"expert": experts.respondents[i], "max_change": float(np.abs(w - full).max()),
                     "spearman": spearmanr(w, full)[0], "top": w.idxmax()})
    return pd.DataFrame(rows)


def subgroup_weights(experts, groups, control: QmccmControl | None = None) -> dict:
    """Criterion and block weights derived within every subgroup of experts.

    When the control holds one anchor per expert, every subgroup uses the anchors of its own experts. The criterion
    weights of every group are subjective, objective or combined, as ``weights_source`` of the control sets them.
    """
    ctl = control or QmccmControl()
    g = np.asarray(groups, dtype=object)
    n = experts.criteria_ranks.shape[0]
    if g.shape[0] != n:
        raise ValueError("`groups` needs one entry per expert.")
    _anchor_subset(ctl.anchor, np.arange(n), n)
    levels = sorted({x for x in g if x is not None and x == x})
    bw, cw = {}, {}
    for lv in levels:
        idx = np.where(g == lv)[0]
        b, w = _block_weight_vector(experts, idx, ctl)
        bw[lv] = b
        cw[lv] = pd.Series(w, index=experts.design.criterion_ids)
    W = pd.DataFrame(bw).T
    return {"weights": W, "criterion_weights": pd.DataFrame(cw).T,
            "agreement": W.T.corr(method="spearman") if len(W) > 1 else None}
