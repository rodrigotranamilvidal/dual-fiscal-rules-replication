"""Appendix figure (impulse responses) and table (fiscal multipliers), from the output of code/model/run_irf.m.

Usage: python make_irf_appendix.py IRF_JSON OUT_DIR
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

SHOCKS = [("copper_price", "Copper price", "-"), ("gov_consumption", "Government consumption", "--"),
          ("transfers", "Transfers", "-."), ("sovereign_risk", "Sovereign risk", ":"),
          ("currency_premium", "Currency premium", (0, (5, 1, 1, 1)))]
PANELS = [("y", "Output (%)"), ("cR", "Ricardian consumption (%)"), ("cNR", "Hand-to-mouth consumption (%)"),
          ("debt_pp", "Public debt (pp of GDP)"), ("spread_bp", "Sovereign spread (bp)"),
          ("rer", "Real exchange rate (%)")]


def main(json_path: str, out_dir: str) -> None:
    res = json.loads(Path(json_path).read_text(encoding="utf-8"))
    out = Path(out_dir)
    (out / "figures").mkdir(parents=True, exist_ok=True)
    (out / "tables").mkdir(parents=True, exist_ok=True)

    fig, axes = plt.subplots(3, 2, figsize=(7.5, 8.2), sharex=True)
    for ax, (var, title) in zip(axes.flat, PANELS):
        for key, label, style in SHOCKS:
            path = res[key][var]
            ax.plot(range(1, len(path) + 1), path, linestyle=style, linewidth=1.3, label=label)
        ax.axhline(0, color="black", linewidth=0.6)
        ax.set_title(title, fontsize=9)
        ax.tick_params(labelsize=8)
    for ax in axes[-1]:
        ax.set_xlabel("Quarters", fontsize=8)
    handles, labels = axes[0, 0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="lower center", ncol=3, fontsize=8, frameon=False)
    fig.tight_layout(rect=(0, 0.06, 1, 1))
    fig.savefig(out / "figures" / "fig_irf_appendix.pdf", metadata={"CreationDate": None})
    plt.close(fig)

    horizons = res["gov_consumption"]["horizons"]
    lines = [r"\begin{table}[htbp]", r"\centering", r"\caption{Cumulative Fiscal Multipliers}",
             r"\label{tab:multipliers}", r"\begin{tabular}{l" + "c" * len(horizons) + "}", r"\toprule",
             r" & \multicolumn{" + str(len(horizons)) + r"}{c}{Horizon in quarters} \\",
             "Instrument & " + " & ".join(str(h) for h in horizons) + r" \\", r"\midrule"]
    for key, label, _ in SHOCKS[1:3]:
        lines.append(label + " & " + " & ".join(f"${round(m, 2) + 0.0:.2f}$" for m in res[key]["multiplier"]) + r" \\")
    lines += [r"\bottomrule", r"\end{tabular}", r"\begin{minipage}{0.9\linewidth}\vspace{4pt}\footnotesize",
              r"\textit{Notes:} Cumulative change in output divided by the cumulative change in the",
              r"instrument after a one-standard-deviation shock, with the linear rule and public debt at",
              r"41\% of GDP in steady state. Output is valued at its steady-state relative price, so both",
              r"changes are in units of the consumption good.", r"\end{minipage}", r"\end{table}", ""]
    (out / "tables" / "table_multipliers.tex").write_text("\n".join(lines), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
