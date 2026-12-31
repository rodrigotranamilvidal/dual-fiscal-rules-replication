"""Makes the tables and figures of the model at the parameter values in code/model/parameters.json.

    python run_all.py              # solves the model (MATLAB, Dynare 7.2) and makes the outputs in output/
    python run_all.py --estimate   # also estimates the model; off by default, needs data that this package does not include

The outputs are compared with the reference copies in expected/. Tables are compared as text (line endings aside); figures
are compared by the numbers inside the PDF, because a different solution or library changes the bytes of the file.
"""
import argparse
import re
import shutil
import subprocess
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "output"
EXPECTED = ROOT / "expected"
MODEL = ROOT / "code" / "model"
ESTIMATION = ROOT / "code" / "estimation"
REPORTING = ROOT / "code" / "reporting"
DATA_FILES = ["data/chile_sample_full.mat", "data/chile_sample_precovid.mat"]
TABLES = ["macros_results", "table_5_1_occbin_stress", "table_a_piecewise", "table_5_2_fx_sweep",
          "table_5_3_shock_scenarios", "table_6_1_robustness", "table_a_psib_sweep", "table_c2_variance",
          "table_multipliers"]
FIGURES = ["fig2_linear_vs_occbin", "fig3_fx_amplifier", "fig4_welfare_frontier", "fig5_public_consumption",
           "fig_irf_appendix"]
FIGURE_TOLERANCE = 1e-3   # in the units of the PDF (points), for the numbers of the figures
failed = []


def step(name, function, *args):
    print("==", name, flush=True)
    try:
        function(*args)
    except Exception as error:
        print(f"   failed: {type(error).__name__}: {error}")
        failed.append(name)


def matlab(command):
    """Runs one command of code/model in MATLAB (with Dynare 7.2)."""
    subprocess.run(["matlab", "-batch", command], cwd=MODEL, check=True)


def python(program, *args):
    subprocess.run([sys.executable, str(REPORTING / program), *map(str, args)], check=True)


def simulate():
    """Solves the model at the parameter values of code/model/parameters.json (both samples)."""
    matlab("run_simulations(load_parameters(), 1000)")
    if not (OUTPUT / "simulations.json").exists():
        raise FileNotFoundError("output/simulations.json was not written")


def tables_and_figures():
    python("generate_results.py", "--results", OUTPUT / "simulations.json", "--outdir", OUTPUT)


def impulse_responses():
    """Impulse responses and multipliers at the point values of the full sample."""
    matlab("run_irf()")
    python("make_irf_appendix.py", OUTPUT / "irf.json", OUTPUT)


def variance_decomposition():
    """Variance decomposition at the point values of both samples."""
    matlab("run_variance()")
    python("make_variance_table.py", OUTPUT / "variance.json", OUTPUT)


def estimate():
    """Estimates the two samples with Dynare: posterior mode, then Metropolis-Hastings. The results stay in
    code/estimation/; this package keeps no copy of them and does not make the tables that report them."""
    missing = [f for f in DATA_FILES if not (ROOT / f).exists()]
    if missing:
        raise FileNotFoundError(f"missing data: {', '.join(missing)} (see data/README.md)")
    for sample in ("full", "precovid"):
        subprocess.run(["matlab", "-batch", f"dynare estimate_{sample}.mod -DMODE_COMPUTE=4 -DMH_REPLIC=100000 "
                                            "console nograph"], cwd=ESTIMATION, check=True)


def pdf_numbers(path):
    """The numbers of the drawing: numbers of the decompressed page streams, in order."""
    data = path.read_bytes()
    streams = []
    for match in re.finditer(rb"stream\r?\n(.*?)\r?\nendstream", data, flags=re.S):
        try:
            streams.append(zlib.decompressobj().decompress(match.group(1)))
        except zlib.error:
            streams.append(match.group(1))
    return [float(x) for x in re.findall(rb"-?\d+\.\d+|-?\d+", b"\n".join(streams))]


def same_table(new, reference):
    a, b = (p.read_bytes().replace(b"\r\n", b"\n") for p in (new, reference))
    return a == b


def table_difference(new, reference):
    if not new.exists():
        return "not made"
    a, b = (p.read_text(encoding="utf-8").splitlines() for p in (new, reference))
    if len(a) != len(b):
        return f"different number of lines ({len(a)}, in expected/ {len(b)})"
    pairs = [(x, y) for x, y in zip(a, b) if x != y]
    return f"{len(pairs)} of {len(a)} lines differ"


def figure_difference(new, reference):
    """None if the numbers of the two drawings are equal within FIGURE_TOLERANCE, else a description."""
    if not new.exists():
        return "not made"
    a, b = pdf_numbers(new), pdf_numbers(reference)
    if len(a) != len(b):
        return f"different number of values ({len(a)}, in expected/ {len(b)})"
    gap = max((abs(x - y) for x, y in zip(a, b)), default=0.0)
    return None if gap <= FIGURE_TOLERANCE else f"largest difference in the numbers {gap:.4g}"


def compare(kind, names, suffix):
    """Prints the result for one kind of output and returns True if all of them agree with expected/."""
    print(f"{kind.capitalize()}:")
    ok = True
    for name in names:
        new, reference = OUTPUT / kind / (name + suffix), EXPECTED / kind / (name + suffix)
        if kind == "tables":
            difference = None if same_table(new, reference) else table_difference(new, reference)
        else:
            difference = figure_difference(new, reference)
        print(f"   {name}: {'equal' if difference is None else difference}")
        ok = ok and difference is None
    return ok


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--estimate", action="store_true", help="also estimate the model (needs the data files)")
    options = parser.parse_args()
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    (OUTPUT / "tables").mkdir(parents=True)
    (OUTPUT / "figures").mkdir()
    step("Solution of the model and simulations", simulate)
    step("Tables and figures of the simulations", tables_and_figures)
    step("Impulse responses and multipliers", impulse_responses)
    step("Variance decomposition", variance_decomposition)
    if options.estimate:
        step("Estimation of both samples", estimate)
    ok = [compare("tables", TABLES, ".tex"), compare("figures", FIGURES, ".pdf")]
    print(f"Steps that failed: {len(failed)}", *failed)
    sys.exit(bool(failed) or not all(ok))
