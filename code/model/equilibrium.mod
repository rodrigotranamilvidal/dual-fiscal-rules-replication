model;
lamR*(1+tauC)=(cR-VARSIGMA*cR(-1)/a(-1))^(-1);
lamR=BETTA/a*R*v(+1)/v*lamR(+1)/pi(+1);
lamR=BETTA/a*Rstar*xi*exp((zetau-zetau_ss)/zetau_ss)*v(+1)/v*piS(+1)*lamR(+1)/pi(+1);
q=BETTA/a*v(+1)/v*lamR(+1)/lamR*((1-tauK(+1))*rK(+1)+tauK(+1)*DELTA+q(+1)*(1-DELTA));
1/q=(1-GAMA/2*(i/i(-1)*a(-1)-a_ss)^2-GAMA*(i/i(-1)*a(-1)-a_ss)*i/i(-1)*a(-1))*u
        +BETTA/a*GAMA*v(+1)/v*lamR(+1)/lamR*q(+1)/q*(i(+1)/i*a-a_ss)*(i(+1)/i*a)^2*u(+1);
k=(1-DELTA)*k(-1)/a(-1)+(1-GAMA/2*(i/i(-1)*a(-1)-a_ss)^2)*u*i;
lamNR*(1+tauC)=(cNR-VARSIGMA*cNR(-1)/a(-1))^(-1);
(1+tauC)*cNR=(1-tauW)*w*h-OMEGA_TAU/OMEGA*TAU_T*pY*y+OMEGA_TR/OMEGA*tr;
thetaR = chiR*(cR-VARSIGMA*cR(-1)/a(-1))^(-1);
thetaNR = chiNR*(cNR-VARSIGMA*cNR(-1)/a(-1))^(-1);
chiR = chiR(-1)^(1-NU)*(cR-VARSIGMA*cR(-1)/a(-1))^NU;
chiNR = chiNR(-1)^(1-NU)*(cNR-VARSIGMA*cNR(-1)/a(-1))^NU;
lam=(1-OMEGA_U)*lamR+OMEGA_U*lamNR;
(1-tauW)*w*lam*mcW=((1-OMEGA_U)*thetaR+OMEGA_U*thetaNR)*KAPPA*h^PHI;
h=hd*DelW;
fW=mcW*wtil^(-EPSILON_W*(1+PHI))*hd
        +BETTA*THETA_W*v(+1)/v*lam(+1)/lam*(1-tauW(+1))/(1-tauW)
        *(pi^VARTHETA_W*pi_ss^(1-VARTHETA_W)/pi(+1))^(-EPSILON_W*(1+PHI))
        *(wtil/wtil(+1))^(-EPSILON_W*(1+PHI))*(w/w(+1))^(-1-EPSILON_W*(1+PHI))*fW(+1);
fW=wtil^(1-EPSILON_W)*hd*(EPSILON_W-1)/EPSILON_W
        +BETTA*THETA_W*v(+1)/v*lam(+1)/lam*(1-tauW(+1))/(1-tauW)
        *(pi^VARTHETA_W*pi_ss^(1-VARTHETA_W)/pi(+1))^(1-EPSILON_W)
        *(wtil/wtil(+1))^(1-EPSILON_W)*(w/w(+1))^-EPSILON_W*fW(+1);
1=(1-THETA_W)*wtil^(1-EPSILON_W)+THETA_W*(w(-1)/w*pi(-1)^VARTHETA_W*pi_ss^(1-VARTHETA_W)/pi)^(1-EPSILON_W);
yC=((1-O)^(1/ETA)*xH^((ETA-1)/ETA)+O^(1/ETA)*xF^((ETA-1)/ETA))^(ETA/(ETA-1));
xH=(1-O)*pH^(-ETA)*yC;
xF=O*pF^(-ETA)*yC;
yH*DelH=z*(kG(-1)/a(-1))^ALPHA_KG*(k(-1)/a(-1))^ALPHA*(a*hd)^(1-ALPHA);
yF=xF;
hd=(1-ALPHA)/ALPHA*rK/w*k(-1)/a(-1);
mcH=rK^ALPHA*w^(1-ALPHA)/(pH*z*(kG(-1)/a(-1))^ALPHA_KG*a^(1-ALPHA))/(ALPHA^ALPHA*(1-ALPHA)^(1-ALPHA));
mcF=rer/pF;
fH=ptilH^-EPSILON_H*yH*mcH
        +BETTA*THETA_H*v(+1)/v*lamR(+1)/lamR*(1+tauC)/(1+tauC(+1))
        *(pi^VARTHETA_H*pi_ss^(1-VARTHETA_H)/pi(+1))^-EPSILON_H
        *(ptilH/ptilH(+1))^-EPSILON_H*(pH/pH(+1))^(-1-EPSILON_H)*fH(+1);
