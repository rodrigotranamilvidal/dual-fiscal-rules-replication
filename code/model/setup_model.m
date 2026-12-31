function [M_, options_, oo_] = setup_model(post_mean, sample)
persistent WORK
if nargin < 2, sample = 'full'; end
here = fileparts(mfilename('fullpath'));
if isempty(which('dynare'))
    p = getenv('DYNARE_PATH');
    if isempty(p), p = fullfile(getenv('SystemDrive'), 'dynare', '7.2', 'matlab'); end
    addpath(p);
end
assert(~isempty(which('dynare')), 'Dynare not found: set DYNARE_PATH.');
old = pwd; cleanup = onCleanup(@() cd(old));
WORK = tempname; mkdir(WORK);
copyfile(fullfile(here, '*.mod'), WORK);
if ~strcmp(sample, 'full')
    f = fullfile(WORK, 'model.mod'); s = fileread(f); line = '@#include "calibration_full.mod"';
    assert(isscalar(strfind(s, line)), 'Line of the calibration not found');
    h = fopen(f, 'w'); fwrite(h, strrep(s, line, ['@#include "calibration_' sample '.mod"'])); fclose(h);
end
cd(WORK);
evalin('base', 'dynare model.mod console noclearall nograph nointeractive');
addpath(WORK);
M_ = evalin('base', 'M_'); options_ = evalin('base', 'options_'); oo_ = evalin('base', 'oo_');
pn = fieldnames(post_mean);
for k = 1:numel(pn)
    v = post_mean.(pn{k});
    if ~isscalar(v) || isnan(v), continue; end
    i = find(strcmp(M_.param_names, pn{k}), 1);
    if ~isempty(i), M_.params(i) = v; end
    if strncmp(pn{k}, 'SIG_', 4)
        e = find(strcmp(M_.exo_names, ['eps_' pn{k}(5:end)]), 1);
        if ~isempty(e), M_.Sigma_e(e, e) = v^2; end
    end
end
cal = {'debt_gdp_ss',0.415,'ALPHA_G',0.349};
for k = 1:2:numel(cal), M_.params(strcmp(M_.param_names, cal{k})) = cal{k+1}; end
options_.steadystate.nocheck = false; options_.nograph = true; options_.noprint = true;
options_.occbin.simul.waitbar = false;
end
