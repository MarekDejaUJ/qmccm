"""Greyscale plots of Q-MCCM results; requires matplotlib."""

from __future__ import annotations

import numpy as np


def _plt():
    try:
        import matplotlib.pyplot as plt
    except ImportError as err:
        raise ImportError("Plots need matplotlib: pip install 'qmccm[plot]'") from err
    return plt


def plot_qgrid(tiers, items=None, fill=None, blocks=None, order_by=None, orientation: str = "pyramid", ax=None,
               fill_label=None, labels: bool = True):
    """Q-grid with tiers on the horizontal axis.

    Items of a tier are stacked in its column, so a symmetric distribution
    forms a pyramid (``orientation="inverted"`` hangs the columns from the
    top). Cells are shaded by block or, with ``fill``, by a numeric item
    statistic as a heat map.

    Parameters
    ----------
    tiers : pandas.Series or array_like
        Tier level of every item.
    items : list of str, optional
    fill : array_like, optional
    blocks : array_like, optional
    order_by : array_like, optional
    orientation : {"pyramid", "inverted"}
    ax : matplotlib Axes, optional
    fill_label : str, optional
    labels : bool

    Returns
    -------
    matplotlib Axes
    """
    plt = _plt()
    import pandas as pd

    if isinstance(tiers, pd.Series):
        items = list(tiers.index)
        tl = tiers.to_numpy()
    else:
        tl = np.asarray(tiers)
        items = list(items) if items is not None else [f"I{k + 1}" for k in range(len(tl))]
    ob = -np.arange(len(items)) if order_by is None else np.asarray(order_by, dtype=float)
    pos = np.zeros(len(items), dtype=int)
    for lv in np.unique(tl):
        idx = np.where(tl == lv)[0]
        idx = idx[np.lexsort((np.array(items, dtype=object)[idx], -ob[idx]))]
        pos[idx] = np.arange(1, len(idx) + 1)
    y = pos if orientation == "pyramid" else -pos
    ax = ax or plt.subplots(figsize=(7, 3.6))[1]
    if fill is None:
        blk = np.asarray(blocks) if blocks is not None else np.array([i.rstrip("0123456789") for i in items])
        levels = list(dict.fromkeys(sorted(blk)))
        shades = np.linspace(0.25, 0.9, len(levels))
        colours = {b: str(s) for b, s in zip(levels, shades)}
        face = [colours[b] for b in blk]
        ink = ["white" if float(colours[b]) < 0.55 else "black" for b in blk]
        for b in levels:
            ax.bar(0, 0, color=colours[b], label=b)
        ax.legend(title=fill_label or "Block", ncol=len(levels), loc="upper center", bbox_to_anchor=(0.5, -0.12),
                  frameon=False)
    else:
        v = np.asarray(fill, dtype=float)
        norm_v = (v - np.nanmin(v)) / max(np.nanmax(v) - np.nanmin(v), 1e-12)
        cmap = plt.get_cmap("Greys")
        face = [cmap(0.05 + 0.9 * t) for t in norm_v]
        ink = ["white" if t > 0.55 else "black" for t in norm_v]
        sm = plt.cm.ScalarMappable(cmap=cmap, norm=plt.Normalize(np.nanmin(v), np.nanmax(v)))
        plt.colorbar(sm, ax=ax, orientation="horizontal", pad=0.15, fraction=0.05, label=fill_label or "Value")
    for k, it in enumerate(items):
        ax.add_patch(plt.Rectangle((tl[k] - 0.475, y[k] - 0.46), 0.95, 0.92, facecolor=face[k], edgecolor="white"))
        if labels:
            ax.text(tl[k], y[k], it, ha="center", va="center", fontsize=7, color=ink[k])
    lv = np.unique(tl)
    ax.set_xlim(lv.min() - 0.6, lv.max() + 0.6)
    ax.set_ylim(min(y.min(), 0) - 0.6, max(y.max(), 0) + 0.6)
    ax.set_xticks(lv)
    ax.set_xticklabels([f"+{v}" if v > 0 else str(v) for v in lv])
    ax.set_yticks([])
    ax.set_xlabel("Tier")
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    return ax


def plot_tier_heatmap(z, counts: dict, items=None, ax=None):
    """Share of respondents placing every item in every tier."""
    from .integrate import assign_tiers

    plt = _plt()
    z = np.asarray(z, dtype=float)
    items = list(items) if items is not None else [f"I{k + 1}" for k in range(z.shape[1])]
    tm = np.vstack([assign_tiers(r, counts) for r in z])
    lv = sorted(counts)
    share = np.column_stack([(tm == l).mean(axis=0) for l in lv])
    order = np.argsort(tm.mean(axis=0))
    ax = ax or plt.subplots(figsize=(5, 8))[1]
    im = ax.imshow(share[order], cmap="Greys", vmin=0, vmax=1, aspect="auto")
    ax.set_yticks(range(len(items)))
    ax.set_yticklabels(np.array(items)[order], fontsize=7)
    ax.set_xticks(range(len(lv)))
    ax.set_xticklabels([f"+{v}" if v > 0 else str(v) for v in lv])
    ax.set_xlabel("Tier")
    plt.colorbar(im, ax=ax, label="Share of respondents")
    return ax


