function res = run_simulations(post, T)
t0 = tic; here = fileparts(mfilename('fullpath')); addpath(here);
OUT = fullfile(fileparts(fileparts(here)), 'output', 'simulations.json');
assert(~isfile(OUT), 'Result already exists: %s', OUT);
if nargin < 3, T = 1000; end
assert(isfield(post, 'full') && all(ismember(fieldnames(post), {'full','pre'})), 'post has the fields full and, optionally, pre');
pm = post.full; R1 = {'W_CG',1,'W_TR',0};
two = @(a,b,c) {'eps_pCostar', a*pm.SIG_pCostar*[1 1]; 'eps_ystar', b*pm.SIG_ystar*[1 1]; 'eps_zetau', c*pm.SIG_zetau*[1 1]};
stress = two(-3,-2,1);
pol = {'linear_rule',{'PHI_CAP',0}; 'benchmark',{}; 'reform1',R1; 'transfers_only',{'W_CG',0,'W_TR',1}; ...
       'reform2a',{'PHI_CAP',0.40}; 'reform2b',{'DEBT_CAP',0.47,'DEBT_RELAX',0.465}; ...
       'reform3a',{'ALPHA_G',0.15}; 'reform3b',{'ALPHA_G',0}};
fx = [0 0.20 0.35 0.50];
rob = {'phi_020',{'PHI_CAP',0.2}; 'phi_040',{'PHI_CAP',0.4}; 'phi_120',{'PHI_CAP',1.2}; ...
       'relax_440',{'DEBT_RELAX',0.44}; ...
       'long_debt',{'RHO_B',0.95}; 'copper_import_price',{'USE_COPPER_RER',0}; ...
       'no_public_capital',{'ALPHA_KG',0}; 'nfa_zero',{'nfa_gdp_ss',0}; ...
       'psi_b_x05',{'PSI_B',0.5*pm.PSI_B}; 'psi_b_x15',{'PSI_B',1.5*pm.PSI_B}; ...
       'psi_b_x20',{'PSI_B',2*pm.PSI_B}; 'psi_b_x30',{'PSI_B',3*pm.PSI_B}; ...
       'tax_consumption',{'W_CG',0.27,'W_TR',0.23,'W_TAUC',0.5}; 'tax_labor',{'W_CG',0.27,'W_TR',0.23,'W_TAUW',0.5}; ...
       'tax_capital',{'W_CG',0.27,'W_TR',0.23,'W_TAUK',0.5}};
if isfield(post, 'pre'), Mp = setup_model(post.pre, 'precovid'); end
[Ml, ol, ool] = setup_model(pm);
cal = @(n) Ml.params(strcmp(Ml.param_names, n));
fx(fx == 0.35) = cal('ALPHA_G');
for om = [0.35 0.50 0.65]
    rob(end+1,:) = {sprintf('omega_%03d',100*om), {'OMEGA',om,'OMEGA_TR',cal('OMEGA_TR')/cal('OMEGA')*om,'OMEGA_TAU',cal('OMEGA_TAU')/cal('OMEGA')*om}};
end
rob(end+1,:) = {'policy_rate_580', {'R_ss',1.058^.25,'Rstar_ss',cal('Rstar_ss')*1.058^.25/cal('R_ss')}};
if isfield(post, 'pre')
    assert(isequal(Mp.param_names, Ml.param_names), 'The two samples have different parameters');
    k = find(Mp.params ~= Ml.params)'; assert(~any(ismember({'debt_gdp_ss','ALPHA_G'}, Ml.param_names(k))), 'Different initial debt');
    rob(end+1,:) = {'sample_pre', reshape([reshape(Ml.param_names(k), 1, []); num2cell(reshape(Mp.params(k), 1, []))], 1, [])};
end
S = [];
for k = 1:size(stress,1), for t = 1:2, S = [S; t find(strcmp(Ml.exo_names, stress{k,1})) stress{k,2}(t)]; end, end
for c = 1:size(pol,1), res.piecewise.(pol{c,1}) = pack(run_scenario(Ml, ol, ool, S, T, pol{c,2}), pol{c,1}, 'pw'); end
NL = setup_nonlinear(Ml);
jobs = cell(0,5);
for c = 1:size(pol,1), jobs(end+1,:) = {'policy', pol{c,1}, stress, pol{c,2}, {}}; end
for m = fx, jobs(end+1,:) = {'fx', sprintf('fx_%02d', round(100*m)), stress, {'ALPHA_G',m}, R1}; end
scen = {'copper_only',two(-3,0,0); 'sovereign_only',{'eps_zetao',2*pm.SIG_zetao*[1 1]}; 'milder',two(-2,-1,1); 'severe',two(-4,-2,1); ...
        'with_sovereign',[stress; {'eps_zetao',pm.SIG_zetao*[1 1]}]};
