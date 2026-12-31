function post = load_parameters()
% Point estimates (posterior means) typed in parameters.json, for the full and the pre-pandemic sample.
here = fileparts(mfilename('fullpath'));
P = jsondecode(fileread(fullfile(here, 'parameters.json')));
post = struct('full', P.full, 'pre', P.precovid);
end
