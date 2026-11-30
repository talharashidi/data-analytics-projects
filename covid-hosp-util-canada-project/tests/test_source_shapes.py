"""Lightweight structure checks for the expected source extracts."""
from pathlib import Path
import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"

EXPECTED = {
    "Inpatient age and sex/female_2019.csv": (12, 6),
    "Inpatient age and sex/female_2020.csv": (12, 6),
    "Inpatient age and sex/male_2019.csv": (12, 6),
    "Inpatient age and sex/male_2020.csv": (12, 6),
    "patient_flow/admit_from.csv": (5, 3),
    "patient_flow/Discharge_to.csv": (9, 29),
    "patient_flow/LOS_pre_pan.csv": (14, 13),
    "Income_geog/By_demog.csv": (9, 28),
}


def test_source_csv_shapes():
    missing = [name for name in EXPECTED if not (RAW / name).exists()]
    if missing:
        pytest.skip(f"Source extracts are not distributed; add local CSVs to run shape checks: {missing}")
    for name, shape in EXPECTED.items():
        frame = pd.read_csv(RAW / name, encoding="utf-8-sig")
        assert frame.shape == shape, f"{name}: expected {shape}, got {frame.shape}"
