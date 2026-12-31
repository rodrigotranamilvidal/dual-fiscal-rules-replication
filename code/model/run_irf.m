function run_irf()
% RUN_IRF  Impulse responses and fiscal multipliers at the posterior means of the full sample,
% for the appendix: linear reference regime (no debt threshold), 41% debt calibration,
% one-standard-deviation shocks in quarter 1. No estimation.
% Writes output/irf.json; code/reporting/make_irf_appendix.py makes the figure and the table.
here = fileparts(mfilename('fullpath')); root = fileparts(fileparts(here));
addpath(here);
OUT = fullfile(root, 'output', 'irf.json');
assert(~isfile(OUT), 'Result already exists: %s', OUT);
P = load_parameters();
[M_, options_, oo_] = setup_model(P.full);
T = 20;
shocks = {'copper_price','eps_pCostar'; 'gov_consumption','eps_xiCG'; 'transfers','eps_xiTR'; ...
          'sovereign_risk','eps_zetao'; 'currency_premium','eps_zetau'};
res = struct();
for s = 1:size(shocks, 1)
    name = shocks{s,1};
    j = find(strcmp(M_.exo_names, shocks{s,2}));
    sd = sqrt(M_.Sigma_e(j, j));
    assert(sd > 0, 'Zero standard deviation for %s', shocks{s,2});
    sc = run_scenario(M_, options_, oo_, [1, j, sd], T, {}, false);
    dev = @(v) sc.path.(v) - sc.ss.(v);
    pct = @(v) 100 * dev(v) / sc.ss.(v);
    r = struct('y', pct('y'), 'cR', pct('cR'), 'cNR', pct('cNR'), 'rer', pct('rer'), ...
        'debt_pp', 100 * dev('debt_gdp'), 'spread_bp', 40000 * log(sc.path.xi / sc.ss.xi));
    if any(strcmp(name, {'gov_consumption', 'transfers'}))
        inst = 'cG'; if strcmp(name, 'transfers'), inst = 'tr'; end
        h = [1 4 8 20];
        cy = sc.ss.pY * cumsum(dev('y'));   % output in consumption units, as cG and tr
        ci = cumsum(dev(inst));
        r.horizons = h;
        r.multiplier = cy(h) ./ ci(h);   % cumulative GDP (steady-state prices) / cumulative instrument
    end
    res.(name) = r;
end
fid = fopen(OUT, 'w'); assert(fid > 0);
fprintf(fid, '%s\n', jsonencode(res)); fclose(fid);
end
