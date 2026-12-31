function NL = setup_nonlinear(Ml)
here = fileparts(mfilename('fullpath'));
W = tempname; mkdir(W); copyfile(fullfile(here,'*.mod'), W);
f = fullfile(W,'equilibrium.mod'); s = strrep(fileread(f), sprintf('\r\n'), newline);
for v = {'cg_rule','tr_rule','tauC_ar','tauW_ar','tauK_ar'}
    pat = ['\[name=''' v{1} ''', relax=''debt_cap''\]\n[^\n]*\n\[name=''' v{1} ''', bind=''debt_cap''\]\n([^\n]*)\n'];
    assert(numel(regexp(s, pat)) == 1, 'Regime equation %s not found', v{1}); s = regexprep(s, pat, '$1\n');
end
for v = {' - W_CG*PHI_CAP',' - W_TR*PHI_CAP',' + W_TAUC*SCALE_TC',' + W_TAUW*SCALE_TW',' + W_TAUK*SCALE_TK'}
    assert(numel(strfind(s, v{1})) == 1, 'Term %s not found', v{1});
    s = strrep(s, v{1}, [v{1}(1:3) 'bindx*' v{1}(4:end)]);
end
put(f, s);
m = strrep(fileread(fullfile(W,'model.mod')), sprintf('\r\n'), newline);
m = regexprep(m, 'occbin_constraints;.*?end;', ''); m = regexprep(m, 'occbin_setup\([^\n]*\n?', '');
m = strrep(m, '@#include "calibration.mod"', sprintf('varexo bindx;\n@#include "calibration.mod"'));
put(fullfile(W,'nonlinear.mod'), m); delete(fullfile(W,'model.mod'));
old = pwd; cleanup = onCleanup(@() cd(old)); cd(W);
evalin('base', 'dynare nonlinear.mod console noclearall nograph nointeractive');
addpath(W);
NL.M = evalin('base','M_'); NL.options = evalin('base','options_'); NL.oo = evalin('base','oo_');
for k = 1:numel(Ml.param_names)
    i = strcmp(NL.M.param_names, Ml.param_names{k}); if any(i), NL.M.params(i) = Ml.params(k); end
end
NL.options.verbosity = 0; NL.options.noprint = true;
end
function put(f, s), h = fopen(f,'w'); fwrite(h, s); fclose(h); end
