"""Data-generating process of the Q-MCCM demonstration study."""

from __future__ import annotations

import numpy as np

from .design import ExpertData, demo_design, expert_data, stakeholder_data

_ITEM = {
    "P1": [4, 4, 5, 4, 5, 5, 6, 6, 5, 6, 7, 6, 4, 4, 5, 5, 5, 5, 5, 5, 6, 6, 6, 5, 6, 6, 6, 7, 6, 5, 6, 5],
    "P2": [5, 5, 4, 3, 4, 5, 5, 5, 5, 4, 5, 4, 6, 7, 6, 7, 4, 4, 7, 7, 6, 6, 5, 7, 3, 3, 3, 4, 4, 4, 5, 5],
    "P3": [4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 5, 5, 5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 6, 7, 6, 7, 7, 7, 6, 6, 6],
}
_RATING = {
    "P1": [4, 3, 3, 5, 5, 4, 7, 5, 5, 6, 5, 6, 5, 4, 4, 5, 4, 5, 5, 5, 5, 6, 4, 6, 6, 4, 6, 5, 3, 5],
    "P2": [5, 3, 2, 4, 6, 5, 5, 4, 4, 5, 5, 6, 7, 5, 4, 5, 5, 7, 7, 6, 5, 6, 4, 7, 3, 3, 6, 4, 3, 3],
    "P3": [4, 4, 2, 5, 6, 4, 5, 5, 4, 6, 5, 5, 5, 4, 4, 4, 4, 5, 7, 6, 5, 7, 4, 6, 7, 5, 6, 6, 3, 6],
}
_DEMAND = {
    "Novice": [7, 6, 6, 5, 6, 5, 6, 6, 6, 5, 5, 5, 4, 4, 3, 4, 3, 3, 4, 4, 3, 3, 3, 3, 3, 3, 2, 3, 2, 2, 3, 3],
    "Intermediate": [4, 5, 5, 4, 5, 5, 5, 5, 5, 5, 6, 5, 5, 5, 5, 5, 4, 4, 6, 6, 5, 5, 5, 5, 4, 4, 4, 5, 5, 4, 5, 5],
    "Advanced": [3, 3, 3, 3, 3, 4, 3, 3, 4, 5, 5, 4, 5, 4, 5, 5, 6, 6, 6, 5, 6, 6, 6, 5, 7, 6, 7, 7, 7, 6, 6, 6],
}


def simulate_experts(n=None, separation: float = 1.0, rating_separation: float = 1.0, sd_person: float = 0.4,
                     sd_block: float = 0.6, sd_item: float = 0.5, sd_noise: float = 0.7, sd_rating: float = 0.9,
                     sd_criteria: float = 0.25, design=None, item_baseline=None, rating_baseline=None,
                     seed=None) -> ExpertData:
    """Simulate an expert panel from the hierarchical latent-utility model.

    ``u_ij = s * (mu_p(i)j - mid) + alpha_i + beta_i,b(j) + gamma_j + eps_ij``
    with item displacements ``gamma`` shared by the panel. Within-block
    rankings, global rankings, criterion ranks and block ratings follow the
    model of the R package; the random streams of the two languages differ.

    Parameters
    ----------
    n : dict, optional
        Experts per archetype, default ``{"P1": 5, "P2": 5, "P3": 5}``.
    separation, rating_separation : float
    sd_person, sd_block, sd_item, sd_noise, sd_rating, sd_criteria : float
    design : Design, optional
    item_baseline : dict, optional
        Archetype to item baseline vector.
    rating_baseline : dict, optional
        Archetype to blocks-by-criteria baseline matrix.
    seed : int, optional

    Returns
    -------
    ExpertData
    """
    n = n or {"P1": 5, "P2": 5, "P3": 5}
    design = design or demo_design()
    ib = item_baseline or {k: np.asarray(v, dtype=float) for k, v in _ITEM.items()}
    rb = rating_baseline or {k: np.asarray(v, dtype=float).reshape(5, 6) for k, v in _RATING.items()}
    rng = np.random.default_rng(seed)
    blocks = design.item_blocks
    bids = design.block_ids
    lo, hi = design.scale
    mid = (lo + hi) / 2
    prof = rng.permutation(np.repeat(list(n), list(n.values())))
    N, m, J = len(prof), len(blocks), len(design.criterion_ids)
    gamma = rng.normal(0, sd_item, m)
    U = np.empty((N, m))
    CR = np.empty((N, J))
    RT = np.empty((N, len(bids), J))
    bpos = np.array([bids.index(b) for b in blocks])
    for i, p in enumerate(prof):
        bshift = rng.normal(0, sd_block, len(bids))
        U[i] = separation * (ib[p] - mid) + rng.normal(0, sd_person) + bshift[bpos] + gamma + rng.normal(0, sd_noise, m)
        cu = rb[p].mean(axis=0) + rng.normal(0, sd_criteria, J)
        CR[i] = np.argsort(np.argsort(-cu, kind="stable"), kind="stable") + 1
        mu = mid + rating_separation * (rb[p] - mid)
        RT[i] = np.clip(np.round(mu + rng.normal(0, sd_rating, mu.shape)), lo, hi)
    RK = np.empty_like(U)
    for b in bids:
        idx = np.where(blocks == b)[0]
        RK[:, idx] = np.argsort(np.argsort(-U[:, idx], axis=1, kind="stable"), axis=1, kind="stable") + 1
    GR = np.argsort(np.argsort(-U, axis=1, kind="stable"), axis=1, kind="stable") + 1
    out = expert_data(RK, CR, RT, design, group=prof)
    out.utility = U
    out.global_rankings = GR.astype(float)
    return out


def simulate_stakeholders(n=None, sd_person: float = 0.6, sd_block: float = 0.7, sd_item: float = 0.5,
                          sd_noise: float = 0.8, design=None, baseline=None, seed=None):
    """Simulate stakeholder item ratings around archetype demand baselines.

    Parameters
    ----------
    n : dict, optional
        Stakeholders per archetype, default novice 35, intermediate 28,
        advanced 17.

    Returns
    -------
    StakeholderData
    """
    n = n or {"Novice": 35, "Intermediate": 28, "Advanced": 17}
    design = design or demo_design()
    bl = baseline or {k: np.asarray(v, dtype=float) for k, v in _DEMAND.items()}
    rng = np.random.default_rng(seed)
    blocks = design.item_blocks
    bids = design.block_ids
    bpos = np.array([bids.index(b) for b in blocks])
    prof = rng.permutation(np.repeat(list(n), list(n.values())))
    N, m = len(prof), len(blocks)
    gamma = rng.normal(0, sd_item, m)
    X = np.empty((N, m))
    for i, p in enumerate(prof):
        bshift = rng.normal(0, sd_block, len(bids))
        v = bl[p] + rng.normal(0, sd_person) + bshift[bpos] + gamma + rng.normal(0, sd_noise, m)
        X[i] = np.clip(np.round(v), *design.scale)
    return stakeholder_data(X, design, group=prof)
