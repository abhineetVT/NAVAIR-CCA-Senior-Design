%RUN_DEMO  End-to-end demonstration of the CCA sizing framework.
%
%   1. Wire up every discipline from the requirements json.
%   2. Close TOGW with the fixed-point sizing loop (hard spot-factor gate
%      enforced every iteration).
%   3. Re-plot the converged matching diagram and report the design point.
%   4. Run the standalone geometric RCS estimate (NOT part of sizing).
%   5. Run the airfoil-robustness panel-method sweep (NOT part of sizing).
%
%   Everything printed, checked or plotted is also collected into the
%   struct `out`, which is saved at the end as <json file name>.mat in the
%   current folder (e.g. cca_requirements_X1.json -> cca_requirements_X1.mat).
%
%   Run with: run_demo   (from the cca_sizing/ folder, with all
%   subfolders on the MATLAB path -- addpath(genpath(pwd)) below does this
%   automatically if run from that folder).

addpath(genpath(pwd));

out = struct();
diary_file = [tempname '.txt'];
diary(diary_file); diary on; % captures every printed line


% Pick the case to run (path relative to cca_sizing/):
%   strike:      'cca_requirements.json' + 'carrier_strike' (4x SDB-II)
%   counter-air: 'cca_counter_air.json'  + 'counter_air'    (2x AIM-120D)
req_json = fullfile('aircraft json', 'cca_requirements_x2.json'); % requirements file to run
if strcmp(json_name, 'x47b_sizing')
    mission_name = 'ferry';
else
    mission_name = 'carrier_strike';
end
[~, json_name] = fileparts(req_json); % file name with no folder and no .json, names the .mat file

out.meta = struct('req_json', req_json, 'json_name', json_name, 'mission_name', mission_name, ...
    'run_time', char(datetime('now')), 'matlab_release', version('-release'));
out.requirements = jsondecode(fileread(req_json)); % every input the run used, so the .mat is self-contained

fprintf('=== CCA sizing: fixed-point TOGW closure (%s) ===\n', mission_name);

if strcmp(json_name, 'x47b_sizing')
    disc = cca_disciplines(req_json, 40000, 47, mission_name);   % X-47B: start near 44,500 lb
else
    disc = cca_disciplines(req_json, 5000, 70, mission_name);    
end

opts.relax = 0.5;
opts.tol_rel = 1e-4;
opts.max_iter = 50;
opts.verbose = true;

result = sizing_mainloop(disc.geom, disc.aero, disc.prop, disc.weights, ...
    disc.conditions, disc.missions, disc.W_TO_guess, opts);

fprintf('\nConverged in %d iterations.\n', result.n_iter);
fprintf('  W_TO        = %8.1f lbf\n', result.W_TO);
fprintf('  OEW         = %8.1f lbf\n', result.final_pass.OEW);
fprintf('  W_payload   = %8.1f lbf\n', result.final_pass.W_payload);
fprintf('  W_fuel load = %8.1f lbf  (burned %.1f + reserve %.1f)\n', result.final_pass.W_fuel_total, ...
    result.final_pass.W_fuel_burned, result.final_pass.W_fuel_reserve);
fprintf('  fuel capacity = %6.1f lbf  (wing %.1f ft^3, fuselage %.1f ft^3, usable %.1f ft^3)\n', ...
    disc.geom.fuel_capacity_lb, disc.geom.V_wing_ft3, disc.geom.V_fus_ft3, disc.geom.fuel_volume_ft3);