for c = 1:size(scen,1), jobs(end+1,:) = {'scenario', scen{c,1}, scen{c,2}, {}, R1}; end
for c = 1:size(rob,1)
    r1 = R1; if strncmp(rob{c,1},'tax_',4), r1 = {'W_CG',0.5,'W_TR',0}; end
    jobs(end+1,:) = {'robust', rob{c,1}, stress, rob{c,2}, r1};
end
nw = str2double(getenv('RESULTS_WORKERS')); if isnan(nw), nw = 3; end
if ~license('test','Distrib_Computing_Toolbox') || isempty(ver('parallel')), nw = 0; end
if nw > 0
    pool = gcp('nocreate'); if isempty(pool), pool = parpool('Processes', nw); end
    work = fileparts(fileparts(which([NL.M.fname '.steadystate'])));
    wait(parfevalOnAll(pool, @worker_setup, 0, fileparts(which('dynare')), work, here));
end
out = cell(size(jobs,1),1);
parfor (j = 1:size(jobs,1), nw), out{j} = one_case(NL, T, jobs(j,:)); end
for j = 1:size(jobs,1), res.(jobs{j,1}).(jobs{j,2}) = out{j}; end
b = res.policy.benchmark; r = res.policy.reform1; res.gain.benchmark = gain(b, r);
fprintf('RESULT chi* R=%.4f NR=%.4f S=%.4f\n', res.gain.benchmark.chi_star);
res.parameters = pm;
fid = fopen(OUT,'w'); fprintf(fid,'%s\n',jsonencode(res)); fclose(fid); fprintf('RESULT seconds %.0f\n', toc(t0));
end
function p = one_case(NL, T, job)
[group, name, shocks, ov, r1] = job{:};
if strcmp(group,'policy'), p = pack(run_episode(NL, shocks, T, ov), name, 'nl');
else, p = pair(NL, shocks, T, ov, r1, name); end
end
function worker_setup(dyn, work, here)
addpath(dyn, work, here); dynare_config();
end
function p = pair(NL, shocks, T, ov, R1, name)
try
    p.base = pack(run_episode(NL, shocks, T, ov), name, 'nl');
    p.reform1 = pack(run_episode(NL, shocks, T, [ov R1]), [name '+R1'], 'nl');
    p.gain = gain(p.base, p.reform1);
    g = p.gain; fprintf('RESULT    gain %-20s R=%+.4f NR=%+.4f S=%+.4f chi* R=%.3f NR=%.3f S=%.3f\n', name, g.R, g.NR, g.S, g.chi_star);
catch err
    p.failed = err.message; fprintf('RESULT %-24s FAILED: %s\n', name, err.message);
end
end
function g = gain(b, r)
g.R = r.R-b.R; g.NR = r.NR-b.NR; g.S = r.S-b.S; g.chi_star = -(r.priv-b.priv)/(r.pub-b.pub);
end
function p = pack(sc, name, method)
assert(~sc.error_flag, '%s: regime path not consistent', name);
w = welfare(sc); p = struct('R',100*w.R,'NR',100*w.NR,'S',100*w.S,'priv',w.priv,'pub',w.pub, ...
    'quarters',sc.quarters_above,'peak',100*sc.peak_debt); H = 1:60;
p.BETTA = sc.par.BETTA; p.CHI_G = sc.par.CHI_G;
p.debt = 100*sc.path.debt_gdp(H); p.spread = 4e4*(sc.path.xi(H)-sc.ss.xi);
for n = {'y','c','cR','cNR','cG','tr','h','rer','i'}, p.(n{1}) = 100*(sc.path.(n{1})(H)/sc.ss.(n{1})-1); end
if isfield(sc,'regime'), p.regime_quarters = sum(sc.regime); p.gap = 100*sc.gap;
else, p.regime_quarters = sc.active_quarters; p.gap = 0; end
if strcmp(name,'linear_rule'), p.regime_quarters = 0; end
fprintf('RESULT %s %-24s regime=%3d gap=%.4f q=%2d peak=%.2f R=%.4f NR=%.4f S=%.4f\n', method, name, p.regime_quarters, p.gap, p.quarters, p.peak, p.R, p.NR, p.S);
end
