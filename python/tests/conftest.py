from pathlib import Path

import numpy as np
import pandas as pd
import pytest

import qmccm

DATA = Path(__file__).parent / "data"


@pytest.fixture(scope="session")
def design():
    return qmccm.demo_design()


@pytest.fixture(scope="session")
def experts(design):
    rk = pd.read_csv(DATA / "expert_rankings.csv").set_index("respondent")
    cr = pd.read_csv(DATA / "expert_criteria_ranks.csv").set_index("respondent")
    rt = pd.read_csv(DATA / "expert_ratings.csv")
    resp = list(rk.index)
    arr = np.empty((len(resp), len(design.block_ids), len(design.criterion_ids)))
    for _, row in rt.iterrows():
        arr[resp.index(row["respondent"]), design.block_ids.index(row["block"]),
            design.criterion_ids.index(row["criterion"])] = row["rating"]
    grp = pd.read_csv(DATA / "expert_groups.csv")["group"].to_numpy()
    return qmccm.expert_data(rk, cr, arr, design, group=grp)


@pytest.fixture(scope="session")
def stakeholders(design):
    s = pd.read_csv(DATA / "stakeholder_ratings.csv").set_index("respondent")
    return qmccm.stakeholder_data(s, design)


def r_csv(name):
    return pd.read_csv(DATA / name)
