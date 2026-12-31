function res = run_variance()
% RUN_VARIANCE  Variance of the observables, output and consumption due to each shock, at the
% posterior means of both samples: unconditional and at 40 quarters, in percent. No estimation.
% Writes output/variance.json; code/reporting/make_variance_table.py makes the table.
here = fileparts(mfilename('fullpath')); root = fileparts(fileparts(here));
addpath(here);
out = fullfile(root, 'output', 'variance.json');
assert(~isfile(out), 'Result already exists: %s', out);
P = load_parameters();
H = 40;
res = struct('horizon', H);
res.full = variance_shares(P.full, H, 'full');
res.precovid = variance_shares(P.pre, H, 'precovid');
fid = fopen(out, 'w'); assert(fid > 0); fprintf(fid, '%s\n', jsonencode(res)); fclose(fid);
fprintf('RESULT saved %s\n', out);
end

function r = variance_shares(x, H, label)
r = struct();
%% First-order solution
[M_, options_, oo_] = setup_model(x, label);
% setup_model sets the debt of the simulations; the model as compiled, which it
% leaves in the base workspace, has the values of the sample
compiled = evalin('base', 'M_');
for p = {'debt_gdp_ss','ALPHA_G'}
    i = strcmp(M_.param_names, p{1}); M_.params(i) = compiled.params(i);
end
[ss, M_.params, bad] = feval([M_.fname '.steadystate'], oo_.steady_state, oo_.exo_steady_state, M_.params);
assert(~any(bad), 'Steady state failed in %s', label);
[dr, info, M_.params] = resol(0, M_, options_, oo_.dr, ss, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1) == 0, 'First-order solution failed in %s (info=%d)', label, info(1));

%% Variance of each variable due to each shock
names = {'xi_obs','y','cNR','debt_gdp','gam_Y_obs','gam_C_obs','pi_obs','pCostar_obs','rer_obs','stb_obs'};
rows = cellfun(@(n) find(dr.order_var == find(strcmp(M_.endo_names, n))), names);
states = M_.nstatic + (1:M_.nspred);
A = dr.ghx(states, :); B = dr.ghu(states, :); C = dr.ghx(rows, :); D = dr.ghu(rows, :);
S = M_.Sigma_e; assert(isdiag(S), 'Correlated shocks');
n = numel(rows); m = M_.exo_nbr; V = zeros(n, n, m); F = zeros(n, m);
for j = 1:m
    if S(j,j) == 0, continue; end
    P0 = S(j,j)*(B(:,j)*B(:,j)'); Q = P0; Ak = A; done = false;
    for it = 1:100              % sum of A^i*P0*A^i' by doubling
        Qn = Q + Ak*Q*Ak'; Ak = Ak*Ak;
        done = max(abs(Qn(:) - Q(:))) <= 1e-13*max(1, max(abs(Q(:)))); Q = Qn;
        if done, break; end
    end
    assert(done, 'The variance did not converge in %s (unit root?)', label);
    V(:,:,j) = C*Q*C' + S(j,j)*(D(:,j)*D(:,j)');
    b = B(:,j); F(:,j) = D(:,j).^2;     % forecast error 1 to H quarters ahead
    for h = 2:H, F(:,j) = F(:,j) + (C*b).^2; b = A*b; end
    F(:,j) = S(j,j)*F(:,j);
end
U = zeros(n, m); for j = 1:m, U(:,j) = diag(V(:,:,j)); end
total = sum(V, 3);
ushare = 100*U./sum(U, 2); hshare = 100*F./sum(F, 2);
assert(all(sum(F, 2) <= sum(U, 2)*(1 + 1e-8)), 'Forecast-error variance above the unconditional one');

% The same shares computed by Dynare
o = options_; o.ar = 1; o.hp_filter = 0; o.order = 1; o.nodecomposition = false;
if isempty(o.qz_criterium), o.qz_criterium = 1 + 1e-6; end     % default of stoch_simul
[~, iv] = ismember(names, M_.endo_names);
G = th_autocovariances(dr, iv(:), M_, o, 0);
gap = max(abs(100*G{o.ar+2} - ushare(:, 1:size(G{o.ar+2}, 2))), [], 'all');
CV = conditional_variance_decomposition(M_, o, dr, H, iv(:));
gap40 = max(abs(100*reshape(CV(:,1,:), n, []) - hshare), [], 'all');
fprintf('RESULT %s gap with Dynare: unconditional %.2e, %d quarters %.2e (points)\n', label, gap, H, gap40);
assert(gap < 1e-3 && gap40 < 1e-3, 'Shares differ from those of Dynare in %s', label);

ex = regexprep(M_.exo_names, '^eps_', '');
r.shocks = ex(:)';
for v = 1:n
    r.unconditional.(names{v}) = cell2struct(num2cell(ushare(v,:)'), ex(:), 1);
    r.horizon.(names{v}) = cell2struct(num2cell(hshare(v,:)'), ex(:), 1);
end

end
