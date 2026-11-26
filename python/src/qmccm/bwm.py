"""Vector Propagation into the Best-Worst Method."""

from __future__ import annotations

import numpy as np
from scipy.optimize import linprog

from .scores import blom_scores


def bwm_vectors(ranks, anchor: float = 9, map: str = "geometric", round: bool = False,
                alpha: float = 3 / 8, names=None) -> dict:
    """Best-Worst Method vectors propagated from a ranking.

    With Blom scores ``z`` and ``t_j = (z_B - z_j) / (z_B - z_W)``, the
    geometric map gives ``a_Bj = anchor ** t_j`` and
    ``a_jW = anchor ** (1 - t_j)``, which satisfy ``a_Bj * a_jW = anchor`` for
    every criterion; the linear map gives ``1 + (anchor - 1) * t_j`` and
    ``1 + (anchor - 1) * (1 - t_j)``.

    Parameters
    ----------
    ranks : array_like
        Ranks of the criteria, 1 for the most important.
    anchor : float
    map : {"geometric", "linear"}
    round : bool
        Round to integers of the comparison scale.
    alpha : float
    names : list of str, optional

    Returns
    -------
    dict
        ``best``, ``worst``, ``best_to_others``, ``others_to_worst``, ``names``.
    """
    z = blom_scores(ranks, alpha)
    names = list(names) if names is not None else [f"C{k + 1}" for k in range(len(z))]
    b = int(np.argmax(z))
    w = int(np.argmin(z))
    span = z[b] - z[w]
    if span < 1e-12:
        bo = np.ones(len(z))
        ow = np.ones(len(z))
    else:
        t = (z[b] - z) / span
        if map == "geometric":
            bo, ow = anchor ** t, anchor ** (1 - t)
        elif map == "linear":
            bo, ow = 1 + (anchor - 1) * t, 1 + (anchor - 1) * (1 - t)
        else:
            raise ValueError("`map` must be 'geometric' or 'linear'.")
    if round:
        bo = np.clip(np.round(bo), 1, anchor)
        ow = np.clip(np.round(ow), 1, anchor)
    return {"best": names[b], "worst": names[w], "best_to_others": bo, "others_to_worst": ow, "names": names}


def bwm_solve(best_to_others, others_to_worst, best: int, worst: int) -> dict:
    """Solve the linear Best-Worst Method of Rezaei (2016).

    Parameters
    ----------
    best_to_others, others_to_worst : array_like
    best, worst : int
        Positions of the best and the worst criterion.

    Returns
    -------
    dict
        ``weights`` and ``xi``.
    """
    bo = np.asarray(best_to_others, dtype=float)
    ow = np.asarray(others_to_worst, dtype=float)
    n = len(bo)
    rows = []
    for j in range(n):
        if j != best:
            v = np.zeros(n)
            v[best] += 1
            v[j] -= bo[j]
            rows.append(np.append(v, -1))
            rows.append(np.append(-v, -1))
        if j != worst:
            v = np.zeros(n)
            v[j] += 1
            v[worst] -= ow[j]
            rows.append(np.append(v, -1))
            rows.append(np.append(-v, -1))
    A = np.vstack(rows)
    c = np.zeros(n + 1)
    c[-1] = 1
    res = linprog(c, A_ub=A, b_ub=np.zeros(len(rows)), A_eq=np.append(np.ones(n), 0)[None, :], b_eq=[1],
                  bounds=[(0, None)] * (n + 1), method="highs")
    if not res.success:
        raise RuntimeError("The linear BWM has no solution.")
    return {"weights": res.x[:n], "xi": res.x[n]}


def bwm_consistency(best_to_others, others_to_worst, best: int, worst: int) -> dict:
    """Input-based consistency ratio of Liang, Brunelli and Rezaei (2020).

    Returns
    -------
    dict
        ``criterion`` ratios and the overall ``ratio``.
    """
    bo = np.asarray(best_to_others, dtype=float)
    ow = np.asarray(others_to_worst, dtype=float)
    abw = bo[worst]
    denom = abw ** 2 - abw if abw > 1 else 1.0
    cr = np.abs(bo * ow - abw) / denom
    return {"criterion": cr, "ratio": float(cr.max())}