fH=ptilH^(1-EPSILON_H)*yH*(EPSILON_H-1)/EPSILON_H
        +BETTA*THETA_H*v(+1)/v*lamR(+1)/lamR*(1+tauC)/(1+tauC(+1))
        *(pi^VARTHETA_H*pi_ss^(1-VARTHETA_H)/pi(+1))^(1-EPSILON_H)
        *(ptilH/ptilH(+1))^(1-EPSILON_H)*(pH/pH(+1))^-EPSILON_H*fH(+1);
1=THETA_H*(pH(-1)/pH*pi(-1)^VARTHETA_H*pi_ss^(1-VARTHETA_H)/pi)^(1-EPSILON_H)+(1-THETA_H)*ptilH^(1-EPSILON_H);
fF=ptilF^-EPSILON_F*yF*mcF
        +BETTA*THETA_F*v(+1)/v*lamR(+1)/lamR*(1+tauC)/(1+tauC(+1))
        *(pi^VARTHETA_F*pi_ss^(1-VARTHETA_F)/pi(+1))^-EPSILON_F
        *(ptilF/ptilF(+1))^-EPSILON_F*(pF/pF(+1))^(-1-EPSILON_F)*fF(+1);
fF=ptilF^(1-EPSILON_F)*yF*(EPSILON_F-1)/EPSILON_F
        +BETTA*THETA_F*v(+1)/v*lamR(+1)/lamR*(1+tauC)/(1+tauC(+1))
        *(pi^VARTHETA_F*pi_ss^(1-VARTHETA_F)/pi(+1))^(1-EPSILON_F)
        *(ptilF/ptilF(+1))^(1-EPSILON_F)*(pF/pF(+1))^-EPSILON_F*fF(+1);
