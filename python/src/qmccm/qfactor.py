"""Q-factor analysis with parallel analysis, flagging and distinguishing items."""

from __future__ import annotations

from dataclasses import dataclass, field
from itertools import combinations

import numpy as np
import pandas as pd
from scipy.stats import rankdata

from .scores import blom_scores


def varimax(x, normalize: bool = True, eps: float = 1e-10, max_iter: int = 1000) -> np.ndarray:
    """Varimax rotation with Kaiser normalisation, as in ``stats::varimax`` of R."""
    x = np.asarray(x, dtype=float)
    nc = x.shape[1]
    if nc < 2:
        return x
    sc = np.sqrt((x ** 2).sum(axis=1)) if normalize else np.ones(x.shape[0])
    xn = x / sc[:, None]
    p = xn.shape[0]
    TT = np.eye(nc)
    d = 0.0
    for _ in range(max_iter):
        z = xn @ TT
        B = xn.T @ (z ** 3 - z @ np.diag((z ** 2).sum(axis=0)) / p)
        u, s, vt = np.linalg.svd(B)
        TT = u @ vt
        dpast = d
        d = s.sum()
        if d < dpast * (1 + eps):
            break
    return (xn @ TT) * sc[:, None]


@dataclass
class QFactor:
    """Result of :func:`q_factor`."""

    values: np.ndarray
    threshold: np.ndarray
    nfactors: int
    kaiser: int
    loadings: pd.DataFrame
    communality: np.ndarray
    flags: pd.DataFrame
    assignment: np.ndarray
    n_defining: np.ndarray
    zscores: pd.DataFrame
    arrays: pd.DataFrame | None
    reliability: np.ndarray
    se: np.ndarray
    sed: np.ndarray
    items: pd.DataFrame
    explained: np.ndarray

    def __repr__(self) -> str:
        return (f"QFactor({self.nfactors} factor(s); Kaiser {self.kaiser}; defining "
                f"{', '.join(f'F{k + 1}={n}' for k, n in enumerate(self.n_defining))}; "
                f"consensus items {(self.items['category'] == 'consensus').sum()})")


def _parallel(z, blocks, n_parallel, quantile, rng):
    n = z.shape[0]
    groups = np.repeat(0, z.shape[1]) if blocks is None else np.asarray(blocks)
    idx = [np.where(groups == g)[0] for g in dict.fromkeys(groups)]
    sims = np.empty((n_parallel, n))
    for s in range(n_parallel):
        zp = z.copy()
        for r in range(n):
            for g in idx:
                zp[r, g] = z[r, g][rng.permutation(len(g))]
        sims[s] = np.sort(np.linalg.eigvalsh(np.corrcoef(zp)))[::-1]
    return np.quantile(sims, quantile, axis=0)


def _distinguishing(zsc, sed, names):
    ok = [k for k in range(zsc.shape[1]) if not np.isnan(zsc[:, k]).any()]
    out = pd.DataFrame({"item": names, "category": ""})
    if len(ok) < 2:
        return out
    pairs = list(combinations(ok, 2))
    sig = np.column_stack([np.abs(zsc[:, a] - zsc[:, b]) > 1.96 * sed[a, b] for a, b in pairs])
    cat = np.where(sig.sum(axis=1) == 0, "consensus", "").astype(object)
    for k in ok:
        cols = [i for i, pr in enumerate(pairs) if k in pr]
        dist = sig[:, cols].sum(axis=1) == len(cols)
        if len(ok) == 2:
            cat[dist] = "distinguishing"
        else:
            cat[dist & (cat == "")] = f"distinguishing F{k + 1}"
    out["category"] = cat
    out["max_difference"] = zsc[:, ok].max(axis=1) - zsc[:, ok].min(axis=1)
    for i, (a, b) in enumerate(pairs):
        out[f"F{a + 1}_F{b + 1}"] = sig[:, i]
    return out


