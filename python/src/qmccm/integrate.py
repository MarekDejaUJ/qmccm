"""Integration of demand and strategy, forced distributions and tiers."""

from __future__ import annotations

import numpy as np
import pandas as pd
from scipy.stats import norm, rankdata

_PRESETS = {
    "sym7_32": {-3: 2, -2: 4, -1: 6, 0: 8, 1: 6, 2: 4, 3: 2},
    "sym5_32": {-2: 4, -1: 8, 0: 8, 1: 8, 2: 4},
    "sym9_32": {-4: 1, -3: 2, -2: 4, -1: 6, 0: 6, 1: 6, 2: 4, 3: 2, 4: 1},
    "asym5_32": {-2: 3, -1: 6, 0: 10, 1: 8, 2: 5},
    "funnel_32": {-2: 10, -1: 8, 0: 6, 1: 4, 2: 4},
}


def item_position(z) -> np.ndarray:
    """Probability-scale position ``Phi(mean z)`` of every item, in (0, 1)."""
    return norm.cdf(np.nanmean(np.asarray(z, dtype=float), axis=0))


def integrate_priorities(demand, block_weight: dict, item_block, expert=None, operator: str = "multiplicative",
                         alpha: float = 0.5, items=None) -> pd.DataFrame:
    """Combine demand positions with block weights.

    ``"multiplicative"``: ``S = D * W`` (or ``D * E * W``); ``"geometric"``:
    ``D ** alpha * (W / max W) ** (1 - alpha)``; ``"additive"``:
    ``alpha * D + (1 - alpha) * W / max W``.

    Parameters
    ----------
    demand : array_like
        Demand positions in (0, 1).
    block_weight : dict
        Block identifier to weight.
    item_block : array_like
        Block of every item.
    expert : array_like, optional
        Expert positions in (0, 1).
    operator : str
    alpha : float
    items : list of str, optional

    Returns
    -------
    pandas.DataFrame
    """
    d = np.asarray(demand, dtype=float)
    blk = np.asarray(item_block)
    if len(blk) != len(d):
        raise ValueError("`item_block` needs one entry per item.")
    wb = np.array([block_weight[b] for b in blk], dtype=float)
    wr = wb / max(block_weight.values())
    e = None if expert is None else np.asarray(expert, dtype=float)
    if operator == "multiplicative":
        s = d * wb if e is None else d * e * wb
    elif operator == "geometric":
        s = d ** alpha * wr ** (1 - alpha) if e is None else d ** alpha * (wr * e) ** ((1 - alpha) / 2)
    elif operator == "additive":
        s = alpha * d + (1 - alpha) * wr if e is None else alpha * d + (1 - alpha) * (wr + e) / 2
    else:
        raise ValueError(f"Unknown operator {operator!r}.")
    items = list(items) if items is not None else [f"I{k + 1}" for k in range(len(d))]
    return pd.DataFrame({"item": items, "block": blk, "demand": d,
                         "expert": np.nan if e is None else e, "block_weight": wb, "score": s,
                         "rank": rankdata(-s, method="ordinal").astype(int)})


def qsort_preset(name: str) -> dict:
    """Tier sizes of a registered forced distribution."""
    if name not in _PRESETS:
        raise ValueError(f"Unknown distribution {name!r}. Available: {', '.join(sorted(_PRESETS))}")
    return dict(_PRESETS[name])


def qsort_presets() -> list:
    """Names of the registered forced distributions."""
    return sorted(_PRESETS)


def register_qsort_preset(name: str, counts: dict) -> dict:
    """Register a forced distribution given as ``{tier_level: size}``."""
    _PRESETS[name] = {int(k): int(v) for k, v in counts.items()}
    return dict(_PRESETS[name])


def assign_tiers(scores, counts: dict) -> np.ndarray:
    """Fill the tiers from the highest level down; ties keep the item order."""
    s = np.asarray(scores, dtype=float)
    if sum(counts.values()) != len(s):
        raise ValueError(f"The distribution holds {sum(counts.values())} items but `scores` has {len(s)}.")
    levels = sorted(counts, reverse=True)
    order = np.lexsort((np.arange(len(s)), -s))
    tiers = np.empty(len(s), dtype=int)
    tiers[order] = np.repeat(levels, [counts[l] for l in levels])
    return tiers


def is_symmetric_preset(counts: dict) -> bool:
    """True when the tier sizes read the same from both ends around zero."""
    levels = sorted(counts)
    sizes = [counts[l] for l in levels]
    return sizes == sizes[::-1] and levels == [-l for l in reversed(levels)]