fprintf('  combat radius = %6.1f nm\n', result.final_pass.radius_nm);
fprintf('  S_ref       = %8.1f ft^2\n', result.final_pass.S_ref);
fprintf('  span b      = %8.1f ft\n', result.final_pass.b);
out.sizing = struct('W_TO', result.W_TO, 'n_iter', result.n_iter, 'converged', result.converged);
out.final_pass = result.final_pass;
out.history = result.history;
out.mission_log = struct2table(result.final_pass.mission.log);
out.oew_breakdown = disc.weights.OEW_breakdown(result.W_TO); % structure, systems, fuel system, engines, store hardware
out.geometry = struct('S_ref', disc.geom.S_ref, 'b', disc.geom.b, 'AR', disc.geom.AR, ...
    'l_fus', disc.geom.l_fus, 'spot_factor', disc.geom.spot_factor, ...
    'fuel_capacity_lb', disc.geom.fuel_capacity_lb, 'V_wing_ft3', disc.geom.V_wing_ft3, ...
    'V_fus_ft3', disc.geom.V_fus_ft3, 'fuel_volume_ft3', disc.geom.fuel_volume_ft3, ...
    'b_effective', disc.geom.b_effective, 'c_root', disc.geom.c_root, 'c_tip', disc.geom.c_tip, ...
    'MAC', disc.geom.MAC, 'tc_mean', disc.geom.tc_mean, 'S_ht', disc.geom.S_ht, ...
    'S_vt_total', disc.geom.S_vt_total, 'S_wet_wing', disc.geom.S_wet_wing, ...
    'S_wet_fuselage', disc.geom.S_wet_fuselage, 'S_wet_nacelle', disc.geom.S_wet_nacelle, ...
    'S_wet_ht', disc.geom.S_wet_ht, 'S_wet_vt', disc.geom.S_wet_vt, 'S_wet', disc.geom.S_wet, ...
    'Mdd', disc.geom.Mdd, 'dash_margin_actual', disc.geom.dash_margin_actual);

%% Aero numbers for the report
g = disc.geom;  aero = disc.aero;
state = get_state(30000, 0.70);                  % 30 kft, M0.7 cruise
polar = aero.drag_polar(state);

fprintf('\n--- Aero summary (30 kft, M0.70) ---\n');
fprintf('  CD0 (clean, incl. store increment) = %.4f\n', polar.CD0);
fprintf('  Oswald efficiency e                = %.3f\n', polar.e);
fprintf('  K1 = 1/(pi*AR*e)                   = %.4f\n', polar.K1);
fprintf('  Max L/D                            = %.2f at CL = %.2f\n', polar.LD_max, polar.CL_at_LDmax);
fprintf('  CLmax clean                        = %.2f\n', aero.get_CLmax(state, struct('config','clean')));
fprintf('  CLmax takeoff                      = %.2f\n', aero.get_CLmax(state, struct('config','takeoff')));
fprintf('  CLmax landing                      = %.2f\n', aero.get_CLmax(state, struct('config','landing')));
fprintf('  footprint   = %8.1f ft^2 (folded span x length)\n', disc.geom.b_effective*disc.geom.l_fus);
fprintf('  spot factor = %8.3f   (limit %.2f, reference %.0f ft^2)\n', result.final_pass.spot_factor, disc.geom.spot_factor_max, disc.geom.spot_reference_area);
out.aero_summary = struct('CD0', polar.CD0, 'e', polar.e, 'K1', polar.K1, ...
    'LD_max', polar.LD_max, 'CL_at_LDmax', polar.CL_at_LDmax, ...
    'CLmax_clean', aero.get_CLmax(state, struct('config','clean')), ...
    'CLmax_takeoff', aero.get_CLmax(state, struct('config','takeoff')), ...
    'CLmax_landing', aero.get_CLmax(state, struct('config','landing')), ...
    'condition', '30 kft, M0.70');
fprintf('  engine mode = %s  (%d x %s)\n', disc.prop.engine_mode, disc.prop.n_engines, disc.prop.engine_type);
fprintf('  T_SL total  = %8.0f lbf (dry, sea-level static); required by constraints = %.0f lbf\n', ...
    result.final_pass.T_SL, result.final_pass.T_SL_required);
if disc.prop.engine_mode == "fixed"
    if result.final_pass.engine_ok
        fprintf('  [ OK ] engine is large enough; wing loading chosen = %.1f psf\n', result.final_pass.WS_design);
    else
        fprintf('  [FAIL] fixed engine cannot meet the constraint set at any allowed wing loading (short by %.0f lbf)\n', ...
            result.final_pass.T_SL_required - result.final_pass.T_SL);
    end
end
out.engine = struct('mode', char(disc.prop.engine_mode), 'T_SL', result.final_pass.T_SL, ...
    'T_SL_required', result.final_pass.T_SL_required, 'engine_ok', result.final_pass.engine_ok, ...
    'WS_design', result.final_pass.WS_design, 'dash_feasible', result.final_pass.dash_feasible);
fprintf('  dash feasible (Mdd vs M=0.85+margin): %d\n', result.final_pass.dash_feasible);

