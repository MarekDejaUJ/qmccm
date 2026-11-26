"""Scale-anchored fuzzy MCDA scores of blocks and block weights."""

from __future__ import annotations

import numpy as np
import pandas as pd
from scipy.stats import rankdata, spearmanr

from .fuzzy import defuzzify


def _check(fm, weights):
    fm = np.asarray(fm, dtype=float)
    if fm.ndim != 3 or fm.shape[2] != 3:
        raise ValueError("`fm` must be blocks x criteria x 3.")
    if len(weights) != fm.shape[1]:
        raise ValueError("`weights` needs one value per criterion.")
    if np.isnan(fm).any():
        raise ValueError("`fm` contains missing values.")
    return fm


def _names(blocks, n):
    return list(blocks) if blocks is not None else [f"B{k + 1}" for k in range(n)]


def fuzzy_topsis(fm, weights, types=None, reference: str = "scale", scale=(1, 7), blocks=None) -> pd.DataFrame:
    """Fuzzy TOPSIS closeness coefficients with vertex distances (Chen 2000).

    With ``reference="scale"`` the ideal and anti-ideal are the scale bounds,
    so the coefficient of a block does not depend on the other blocks.

    Returns
    -------
    pandas.DataFrame
        ``block``, ``d_pos``, ``d_neg``, ``score``, ``rank``.
    """
    fm = _check(fm, weights)
    B, J, _ = fm.shape
    types = list(types) if types is not None else ["max"] * J
    w = np.asarray(weights, dtype=float)
    w = w / w.sum()
    lo, hi = scale
    nrm = np.empty_like(fm)
    for j in range(J):
        x = fm[:, j, :]
        if types[j] == "max":
            cs = hi if reference == "scale" else x[:, 2].max()
            nrm[:, j, :] = x / cs
        else:
            am = lo if reference == "scale" else x[:, 0].min()
            nrm[:, j, :] = np.column_stack([am / x[:, 2], am / x[:, 1], am / x[:, 0]])
    v = nrm * w[None, :, None]
    dpos = np.zeros(B)
    dneg = np.zeros(B)
    for j in range(J):
        vj = v[:, j, :]
        if reference == "scale":
            ap = np.full(3, w[j])
            an = np.full(3, w[j] * lo / hi)
        else:
            ap = vj.max(axis=0)
            an = vj.min(axis=0)
        dpos += np.sqrt(((vj - ap) ** 2).mean(axis=1))
        dneg += np.sqrt(((vj - an) ** 2).mean(axis=1))
    with np.errstate(invalid="ignore", divide="ignore"):
        cc = np.where(dpos + dneg > 0, dneg / (dpos + dneg), 0.5)
    return pd.DataFrame({"block": _names(blocks, B), "d_pos": dpos, "d_neg": dneg, "score": cc,
                         "rank": rankdata(-cc, method="min").astype(int)})


def fuzzy_vikor(fm, weights, types=None, v: float = 0.5, reference: str = "scale", scale=(1, 7),
                blocks=None) -> pd.DataFrame:
    """Fuzzy VIKOR with fuzzy differences to the ideal (Opricovic 2011).

    With ``reference="scale"``, ``Q = v S + (1 - v) R / max(w)`` uses the
    theoretical ranges of ``S`` and ``R``. The score is ``1 - Q``.
    """
    fm = _check(fm, weights)
    B, J, _ = fm.shape
    types = list(types) if types is not None else ["max"] * J
    w = np.asarray(weights, dtype=float)
    w = w / w.sum()
    lo, hi = scale
    sw = np.zeros((B, 3))
    rw = np.zeros((B, 3))
    for j in range(J):
        x = fm[:, j, :]
        if reference == "scale":
            best = np.full(3, hi if types[j] == "max" else lo)
            worst = np.full(3, lo if types[j] == "max" else hi)
        else:
            mx = x.max(axis=0)
            mn = x.min(axis=0)
            best = mx if types[j] == "max" else mn
            worst = mn if types[j] == "max" else mx
        if types[j] == "max":
            den = best[2] - worst[0]
            d = np.column_stack([best[0] - x[:, 2], best[1] - x[:, 1], best[2] - x[:, 0]])
        else:
            den = worst[2] - best[0]
            d = np.column_stack([x[:, 0] - best[2], x[:, 1] - best[1], x[:, 2] - best[0]])
        d = d / den if np.isfinite(den) and den > 0 else np.zeros_like(d)
        sw += w[j] * d
        rw = np.maximum(rw, w[j] * d)
    g = np.array([1, 4, 1]) / 6
    S = sw @ g
    R = rw @ g
    if reference == "scale":
        Q = v * S + (1 - v) * R / w.max()
    else:
        ds = S.max() - S.min()
        dr = R.max() - R.min()
        Q = v * ((S - S.min()) / ds if ds > 0 else 0) + (1 - v) * ((R - R.min()) / dr if dr > 0 else 0)
    Q = np.clip(Q, 0, 1)
    return pd.DataFrame({"block": _names(blocks, B), "S": S, "R": R, "Q": Q, "score": 1 - Q,
                         "rank": rankdata(Q, method="min").astype(int)})


