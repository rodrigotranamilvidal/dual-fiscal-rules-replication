# Data

`chile_estimation_observables.csv` is the only data file in this package. It holds the permitted observables of the full estimation sample (2001-Q3 to 2025-Q4, 98 rows, one row per quarter, `period` as `YYYY-Qn`). Empty cells are missing values: all eleven columns are missing for 2020 (4 quarters, 44 cells), as in the estimation sample.

The default run (`python run_all.py`) does not read any data file. The file is provided as a reference for the transformed observables; no program in this package reads it.

**Not a full replacement for the estimation sample.** `--estimate` reads `data/chile_sample_full.mat` and `data/chile_sample_precovid.mat`, which contain five observables that cannot be redistributed (see below). This CSV therefore cannot reproduce the estimation. The precovid sample (2001-Q3 to 2019-Q4) is the first 74 rows of the full sample and is not shipped separately.

## Terms and attribution

- **Banco Central de Chile (BCCh) statistics**, through the BCCh statistical database. Series whose producer is the Instituto Nacional de Estadísticas (INE) and that the BCCh distributes are attributed to the INE. Attribution required: Banco Central de Chile.
- **US policy rate** (`Rstar_obs`): BCCh series F019.TPM.TIN.10.M, which the producer code labels as the US policy rate. The producer of the rate is the US Federal Reserve. Attribution required: Banco Central de Chile and the Federal Reserve.

Transformations, computed by the producer code (not in this package):
- Growth rates (`gam_*`, `pi_obs`, `gam_W_obs`): 100 × first difference of the log of the quarterly level; `pi_obs` and `gam_W_obs` are seasonally adjusted with additive quarter-of-year means first.
- `R_obs`, `Rstar_obs`: 100 × log((1 + r/100)^(1/4)).
- `rer_obs`: 100 × log of the level. `stb_obs`: 100 × (exports − imports) / nominal GDP.
- `yCo_obs`: 100 × log of the level, minus a linear trend.
- All columns except `yCo_obs` are demeaned over the sample.

## Columns in `chile_estimation_observables.csv`

| Column | BCCh series code | Description |
|---|---|---|
| `gam_Y_obs` | F032.PIB.FLU.R.CLP.EP18.Z.Z.1.T | Real GDP, growth rate |
| `gam_C_obs` | F033.CPR.FLU.R.CLP.EP18.3.T | Real consumption, growth rate |
| `gam_I_obs` | F033.FKF.FLU.R.CLP.EP18.3.T | Real gross fixed capital formation, growth rate |
| `gam_CG_obs` | F033.COG.FLU.R.CLP.EP18.3.T | Real government consumption, growth rate |
| `gam_W_obs` | F049.RMU.IND.INE1.81.M (before the link date), G049.RMM.IND.INE23.NE.M (after), deflated by G073.IPC.IND.2023.M | Real wage index (INE via BCCh), growth rate, seasonally adjusted |
| `R_obs` | F022.TPM.TIN.D001.NO.Z.D | BCCh monetary policy rate |
| `pi_obs` | G073.IPC.IND.2023.M | CPI inflation, seasonally adjusted |
| `stb_obs` | F033.XBS.FLU.N.CLP.EP18.1.T, F033.IBS.FLU.N.CLP.EP18.1.T, F032.PIB.FLU.N.CLP.EP18.Z.Z.1.T | Trade balance relative to nominal GDP |
| `rer_obs` | F073.TCR.IND.199101.M | Real exchange rate index (log) |
| `yCo_obs` | F032.PIB.FLU.R.CLP.EP18.03.05.3.T | Real output of the copper-mining sector (national accounts), detrended. This is output, not the copper price. |
| `Rstar_obs` | F019.TPM.TIN.10.M | US policy rate (see Terms above) |

## Observables not included, and why

| Observable | Reason | Where to get it |
|---|---|---|
| `xi_obs` (sovereign spread) | Built from the J.P. Morgan EMBI. The EMBI is licensed and is not redistributed. | JP Morgan EMBI (licensed) |
| `gam_TRG_obs` (transfers) | Built from central government operations published by the Budget Office (DIPRES, series F051.AT024 and F051.AT025 as distributed by the BCCh). DIPRES is not on the list of sources this package allows. | Budget Office (DIPRES) |
| `pistar_obs` (external prices) | Built from BCCh F073.IPE.IND.198601.M, an external price index whose compilation sources were not traced | BCCh (F073.IPE.IND.198601.M); producer terms not verified |
| `ystar_obs` (partner output) | Built from BCCh F019.PIB.VPA.09.T, partner GDP growth, whose compilation sources were not traced | BCCh (F019.PIB.VPA.09.T); producer terms not verified |
| `pCostar_obs` (real copper price) | Built from the copper price (London Metal Exchange, BCCh F019.PPB.PRE.40.M) | London Metal Exchange |

## Other files of the estimation and empirical sections

| File | Status |
|---|---|
| `chile_evidence.csv` | Not included. Of its columns, only `Rstar_obs` is permitted, and it is already in this file. The rest come from the EMBI, Cboe (VIX), DIPRES (public debt) and the copper price. |
| `dipres_debt_annual.csv` | Not included. Source: Budget Office (DIPRES). |
| `panel_6countries_quarterly.csv` | Not included. It combines FRED series (commodity prices, and real effective exchange rates that come from BIS), ICE BofA spreads, the EMBI, and World Bank series whose database has not been confirmed. Pending. |