fprintf('\n=== RFP geometry / weight limit checks ===\n');
g = disc.geom;
checks = struct('label', {}, 'value', {}, 'limit', {}, 'kind', {}, 'pass', {});
checks = rfp_check(checks, 'unfolded span <= 60 ft',            g.b,                 60);
checks = rfp_check(checks, 'folded span <= 35 ft',              g.b*g.fold_fraction, 35);
checks = rfp_check(checks, 'length <= F-35C (~51.5 ft, verify)', g.l_fus,            51.5);
checks = rfp_check(checks, 'TOGW <= 60,000 lbf',                result.W_TO,         60000);
checks = rfp_check(checks, 'spot factor <= 0.8 (footprint / reference)', g.spot_factor, 0.8);
checks = rfp_check_min(checks, 'combat radius >= 500 nm (threshold)', result.final_pass.radius_nm, 500);
checks = rfp_check_min(checks, 'combat radius >= 700 nm (objective)', result.final_pass.radius_nm, 700);
checks = rfp_check_min(checks, 'fuel capacity >= fuel loaded (lbf)', g.fuel_capacity_lb, result.final_pass.W_fuel_total);

out.rfp_checks = struct2table(checks);

out.thrust_table = thrust_report(disc, result);

fprintf('\n=== Converged matching diagram + design-point check ===\n');
WS_vec = linspace(40, 140, 100);
env = run_constraints(disc.geom, disc.aero, disc.prop, disc.conditions, WS_vec, false);
[~, dp_checks] = design_point_check(result.W_TO/disc.geom.S_ref, disc.prop.T_SL/result.W_TO, env.WS_vec, env.TW_curves, ...
    env.WS_max_landing, env.names);

% Matching diagram for the selected mission only: cruise/dash constraints
% are drawn only if the mission flies that leg (same type, altitude and
% Mach); climb and catapult always apply. (Sizing above still uses every
% constraint in the json -- this only selects what is plotted.)
miss_struct = struct('segments', disc.missions);
keep = false(1, numel(env.names));  V_app = NaN;  ic = 0;
for k = 1:numel(disc.conditions)
    con = get_con(k, disc.conditions);
    if strcmp(con.type, 'landing'), V_app = con.V_app_kts; continue; end
    ic = ic + 1;
    if any(strcmp(con.type, {'climb', 'takeoff'}))
        keep(ic) = true;
    else
        for m = 1:numel(disc.missions)
            sg = get_miss_seg(m, miss_struct);
            if strcmp(sg.type, con.type) && abs(sg.alt - con.alt) < 1 && abs(sg.mach - con.mach) < 0.005
                keep(ic) = true;
            end
        end
    end
