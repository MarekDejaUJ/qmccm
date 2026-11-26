"""Blom normal scores of rankings and ratings."""

from __future__ import annotations

import numpy as np
from scipy.stats import norm, rankdata


def blom_scores(ranks, alpha: float = 3 / 8) -> np.ndarray:
    """Blom normal scores of a ranking.

    The object at ascending position ``i`` of ``n`` receives
    ``norm.ppf((i - alpha) / (n + 1 - 2 * alpha))``; with ``alpha = 3/8`` this
    is Blom's approximation to the expected ``i``-th normal order statistic.
    Tied objects, given as average ranks, receive the mean score of the
    positions their tie occupies.

    Parameters
    ----------
    ranks : array_like
        Ranks with 1 for the highest priority; ties as average ranks; ``nan``
        for missing objects.
    alpha : float
        Plotting-position constant (3/8 Blom, 0 van der Waerden, 1/3 Tukey,
        1/2 rankit).

    Returns
    -------
    numpy.ndarray
        Scores that increase with priority.
    """
    r = np.asarray(ranks, dtype=float)
    out = np.full(r.shape, np.nan)
    ok = ~np.isnan(r)
    n = int(ok.sum())
    if n == 0:
        return out
    rv = r[ok]
    if abs(rv.sum() - n * (n + 1) / 2) > 1e-8 or np.any((rv < 1) | (rv > n)):
        raise ValueError(f"`ranks` is not a ranking of {n} objects with average ranks for ties.")
    pos = n + 1 - rv
    z = np.empty(n)
    for v in np.unique(pos):
        idx = np.where(np.abs(pos - v) < 1e-9)[0]
        t = len(idx)
        occupied = v - (t - 1) / 2 + np.arange(t)
        if np.any(np.abs(occupied - np.round(occupied)) > 1e-8):
            raise ValueError("`ranks` holds an average rank that no tie block can produce.")
        z[idx] = np.mean(norm.ppf((np.round(occupied) - alpha) / (n + 1 - 2 * alpha)))
    out[ok] = z
    return out


def ratings_to_ranks(ratings, blocks=None) -> np.ndarray:
    """Ranks of ratings, 1 for the highest rating, average ranks for ties.

    Parameters
    ----------
    ratings : array_like
        Respondents by items.
    blocks : array_like, optional
        Block of every column; ranks are computed within blocks when given.

    Returns
    -------
    numpy.ndarray
    """
    x = np.asarray(ratings, dtype=float)
    groups = np.repeat("all", x.shape[1]) if blocks is None else np.asarray(blocks)
    out = np.full(x.shape, np.nan)
    for b in dict.fromkeys(groups):
        idx = np.where(groups == b)[0]
        for r in range(x.shape[0]):
            v = x[r, idx]
            ok = ~np.isnan(v)
            rr = np.full(len(idx), np.nan)
            rr[ok] = rankdata(-v[ok], method="average")
            out[r, idx] = rr
    return out


def normal_scores(rankings, blocks=None, alpha: float = 3 / 8) -> np.ndarray:
    """Blom scores of every row of a ranking matrix, within blocks or globally.

    Parameters
    ----------
    rankings : array_like
        Respondents by items.
    blocks : array_like, optional
    alpha : float

    Returns
    -------
    numpy.ndarray
    """
    x = np.asarray(rankings, dtype=float)
    groups = np.repeat("all", x.shape[1]) if blocks is None else np.asarray(blocks)
    out = np.full(x.shape, np.nan)
    for b in dict.fromkeys(groups):
        idx = np.where(groups == b)[0]
        for r in range(x.shape[0]):
            out[r, idx] = blom_scores(x[r, idx], alpha)
    return out


def track_scores(data, scope: str = "global", alpha: float = 3 / 8) -> np.ndarray:
    """Normal scores of an expert panel or a stakeholder sample.

    Expert rankings are scored within blocks. Stakeholder ratings are ranked
    across all items (``scope="global"``) or within blocks (``scope="block"``)
    and then scored.

    Parameters
    ----------
    data : ExpertData or StakeholderData
    scope : {"global", "block"}
    alpha : float

    Returns
    -------
    numpy.ndarray
    """
    from .design import ExpertData, StakeholderData

    blocks = data.design.item_blocks
    if isinstance(data, ExpertData):
        return normal_scores(data.rankings, blocks, alpha)
    if not isinstance(data, StakeholderData):
        raise TypeError("Unsupported object.")
    if scope not in ("global", "block"):
        raise ValueError("`scope` must be 'global' or 'block'.")
    grp = None if scope == "global" else blocks
    return normal_scores(ratings_to_ranks(data.ratings, grp), grp, alpha)
