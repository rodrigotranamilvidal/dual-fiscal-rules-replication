function sc = run_scenario(M_, options_, oo_, shocks, T, overrides, use_threshold)
if nargin < 6, overrides = {}; end
if nargin < 7, use_threshold = true; end
for k = 1:2:numel(overrides)
    i = strcmp(M_.param_names, overrides{k}); assert(any(i), 'Unknown parameter %s', overrides{k});
    M_.params(i) = overrides{k+1};
end
[ss, M_.params, bad] = feval([M_.fname '.steadystate'], oo_.steady_state, oo_.exo_steady_state, M_.params);
assert(~any(bad), 'Steady state failed');
oo_.steady_state = ss;
[oo_.dr, info, M_.params] = resol(0, M_, options_, oo_.dr, ss, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1) == 0, 'First-order solution failed (info=%d)', info(1));
S = zeros(max(shocks(:,1)), M_.exo_nbr);
for k = 1:size(shocks,1), S(shocks(k,1), shocks(k,2)) = S(shocks(k,1), shocks(k,2)) + shocks(k,3); end
o = options_; o.occbin.simul.SHOCKS = S; o.occbin.simul.periods = T; sc.alg = 1;
o.occbin.simul.maxit = 200; o.occbin.simul.curb_retrench = 0;
[~, ob] = occbin.solver(M_, o, oo_.dr, ss, oo_.exo_steady_state, oo_.exo_det_steady_state);
if ob.error_flag ~= 0
    o.occbin.simul.maxit = 400; o.occbin.simul.curb_retrench = 1; sc.alg = 2;
    [~, ob] = occbin.solver(M_, o, oo_.dr, ss, oo_.exo_steady_state, oo_.exo_det_steady_state);
end
sc.error_flag = ob.error_flag; sc.T = T; sc.path = struct(); sc.ss = struct();
if ~use_threshold, X = ob.linear; elseif ob.error_flag == 0, X = ob.piecewise; else, X = []; end
for v = 1:M_.orig_endo_nbr
    n = M_.endo_names{v}; sc.ss.(n) = ss(v);
    if ~isempty(X), sc.path.(n) = X(1:T, v); end
end
for q = {'BETTA','VARSIGMA','CHI_G','KAPPA','PHI','OMEGA','DEBT_CAP','DEBT_RELAX'}
    sc.par.(q{1}) = M_.params(strcmp(M_.param_names, q{1}));
end
sc.min_cut = NaN; sc.active_quarters = 0;
if use_threshold && ~isempty(X)
    q = sc.path; z = sc.ss; acg = M_.params(strcmp(M_.param_names, 'ALPHA_CG'));
    cut = (q.gtil + z.gtil*(acg*(q.xiCG/z.xiCG - 1) + (1-acg)*(q.xiTR/z.xiTR - 1)) - q.cG - q.tr)/(z.pY*z.y);
    active = abs(cut) > 1e-8; sc.active_quarters = sum(active);
    if any(active), sc.min_cut = min(cut(active)); end
    assert(~any(cut < -1e-8), 'Negative corrective cut: minimum %.3e of GDP', min(cut));
end
if ~isempty(X)
    sc.quarters_above = sum(sc.path.debt_gdp > sc.par.DEBT_CAP); sc.peak_debt = max(sc.path.debt_gdp);
end
end