def q_factor(z, nfactors=None, blocks=None, rotation: str = "varimax", n_parallel: int = 500,
             quantile: float = 0.95, seed=None, items=None, respondents=None) -> QFactor:
    """Q-factor analysis of respondents.

    By-person correlations over items, principal components, varimax rotation
    and Brown's flagging rule (squared loading above the sum of the other
    squared loadings and absolute loading above ``1.96 / sqrt(m)``). Factor
    scores weight the flagged profiles by ``l / (1 - l^2)`` and are
    standardised. The number of factors follows a parallel analysis that
    permutes every respondent's scores within blocks. Distinguishing and
    consensus items use the standard error of differences of Brown (1980).

    Parameters
    ----------
    z : array_like
        Respondents by items.
    nfactors : int, optional
    blocks : array_like, optional
    rotation : {"varimax", "none"}
    n_parallel : int
    quantile : float
    seed : int, optional
    items, respondents : list of str, optional

    Returns
    -------
    QFactor
    """
    z = np.asarray(z, dtype=float)
    n, m = z.shape
    if n < 3:
        raise ValueError("Q-factor analysis needs at least three respondents.")
    items = list(items) if items is not None else [f"I{k + 1}" for k in range(m)]
    respondents = list(respondents) if respondents is not None else [f"R{k + 1}" for k in range(n)]
    R = np.corrcoef(z)
    vals, vecs = np.linalg.eigh(R)
    order = np.argsort(vals)[::-1]
    vals, vecs = vals[order], vecs[:, order]
    rng = np.random.default_rng(seed)
    threshold = _parallel(z, blocks, n_parallel, quantile, rng) if n_parallel > 0 else np.full(n, np.nan)
    if nfactors is None:
        above = vals > threshold
        nfactors = int(np.max(np.where(np.cumprod(above) == 1)[0]) + 1) if above[0] else 1
    nfactors = max(1, min(int(nfactors), n - 1))
    L = vecs[:, :nfactors] * np.sqrt(vals[:nfactors])
    if rotation == "varimax" and nfactors > 1:
        L = varimax(L)
    sg = np.sign(L.sum(axis=0))
    sg[sg == 0] = 1
    L = L * sg
    L = L[:, np.argsort(-(L ** 2).sum(axis=0), kind="stable")]
    fn = [f"F{k + 1}" for k in range(nfactors)]
    h2 = (L ** 2).sum(axis=1)
    crit = 1.96 / np.sqrt(m)
    flags = (L ** 2 > h2[:, None] - L ** 2) & (np.abs(L) > crit)
    assignment = np.array([fn[int(np.where(f)[0][0])] if f.sum() == 1 else None for f in flags], dtype=object)
    zsc = np.full((m, nfactors), np.nan)
    for k in range(nfactors):
        idx = np.where(flags[:, k])[0]
        if len(idx) == 0:
            continue
        wts = L[idx, k] / (1 - L[idx, k] ** 2)
        s = (z[idx] * wts[:, None]).sum(axis=0)
        zsc[:, k] = (s - s.mean()) / s.std(ddof=1)
    nk = flags.sum(axis=0)
    rel = 0.8 * nk / (1 + (nk - 1) * 0.8)
    se = np.sqrt(1 - rel)
    sed = np.sqrt(se[:, None] ** 2 + se[None, :] ** 2)
    arrays = None
    if blocks is not None:
        blk = np.asarray(blocks)
        arr = np.full((m, nfactors), np.nan)
        for k in range(nfactors):
            if np.isnan(zsc[:, k]).any():
                continue
            for b in dict.fromkeys(blk):
                idx = np.where(blk == b)[0]
                arr[idx, k] = blom_scores(rankdata(-zsc[idx, k], method="average"))
        arrays = pd.DataFrame(arr, index=items, columns=fn)
    return QFactor(vals, threshold, nfactors, int((vals > 1).sum()), pd.DataFrame(L, index=respondents, columns=fn),
                   h2, pd.DataFrame(flags, index=respondents, columns=fn), assignment, nk,
                   pd.DataFrame(zsc, index=items, columns=fn), arrays, rel, se, sed,
                   _distinguishing(zsc, sed, items), 100 * (L ** 2).sum(axis=0) / n)
