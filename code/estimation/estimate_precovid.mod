% =========================================================================
% SOE-TANK Model -- estimation, sample up to 2019 (2001Q3-2019Q4)
% Equations, calibration and steady state: code/model (single source).
% Without an occbin_constraints block the 45% debt threshold never binds
% (occbin_debt_cap_bind = 0), so the model estimated is the linear rule.
% Calibration of the sample: code/model/calibration_precovid.mod
% Not run by default. The option --estimate of run_all.py runs it with
% -DMODE_COMPUTE=4 -DMH_REPLIC=100000 and needs data/chile_sample_precovid.mat (data/README.md).
% Dynare 7.2 | Run from: code/estimation/
% =========================================================================

@#ifndef MODE_COMPUTE
@#define MODE_COMPUTE = 0
@#endif
@#ifndef MH_REPLIC
@#define MH_REPLIC = 0
@#endif

@#define SAMPLE = "precovid"
@#include "../model/declarations.mod"
@#include "../model/calibration.mod"
@#include "../model/calibration_" + SAMPLE + ".mod"
@#include "../model/equilibrium.mod"
@#include "../model/steady_state.mod"
@#include "specification.mod"

estimation(
    datafile           = '../../data/chile_sample_precovid.mat',
    first_obs          = 1,
    nobs               = 74,
    mode_compute       = @{MODE_COMPUTE},
    mh_replic          = @{MH_REPLIC},
    mh_nblocks         = 2,
    mh_drop            = 0.3,
    mh_jscale          = 0.35,
    nograph,
    moments_varendo,
    conditional_variance_decomposition = [1 4 8 16]
) gam_Y_obs gam_C_obs gam_I_obs gam_W_obs gam_CG_obs gam_TRG_obs
  R_obs xi_obs pi_obs stb_obs rer_obs
  yCo_obs Rstar_obs ystar_obs pistar_obs pCostar_obs;
