"""Fuzzy and hard clustering of respondents and partition agreement."""

from __future__ import annotations

from math import comb

import numpy as np
import pandas as pd


def membership_entropy(u) -> np.ndarray:
    """Normalized membership entropy ``-sum u log u / log k`` of every row."""
    u = np.asarray(u, dtype=float)
    with np.errstate(divide="ignore", invalid="ignore"):
        t = np.where(u > 0, u * np.log(u), 0.0)
    return -t.sum(axis=1) / np.log(u.shape[1])


def _fcm_run(x, u, m, max_iter, tol):
    it = 0
    while True:
        it += 1
        um = u ** m
        centers = (um.T @ x) / um.sum(axis=0)[:, None]
        d2 = ((x[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2)
        unew = np.zeros_like(u)
        zero = d2 < 1e-300
        for r in range(x.shape[0]):
            if zero[r].any():
                unew[r, zero[r]] = 1 / zero[r].sum()
            else:
                inv = d2[r] ** (-1 / (m - 1))
                unew[r] = inv / inv.sum()
        delta = np.abs(unew - u).max()
        u = unew
        if delta < tol or it >= max_iter:
            break
    um = u ** m
    centers = (um.T @ x) / um.sum(axis=0)[:, None]
    d2 = ((x[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2)
    return {"membership": u, "centers": centers, "objective": float((um * d2).sum()), "iterations": it}


def fuzzy_cmeans(x, k: int, m: float = 2.0, n_start: int = 50, max_iter: int = 1000, tol: float = 1e-9,
                 init=None, seed=None) -> dict:
    """Fuzzy c-means with several random starts; clusters numbered by size.

    Returns
    -------
    dict
        ``membership``, ``centers``, ``objective``, ``iterations``, ``cluster``,
        ``entropy``, ``partition_coefficient``.
    """
    x = np.asarray(x, dtype=float)
    n = x.shape[0]
    if m <= 1:
        raise ValueError("`m` must exceed 1.")
    rng = np.random.default_rng(seed)
    if init is not None:
        starts = [np.asarray(init, dtype=float)]
    else:
        starts = []
        for _ in range(n_start):
            u = rng.random((n, k))
            starts.append(u / u.sum(axis=1, keepdims=True))
    best = None
    for u in starts:
        fit = _fcm_run(x, u, m, max_iter, tol)
        if best is None or fit["objective"] < best["objective"] - 1e-12:
            best = fit
    u = best["membership"]
    hard = u.argmax(axis=1)
    size = np.bincount(hard, minlength=k)
    first = np.array([np.where(hard == c)[0].min() if (hard == c).any() else n + c for c in range(k)])
    order = np.lexsort((first, -size))
    u = u[:, order]
    labels = np.array([f"C{c + 1}" for c in range(k)])
    return {"membership": u, "centers": best["centers"][order], "objective": best["objective"],
            "iterations": best["iterations"], "cluster": labels[u.argmax(axis=1)],
            "entropy": membership_entropy(u), "partition_coefficient": float((u ** 2).sum(axis=1).mean()), "m": m}


def kmeans_clusters(x, k: int, n_start: int = 50, max_iter: int = 100, seed=None) -> np.ndarray:
    """Lloyd's k-means with k-means++ starts; clusters numbered by size."""
    x = np.asarray(x, dtype=float)
    n = x.shape[0]
    rng = np.random.default_rng(seed)
    best = None
    for _ in range(n_start):
        c = [x[rng.integers(n)]]
        for _ in range(1, k):
            d = np.min(((x[:, None, :] - np.array(c)[None]) ** 2).sum(axis=2), axis=1)
            c.append(x[rng.choice(n, p=d / d.sum())] if d.sum() > 0 else x[rng.integers(n)])
        c = np.array(c)
        for _ in range(max_iter):
            lab = (((x[:, None, :] - c[None]) ** 2).sum(axis=2)).argmin(axis=1)
            cn = np.array([x[lab == j].mean(axis=0) if (lab == j).any() else c[j] for j in range(k)])
            if np.allclose(cn, c):
                break
            c = cn
        ss = sum(((x[lab == j] - c[j]) ** 2).sum() for j in range(k))
        if best is None or ss < best[0] - 1e-12:
            best = (ss, lab)
    lab = best[1]
    size = np.bincount(lab, minlength=k)
    first = np.array([np.where(lab == j)[0].min() if (lab == j).any() else n + j for j in range(k)])
    order = np.lexsort((first, -size))
    rank = np.empty(k, dtype=int)
    rank[order] = np.arange(k)
    return np.array([f"K{rank[j] + 1}" for j in lab])


def _table(a, b):
    a = np.asarray(a, dtype=object)
    b = np.asarray(b, dtype=object)
    ok = np.array([x is not None and not (isinstance(x, float) and np.isnan(x)) for x in a]) & \
        np.array([x is not None and not (isinstance(x, float) and np.isnan(x)) for x in b])
    return pd.crosstab(pd.Series(a[ok].astype(str)), pd.Series(b[ok].astype(str))).to_numpy()


def adjusted_rand_index(a, b) -> float:
    """Adjusted Rand index of Hubert and Arabie (1985); missing labels are dropped."""
    tab = _table(a, b)
    n = tab.sum()
    if n < 2:
        return float("nan")
    sc = sum(comb(int(v), 2) for v in tab.ravel())
    ra = sum(comb(int(v), 2) for v in tab.sum(axis=1))
    cb = sum(comb(int(v), 2) for v in tab.sum(axis=0))
    expected = ra * cb / comb(int(n), 2)
    maxi = (ra + cb) / 2
    if abs(maxi - expected) < 1e-12:
        return 1.0 if abs(sc - expected) < 1e-12 else 0.0
    return float((sc - expected) / (maxi - expected))


def rand_index(a, b) -> float:
    """Rand index (Rand 1971); missing labels are dropped."""
    tab = _table(a, b)
    n = int(tab.sum())
    if n < 2:
        return float("nan")
    both = sum(comb(int(v), 2) for v in tab.ravel())
    sa = sum(comb(int(v), 2) for v in tab.sum(axis=1))
    sb = sum(comb(int(v), 2) for v in tab.sum(axis=0))
    return (comb(n, 2) + 2 * both - sa - sb) / comb(n, 2)
