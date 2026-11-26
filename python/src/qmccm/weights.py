"""Criterion weights from rankings, concordance and objective weights."""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np
from scipy.stats import chi2

from .scores import blom_scores

METHODS = ("blom", "geometric", "rank_sum", "rank_reciprocal", "roc", "equal")


def _tie_mean(r, f):
    out = np.empty(len(r))
    for v in np.unique(r):
        idx = np.where(np.abs(r - v) < 1e-9)[0]
        t = len(idx)
        occupied = np.round(v - (t - 1) / 2 + np.arange(t)).astype(int)
        out[idx] = np.mean([f(k) for k in occupied])
    return out


def rank_weights(ranks, method: str = "blom", anchor: float = 9, alpha: float = 3 / 8) -> np.ndarray:
    """Weights from one ranking of criteria.

    ``"blom"`` gives null-anchored normal-score weights: the criteria and a
    virtual criterion of no importance ranked below them are scored as a
    ranking of ``J + 1`` objects, and ``w_j = (z_j - z_0) / sum(z_k - z_0)``.
    The best criterion receives ``2 / (J + 1)`` and, for even ``J``, the
    median criterion ``1 / (J + 1)``. ``"geometric"`` gives weights proportional to
    ``anchor ** ((z_j - z_W) / (z_B - z_W))``, the exact solution of the
    Best-Worst Method for the vectors of :func:`qmccm.bwm_vectors`.
    ``"rank_sum"``, ``"rank_reciprocal"``, ``"roc"`` and ``"equal"`` are
    surrogate weights.

    Parameters
    ----------
    ranks : array_like
        Ranks with 1 for the most important criterion; ties as average ranks.
    method : str
    anchor : float
        Ratio of the best to the worst weight under ``"geometric"``.
    alpha : float
        Plotting-position constant.

    Returns
    -------
    numpy.ndarray
        Weights summing to one.
    """
    r = np.asarray(ranks, dtype=float)
    if np.isnan(r).any():
        raise ValueError("`ranks` must not contain missing values.")
    J = len(r)
    if method == "blom":
        z = blom_scores(np.append(r, J + 1), alpha)
        d = z[:J] - z[J]
        return d / d.sum()
    if method == "geometric":
        if anchor <= 1:
            raise ValueError("`anchor` must exceed 1.")
        z = blom_scores(r, alpha)
        span = z.max() - z.min()
        if span < 1e-12:
            return np.full(J, 1 / J)
        v = anchor ** ((z - z.min()) / span)
        return v / v.sum()
    if method == "rank_sum":
        v = J + 1 - r
        return v / v.sum()
    if method == "rank_reciprocal":
        v = _tie_mean(r, lambda k: 1 / k)
        return v / v.sum()
    if method == "roc":
        roc = [np.sum(1 / np.arange(k, J + 1)) / J for k in range(1, J + 1)]
        v = _tie_mean(r, lambda k: roc[k - 1])
        return v / v.sum()
    if method == "equal":
        return np.full(J, 1 / J)
    raise ValueError(f"Unknown method {method!r}.")


def kendall_w(ranks) -> dict:
    """Kendall's coefficient of concordance with the correction for ties.

    Parameters
    ----------
    ranks : array_like
        Raters by objects.

    Returns
    -------
    dict
        ``W``, ``statistic``, ``df`` and ``p_value``.
    """
    R = np.asarray(ranks, dtype=float)
    m, n = R.shape
    S = np.sum((R.sum(axis=0) - m * (n + 1) / 2) ** 2)
    ties = 0.0
    for row in R:
        _, t = np.unique(row, return_counts=True)
        ties += np.sum(t ** 3 - t)
    W = 12 * S / (m ** 2 * (n ** 3 - n) - m * ties)
    stat = m * (n - 1) * W
    return {"W": W, "statistic": stat, "df": n - 1, "p_value": chi2.sf(stat, n - 1)}


@dataclass
class CriterionWeights:
    """Group criterion weights with the individual weights and concordance."""

    weights: np.ndarray
    individual: np.ndarray
    mode: str
    anchor: float
    aggregation: str
    concordance: dict
    names: list

    def __repr__(self) -> str:
        w = " ".join(f"{n}={v:.4f}" for n, v in zip(self.names, self.weights))
        c = self.concordance
        return (f"CriterionWeights({self.mode}, {self.aggregation}): {w}; "
                f"Kendall's W = {c['W']:.3f}, p = {c['p_value']:.4g}")