end
tc_keep = env.TW_curves(keep);
TW_shown = cell2mat(cellfun(@(c) c(:)', tc_keep(:), 'UniformOutput', false));  % one row per curve
WS_pt = result.W_TO/disc.geom.S_ref;                                  % actual wing loading
TW_pt = interp1(env.WS_vec, max(TW_shown, [], 1), WS_pt, 'linear', 'extrap');  % T/W required there

if isfinite(disc.geom.S_ref_fixed)
    pt_label = sprintf('Design point (%.0f ft%s CAD wing)', disc.geom.S_ref, char(178));
else
    pt_label = sprintf('Design point (S = %.0f ft%s)', disc.geom.S_ref, char(178));
end
mopts = struct('point_label', pt_label, ...
    'landing_label', sprintf('Landing W/S cap (%g kt)', V_app), 'engine_label', 'Installed engine');
if isfield(out.requirements.propulsion, 'engine_name')               % optional label, e.g. "F414"
    mopts.engine_label = char(out.requirements.propulsion.engine_name);
end
if disc.prop.engine_mode == "fixed", mopts.TW_avail = disc.prop.T_SL/result.W_TO; end
plot_matching_diagram(env.WS_vec, env.TW_curves(keep), env.names(keep), env.WS_max_landing, ...
    WS_pt, TW_pt, mopts);

out.design_point_checks = dp_checks;
out.matching = struct('WS_vec', env.WS_vec, 'names', {cellstr(string(env.names))}, ...
    'TW_curves', cell2mat(cellfun(@(c) c(:)', env.TW_curves(:), 'UniformOutput', false)), ...
    'TW_envelope', env.TW_envelope, 'WS_max_landing', env.WS_max_landing, ...
    'WS_design', env.WS_design, 'TW_design', env.TW_design);
out.matching_table = array2table( ...
    [env.WS_vec(:), cell2mat(cellfun(@(c) c(:), env.TW_curves(:)', 'UniformOutput', false)), env.TW_envelope(:)], ...
    'VariableNames', [{'WS_psf'}, matlab.lang.makeValidName(cellstr(string(env.names(:)))'), {'TW_envelope'}]);

fprintf('\n=== Standalone geometric RCS estimate (NOT wired into sizing) ===\n');
rcs_out = rcs_estimate(disc.geom, 0.03, 0:2:358, true);
out.rcs = rcs_out;
out.rcs_table = table(rcs_out.az_deg(:), rcs_out.sigma_m2(:), rcs_out.sigma_dBsm(:), ...
    'VariableNames', {'az_deg','sigma_m2','sigma_dBsm'});

fprintf('\n=== Airfoil panel-method robustness sweep (NOT wired into sizing) ===\n');
[airfoil_table, airfoil_curves] = airfoil_robustness_sweep();
out.airfoil_robustness = airfoil_table;
out.airfoil_robustness_curves = airfoil_curves;

fprintf('\n=== Transonic foil estimate: NACA 65A210 ===\n');
out.airfoil_transonic = airfoil_transonic('naca65a210');

out.drag_polar = plot_drag_polar(disc, result);

fprintf('\nDone.\n');

diary off;
out.console_log = fileread(diary_file); % full text of the command-window output
delete(diary_file);

% The .mat is named after the input json (folder and .json stripped above),
% so cca_requirements_X1.json gives cca_requirements_X1.mat. Using json_name
% instead of req_json matters: req_json includes the 'aircraft json' folder,
% and save cannot write into a folder that does not exist.
out_file = [json_name '.mat'];
save(out_file, 'out');
fprintf('Saved all outputs, checks and plot data to %s\n', fullfile(pwd, out_file));


function checks = rfp_check_min(checks, label, value, minimum)
    ok = value >= minimum;
    if ok, tag = ' OK '; else, tag = 'FAIL'; end
    fprintf('[%s] %-48s %8.2f  (min %.2f)\n', tag, label, value, minimum);
    checks(end+1) = struct('label', string(label), 'value', value, 'limit', minimum, 'kind', "min", 'pass', ok);
end

function checks = rfp_check(checks, label, value, limit)
    ok = value <= limit;
    if ok, tag = ' OK '; else, tag = 'FAIL'; end
    fprintf('[%s] %-48s %8.2f  (limit %.2f)\n', tag, label, value, limit);
    checks(end+1) = struct('label', string(label), 'value', value, 'limit', limit, 'kind', "max", 'pass', ok);
end


function T = thrust_report(disc, result)
%THRUST_REPORT  Dry vs afterburner thrust against drag at each cruise/dash
%   condition and at takeoff, at the converged aircraft.
    prop = disc.prop; geom = disc.geom; aero = disc.aero;
    W_TO = result.W_TO;
    fprintf('\n=== Thrust: dry vs afterburner (converged aircraft, W_TO = %.0f lbf) ===\n', W_TO);
    fprintf('SL static thrust: dry %.0f lbf, afterburner %.0f lbf  ->  T/W dry %.3f, AB %.3f\n', ...
        prop.T_SL, prop.T_SL*prop.ab_thrust_ratio*double(prop.has_afterburner) + prop.T_SL*double(~prop.has_afterburner), ...
        prop.T_SL/W_TO, prop.T_SL*(prop.ab_thrust_ratio*double(prop.has_afterburner) + double(~prop.has_afterburner))/W_TO);
    fprintf('%-28s %9s %10s %10s  %s\n', 'condition', 'drag lbf', 'dry avail', 'AB avail', 'needs AB?');
    nm = strings(0,1); dr = zeros(0,1); dry = zeros(0,1); abv = zeros(0,1); nd = strings(0,1);
    for i = 1:numel(disc.conditions)
        con = get_con(i, disc.conditions);
        if ~any(con.type == ["cruise","dash"]), continue; end
        state = get_state(con.alt, con.mach);
        W = con.beta * W_TO;
        CL = W/(state.q*geom.S_ref);
        D = aero.compute_CD_at(state, CL, con) * state.q * geom.S_ref;
        cd = con; cd.rating = "max";
        T_dry = prop.thrust_ratio(state, cd)*prop.T_SL;
        if prop.has_afterburner
            ca = con; ca.rating = "ab";
            T_ab = prop.thrust_ratio(state, ca)*prop.T_SL;
        else
            T_ab = NaN;
        end
        if D <= T_dry, need = 'no (dry is enough)';
        elseif D <= T_ab, need = 'YES (afterburner)';
        else, need = 'NO MARGIN even with AB'; end
        fprintf('%-28s %9.0f %10.0f %10.0f  %s\n', con.name, D, T_dry, T_ab, need);
        nm(end+1,1) = string(con.name); dr(end+1,1) = D; dry(end+1,1) = T_dry; abv(end+1,1) = T_ab; nd(end+1,1) = string(need); %#ok<AGROW>
    end
    for k = 1:numel(result.final_pass.mission.log)
        L = result.final_pass.mission.log(k);
        if L.used_ab
            fprintf('mission segment %d (%s) burned fuel with afterburner (%.1f lbf in segment)\n', k, L.type, L.fuel_burn_lbf);
        end
    end
    T = table(nm, dr, dry, abv, nd, 'VariableNames', {'condition','drag_lbf','dry_avail_lbf','AB_avail_lbf','needs_AB'});
end

function dp = plot_drag_polar(disc, result)
%PLOT_DRAG_POLAR  Drag polars of the converged aircraft at key flight conditions.
%   Plots are limited to the useful lift range (0 <= CL <= 1.0) so the
%   high-Mach, high-CL wave-drag rise does not squash the cruise polars;
%   the tabulated data (dp.curves) still covers the full CL sweep.
    g    = disc.geom;
    aero = disc.aero;
    S    = g.S_ref;
    W_TO = result.W_TO;
    W_end = W_TO - result.final_pass.W_fuel_burned;   % weight after the mission fuel is burned

    % name, altitude [ft], Mach
    conds = { ...
        'Cruise M0.7, 30 kft',   30000, 0.70; ...
        'Dash M0.8, 30 kft',     30000, 0.80; ...
        'Dash M0.9, 30 kft',     30000, 0.90; ...
        'Dash M0.8, sea level',      0, 0.80; ...
        'Loiter M0.45, 10 kft',  10000, 0.45 };
    n = size(conds, 1);
    colors = [0.15 0.40 0.70; 0.85 0.33 0.10; 0.93 0.69 0.13; 0.50 0.20 0.75; 0.20 0.60 0.20];
    con = struct('stores_present', true);
    CL_plot_max = min(1.0, aero.CLmax_clean);           % plotted lift range

    fig = figure('Name', 'Drag polar', 'Color', 'w', 'Position', [100 100 1400 480]); %#ok<NASGU>
    ax1 = subplot(1,3,1); ax2 = subplot(1,3,2); ax3 = subplot(1,3,3);
    for a = [ax1 ax2 ax3]
        hold(a, 'on');
        set(a, 'FontSize', 10, 'Box', 'off', 'XGrid', 'on', 'YGrid', 'on', ...
            'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1, 'TickDir', 'out');
    end

    fprintf('\n=== Drag polar (converged aircraft, S_ref = %.1f ft^2, AR = %.2f) ===\n', S, g.AR);
    fprintf('%-24s %8s %8s %6s %8s %9s | %7s %7s %6s | %7s %6s\n', ...
        'condition', 'CD0', 'K', 'e', 'L/Dmax', 'CL@L/Dmax', 'CL@WTO', 'CD@WTO', 'L/D', 'CL@Wend', 'L/D');

    csv = table();
    stack = zeros(n, 4);          % CD0, CDi, CDwave, CDstores at W_TO  [drag counts]
    labels = cell(n, 1);
    summ = zeros(n, 10);          % per-condition numbers printed in the table
    hcurve = gobjects(1, n);  CD_max_shown = 0;

    for k = 1:n
        name = conds{k,1};  alt = conds{k,2};  M = conds{k,3};
        state = get_state(alt, M);
        P = aero.drag_polar(state, con);              % CL, CD, LD, CD0, K1, e, LD_max ...
        labels{k} = sprintf('%s', name);
        c = colors(k,:);

        show = P.CL >= 0 & P.CL <= CL_plot_max;
        hcurve(k) = plot(ax1, P.CD(show), P.CL(show), '-', 'LineWidth', 2, 'Color', c);
        plot(ax2, P.CL(show), P.LD(show), '-', 'LineWidth', 2, 'Color', c);

        % best L/D point
        [~, ib] = max(P.LD);
        plot(ax1, P.CD(ib), P.CL(ib), 's', 'Color', c, 'MarkerFaceColor', 'w', 'MarkerSize', 7, 'LineWidth', 1.5);
        plot(ax2, P.CL(ib), P.LD(ib), 's', 'Color', c, 'MarkerFaceColor', 'w', 'MarkerSize', 7, 'LineWidth', 1.5);

        % operating points in level flight at start and end of mission weight
        CL_to  = W_TO  / (state.q * S);
        CL_end = W_end / (state.q * S);
        CD_to  = aero.compute_CD_at(state, CL_to,  con);
        CD_end = aero.compute_CD_at(state, CL_end, con);
        plot(ax1, CD_to,  CL_to,  'o', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 7);
        plot(ax1, CD_end, CL_end, '^', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 7);
        plot(ax2, CL_to,  CL_to/CD_to,   'o', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 7);
        plot(ax2, CL_end, CL_end/CD_end, '^', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 7);
        CD_max_shown = max([CD_max_shown, CD_to, CD_end, 2*P.CD(ib)]);

        fprintf('%-24s %8.4f %8.4f %6.3f %8.2f %9.3f | %7.3f %7.4f %6.2f | %7.3f %6.2f\n', ...
            name, P.CD0, P.K1, P.e, P.LD_max, P.CL_at_LDmax, ...
            CL_to, CD_to, CL_to/CD_to, CL_end, CL_end/CD_end);

        summ(k,:) = [P.CD0, P.K1, P.e, P.LD_max, P.CL_at_LDmax, CL_to, CD_to, CL_to/CD_to, CL_end, CL_end/CD_end];

        % drag breakdown at the W_TO operating point
        e_   = aero.oswald_efficiency();
        stack(k,1) = aero.cd0_buildup(state);
        stack(k,2) = CL_to^2 / (pi * g.AR * e_);
        stack(k,3) = aero.wave_drag(state, CL_to);
        stack(k,4) = aero.store_drag(g.n_stores);

        % collect for csv (full CL sweep, not just the plotted range)
        T = table(repmat({name}, numel(P.CL), 1), P.CL(:), P.CD(:), P.LD(:), ...
            'VariableNames', {'condition', 'CL', 'CD', 'LD'});
        csv = [csv; T]; %#ok<AGROW>
    end

    % marker key as legend entries (no text box over the data)
    hk(1) = plot(ax1, NaN, NaN, 'o', 'Color', [0.3 0.3 0.3], 'MarkerFaceColor', [0.3 0.3 0.3]);
    hk(2) = plot(ax1, NaN, NaN, '^', 'Color', [0.3 0.3 0.3], 'MarkerFaceColor', [0.3 0.3 0.3]);
    hk(3) = plot(ax1, NaN, NaN, 's', 'Color', [0.3 0.3 0.3], 'MarkerFaceColor', 'w', 'LineWidth', 1.5);

    xlim(ax1, [0, 1.1*CD_max_shown]);  ylim(ax1, [0, CL_plot_max]);
    xlim(ax2, [0, CL_plot_max]);       ylim(ax2, [0, 1.15*max(summ(:,4))]);
    xlabel(ax1, 'C_D');  ylabel(ax1, 'C_L');  title(ax1, 'Drag polar');
    xlabel(ax2, 'C_L');  ylabel(ax2, 'L/D');  title(ax2, 'Lift-to-drag ratio');
    legend(ax1, [hcurve, hk], [labels', {'at W_{TO}', 'at W_{TO} - fuel burned', 'L/D_{max}'}], ...
        'Location', 'southeast', 'FontSize', 8);

    hb = barh(ax3, stack * 1e4, 'stacked', 'EdgeColor', 'w');
    bcol = [0.15 0.40 0.70; 0.55 0.75 0.90; 0.85 0.33 0.10; 0.60 0.60 0.60];
    for q = 1:numel(hb), hb(q).FaceColor = bcol(q,:); end
    set(ax3, 'YTick', 1:n, 'YTickLabel', labels, 'YDir', 'reverse', 'YGrid', 'off');
    xlabel(ax3, 'drag counts (C_D \times 10^4) at W_{TO}');
    title(ax3, 'Drag breakdown at W_{TO}');
    legend(ax3, {'CD0', 'induced', 'wave', 'stores'}, 'Location', 'southeast', 'FontSize', 8);

    % CD0 by component at the cruise condition, with a sum check
    cd0_tbl = cd0_components(disc, get_state(conds{1,2}, conds{1,3}));

    % tabulated data behind the three drag-polar plots + the CD0 table
    dp.curves = csv;                                   % CL, CD, L/D vs CL per condition (plots 1 and 2)
    dp.summary = [table(string(labels), cell2mat(conds(:,2)), cell2mat(conds(:,3)), ...
        'VariableNames', {'condition','alt_ft','mach'}), ...
        array2table(summ, 'VariableNames', {'CD0','K','e','LD_max','CL_at_LDmax', ...
        'CL_at_WTO','CD_at_WTO','LD_at_WTO','CL_at_Wend','LD_at_Wend'})];
    dp.drag_breakdown_counts = array2table(stack*1e4, 'VariableNames', {'CD0','induced','wave','stores'});
    dp.drag_breakdown_counts.condition = string(labels);   % plot 3 (drag counts at W_TO)
    dp.cd0_components = cd0_tbl;
end

function tbl = cd0_components(disc, state)
%CD0_COMPONENTS  Parasite-drag build-up by component, mirroring CcaAero.cd0_buildup.
%   Replicates the formulas so each part can be reported; the last line checks
%   that the parts add up to aero.cd0_buildup (if not, the class changed and
%   this function needs the same edit).
    g = disc.geom;  aero = disc.aero;  M = state.mach;

    Cf = @(Re) 0.455 / ((log10(Re))^2.58 * (1 + 0.144*M^2)^0.65);
    FF_fus = 1 + 60/(g.fineness_ratio^3) + g.fineness_ratio/400;

    f.wing = Cf(state.atm.reynolds(g.MAC))    * aero.FF_wing    * aero.Q_interference * g.S_wet_wing;
    f.fus  = Cf(state.atm.reynolds(g.l_fus))  * FF_fus          * aero.Q_interference * g.S_wet_fuselage;
    f.nac  = Cf(state.atm.reynolds(g.l_nacelle)) * aero.FF_nacelle * aero.Q_interference * g.S_wet_nacelle;
    if g.tail_type == "none"
        f.tail = 0;
    else
        f.tail = Cf(state.atm.reynolds(max(g.MAC*0.6, 1))) * aero.FF_tail * aero.Q_interference * ...
                 (g.S_wet_ht + g.S_wet_vt);
    end

    parts = [f.wing f.fus f.nac f.tail];
    names = {'wing', 'fuselage', 'nacelle / intakes', 'tails'};
    wet   = [g.S_wet_wing g.S_wet_fuselage g.S_wet_nacelle g.S_wet_ht + g.S_wet_vt];
    scale = (1 + aero.misc_drag_frac) / g.S_ref;       % to CD, including the misc allowance
    CD0_parts = parts * scale;

    fprintf('\n=== CD0 by component (M %.2f, %.0f ft) ===\n', M, state.alt);
    fprintf('%-20s %10s %12s %8s\n', 'component', 'S_wet ft^2', 'CD0 (counts)', '% of CD0');
    for i = 1:numel(parts)
        fprintf('%-20s %10.1f %12.1f %8.1f\n', names{i}, wet(i), CD0_parts(i)*1e4, 100*CD0_parts(i)/sum(CD0_parts));
    end
    fprintf('%-20s %10.1f %12.1f %8.1f\n', 'TOTAL', sum(wet), sum(CD0_parts)*1e4, 100);
    ref = aero.cd0_buildup(state);
    fprintf('check vs aero.cd0_buildup: %.5f vs %.5f (diff %.2e)\n', sum(CD0_parts), ref, sum(CD0_parts) - ref);
    tbl = table(string(names(:)), wet(:), CD0_parts(:)*1e4, 100*CD0_parts(:)/sum(CD0_parts), ...
        'VariableNames', {'component','S_wet_ft2','CD0_counts','pct_of_CD0'});
end