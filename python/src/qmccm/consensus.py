"""Dominance, rank-ordered logit, split-plot ANOVA and the Gao-Soranzo protocol."""

from __future__ import annotations

import numpy as np
import pandas as pd
from scipy.stats import chi2, f as fdist, norm


def q_dominance(scores, variables) -> dict:
    """Dominance of categorical item variables for every respondent.

    ``D`` is the largest difference between two level means of a respondent's
    scores and ``Dmax`` the largest difference the same scores could produce
    with the given level sizes; ``WD = D / Dmax`` and ``PD = WD / sum(WD)``.

    Returns
    -------
    dict
        ``WD`` and ``PD`` as DataFrames (respondents by variables).
    """
    S = np.asarray(scores, dtype=float)
    V = pd.DataFrame(variables).reset_index(drop=True)
    if len(V) != S.shape[1]:
        raise ValueError("`variables` needs one row per item.")
    WD = np.empty((S.shape[0], V.shape[1]))
    for v, col in enumerate(V.columns):
        lev = V[col].astype(str).to_numpy()
        levels = sorted(set(lev))
        sizes = [int((lev == l).sum()) for l in levels]
        for r in range(S.shape[0]):
            s = S[r]
            means = [s[lev == l].mean() for l in levels]
            d = max(means) - min(means)
            desc = np.sort(s)[::-1]
            asc = np.sort(s)
            dmax = 0.0
            for a in range(len(sizes)):
                for b in range(len(sizes)):
                    if a != b:
                        dmax = max(dmax, desc[:sizes[a]].mean() - asc[:sizes[b]].mean())
            WD[r, v] = d / dmax if dmax > 0 else 0.0
    with np.errstate(invalid="ignore", divide="ignore"):
        PD = WD / WD.sum(axis=1, keepdims=True)
    PD = np.nan_to_num(PD)
    return {"WD": pd.DataFrame(WD, columns=V.columns), "PD": pd.DataFrame(PD, columns=V.columns)}


def _stages(R, blocks):
    item, resp, stage, chosen = [], [], [], []
    s = 0
    blocks = np.asarray(blocks)
    for r in range(R.shape[0]):
        for b in dict.fromkeys(blocks):
            idx = np.where(blocks == b)[0]
            rk = R[r, idx]
            if np.isnan(rk).any():
                continue
            o = idx[np.lexsort((idx, rk))]
            for k in range(len(o) - 1):
                alt = o[k:]
                item.extend(alt)
                resp.extend([r] * len(alt))
                stage.extend([s] * len(alt))
                chosen.extend([1] + [0] * (len(alt) - 1))
                s += 1
    return {"item": np.array(item), "resp": np.array(resp), "stage": np.array(stage), "chosen": np.array(chosen),
            "n": s}


def _pl_fit(Xa, st, max_iter=100, tol=1e-10):
    p = Xa.shape[1]
    beta = np.zeros(p)
    stage = st["stage"]
    ns = st["n"]
    ch = st["chosen"] == 1

    def parts(b):
        eta = Xa @ b
        mx = np.full(ns, -np.inf)
        np.maximum.at(mx, stage, eta)
        ex = np.exp(eta - mx[stage])
        den = np.bincount(stage, weights=ex, minlength=ns)
        pr = ex / den[stage]
        ll = eta[ch].sum() - (np.log(den) + mx).sum()
        xbar = np.zeros((ns, p))
        np.add.at(xbar, stage, Xa * pr[:, None])
        info = (Xa * pr[:, None]).T @ Xa - xbar.T @ xbar
        return ll, xbar, info

    ll_old = -np.inf
    for _ in range(max_iter):
        ll, xbar, info = parts(beta)
        grad = Xa[ch].sum(axis=0) - xbar.sum(axis=0)
        try:
            step = np.linalg.solve(info, grad)
        except np.linalg.LinAlgError:
            step = np.linalg.pinv(info) @ grad
        beta = beta + step
        if abs(ll - ll_old) < tol:
            break
        ll_old = ll
    ll, _, info = parts(beta)
    try:
        vc = np.linalg.inv(info)
    except np.linalg.LinAlgError:
        vc = np.linalg.pinv(info)
    return {"beta": beta, "se": np.sqrt(np.maximum(np.diag(vc), 0)), "loglik": float(ll)}


def _dummies(V):
    cols, owner, names = [], [], []
    for v, col in enumerate(V.columns):
        lev = sorted(set(V[col].astype(str)))
        for l in lev[1:]:
            cols.append((V[col].astype(str) == l).to_numpy(dtype=float))
            owner.append(v)
            names.append(f"{col}{l}")
    return np.column_stack(cols), np.array(owner), names