def criterion_weights(criteria_ranks, mode: str = "blom", anchor=9, alpha: float = 3 / 8,
                      aggregation: str | None = None, names=None) -> CriterionWeights:
    """Group criterion weights from the criterion ranks of a panel.

    Interval-type modes are aggregated by the arithmetic mean; the geometric
    mode by the normalized geometric mean, which preserves the ratio structure.

    Parameters
    ----------
    criteria_ranks : array_like
        Experts by criteria.
    mode : str
        A method of :func:`rank_weights`.
    anchor : float or array_like
        Ratio of the best to the worst weight in the geometric mode: one value
        for the panel, or one value per expert, such as the best-to-worst
        comparison each expert states on the scale of the Best-Worst Method.
    alpha : float
    aggregation : {"arithmetic", "geometric"}, optional
    names : list of str, optional

    Returns
    -------
    CriterionWeights
    """
    R = np.asarray(criteria_ranks, dtype=float)
    a = np.atleast_1d(np.asarray(anchor, dtype=float))
    if a.size not in (1, R.shape[0]):
        raise ValueError("`anchor` needs one value for the panel or one value per expert.")
    a = np.broadcast_to(a, (R.shape[0],))
    W = np.vstack([rank_weights(row, mode, float(ak), alpha) for row, ak in zip(R, a)])
    anchor = float(a[0]) if np.all(a == a[0]) else a.copy()
    if aggregation is None:
        aggregation = "geometric" if mode == "geometric" else "arithmetic"
    if aggregation == "geometric":
        w = np.exp(np.log(W).mean(axis=0))
    elif aggregation == "arithmetic":
        w = W.mean(axis=0)
    else:
        raise ValueError("`aggregation` must be 'arithmetic' or 'geometric'.")
    w = w / w.sum()
    names = list(names) if names is not None else [f"C{k + 1}" for k in range(R.shape[1])]
    return CriterionWeights(w, W, mode, anchor, aggregation, kendall_w(R), names)


def _minmax(v, tp):
    if v.max() == v.min():
        return np.ones_like(v)
    if tp == "min":
        return (v.max() - v) / (v.max() - v.min())
    return (v - v.min()) / (v.max() - v.min())


def _cilos(x, types):
    k = x.shape[1]
    xc = x.copy()
    for j in range(k):
        if types[j] == "min":
            xc[:, j] = x[:, j].min() / x[:, j]
    r = xc / xc.sum(axis=0)
    a = r[np.argmax(r, axis=0), :]
    d = np.diag(a)
    p = (d[None, :] - a) / d[None, :]
    f = p.copy()
    np.fill_diagonal(f, -p.sum(axis=0) + np.diag(p))
    _, _, vt = np.linalg.svd(f)
    return np.abs(vt[-1])


def objective_weights(x, method: str = "entropy", types=None) -> np.ndarray:
    """Objective criterion weights of a crisp decision matrix.

    Parameters
    ----------
    x : array_like
        Blocks by criteria, positive entries.
    method : str
        ``"entropy"``, ``"critic"``, ``"merec"``, ``"cilos"``, ``"idocriw"``,
        ``"sd"``, ``"variance"``, ``"gini"``, ``"angle"`` or ``"equal"``.
    types : list of str, optional
        ``"max"`` or ``"min"`` for every criterion.

    Returns
    -------
    numpy.ndarray
    """
    x = np.asarray(x, dtype=float)
    n, k = x.shape
    types = list(types) if types is not None else ["max"] * k
    if np.any(x <= 0):
        raise ValueError("`x` must be positive.")
    if method == "equal":
        w = np.ones(k)
    elif method == "entropy":
        p = x / x.sum(axis=0)
        e = -np.sum(np.where(p > 0, p * np.log(p), 0), axis=0) / np.log(n)
        d = 1 - e
        w = np.ones(k) if np.all(d <= 0) else d
    elif method == "critic":
        r = np.column_stack([_minmax(x[:, j], types[j]) for j in range(k)])
        s = r.std(axis=0, ddof=1)
        with np.errstate(invalid="ignore", divide="ignore"):
            cm = np.corrcoef(r, rowvar=False)
        cm = np.nan_to_num(cm)
        w = s * (1 - cm).sum(axis=0)
    elif method == "merec":
        nij = np.column_stack([x[:, j].min() / x[:, j] if types[j] == "max" else x[:, j] / x[:, j].max()
                               for j in range(k)])
        a = np.abs(np.log(nij))
        s0 = np.log(1 + a.sum(axis=1) / k)
        w = np.array([np.sum(np.abs(np.log(1 + np.delete(a, j, axis=1).sum(axis=1) / k) - s0)) for j in range(k)])
    elif method == "cilos":
        w = _cilos(x, types)
    elif method == "idocriw":
        w = objective_weights(x, "entropy", types) * objective_weights(x, "cilos", types)
    elif method == "sd":
        w = x.std(axis=0, ddof=1)
    elif method == "variance":
        r = np.column_stack([_minmax(x[:, j], "max") for j in range(k)])
        w = r.var(axis=0, ddof=1)
    elif method == "gini":
        w = np.array([np.abs(np.subtract.outer(v, v)).sum() / (2 * len(v) ** 2 * v.mean()) for v in x.T])
    elif method == "angle":
        p = x / x.sum(axis=0)
        ref = np.full(n, 1 / n)
        cos = (p * ref[:, None]).sum(axis=0) / (np.sqrt((p ** 2).sum(axis=0)) * np.sqrt((ref ** 2).sum()))
        w = np.arccos(np.minimum(1, cos))
    else:
        raise ValueError(f"Unknown method {method!r}.")
    if w.sum() <= 0:
        w = np.ones(k)
    return w / w.sum()


def combine_weights(subjective, objective, method: str = "multiplicative") -> np.ndarray:
    """Combine subjective and objective weights by product or mean.

    Parameters
    ----------
    subjective, objective : array_like
    method : {"multiplicative", "average"}

    Returns
    -------
    numpy.ndarray
    """
    a = np.asarray(subjective, dtype=float)
    b = np.asarray(objective, dtype=float)
    if a.shape != b.shape:
        raise ValueError("Weight vectors differ in length.")
    w = a * b if method == "multiplicative" else (a + b) / 2
    return w / w.sum()
