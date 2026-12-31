# Replication files: dual fiscal rules, sovereign risk and distributional welfare

Replication of the tables and figures of the model in the paper, with the parameter values written by hand. The default run solves the model and makes the outputs; it does not estimate the model.

```
pip install -r requirements.txt
python run_all.py              # needs MATLAB and Dynare 7.2
python run_all.py --estimate   # also estimates the model; not run by default, needs data not included here
```

Requirements: Python 3.11 or later, MATLAB, and Dynare 7.2. If Dynare is not in the default location, set the environment variable `DYNARE_PATH` to its `matlab` folder.

`run_all.py` writes its outputs to `output/` and compares them with the copies in `expected/`. Tables are compared as text. Figures are compared by the numbers inside the PDF, because a different solver or plotting library changes the bytes of a file.

## Contents

| Folder | Content |
|---|---|
| `code/model/` | Model equations, calibration, steady state, the parameter values (`parameters.json`), and the MATLAB programs that solve the model and produce the simulations, impulse responses and variance decomposition |
| `code/reporting/` | Python programs that turn those results into tables and figures |
| `code/estimation/` | Priors, measurement errors and Dynare estimation files; used only with `--estimate` |
| `expected/` | Reference copies of the outputs of the default run |
| `data/` | Estimation observables that can be redistributed, and notes on the series that are not included |

## Parameter values

`code/model/parameters.json` holds the values of the estimated parameters for the full sample and for the pre-pandemic sample. They are the posterior means reported in the paper, written by hand. Edit this file to explore other values; the default run then reports the differences from `expected/`.

## What the default run makes

Every output is a function of the model at the parameter values above.

| Output | Program |
|---|---|
| `table_5_1_occbin_stress`, `table_5_2_fx_sweep`, `table_5_3_shock_scenarios`, `table_6_1_robustness`, `table_a_piecewise`, `table_a_psib_sweep`, `macros_results` (the numbers quoted in the text) | `code/model/run_simulations.m`, `code/reporting/generate_results.py` |
| `fig2_linear_vs_occbin`, `fig3_fx_amplifier`, `fig4_welfare_frontier`, `fig5_public_consumption` | same |
| `table_multipliers`, `fig_irf_appendix` (impulse responses and fiscal multipliers) | `code/model/run_irf.m`, `code/reporting/make_irf_appendix.py` |
| `table_c2_variance` (variance decomposition) | `code/model/run_variance.m`, `code/reporting/make_variance_table.py` |

Result: 9 tables and 5 figures in `expected/`.

## Not in the default run

- **Estimation outputs** (posterior tables and figures, chains, draws, convergence): these need the posterior chains and draws, which are not published. `--estimate` runs the Dynare estimation of both samples and keeps its results in `code/estimation/`. The programs that turn those results into the posterior tables and figures are not included in this package.
- **Empirical outputs** (the panel and spread regressions, the country local projections, and the data moments): these need the data files listed in `data/README.md`.

## Estimation (`--estimate`)

`--estimate` checks that `data/chile_sample_full.mat` and `data/chile_sample_precovid.mat` exist and stops with a message if they do not. It then runs `code/estimation/estimate_full.mod` and `estimate_precovid.mod` with Dynare (posterior mode, then Metropolis-Hastings). This path has not been run in this package.

## Licence

The code is released under the MIT licence (`LICENSE`). The licence does not cover third-party data.
