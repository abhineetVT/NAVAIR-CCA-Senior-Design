%TORNADO_SENSITIVITY  +/-10% one-at-a-time TOGW sensitivities for the slide.
%   Put this file in the cca_sizing/ folder (next to run_demo.m) and run it.
%   Each case edits a copy of the JSON (or the aero object), re-closes TOGW,
%   and records the % change in W_TO versus the baseline.
%
%   Parameter -> what is perturbed
%     TSFC               propulsion.TSFC_sl_dry_per_hr  (+ AB TSFC)
%     L/D                CD0 scaled by 1/(1+d)^2  (L/Dmax ~ 1/sqrt(CD0*K))
%     Empty-weight frac  weights.structure_frac_of_WTO
%     Radius             cruise distance_nm in the mission (both legs)
%     Payload            weights.store_weight_each_lbf
%     Aspect ratio       geometry.AR
%     W/S                landing approach speed (W/S_max ~ V_app^2)
%     T/W                propulsion.T_SL_each_lbf
%     Avionics/systems   weights.systems_frac_of_WTO (avionics are lumped in)

% Paths are set by team11_main.prj.
base_json    = proj_path('src','data','aircraft','cca_requirements.json');     % <-- your aircraft's JSON
mission_name = 'carrier_strike';            % <-- its mission name
d = 0.10;

opts.relax = 0.5; opts.tol_rel = 1e-6; opts.max_iter = 100; opts.verbose = false;

names = {'TSFC','L/D','Empty-weight fraction','Radius','Payload', ...
         'Aspect ratio','W/S','T/W','Avionics/systems weight'};

[W0, LD0] = run_case(base_json, mission_name, opts, @(S) S, @(disc) disc);
fprintf('Baseline TOGW = %.1f lbf, L/Dmax (30 kft, M0.7) = %.2f\n', W0, LD0);

dW = nan(numel(names), 2);   % columns: -10%, +10%
for k = 1:numel(names)
    for j = 1:2
        s = [-1, +1];  f = 1 + s(j)*d;
        switch k
            case 1, ed = @(S) setp(setp(S,'propulsion','TSFC_sl_dry_per_hr',f), ...
                                   'propulsion','TSFC_sl_ab_per_hr',f);
                    po = @(disc) disc;
            case 2, ed = @(S) S;
                    po = @(disc) swap_aero(disc, 1/(1 + s(j)*d)^2);
            case 3, ed = @(S) setp(S,'weights','structure_frac_of_WTO',f); po = @(disc) disc;
            case 4, ed = @(S) scale_cruise(S, mission_name, f);            po = @(disc) disc;
            case 5, ed = @(S) setp(S,'weights','store_weight_each_lbf',f); po = @(disc) disc;
            case 6, ed = @(S) setp(S,'geometry','AR',f);                   po = @(disc) disc;
            case 7, ed = @(S) scale_vapp(S, sqrt(f));                      po = @(disc) disc;
            case 8, ed = @(S) setp(S,'propulsion','T_SL_each_lbf',f);      po = @(disc) disc;
            case 9, ed = @(S) setp(S,'weights','systems_frac_of_WTO',f);   po = @(disc) disc;
        end
        [W, LD] = run_case(base_json, mission_name, opts, ed, po);
        dW(k,j) = 100*(W - W0)/W0;
        if k == 2
            fprintf('L/D case %+d%%: L/Dmax = %.2f (%+.1f%% vs baseline), dTOGW = %+.2f%%\n', s(j)*10, LD, 100*(LD/LD0-1), dW(k,j));
        end
    end
end

T = table(names(:), dW(:,1), dW(:,2), 'VariableNames', {'Parameter','dTOGW_pct_minus10','dTOGW_pct_plus10'});
T.span = max(abs(dW),[],2);
T = sortrows(T, 'span', 'descend');
disp(T);
writetable(T, proj_path('studies','results','tornado_sensitivity.csv'));

% ---- tornado plot (largest at top) ----
Tp = flipud(T);
figure('Color','w','Position',[100 100 760 420]);
barh(Tp.dTOGW_pct_minus10, 'FaceColor',[0.55 0.55 0.55]); hold on
barh(Tp.dTOGW_pct_plus10,  'FaceColor',[0.53 0.11 0.26]);
yticks(1:height(Tp)); yticklabels(Tp.Parameter);
xlabel('\DeltaTOGW (%) for \pm10% change in parameter'); grid on; box on
legend({'-10%','+10%'}, 'Location','southeast');
title(sprintf('TOGW sensitivity (baseline %.0f lbf)', W0));
exportgraphics(gcf, proj_path('studies','results','tornado_sensitivity.png'), 'Resolution', 200);

% ======================= helpers =======================
function [W, LD] = run_case(base_json, mission_name, opts, edit_fn, post_fn)
    S = jsondecode(fileread(base_json));
    S = edit_fn(S);
    tmp = [tempname '.json'];
    fid = fopen(tmp,'w'); fwrite(fid, jsonencode(S)); fclose(fid);
    cleanup = onCleanup(@() delete(tmp));
    try
        disc = cca_disciplines(tmp, 15000, 70, mission_name);
        disc = post_fn(disc);
        res = sizing_mainloop(disc.geom, disc.aero, disc.prop, disc.weights, ...
            disc.conditions, disc.missions, disc.W_TO_guess, opts);
        W = res.W_TO;
        pol = disc.aero.drag_polar(get_state(30000, 0.70));
        LD = pol.LD_max;
    catch ME
        warning('Case failed: %s', ME.message);
        W = NaN;  LD = NaN;
    end
end

function S = setp(S, blk, fld, factor)
    S.(blk).(fld) = S.(blk).(fld) * factor;
end

function S = scale_cruise(S, mission_name, factor)
    segs = S.missions.(mission_name).segments;
    isc = iscell(segs);
    for i = 1:numel(segs)
        if isc, s = segs{i}; else, s = segs(i); end
        if strcmp(s.type,'cruise') && isfield(s,'distance_nm')
            s.distance_nm = s.distance_nm * factor;
        end
        if isc, segs{i} = s; else, segs(i) = s; end
    end
    S.missions.(mission_name).segments = segs;
end

function S = scale_vapp(S, factor)
    c = S.constraints.conditions;
    isc = iscell(c);
    for i = 1:numel(c)
        if isc, s = c{i}; else, s = c(i); end
        if strcmp(s.type,'landing')
            s.V_app_kts = s.V_app_kts * factor;
        end
        if isc, c{i} = s; else, c(i) = s; end
    end
    S.constraints.conditions = c;
end

function disc = swap_aero(disc, c)
    % ScaledCcaAero (helper class, see ScaledCcaAero.m) multiplies CD0 by c
    disc.aero = ScaledCcaAero(disc.geom, c);
end
