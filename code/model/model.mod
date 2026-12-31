@#include "declarations.mod"
@#include "calibration.mod"
@#include "calibration_full.mod"
@#include "equilibrium.mod"
@#include "steady_state.mod"
occbin_constraints;
    name 'debt_cap'; bind debt_lag > DEBT_CAP; relax debt_lag < DEBT_RELAX;
end;
shocks;
@#for vars in state - taxes
    var eps_@{vars}; stderr SIG_@{vars};
@#endfor
end;
steady;
check;
occbin_setup(simul_maxit=200, simul_periods=40);
