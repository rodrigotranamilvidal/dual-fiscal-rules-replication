from __future__ import annotations

import math
import re
from pathlib import Path

MEASURE = "ten_years"
SUFFIX = {"permanent": ".perm", "ten_years": ".y10"}
PHRASE = {"permanent": "permanent consumption", "ten_years": "consumption over the first 10 years"}
SHORT = {"permanent": "permanent", "ten_years": "first 10 years"}
QUARTERS = 40

MODEL = Path(__file__).resolve().parents[1] / "model"


def other(measure: str) -> str:
    return "ten_years" if measure == "permanent" else "permanent"


def convert(x, one_minus_beta: float, measure: str):
    if measure == "permanent":
        return x
    power = 1 / (1 - (1 - one_minus_beta) ** QUARTERS)
    if hasattr(x, "shape"):
        import numpy as np

        return 100 * np.expm1(power * np.log1p(x / 100))
    return 100 * math.expm1(power * math.log1p(x / 100))


def calibrated_one_minus_beta() -> float:
    a, pi = calibration_value("calibration_full.mod", "a_ss"), calibration_value("calibration.mod", "pi_ss")
    return 1 - a * pi / calibration_value("calibration.mod", "R_ss")


def calibration_value(file: str, name: str) -> float:
    text = (MODEL / file).read_text(encoding="utf-8")
    expr = re.search(rf"^{name}\s*=\s*([0-9.^*() ]+);", text, re.M).group(1)
    return float(eval(expr.replace("^", "**"), {"__builtins__": {}}))