def fuzzy_waspas(fm, weights, types=None, lam: float = 0.5, reference: str = "scale", scale=(1, 7),
                 blocks=None) -> pd.DataFrame:
    """Fuzzy WASPAS on the defuzzified matrix (Chakraborty and Zavadskas 2014)."""
    fm = _check(fm, weights)
    B, J, _ = fm.shape
    types = list(types) if types is not None else ["max"] * J
    w = np.asarray(weights, dtype=float)
    w = w / w.sum()
    x = defuzzify(fm)
    nx = np.empty_like(x)
    for j in range(J):
        if types[j] == "max":
            nx[:, j] = x[:, j] / (scale[1] if reference == "scale" else x[:, j].max())
        else:
            nx[:, j] = (scale[0] if reference == "scale" else x[:, j].min()) / x[:, j]
    wsm = nx @ w
    wpm = np.exp(np.log(nx) @ w)
    q = lam * wsm + (1 - lam) * wpm
    return pd.DataFrame({"block": _names(blocks, B), "wsm": wsm, "wpm": wpm, "score": q,
                         "rank": rankdata(-q, method="min").astype(int)})


def _preference(x, kind, q, p, s):
    if kind == "usual":
        return (x > 0).astype(float)
    if kind == "u-shape":
        return (x > q).astype(float)
    if kind == "v-shape":
        return np.where(x > p, 1.0, np.where(x <= 0, 0.0, x / p))
    if kind == "level":
        return np.where(x > p, 1.0, np.where(x > q, 0.5, 0.0))
    if kind == "linear":
        return np.where(x > p, 1.0, np.where(x <= q, 0.0, (x - q) / (p - q)))
    if kind == "gaussian":
        return np.where(x <= 0, 0.0, 1 - np.exp(-(x ** 2) / (2 * s ** 2)))
    raise ValueError(f"Unknown preference function {kind!r}.")


def _neat(d, kind, q, p, s):
    P = [_preference(x, kind, q, p, s) for x in d]
    d1, d2, d3, d4 = d
    lower = 0.0 if kind in ("usual", "v-shape", "gaussian") else q
    upper = {"usual": 0.0, "u-shape": q, "gaussian": None}.get(kind, p)
    with np.errstate(invalid="ignore", divide="ignore"):
        m2 = (d1 < lower) & (lower < d2) & ((lower - d1) / (d2 - d1) > 0.5)
        P[1] = np.where(m2, 0.0, P[1])
        if upper is not None:
            m3 = (d3 < upper) & (upper < d4) & ((upper - d4) / (d3 - d4) > 0.5)
            P[2] = np.where(m3, 1.0, P[2])
    return P


