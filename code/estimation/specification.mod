% =========================================================================
% SOE-TANK Model -- estimation specification shared by
% the two samples: measurement errors, 16 observables, priors of the 40
% estimated parameters. PHI is fixed at 1 (calibration.mod).
% The AR coefficients that are not in estimated_params are in calibration_<sample>.mod;
% those of the monetary shock and of the taxes are zero.
% =========================================================================

shocks;
@#for vars in state - taxes
    var eps_@{vars}; stderr SIG_@{vars};
@#endfor
end;
@#include "errors_" + SAMPLE + ".mod"

% 16 observables matching data/chile_sample_<sample>.mat
varobs gam_Y_obs gam_C_obs gam_I_obs gam_W_obs gam_CG_obs gam_TRG_obs
       R_obs xi_obs pi_obs stb_obs rer_obs
       yCo_obs Rstar_obs ystar_obs pistar_obs pCostar_obs;

% Calibrated values, which Dynare replaces with the prior means.
oo_.calibrated_params = M_.params;

% Estimated parameters: lines are "NAME, shape, mean, sd" or, with a lower bound,
% "NAME, , bound, , shape, mean, sd". The priors are those of the paper.
estimated_params;
    PSI,        gamma_pdf,  0.005,  0.003;
    PSI_CO,     gamma_pdf,  0.005,  0.003;
    PSI_B,      gamma_pdf,  0.008,  0.004;
    PSI_Y,      gamma_pdf,  0.02,   0.01;
    GAMA_G,     beta_pdf,   0.50,   0.20;
    GAMA_CO,    beta_pdf,   0.70,   0.15;
    RHO_zetao,  beta_pdf,   0.75,   0.10;

    RHO_R,      beta_pdf,   0.75,   0.10;
    ALPHA_PI, , 1, , normal_pdf, 1.50, 0.10;    % truncated at 1
    ALPHA_Y,    normal_pdf, 0.125,  0.05;
    VARSIGMA,   beta_pdf,   0.70,   0.10;
    THETA_H,    beta_pdf,   0.50,   0.10;
    THETA_F,    beta_pdf,   0.50,   0.10;
    THETA_W,    beta_pdf,   0.50,   0.10;
    ETA,        inv_gamma_pdf, 1.50, 0.25;
    ETASTAR,    inv_gamma_pdf, 0.25, 0.10;
    GAMA, , 0, , normal_pdf, 4.00,  1.50;       % truncated at 0
    NU,         beta_pdf,   0.50,   0.25;
    VARTHETA_W, beta_pdf,   0.50,   0.15;
    VARTHETA_H, beta_pdf,   0.50,   0.15;
    VARTHETA_F, beta_pdf,   0.50,   0.15;

    RHO_v,      beta_pdf,   0.75,   0.10;
    RHO_u,      beta_pdf,   0.75,   0.10;
    RHO_a,      beta_pdf,   0.375,  0.10;
    RHO_zetau,  beta_pdf,   0.75,   0.10;
    RHO_z,      beta_pdf,   0.75,   0.10;

    stderr eps_v,       inv_gamma_pdf, 0.01, inf;
    stderr eps_u,       inv_gamma_pdf, 0.01, inf;
    stderr eps_xiCG,    inv_gamma_pdf, 0.005, inf;
    stderr eps_xiTR,    inv_gamma_pdf, 0.005, inf;
    stderr eps_z,       inv_gamma_pdf, 0.01, inf;
    stderr eps_a,       inv_gamma_pdf, 0.01, inf;
    stderr eps_eR,      inv_gamma_pdf, 0.0025, inf;
    stderr eps_zetao,   inv_gamma_pdf, 0.0025, inf;
    stderr eps_zetau,   inv_gamma_pdf, 0.0025, inf;
    stderr eps_Rstar,   inv_gamma_pdf, 0.005, inf;
    stderr eps_pistar,  inv_gamma_pdf, 0.01, inf;
    stderr eps_pCostar, inv_gamma_pdf, 0.05, inf;
    stderr eps_yCo,     inv_gamma_pdf, 0.01, inf;
    stderr eps_ystar,   inv_gamma_pdf, 0.01, inf;
end;