def plot_consensus_map(q, ax=None, labels: bool = True):
    """Mean factor score against the range of factor scores of every item."""
    plt = _plt()
    zs = q.zscores.dropna(axis=1)
    mean = zs.mean(axis=1).to_numpy()
    rng_ = (zs.max(axis=1) - zs.min(axis=1)).to_numpy()
    cat = q.items["category"].replace("", "other").str.replace(r"^distinguishing.*", "distinguishing", regex=True)
    ax = ax or plt.subplots(figsize=(6, 4))[1]
    for c, mk in (("consensus", "o"), ("distinguishing", "^"), ("other", ".")):
        sel = (cat == c).to_numpy()
        ax.scatter(mean[sel], rng_[sel], marker=mk, c="0.3", label=c)
    if labels:
        for x, y, t in zip(mean, rng_, zs.index):
            ax.annotate(t, (x, y), fontsize=6, xytext=(0, 4), textcoords="offset points", ha="center")
    ax.set_xlabel("Mean factor score")
    ax.set_ylabel("Range of factor scores")
    ax.legend(frameon=False)
    return ax


def plot_rank_acceptability(ra, ax=None):
    """Heat map of rank acceptability indices."""
    plt = _plt()
    a = ra["acceptability"]
    ax = ax or plt.subplots(figsize=(5, 3.5))[1]
    im = ax.imshow(a.to_numpy(), cmap="Greys", vmin=0, vmax=1, aspect="auto")
    for i in range(a.shape[0]):
        for j in range(a.shape[1]):
            v = a.iat[i, j]
            ax.text(j, i, f"{v:.2f}", ha="center", va="center", fontsize=7, color="white" if v > 0.55 else "black")
    ax.set_xticks(range(a.shape[1]))
    ax.set_xticklabels(range(1, a.shape[1] + 1))
    ax.set_yticks(range(a.shape[0]))
    ax.set_yticklabels(a.index)
    ax.set_xlabel("Rank")
    plt.colorbar(im, ax=ax, label="Acceptability")
    return ax


def plot_memberships(fcm, group=None, ax=None):
    """Membership simplex for three clusters, stacked bars otherwise."""
    plt = _plt()
    u = fcm["membership"]
    ax = ax or plt.subplots(figsize=(5, 4.5))[1]
    if u.shape[1] == 3:
        x = u[:, 1] + u[:, 2] / 2
        y = u[:, 2] * np.sqrt(3) / 2
        ax.plot([0, 1, 0.5, 0], [0, 0, np.sqrt(3) / 2, 0], color="0.4")
        grp = np.repeat("respondent", len(x)) if group is None else np.asarray(group)
        for g, mk in zip(dict.fromkeys(grp), "o^sDv"):
            sel = grp == g
            sc = ax.scatter(x[sel], y[sel], c=fcm["entropy"][sel], cmap="Greys", vmin=0, vmax=1, marker=mk,
                            edgecolors="black", label=g)
        for t, (px, py) in zip(("C1", "C2", "C3"), ((-0.04, -0.04), (1.04, -0.04), (0.5, np.sqrt(3) / 2 + 0.05))):
            ax.text(px, py, t, ha="center")
        plt.colorbar(sc, ax=ax, label="Entropy")
        ax.set_aspect("equal")
        ax.axis("off")
        ax.legend(frameon=False, loc="upper left")
    else:
        order = np.argsort(fcm["entropy"])
        bottom = np.zeros(len(order))
        for c in range(u.shape[1]):
            ax.bar(range(len(order)), u[order, c], bottom=bottom, color=str(0.2 + 0.6 * c / max(u.shape[1] - 1, 1)),
                   label=f"C{c + 1}")
            bottom += u[order, c]
        ax.set_xlabel("Respondent (ordered by entropy)")
        ax.set_ylabel("Membership")
        ax.legend(frameon=False)
    return ax


def plot_block_weights(weights, intervals=None, ax=None):
    """Dot plot of block weights with optional percentile intervals."""
    plt = _plt()
    import pandas as pd

    ax = ax or plt.subplots(figsize=(5, 3.5))[1]
    if isinstance(weights, pd.DataFrame):
        for k, (g, row) in enumerate(weights.iterrows()):
            ax.plot(np.arange(row.size) + (k - (len(weights) - 1) / 2) * 0.15, row.to_numpy(), "o^sD"[k % 4],
                    color="0.2", linestyle="none", label=str(g))
        ax.set_xticks(range(weights.shape[1]))
        ax.set_xticklabels(weights.columns)
        ax.legend(frameon=False)
    else:
        w = pd.Series(weights)
        ax.plot(range(len(w)), w.to_numpy(), "o", color="0.2")
        ax.set_xticks(range(len(w)))
        ax.set_xticklabels(w.index)
        if intervals is not None:
            ax.errorbar(range(len(w)), w.to_numpy(),
                        yerr=[w.to_numpy() - intervals["lower"].to_numpy(), intervals["upper"].to_numpy() - w.to_numpy()],
                        fmt="none", ecolor="0.2", capsize=3)
    ax.set_xlabel("Block")
    ax.set_ylabel("Block weight")
    return ax


def plot_agreement(agreement, ax=None):
    """Heat map of a correlation matrix."""
    plt = _plt()
    a = agreement
    ax = ax or plt.subplots(figsize=(4.5, 4))[1]
    im = ax.imshow(a.to_numpy(), cmap="Greys", vmin=-1, vmax=1)
    for i in range(a.shape[0]):
        for j in range(a.shape[1]):
            v = a.iat[i, j]
            ax.text(j, i, f"{v:.2f}", ha="center", va="center", fontsize=8, color="white" if v > 0.6 else "black")
    ax.set_xticks(range(a.shape[1]))
    ax.set_xticklabels(a.columns, rotation=45, ha="right")
    ax.set_yticks(range(a.shape[0]))
    ax.set_yticklabels(a.index)
    plt.colorbar(im, ax=ax, label="Spearman")
    return ax