def fuzzy_promethee(fm, weights, types=None, pref: str = "v-shape", q: float = 0.0, p=None, s=None,
                    scale=(1, 7), blocks=None) -> pd.DataFrame:
    """NEAT fuzzy PROMETHEE II net flows (Ziemba 2018) with thresholds in scale units.

    The default V-shape function reaches full preference at one third of the
    scale range. The score is ``(1 + net flow) / 2``.
    """
    fm = _check(fm, weights)
    B, J, _ = fm.shape
    if B < 2:
        raise ValueError("PROMETHEE needs at least two blocks.")
    types = list(types) if types is not None else ["max"] * J
    p = (scale[1] - scale[0]) / 3 if p is None else p
    s = p / 2 if s is None else s
    pref = list(np.broadcast_to(np.asarray(pref, dtype=object), J))
    q = np.broadcast_to(np.asarray(q, dtype=float), J)
    p = np.broadcast_to(np.asarray(p, dtype=float), J)
    s = np.broadcast_to(np.asarray(s, dtype=float), J)
    w = np.asarray(weights, dtype=float)
    w = w / w.sum()
    pi = np.zeros((B, B, 4))
    for j in range(J):
        l, m, u = fm[:, j, 0], fm[:, j, 1], fm[:, j, 2]
        if types[j] == "max":
            d = [np.subtract.outer(l, u), np.subtract.outer(m, m), np.subtract.outer(m, m), np.subtract.outer(u, l)]
        else:
            d = [-np.subtract.outer(u, l), -np.subtract.outer(m, m), -np.subtract.outer(m, m), -np.subtract.outer(l, u)]
        pr = _neat(d, pref[j], q[j], p[j], s[j])
        for k in range(4):
            pi[:, :, k] += w[j] * pr[k]
    for k in range(4):
        np.fill_diagonal(pi[:, :, k], 0)
    fplus = pi.sum(axis=(1, 2)) / (4 * (B - 1))
    fminus = pi.sum(axis=(0, 2)) / (4 * (B - 1))
    net = fplus - fminus
    return pd.DataFrame({"block": _names(blocks, B), "phi_plus": fplus, "phi_minus": fminus, "phi_net": net,
                         "score": (1 + net) / 2, "rank": rankdata(-net, method="min").astype(int)})


def block_weights(score, method: str = "proportional") -> np.ndarray:
    """Block weights proportional to the scores, or shifted by the smallest score."""
    s = np.asarray(score, dtype=float)
    if method == "proportional":
        return s / s.sum()
    if method == "shift":
        t = s - s.min() + 0.01
        return t / t.sum()
    raise ValueError("`method` must be 'proportional' or 'shift'.")


def mcdm_scores(fm, weights, types=None, methods=("topsis", "vikor", "promethee", "waspas"), reference="scale",
                scale=(1, 7), vikor_v=0.5, waspas_lambda=0.5, promethee=None, normalization="proportional",
                blocks=None) -> dict:
    """Scores, block weights, ranks and agreement of several methods.

    Returns
    -------
    dict
        ``results``, and the DataFrames ``score``, ``weight``, ``rank`` and
        ``agreement``.
    """
    promethee = promethee or {}
    fm = np.asarray(fm, dtype=float)
    blocks = _names(blocks, fm.shape[0])
    res = {}
    for m in methods:
        if m == "topsis":
            res[m] = fuzzy_topsis(fm, weights, types, reference, scale, blocks)
        elif m == "vikor":
            res[m] = fuzzy_vikor(fm, weights, types, vikor_v, reference, scale, blocks)
        elif m == "waspas":
            res[m] = fuzzy_waspas(fm, weights, types, waspas_lambda, reference, scale, blocks)
        elif m == "promethee":
            res[m] = fuzzy_promethee(fm, weights, types, scale=scale, blocks=blocks, **promethee)
        else:
            raise ValueError(f"Unknown method {m!r}.")
    score = pd.DataFrame({m: res[m]["score"].to_numpy() for m in methods}, index=blocks)
    weight = score.apply(lambda c: block_weights(c.to_numpy(), normalization), result_type="broadcast")
    rank = score.apply(lambda c: rankdata(-c.to_numpy(), method="average"), result_type="broadcast")
    agreement = rank.corr(method="spearman") if len(methods) > 1 else None
    return {"results": res, "score": score, "weight": weight, "rank": rank, "agreement": agreement,
            "reference": reference, "normalization": normalization}
