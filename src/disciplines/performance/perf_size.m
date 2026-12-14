function out = perf_size(jsonPath, mission)
%PERF_SIZE Size any requirements JSON (e.g. a trade-study variant) with the team
%   sizing loop, using the same calls as src/sizing/run_demo.m.
    if nargin < 2, mission = 'carrier_strike'; end
    disc = cca_disciplines(jsonPath, 15000, 60, mission);
    opts = struct('relax', 0.5, 'tol_rel', 1e-4, 'max_iter', 50, 'verbose', false);
    r = sizing_mainloop(disc.geom, disc.aero, disc.prop, disc.weights, ...
        disc.conditions, disc.missions, disc.W_TO_guess, opts);
    fp = r.final_pass;
    out = struct('disc', disc, 'converged', r.converged, 'W_TO', r.W_TO, 'OEW', fp.OEW, ...
        'fuel_loaded', fp.W_fuel_total, 'fuel_burned', fp.W_fuel_burned, 'reserve', fp.W_fuel_reserve, ...
        'radius_nm', fp.radius_nm, 'capacity', disc.geom.fuel_capacity_lb, 'log', fp.mission.log);
end
