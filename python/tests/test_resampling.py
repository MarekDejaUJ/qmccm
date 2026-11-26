import numpy as np
import pytest

import qmccm


def reference(x, idx, anchor, ctl):
    d = x.design
    w = qmccm.criterion_weights(x.criteria_ranks[idx], "geometric", anchor, ctl.alpha).weights
    fm = qmccm.fuzzy_matrix(x, ctl.aggregation, ctl.spread, subset=idx)
    b = qmccm.mcdm_scores(fm, w, d.criterion_types, ("topsis",), ctl.reference, d.scale, ctl.vikor_v,
                          ctl.waspas_lambda, ctl.promethee, ctl.normalization, blocks=d.block_ids)["weight"]["topsis"]
    return np.asarray(w, float), b.to_numpy(float)


@pytest.fixture(scope="module")
def panel():
    x = qmccm.simulate_experts(seed=3)
    a = np.repeat([2.0, 9.0, 5.0], 5)
    return x, a, qmccm.qmccm_control(criterion_mode="geometric", anchor=list(a))


def test_bootstrap_keeps_the_anchor_of_every_drawn_expert(panel):
    x, a, ctl = panel
    b = qmccm.bootstrap_weights(x, ctl, n_boot=3, seed=11)
    rng = np.random.default_rng(11)
    for r in range(3):
        idx = rng.integers(0, 15, 15)
        w, bw = reference(x, idx, a[idx], ctl)
        np.testing.assert_allclose(b["criterion_weights"].iloc[r].to_numpy(float), w, rtol=0, atol=1e-12)
        np.testing.assert_allclose(b["block_weights"].iloc[r].to_numpy(float), bw, rtol=0, atol=1e-12)


def test_jackknife_and_subgroups_run_with_one_anchor_per_expert(panel):
    x, a, ctl = panel
    full = reference(x, np.arange(15), a, ctl)[1]
    jk = qmccm.jackknife_weights(x, ctl)
    assert len(jk) == 15
    for i in (0, 7, 14):
        keep = np.delete(np.arange(15), i)
        expected = np.abs(reference(x, keep, a[keep], ctl)[1] - full).max()
        assert jk["max_change"].iloc[i] == pytest.approx(expected, abs=1e-12)
    groups = np.asarray(x.group, dtype=object)
    sg = qmccm.subgroup_weights(x, groups, ctl)
    for g in sorted(set(groups)):
        sel = np.where(groups == g)[0]
        w, bw = reference(x, sel, a[sel], ctl)
        np.testing.assert_allclose(sg["criterion_weights"].loc[g].to_numpy(float), w, rtol=0, atol=1e-12)
        np.testing.assert_allclose(sg["weights"].loc[g].to_numpy(float), bw, rtol=0, atol=1e-12)


def test_a_panel_anchor_gives_the_results_of_a_fixed_anchor(panel):
    x, _, _ = panel
    ctl = qmccm.qmccm_control(criterion_mode="geometric", anchor=7)
    b = qmccm.bootstrap_weights(x, ctl, n_boot=2, seed=5)
    idx = np.random.default_rng(5).integers(0, 15, 15)
    np.testing.assert_allclose(b["criterion_weights"].iloc[0].to_numpy(float), reference(x, idx, 7, ctl)[0],
                               rtol=0, atol=1e-12)


def test_anchors_and_groups_of_the_wrong_length_raise(panel):
    x, _, _ = panel
    ctl = qmccm.qmccm_control(criterion_mode="geometric", anchor=[2.0, 3.0, 4.0])
    with pytest.raises(ValueError, match="one value per expert"):
        qmccm.bootstrap_weights(x, ctl, n_boot=2)
    with pytest.raises(ValueError, match="one value per expert"):
        qmccm.jackknife_weights(x, ctl)
    with pytest.raises(ValueError, match="one value per expert"):
        qmccm.subgroup_weights(x, x.group, ctl)
    with pytest.raises(ValueError, match="one entry per expert"):
        qmccm.subgroup_weights(x, list(x.group)[1:])


@pytest.mark.parametrize("source", ["subjective", "objective", "combined"])
def test_resampling_uses_the_criterion_weights_of_the_control(panel, source):
    x, a, _ = panel
    ctl = qmccm.qmccm_control(criterion_mode="geometric", anchor=list(a), objective="entropy", weights_source=source)
    fit = qmccm.qmccm(x, None, ctl)
    sg = qmccm.subgroup_weights(x, ["all"] * 15, ctl)
    np.testing.assert_allclose(sg["weights"].loc["all"].to_numpy(float), fit.block_weights.to_numpy(float),
                               rtol=0, atol=1e-12)
    np.testing.assert_allclose(sg["criterion_weights"].loc["all"].to_numpy(float), np.asarray(fit.weights, float),
                               rtol=0, atol=1e-12)
    sub = qmccm.subgroup_weights(x, [None] + ["rest"] * 14, ctl)
    jk = qmccm.jackknife_weights(x, ctl)
    expected = np.abs(sub["weights"].loc["rest"].to_numpy(float) - fit.block_weights.to_numpy(float)).max()
    assert jk["max_change"].iloc[0] == pytest.approx(expected, abs=1e-12)
