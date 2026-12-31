@#define main =	[ "lamR",\\
                "lamNR" ,\\
                "c"		,\\
                "cR"    ,\\
                "cNR"   ,\\
                "thetaR" ,\\
                "thetaNR",\\
                "chiR"  ,\\
                "chiNR" ,\\
                "h"		,\\
                "hd"	,\\
                "lam"   ,\\
                "w"		,\\
                "wtil"	,\\
                "mcW"	,\\
                "fW"	,\\
                "DelW"	,\\
                "i"		,\\
                "k"		,\\
                "rK"	,\\
                "q"		,\\
                "yC"	,\\
                "yF"	,\\
                "yH"	,\\
                "xF"	,\\
                "xH"	,\\
                "xHstar",\\
                "bG"    ,\\
                "bGstar",\\
                "pbar"  ,\\
                "d"     ,\\
                "g"     ,\\
                "gtil"  ,\\
                "cG"    ,\\
                "tr"    ,\\
                "R"		,\\
                "xi"	,\\
                "xi_eff",\\
                "pi"	,\\
                "rer"	,\\
                "piS"   ,\\
                "pH"	,\\
                "ptilH"	,\\
                "mcH"   ,\\
                "fH"    ,\\
                "DelH"  ,\\
                "pF"	,\\
                "ptilF"	,\\
                "mcF"   ,\\
                "fF"    ,\\
                "DelF"  ,\\
                "y"     ,\\
                "pY"	,\\
                "bstar"	,\\
                "m"		,\\
                "tb"	,\\
                "debt_gdp",\\
                "debt_lag",\\
                "kG"    ,\\
                "W_R"   ,\\
                "W_NR"  ,\\
                "W"     ]
@#define obs   =	[ "gam_Y_obs"	 ,\\
                      "gam_C_obs"    ,\\
                      "gam_CG_obs"	 ,\\
                      "gam_I_obs"	 ,\\
                      "gam_W_obs"    ,\\
                      "gam_TRG_obs"	 ,\\
                      "R_obs"		 ,\\
                      "xi_obs"		 ,\\
                      "pi_obs"		 ,\\
                      "rer_obs"		 ,\\
                      "stb_obs"		 ,\\
                      "yCo_obs"      ,\\
                      "ystar_obs"    ,\\
                      "Rstar_obs"	 ,\\
                      "pistar_obs"	 ,\\
                      "pCostar_obs"]
@#define state    =	[ "v"		,\\
                      "u"		,\\
                      "xiCG"    ,\\
                      "xiTR"    ,\\
                      "tauC"    ,\\
                      "tauW"    ,\\
                      "tauK"    ,\\
                      "tauD"    ,\\
                      "z"		,\\
                      "a"		,\\
                      "eR"		,\\
                      "zetao"    ,\\
                      "zetau"    ,\\
                      "Rstar"   ,\\
                      "pistar"  ,\\
                      "pCostar" ,\\
                      "yCo"		,\\
                      "ystar"	]
@#define taxes    =	[ "tauC", "tauW", "tauK", "tauD" ]
    @#for vars in main + obs
        var @{vars};
    @#endfor
    @#for vars in state
        var @{vars};
    @#endfor
    @#for vars in state
        varexo eps_@{vars};
    @#endfor
parameters ALPHA DELTA EPSILON_H EPSILON_F EPSILON_W O CHI PHI VARSIGMA PSI
ETA ETASTAR GAMA THETA_W VARTHETA_W THETA_H VARTHETA_H THETA_F VARTHETA_F
RHO_R ALPHA_PI ALPHA_Y BETTA OSTAR OMEGA_TAU OMEGA_TR OMEGA TAU_T ALPHA_CG OMEGA_U
GAMA_G GAMA_CO PSI_CO PSI_B SB ALPHA_G NU KAPPA
PHI_CAP W_CG W_TR DEBT_CAP DEBT_RELAX
RHO_B CHI_G ALPHA_KG DELTA_G nfa_gdp_ss rem_ss PSI_Y
USE_COPPER_RER W_TAUC W_TAUW W_TAUK SCALE_TC SCALE_TW SCALE_TK;
parameters stb_ss sCo_ss sCG_ss sTR_ss;
@#for vars in main + state
    parameters @{vars}_ss;
@#endfor
@#for vars in state
    parameters RHO_@{vars};
@#endfor
@#for vars in state - taxes
    parameters SIG_@{vars};
@#endfor