def rank_ordered_logit(rankings, blocks, variables, group=None) -> dict:
    """Plackett-Luce (rank-ordered logit) model of within-block rankings.

    Every block of every respondent is a choice set ranked from the top; item
    utilities are linear in treatment-coded item variables. With ``group``
    every coefficient interacts with the respondent group.

    Returns
    -------
    dict
        ``coef``, ``loglik``, ``tests`` and, with ``group``, ``interaction``.
    """
    R = np.asarray(rankings, dtype=float)
    V = pd.DataFrame(variables).reset_index(drop=True)
    X, owner, names = _dummies(V)
    vn = list(V.columns)
    keep = np.ones(R.shape[0], dtype=bool) if group is None else np.array([g is not None and g == g for g in group])
    R = R[keep]
    g = None if group is None else np.asarray(group, dtype=object)[keep]
    st = _stages(R, blocks)
    glev = None if g is None else sorted(set(g))

    def build(cols, gcols):
        Xi = X[st["item"]][:, cols]
        if gcols is None:
            return Xi
        G = np.column_stack([(g[st["resp"]] == l).astype(float) for l in glev[1:]])
        return np.column_stack([Xi] + [X[st["item"]][:, gcols] * G[:, [k]] for k in range(G.shape[1])])

    allc = np.arange(X.shape[1])
    full = _pl_fit(build(allc, None), st)
    rows = []
    for v in range(len(vn)):
        cols = np.where(owner != v)[0]
        red = _pl_fit(build(cols, None), st)["loglik"] if len(cols) else -np.log(np.bincount(st["stage"])).sum()
        lr = 2 * (full["loglik"] - red)
        df = int((owner == v).sum())
        rows.append({"variable": vn[v], "statistic": lr, "df": df, "p_value": chi2.sf(lr, df)})
    zval = full["beta"] / full["se"]
    out = {"coef": pd.DataFrame({"term": names, "estimate": full["beta"], "se": full["se"], "z": zval,
                                 "p_value": 2 * norm.sf(np.abs(zval))}),
           "loglik": full["loglik"], "tests": pd.DataFrame(rows), "n_stages": st["n"]}
    if g is not None and len(glev) > 1:
        inter = _pl_fit(build(allc, allc), st)
        lr = 2 * (inter["loglik"] - full["loglik"])
        df = X.shape[1] * (len(glev) - 1)
        rows = [{"variable": "all", "statistic": lr, "df": df, "p_value": chi2.sf(lr, df)}]
        for v in range(len(vn)):
            red = _pl_fit(build(allc, np.where(owner != v)[0]), st)
            l2 = 2 * (inter["loglik"] - red["loglik"])
            d2 = int((owner == v).sum()) * (len(glev) - 1)
            rows.append({"variable": vn[v], "statistic": l2, "df": d2, "p_value": chi2.sf(l2, d2)})
        out["interaction"] = pd.DataFrame(rows)
        out["interaction_loglik"] = inter["loglik"]
    return out


