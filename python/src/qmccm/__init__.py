"""Q-Multi-Criteria Consensus Model.

Consensus-weighted priority structures from within-block expert rankings,
criterion rankings, block evaluations and stakeholder demand, with Q-factor,
clustering, meta-consensus and robustness diagnostics. The functions mirror the
R package ``qmccm`` and share its defaults.
"""

from .bwm import bwm_consistency, bwm_solve, bwm_vectors
from .cluster import adjusted_rand_index, fuzzy_cmeans, kmeans_clusters, membership_entropy, rand_index
from .consensus import gao_soranzo, q_dominance, rank_ordered_logit, split_plot_anova
from .design import (Design, ExpertData, StakeholderData, demo_design, expert_data, qmccm_design,
                     stakeholder_data)
from .fuzzy import aggregate_tfn, defuzzify, fuzzy_matrix, likert_tfn
from .integrate import (assign_tiers, integrate_priorities, is_symmetric_preset, item_position, qsort_preset,
                        qsort_presets, register_qsort_preset)
from .mcdm import block_weights, fuzzy_promethee, fuzzy_topsis, fuzzy_vikor, fuzzy_waspas, mcdm_scores
from .pipeline import QmccmControl, QmccmResult, qmccm, qmccm_control
from .qfactor import QFactor, q_factor, varimax
from .scores import blom_scores, normal_scores, ratings_to_ranks, track_scores
from .sensitivity import bootstrap_weights, jackknife_weights, oat_sensitivity, rank_acceptability, subgroup_weights
from .simulate import simulate_experts, simulate_stakeholders
from .weights import CriterionWeights, combine_weights, criterion_weights, kendall_w, objective_weights, rank_weights

__version__ = "0.3.0"

__all__ = [
    "Design", "ExpertData", "StakeholderData", "QFactor", "QmccmControl", "QmccmResult", "CriterionWeights",
    "adjusted_rand_index", "aggregate_tfn", "assign_tiers", "block_weights", "blom_scores", "bootstrap_weights",
    "bwm_consistency", "bwm_solve", "bwm_vectors", "combine_weights", "criterion_weights", "defuzzify",
    "demo_design", "expert_data", "fuzzy_cmeans", "fuzzy_matrix", "fuzzy_promethee", "fuzzy_topsis",
    "fuzzy_vikor", "fuzzy_waspas", "gao_soranzo", "integrate_priorities", "is_symmetric_preset", "item_position",
    "jackknife_weights", "kendall_w", "kmeans_clusters", "likert_tfn", "mcdm_scores", "membership_entropy",
    "normal_scores", "oat_sensitivity", "objective_weights", "q_dominance", "q_factor", "qmccm", "qmccm_control",
    "qmccm_design", "qsort_preset", "qsort_presets", "rand_index", "rank_acceptability", "rank_ordered_logit",
    "rank_weights", "ratings_to_ranks", "register_qsort_preset", "simulate_experts", "simulate_stakeholders",
    "split_plot_anova", "stakeholder_data", "subgroup_weights", "track_scores", "varimax",
]
