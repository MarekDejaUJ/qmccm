"""Triangular fuzzy evaluations of blocks."""

from __future__ import annotations

import numpy as np


def likert_tfn(x, scale=(1, 7), spread: float = 1.0) -> np.ndarray:
    """Triangular fuzzy numbers ``(x - spread, x, x + spread)`` truncated at the scale.

    Parameters
    ----------
    x : array_like
    scale : tuple
    spread : float

    Returns
    -------
    numpy.ndarray
        The shape of ``x`` with a last axis of length three (l, m, u).
    """
    a = np.asarray(x, dtype=float)
    return np.stack([np.maximum(a - spread, scale[0]), a, np.minimum(a + spread, scale[1])], axis=-1)


def aggregate_tfn(tfn, method: str = "mean") -> np.ndarray:
    """Aggregate respondent fuzzy evaluations per block and criterion.

    ``"mean"`` averages every vertex over respondents (Chen 2000);
    ``"envelope"`` takes the minimum lower vertex, the geometric mean of the
    modal values and the maximum upper vertex.

    Parameters
    ----------
    tfn : numpy.ndarray
        Respondents by blocks by criteria by three.
    method : {"mean", "envelope"}

    Returns
    -------
    numpy.ndarray
        Blocks by criteria by three.
    """
    t = np.asarray(tfn, dtype=float)
    if t.ndim != 4:
        raise ValueError("`tfn` must have four dimensions.")
    out = np.full(t.shape[1:], np.nan)
    for b in range(t.shape[1]):
        for j in range(t.shape[2]):
            v = t[:, b, j, :]
            v = v[~np.isnan(v).any(axis=1)]
            if len(v) == 0:
                continue
            if method == "mean":
                out[b, j] = v.mean(axis=0)
            elif method == "envelope":
                out[b, j] = [v[:, 0].min(), np.exp(np.log(v[:, 1]).mean()), v[:, 2].max()]
            else:
                raise ValueError("`method` must be 'mean' or 'envelope'.")
    return out


def defuzzify(fm, method: str = "gmir") -> np.ndarray:
    """Defuzzify triangular fuzzy numbers on the last axis.

    ``"gmir"`` is the graded mean integration representation
    ``(l + 4m + u) / 6``; ``"centroid"`` is ``(l + m + u) / 3``.
    """
    w = np.array([1, 4, 1]) / 6 if method == "gmir" else np.array([1, 1, 1]) / 3
    return np.asarray(fm, dtype=float) @ w


def fuzzy_matrix(experts, aggregation: str = "mean", spread: float = 1.0, subset=None) -> np.ndarray:
    """Fuzzy decision matrix of an expert panel.

    Parameters
    ----------
    experts : ExpertData
    aggregation : {"mean", "envelope"}
    spread : float
    subset : array_like, optional
        Indices of the experts to use.

    Returns
    -------
    numpy.ndarray
        Blocks by criteria by three.
    """
    r = experts.ratings if subset is None else experts.ratings[np.asarray(subset)]
    return aggregate_tfn(likert_tfn(r, experts.design.scale, spread), aggregation)
