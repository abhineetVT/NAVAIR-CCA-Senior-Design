function D = x2_sized_design()
%X2_SIZED_DESIGN  The X2 (PSC) sized by the team sizing code, for the unit tests.
%
%   D = x2_sized_design()
%     D.req     inputs: jsondecode of src/data/aircraft/cca_requirements_x2.json
%     D.disc    geometry, aero, propulsion, weights, conditions, missions
%               (cca_disciplines)
%     D.result  sizing_mainloop output: W_TO, final_pass, history, converged
%
%   Runs cca_disciplines + sizing_mainloop on the strike mission, the same
%   calls as src/sizing/run_demo.m, once per MATLAB session. The result is
%   cached; editing the X2 JSON makes the next call resize.

persistent cache
src = proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json');
info = dir(src);
if ~isempty(cache) && cache.stamp == info.datenum
    D = cache.D;
    return
end

opts = struct('relax', 0.5, 'tol_rel', 1e-4, 'max_iter', 50, 'verbose', false);
disc = [];
result = [];
evalc(['disc = cca_disciplines(src, 15000, 60, ''carrier_strike''); ' ...
       'result = sizing_mainloop(disc.geom, disc.aero, disc.prop, disc.weights, ' ...
       'disc.conditions, disc.missions, disc.W_TO_guess, opts);']);

D = struct('req', jsondecode(fileread(src)), 'disc', disc, 'result', result);
cache = struct('stamp', info.datenum, 'D', D);
end
