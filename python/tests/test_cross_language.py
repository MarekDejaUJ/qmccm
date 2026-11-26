import numpy as np
import pandas as pd

import qmccm
from conftest import r_csv


def test_normal_scores_match_r(experts, stakeholders):
    np.testing.assert_allclose(qmccm.track_scores(experts), r_csv("r_expert_scores.csv").to_numpy(), atol=1e-12)
    np.testing.assert_allclose(qmccm.track_scores(stakeholders, "global"), r_csv("r_stakeholder_scores.csv").to_numpy(),
                               atol=1e-12)


def test_criterion_weights_match_r(experts):
    r = r_csv("r_criterion_weights.csv")
    for mode in ("blom", "geometric", "roc"):
        w = qmccm.criterion_weights(experts.criteria_ranks, mode).weights
        np.testing.assert_allclose(w, r[mode], atol=1e-12)
    k = qmccm.kendall_w(experts.criteria_ranks)
    np.testing.assert_allclose(k["W"], r_csv("r_kendall.csv")["W"][0], atol=1e-12)


def test_fuzzy_matrix_and_mcdm_match_r(experts, design):
    fm = qmccm.fuzzy_matrix(experts)
    rf = r_csv("r_fuzzy_matrix.csv")
    for _, row in rf.iterrows():
        b = design.block_ids.index(row["block"])
        j = design.criterion_ids.index(row["criterion"])
        np.testing.assert_allclose(fm[b, j], [row["l"], row["m"], row["u"]], atol=1e-12)
    w = qmccm.criterion_weights(experts.criteria_ranks, "blom").weights
    rs = r_csv("r_mcdm_scores.csv")
    for ref in ("scale", "sample"):
        ms = qmccm.mcdm_scores(fm, w, reference=ref, blocks=design.block_ids)
        sub = rs[rs["reference"] == ref].set_index("block")
        for m in ("topsis", "vikor", "promethee", "waspas"):
            np.testing.assert_allclose(ms["score"][m].to_numpy(), sub[m].to_numpy(), atol=1e-12)


def test_objective_weights_match_r(experts):
    x = qmccm.defuzzify(qmccm.fuzzy_matrix(experts))
    r = r_csv("r_objective_weights.csv")
    for m in ("entropy", "critic", "merec", "cilos", "idocriw", "sd", "variance", "gini", "angle"):
        np.testing.assert_allclose(qmccm.objective_weights(x, m), r[m], atol=1e-10)


def test_pipeline_matches_r(experts, stakeholders):
    fit = qmccm.qmccm(experts, stakeholders)
    r = r_csv("r_integration.csv")
    np.testing.assert_allclose(fit.integration["score"], r["score"], atol=1e-12)
    np.testing.assert_array_equal(fit.tiers.to_numpy(), r["tier"])
    ctl = qmccm.qmccm_control(criterion_mode="geometric", primary="vikor", operator="additive", scope="block")
    fit2 = qmccm.qmccm(experts, stakeholders, ctl)
    r2 = r_csv("r_integration_alt.csv")
    np.testing.assert_allclose(fit2.integration["score"], r2["score"], atol=1e-12)
    np.testing.assert_array_equal(fit2.tiers.to_numpy(), r2["tier"])


def test_qfactor_matches_r(experts, design):
    z = qmccm.track_scores(experts)
    qf = qmccm.q_factor(z, nfactors=3, blocks=design.item_blocks, n_parallel=0, items=design.item_ids)
    rl = r_csv("r_qfactor_loadings.csv")
    np.testing.assert_allclose(qf.loadings.to_numpy(), rl[["F1", "F2", "F3"]].to_numpy(), atol=1e-6)
    rz = r_csv("r_qfactor_zscores.csv")
    np.testing.assert_allclose(qf.zscores.to_numpy(), rz[["F1", "F2", "F3"]].to_numpy(), atol=1e-6)
    np.testing.assert_array_equal(qf.items["category"].to_numpy(), rz["category"].fillna("").to_numpy())


def test_fcm_matches_r(experts):
    z = qmccm.track_scores(experts)
    u0 = r_csv("fcm_init.csv").to_numpy()
    fc = qmccm.fuzzy_cmeans(z, 3, init=u0)
    r = r_csv("r_fcm.csv")
    np.testing.assert_allclose(fc["membership"], r[["C1", "C2", "C3"]].to_numpy(), atol=1e-8)
    np.testing.assert_allclose(fc["objective"], r["objective"][0], rtol=1e-10)


def test_gao_soranzo_matches_r(experts, design):
    z = qmccm.track_scores(experts)
    qf = qmccm.q_factor(z, nfactors=3, blocks=design.item_blocks, n_parallel=0, items=design.item_ids)
    gs = qmccm.gao_soranzo(experts, q=qf)
    r = r_csv("r_gao_soranzo.csv")
    np.testing.assert_allclose(gs["summary"]["statistic"].to_numpy(), r["statistic"].to_numpy(), rtol=1e-6)
    np.testing.assert_allclose(gs["summary"]["p_value"].to_numpy(), r["p_value"].to_numpy(), rtol=1e-5, atol=1e-12)
    np.testing.assert_allclose(gs["analysis2"]["dominance"]["PD"].to_numpy(), r_csv("r_dominance_pd.csv").to_numpy(),
                               atol=1e-12)
    np.testing.assert_allclose(gs["analysis1"]["items"]["coef"]["estimate"], r_csv("r_pl_coef.csv")["estimate"],
                               atol=1e-7)