1=THETA_F*(pF(-1)/pF*pi(-1)^VARTHETA_F*pi_ss^(1-VARTHETA_F)/pi)^(1-EPSILON_F)+(1-THETA_F)*ptilF^(1-EPSILON_F);
gtil/(pY*y)=(R(-1)-1)*bG(-1)/pi/(a(-1)*pY*y)+(Rstar(-1)*xi_eff(-1)-1)*rer*bGstar(-1)/pistar/(a(-1)*pY*y)
+CHI*((1-GAMA_CO)*((1-USE_COPPER_RER)*pF+USE_COPPER_RER*rer)*pCostar*yCo+GAMA_CO*rer*pbar*yCo)/(pY*y)
+(1-GAMA_G)*(tauC*c+tauW*w*h+tauK*(rK-DELTA)*k(-1)/a(-1)+tauD*d+TAU_T*pY*y)/(pY*y)
+GAMA_G*(tauC*c_ss+tauW*w_ss*h_ss+tauK*(rK_ss-DELTA)*k_ss/a_ss+tauD*d_ss+TAU_T*pY_ss*y_ss)/(pY*y)-SB;
log(pbar)=1/40*(1-RHO_pCostar^40)/(1-RHO_pCostar)*log(pCostar/pCostar_ss)+log(pCostar_ss);
rer*bGstar=ALPHA_G*(bG+rer*bGstar);
debt_gdp = -(bG + rer*bGstar)/(4*pY*y);
debt_lag = debt_gdp(-1);
g+bG+rer*bGstar=R(-1)/pi*bG(-1)/a(-1)+Rstar(-1)*xi_eff(-1)/pistar*rer*bGstar(-1)/a(-1)
+tauC*c+tauW*w*h+tauK*(rK-DELTA)*k(-1)/a(-1)+tauD*d+TAU_T*pY*y+CHI*((1-USE_COPPER_RER)*pF+USE_COPPER_RER*rer)*pCostar*yCo;
[name='cg_rule', relax='debt_cap']
cG=ALPHA_CG*gtil*xiCG;
[name='cg_rule', bind='debt_cap']
cG=ALPHA_CG*gtil*xiCG - W_CG*PHI_CAP*pY_ss*y_ss*(debt_lag - DEBT_RELAX);
[name='tr_rule', relax='debt_cap']
tr=(1-ALPHA_CG)*gtil*xiTR;
[name='tr_rule', bind='debt_cap']
tr=(1-ALPHA_CG)*gtil*xiTR - W_TR*PHI_CAP*pY_ss*y_ss*(debt_lag - DEBT_RELAX);
g=cG+tr;
R/R_ss=(R(-1)/R_ss)^RHO_R*((pi/pi_ss)^ALPHA_PI*(y/y(-1))^ALPHA_Y)^(1-RHO_R)*eR;
xi=xi_ss*exp(-PSI*(rer*bstar - rer_ss*bstar_ss)/(4*pY_ss*y_ss) - PSI_CO*log(pCostar/pCostar_ss) + PSI_B*(debt_gdp - debt_gdp_ss) - PSI_Y*log(y/y_ss) + (zetao-zetao_ss)/zetao_ss);
rer*bstar=rer*bstar(-1)/a(-1)/pistar*Rstar(-1)*xi_eff(-1)+tb-(1-CHI)*rer*pCostar*yCo+rem_ss;
rer/rer(-1)=piS*pistar/pi;
xHstar=OSTAR*(pH/rer)^-ETASTAR*ystar;
xi_eff = (1-RHO_B)*xi + RHO_B*xi_eff(-1);
kG = (1-DELTA_G)*kG(-1)/a(-1) + cG;
DelW=(1-THETA_W)*wtil^-EPSILON_W+THETA_W*(w(-1)/w*pi(-1)^VARTHETA_W*pi_ss^(1-VARTHETA_W)/pi)^-EPSILON_W*DelW(-1);
DelH=(1-THETA_H)*ptilH^-EPSILON_H+THETA_H*(pH(-1)/pH*pi(-1)^VARTHETA_H*pi_ss^(1-VARTHETA_H)/pi)^-EPSILON_H*DelH(-1);
DelF=(1-THETA_F)*ptilF^-EPSILON_F+THETA_F*(pF(-1)/pF*pi(-1)^VARTHETA_F*pi_ss^(1-VARTHETA_F)/pi)^-EPSILON_F*DelF(-1);
m=yF*DelF;
W_R  = log(cR - VARSIGMA*cR(-1)/a(-1)) + CHI_G*log(cG) - KAPPA*thetaR*h^(1+PHI)/(1+PHI) + BETTA*W_R(+1);
W_NR = log(cNR - VARSIGMA*cNR(-1)/a(-1)) + CHI_G*log(cG) - KAPPA*thetaNR*h^(1+PHI)/(1+PHI) + BETTA*W_NR(+1);
W    = OMEGA*W_NR + (1-OMEGA)*W_R;
tb=pH*xHstar+rer*pCostar*yCo-rer*m;
y=c+i+cG+xHstar+yCo-m;
pY*y=c+i+cG+tb;
yH=xH+xHstar;
yC=c+i+cG;
c=(1-OMEGA)*cR+OMEGA*cNR;
d=c+i+cG+tb-rer*pCostar*yCo-rK*k(-1)/a(-1)-w*hd;
gam_Y_obs   = 100*log(y/y(-1)*a(-1)/a_ss);
gam_C_obs   = 100*log(c/c(-1)*a(-1)/a_ss);
gam_I_obs   = 100*log(i/i(-1)*a(-1)/a_ss);
gam_W_obs   = 100*log(w/w(-1)*a(-1)/a_ss);
R_obs       = 100*log(R/R_ss);
xi_obs      = 100*log(xi/xi_ss);
pi_obs      = 100*log(pi/pi_ss);
rer_obs     = 100*log(rer/rer_ss);
gam_CG_obs  = 100*log(cG/cG(-1)*a(-1)/a_ss);
gam_TRG_obs = 100*log(tr/tr(-1)*a(-1)/a_ss);
yCo_obs     = 100*log(yCo/yCo_ss);
Rstar_obs   = 100*log(Rstar/Rstar_ss);
pistar_obs  = 100*log(pistar/pistar_ss);
pCostar_obs = 100*log(pCostar/pCostar_ss);
ystar_obs   = 100*log(ystar/ystar_ss);
stb_obs     = 100*(tb/(pY*y)-stb_ss);
@#for x in ["v","u","xiCG","xiTR","tauD","z","a","eR","zetao","zetau","Rstar","pistar","pCostar","yCo","ystar"]
    log(@{x}/@{x}_ss) = RHO_@{x}*log(@{x}(-1)/@{x}_ss) + eps_@{x};
@#endfor
[name='tauC_ar', relax='debt_cap']
log(tauC/tauC_ss) = RHO_tauC*log(tauC(-1)/tauC_ss) + eps_tauC;
[name='tauC_ar', bind='debt_cap']
log(tauC/tauC_ss) = RHO_tauC*log(tauC(-1)/tauC_ss) + eps_tauC + W_TAUC*SCALE_TC*(debt_lag - DEBT_RELAX);
[name='tauW_ar', relax='debt_cap']
log(tauW/tauW_ss) = RHO_tauW*log(tauW(-1)/tauW_ss) + eps_tauW;
[name='tauW_ar', bind='debt_cap']
log(tauW/tauW_ss) = RHO_tauW*log(tauW(-1)/tauW_ss) + eps_tauW + W_TAUW*SCALE_TW*(debt_lag - DEBT_RELAX);
[name='tauK_ar', relax='debt_cap']
log(tauK/tauK_ss) = RHO_tauK*log(tauK(-1)/tauK_ss) + eps_tauK;
[name='tauK_ar', bind='debt_cap']
log(tauK/tauK_ss) = RHO_tauK*log(tauK(-1)/tauK_ss) + eps_tauK + W_TAUK*SCALE_TK*(debt_lag - DEBT_RELAX);
end;
