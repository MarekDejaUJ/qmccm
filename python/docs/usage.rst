Usage
=====

A study starts from a design, the metadata contract of items, blocks, criteria
and the rating scale.

.. code-block:: python

   import qmccm

   design = qmccm.demo_design()
   experts = qmccm.simulate_experts({"P1": 5, "P2": 5, "P3": 5}, seed=101)
   stakeholders = qmccm.simulate_stakeholders(seed=202)

Every choice that changes the result is fixed before the analysis.

.. code-block:: python

   control = qmccm.qmccm_control(criterion_mode="blom", primary="topsis",
                                 operator="multiplicative", scope="global",
                                 preset="sym7_32")
   fit = qmccm.qmccm(experts, stakeholders, control)

The result holds the criterion weights, the fuzzy decision matrix, the block
scores of every method with the block weights, the demand and expert positions,
the integrated scores and the tiers.

.. code-block:: python

   fit.weights
   fit.mcdm["score"]
   fit.block_weights
   fit.integration.sort_values("rank").head(10)
   fit.tiers.value_counts()

The structure of the panel and the stability of the weights are diagnosed
separately.

.. code-block:: python

   z = qmccm.track_scores(experts)
   qf = qmccm.q_factor(z, blocks=design.item_blocks, items=design.item_ids, seed=1)
   fc = qmccm.fuzzy_cmeans(z, 3, seed=1)
   gs = qmccm.gao_soranzo(experts, q=qf)
   ra = qmccm.rank_acceptability(fit.fuzzy_matrix, fit.weights, seed=1)
   bt = qmccm.bootstrap_weights(experts, n_boot=500, seed=1)

Plots need matplotlib.

.. code-block:: python

   from qmccm import plots

   plots.plot_qgrid(fit.tiers, order_by=fit.integration["score"])
   plots.plot_qgrid(fit.tiers, fill=fit.demand_position, orientation="inverted")
   plots.plot_rank_acceptability(ra)
