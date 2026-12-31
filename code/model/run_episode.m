function sc = run_episode(NL, shocks, T, overrides)
if nargin < 4, overrides = {}; end
M = NL.M; o = NL.options; oo = NL.oo; o.periods = T;
for k = 1:2:numel(overrides)
    i = strcmp(M.param_names, overrides{k}); assert(any(i), 'Unknown parameter %s', overrides{k});
    M.params(i) = overrides{k+1};
end
[ss, M.params, bad] = feval([M.fname '.steadystate'], oo.steady_state, zeros(M.exo_nbr,1), M.params);
assert(~any(bad), 'Steady state failed');
par = @(n) M.params(strcmp(M.param_names, n));
cap = par('DEBT_CAP'); relax = par('DEBT_RELAX'); id = strcmp(M.endo_names, 'debt_gdp');
nq = max(cellfun(@numel, shocks(:,2))); X = ss; reg = zeros(T+nq,1); sc.gap = 0; sc.error_flag = false; sc.iterations = 0;
TOLS = [1e-3 2e-4];
for q = 1:nq
    ex = zeros(1, M.exo_nbr);
    for k = 1:size(shocks,1)
        if numel(shocks{k,2}) >= q, ex(strcmp(M.exo_names, shocks{k,1})) = shocks{k,2}(q); end
    end
    TOL = TOLS(end - (q < nq)); guess = []; seen = {}; best = inf; after = 0;
    for it = 1:60
        try
            Y = solve_pf(M, o, oo, ss, X(:,end), ex, reg(q:q+T-1), T, guess);
        catch err
            if q > 1 || any(reg), rethrow(err); end
            reg(2:41) = 1;
            Y = solve_pf(M, o, oo, ss, X(:,end), ex, reg(q:q+T-1), T, guess);
        end
        guess = Y;
        d = [X(id,2:end), Y(id,2:T+1)]';
        gap = regime_gap(d, reg, cap, relax);
        if gap < best, best = gap; bestY = Y; bestreg = reg; end
        if gap == 0, break; end
        new = regime_path(d, cap, relax); new = [new; zeros(T+nq-numel(new),1)];
        if after > 0 || any(cellfun(@(z) isequal(z,new), seen))
            after = after + 1; e = find(reg, 1); if isempty(e), e = find(new, 1); end
            if best < TOL && gap > best, break; end
            new = regime_path(d, cap, relax, e); new = [new; zeros(T+nq-numel(new),1)];
            if isequal(new, reg), new(e) = 0; end
            reg = new;
        else
            seen{end+1} = reg; reg = new;
        end
    end
    Y = bestY; reg = bestreg; sc.gap = max(sc.gap, best); sc.error_flag = sc.error_flag || best >= TOL; sc.iterations = sc.iterations + it;
    if q < nq, X = [X, Y(:,2)]; else, X = [X, Y(:,2:T+2-q)]; end
end
X = X(:,2:end); sc.T = T; sc.path = struct(); sc.ss = struct();
for v = 1:M.orig_endo_nbr
    n = M.endo_names{v}; sc.ss.(n) = ss(v); sc.path.(n) = X(v,:)';
end
for n = {'BETTA','VARSIGMA','CHI_G','KAPPA','PHI','OMEGA','DEBT_CAP','DEBT_RELAX'}, sc.par.(n{1}) = par(n{1}); end
sc.regime = reg(1:T); sc.quarters_above = sum(sc.path.debt_gdp > cap); sc.peak_debt = max(sc.path.debt_gdp);
end
function X = solve_pf(M, o, oo, ss, init, ex, reg, T, guess)
oo.steady_state = ss; oo.exo_steady_state = zeros(M.exo_nbr,1);
n = M.maximum_lag + T + M.maximum_lead;
oo.deterministic_simulation.controlled_paths_by_period = [];
oo.initial_steady_state = []; oo.initial_exo_steady_state = [];
oo.endo_simul = repmat(ss, 1, n); if ~isempty(guess), oo.endo_simul = guess; end
oo.endo_simul(:,1) = init;
oo.exo_simul = zeros(n, M.exo_nbr); oo.exo_simul(M.maximum_lag+1,:) = ex;
oo.exo_simul(M.maximum_lag+(1:T), strcmp(M.exo_names,'bindx')) = reg;
start = oo;
try, oo = perfect_foresight_solver(M, o, start); ok = oo.deterministic_simulation.status; catch, ok = false; end
if ~ok && ~isempty(guess)
    start.endo_simul = repmat(ss, 1, n); start.endo_simul(:,1) = init;
    oo = perfect_foresight_solver(M, o, start); ok = oo.deterministic_simulation.status;
end
assert(ok, 'Perfect foresight failed'); X = oo.endo_simul;
end
function g = regime_gap(d, reg, cap, relax)
n = min(numel(d), numel(reg)); x = d(1:n-1); was = reg(1:n-1); now = reg(2:n);
v = zeros(size(x));
i = was == 0 & now ~= (x > cap);   v(i) = abs(x(i) - cap) + eps;
i = was == 1 & now ~= ~(x < relax); v(i) = abs(x(i) - relax) + eps;
g = max(v);
end
function r = regime_path(d, cap, relax, entry)
r = zeros(numel(d),1); on = false;
for t = 2:numel(d)
    if nargin > 3 && t <= entry, on = t == entry;
    elseif ~on && d(t-1) > cap, on = true;
    elseif on && d(t-1) < relax, on = false;
    end
    r(t) = on;
end
end