def split_plot_anova(y, group=None) -> pd.DataFrame:
    """Split-plot ANOVA with a within-respondent factor and an optional group.

    Within-respondent tests carry the Greenhouse-Geisser correction.
    """
    y = np.asarray(y, dtype=float)
    ok = ~np.isnan(y).any(axis=1)
    if group is not None:
        gg = np.asarray(group, dtype=object)
        ok &= np.array([x is not None and x == x for x in gg])
    y = y[ok]
    g = np.repeat("all", len(y)) if group is None else np.asarray(group, dtype=object)[ok].astype(str)
    levels = sorted(set(g))
    n, k = y.shape
    G = len(levels)
    mu = y.mean()
    sub = y.mean(axis=1)
    lev = y.mean(axis=0)
    ss_sub = k * ((sub - mu) ** 2).sum()
    ng = np.array([(g == l).sum() for l in levels], dtype=float)
    gm = np.array([sub[g == l].mean() for l in levels])
    ss_group = k * (ng * (gm - mu) ** 2).sum()
    ss_err_b = ss_sub - ss_group
    ss_within = n * ((lev - mu) ** 2).sum()
    cell = np.vstack([y[g == l].mean(axis=0) for l in levels])
    ss_int = sum(ng[i] * ((cell[i] - gm[i] - lev + mu) ** 2).sum() for i in range(G))
    ss_tot = ((y - mu) ** 2).sum()
    ss_err_w = ss_tot - ss_sub - ss_within - ss_int
    df_w, df_int, df_err_w = k - 1, (G - 1) * (k - 1), (n - G) * (k - 1)
    df_g, df_err_b = G - 1, n - G
    ms_err_w = ss_err_w / df_err_w
    resid = y - cell[[levels.index(x) for x in g]]
    S = resid.T @ resid / df_err_b
    H = np.zeros((k, k - 1))
    for j in range(1, k):
        H[:j, j - 1] = -1
        H[j, j - 1] = j
    C, _ = np.linalg.qr(H)
    M = C.T @ S @ C
    eps = np.trace(M) ** 2 / ((k - 1) * (M * M).sum())
    eps = max(1 / (k - 1), min(1.0, eps))
    rows = []
    if G > 1:
        with np.errstate(invalid="ignore", divide="ignore"):
            fg = (ss_group / df_g) / (ss_err_b / df_err_b)
        rows.append({"effect": "group", "ss": ss_group, "df": df_g, "F": fg, "df_error": df_err_b})
    rows.append({"effect": "within", "ss": ss_within, "df": df_w, "F": (ss_within / df_w) / ms_err_w,
                 "df_error": df_err_w})
    if G > 1:
        rows.append({"effect": "within:group", "ss": ss_int, "df": df_int, "F": (ss_int / df_int) / ms_err_w,
                     "df_error": df_err_w})
    tab = pd.DataFrame(rows)
    tab["p_value"] = fdist.sf(tab["F"], tab["df"], tab["df_error"])
    tab["epsilon"] = np.where(tab["effect"] == "group", np.nan, eps)
    tab["p_gg"] = np.where(tab["effect"] == "group", tab["p_value"],
                           fdist.sf(tab["F"], tab["df"] * eps, tab["df_error"] * eps))
    return tab


def gao_soranzo(experts, q=None, **kwargs) -> dict:
    """Five analyses of the multivariate Q protocol for a within-block design.

    Returns
    -------
    dict
        ``analysis1`` to ``analysis5`` and a ``summary`` DataFrame.
    """
    from .qfactor import q_factor
    from .scores import track_scores

    d = experts.design
    if d.item_variables is None:
        raise ValueError("The design has no item variables.")
    blocks = d.item_blocks
    V = d.item_variables.drop(columns="id")
    z = track_scores(experts)
    if q is None:
        q = q_factor(z, blocks=blocks, items=d.item_ids, respondents=experts.respondents, **kwargs)
    grp = q.assignment
    bs = np.nanmean(experts.ratings, axis=2)
    a1_items = rank_ordered_logit(experts.rankings, blocks, V)
    a1_blocks = split_plot_anova(bs)
    dom = q_dominance(z, V)
    a2 = split_plot_anova(dom["PD"].to_numpy())
    valid = [x for x in grp if x is not None]
    multi = len(valid) > 2 and len(set(valid)) > 1
    a4_items = rank_ordered_logit(experts.rankings, blocks, V, group=grp) if multi else None
    a4_blocks = split_plot_anova(bs, grp) if multi else None
    a5 = split_plot_anova(dom["PD"].to_numpy(), grp) if multi else None
    rows = []
    for _, t in a1_items["tests"].iterrows():
        rows.append([1, f"Preference: {t['variable']}", t["statistic"], t["df"], np.nan, t["p_value"]])
    w = a1_blocks[a1_blocks["effect"] == "within"].iloc[0]
    rows.append([1, "Preference: block (ratings)", w["F"], w["df"], w["df_error"], w["p_gg"]])
    w = a2[a2["effect"] == "within"].iloc[0]
    rows.append([2, "Dominance: variable", w["F"], w["df"], w["df_error"], w["p_gg"]])
    if multi:
        for _, t in a4_items["interaction"].iterrows():
            rows.append([4, f"Preference x factor: {t['variable']}", t["statistic"], t["df"], np.nan, t["p_value"]])
        w = a4_blocks[a4_blocks["effect"] == "within:group"].iloc[0]
        rows.append([4, "Preference x factor: block (ratings)", w["F"], w["df"], w["df_error"], w["p_gg"]])
        w = a5[a5["effect"] == "within:group"].iloc[0]
        rows.append([5, "Dominance x factor", w["F"], w["df"], w["df_error"], w["p_gg"]])
    summary = pd.DataFrame(rows, columns=["analysis", "target", "statistic", "df1", "df2", "p_value"])
    return {"analysis1": {"items": a1_items, "blocks": a1_blocks, "block_means": bs.mean(axis=0)},
            "analysis2": {"dominance": dom, "anova": a2, "mean_pd": dom["PD"].mean()},
            "analysis3": q, "analysis4": {"items": a4_items, "blocks": a4_blocks}, "analysis5": a5,
            "summary": summary}
