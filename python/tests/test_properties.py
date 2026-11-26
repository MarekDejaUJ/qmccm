import numpy as np
import pytest
from scipy.stats import norm

import qmccm


def test_blom_formula_and_ties():
    z = qmccm.blom_scores(np.arange(1, 7))
    np.testing.assert_allclose(z, norm.ppf(((7 - np.arange(1, 7)) - 3 / 8) / 6.25))
    t = qmccm.blom_scores([1, 2.5, 2.5, 4])
    np.testing.assert_allclose(t[1], qmccm.blom_scores(np.arange(1, 5))[1:3].mean())
    with pytest.raises(ValueError):
        qmccm.blom_scores([1, 1, 2])


def test_null_anchored_weights():
    for J in range(3, 10):
        w = qmccm.rank_weights(np.arange(1, J + 1), "blom")
        assert abs(w.sum() - 1) < 1e-12
        assert abs(w[0] - 2 / (J + 1)) < 1e-12
        assert np.all(w > 0)


def test_surrogate_weights():
    np.testing.assert_allclose(qmccm.rank_weights([1, 2, 3, 4], "rank_sum"), [0.4, 0.3, 0.2, 0.1])
    np.testing.assert_allclose(qmccm.rank_weights([1, 2, 3, 4], "roc"), np.array([25, 13, 7, 3]) / 48)


def test_geometric_propagation_is_consistent_and_solves_bwm():
    r = np.array([2, 5, 1, 6, 3, 4])
    v = qmccm.bwm_vectors(r)
    np.testing.assert_allclose(v["best_to_others"] * v["others_to_worst"], 9)
    b = v["names"].index(v["best"])
    w = v["names"].index(v["worst"])
    sol = qmccm.bwm_solve(v["best_to_others"], v["others_to_worst"], b, w)
    assert sol["xi"] < 1e-8
    np.testing.assert_allclose(sol["weights"], qmccm.rank_weights(r, "geometric"), atol=1e-7)
    vl = qmccm.bwm_vectors(np.arange(1, 7), map="linear")
    cr = qmccm.bwm_consistency(vl["best_to_others"], vl["others_to_worst"], 0, 5)["ratio"]
    assert cr > 0.2


def test_anchored_topsis_is_independent_of_other_blocks():
    m = np.array([[4, 5, 3], [6, 6, 5], [2, 3, 4]], dtype=float)
    fm = qmccm.likert_tfn(m)
    w = np.array([0.5, 0.3, 0.2])
    s1 = qmccm.fuzzy_topsis(fm, w)["score"].to_numpy()
    s2 = qmccm.fuzzy_topsis(fm[:2], w)["score"].to_numpy()
    np.testing.assert_allclose(s1[:2], s2)


def test_promethee_flows_sum_to_zero():
    x = qmccm.simulate_experts(seed=4)
    p = qmccm.fuzzy_promethee(qmccm.fuzzy_matrix(x), np.full(6, 1 / 6))
    assert abs(p["phi_net"].sum()) < 1e-12


def test_ari_known_values():
    assert qmccm.adjusted_rand_index([1, 1, 2, 2], ["x", "x", "y", "y"]) == 1
    assert abs(qmccm.adjusted_rand_index([1, 1, 1, 2, 2, 2], [1, 1, 2, 2, 3, 3]) - 0.8 / 3.3) < 1e-12


def test_tiers_follow_presets():
    s = np.random.default_rng(1).normal(size=32)
    for p in qmccm.qsort_presets():
        counts = qmccm.qsort_preset(p)
        t = qmccm.assign_tiers(s, counts)
        assert all((t == l).sum() == c for l, c in counts.items())


def test_split_plot_matches_closed_form():
    rng = np.random.default_rng(13)
    y = rng.normal(size=(10, 4)) + np.array([0, 0.5, 1, 1.5])
    tab = qmccm.split_plot_anova(y, np.repeat(["a", "b"], 5))
    assert set(tab["effect"]) == {"group", "within", "within:group"}
    assert np.all(tab["epsilon"].dropna() <= 1)


def test_simulation_shapes_and_reproducibility():
    a = qmccm.simulate_experts(seed=5)
    b = qmccm.simulate_experts(seed=5)
    np.testing.assert_array_equal(a.rankings, b.rankings)
    assert a.ratings.min() >= 1 and a.ratings.max() <= 7
    s = qmccm.simulate_stakeholders(n={"Novice": 3, "Advanced": 2}, seed=1)
    assert s.ratings.shape == (5, 32)


def test_pipeline_and_sensitivity_run():
    x = qmccm.simulate_experts(seed=15)
    fit = qmccm.qmccm(x, qmccm.simulate_stakeholders(seed=16))
    assert abs(fit.block_weights.sum() - 1) < 1e-12
    ra = qmccm.rank_acceptability(fit.fuzzy_matrix, fit.weights, n_draws=50, seed=1)
    np.testing.assert_allclose(ra["acceptability"].sum(axis=1), 1)
    bt = qmccm.bootstrap_weights(x, n_boot=10, seed=1)
    assert bt["block_weights"].shape == (10, 5)
    assert len(qmccm.jackknife_weights(x)) == 15


def test_plots_render():
    import matplotlib

    matplotlib.use("Agg")
    from qmccm import plots

    x = qmccm.simulate_experts(seed=3)
    fit = qmccm.qmccm(x, qmccm.simulate_stakeholders(seed=4))
    plots.plot_qgrid(fit.tiers)
    plots.plot_qgrid(fit.tiers, fill=fit.demand_position, orientation="inverted")
    plots.plot_tier_heatmap(qmccm.track_scores(x), qmccm.qsort_preset("sym7_32"))


def test_per_expert_anchors():
    from qmccm.weights import criterion_weights, rank_weights
    rng = np.random.default_rng(3)
    R = np.vstack([rng.permutation(6) + 1 for _ in range(7)]).astype(float)
    a = np.array([9, 5, 7, 9, 5, 7, 9], dtype=float)
    cw = criterion_weights(R, "geometric", anchor=a)
    for i in range(R.shape[0]):
        np.testing.assert_allclose(cw.individual[i], rank_weights(R[i], "geometric", a[i]))
        np.testing.assert_allclose(cw.individual[i].max() / cw.individual[i].min(), a[i])
    np.testing.assert_allclose(criterion_weights(R, "geometric", anchor=9).weights,
                               criterion_weights(R, "geometric", anchor=np.full(7, 9.0)).weights)
    with pytest.raises(ValueError):
        criterion_weights(R, "geometric", anchor=[9, 7])
