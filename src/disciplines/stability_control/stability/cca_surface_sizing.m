%CCA_SURFACE_SIZING  Control-surface sizing sweeps for CCA Concept B.
%
%   A. Stabilator area: "X-plot" (scissor plot). For each stabilator size,
%      the aft CG limit comes from stability (neutral point), the forward
%      CG limit from control power (approach trim and catapult launch trim
%      inside 75% of travel). The smallest stabilator whose allowed CG band
%      covers the required CG range is the answer.
%      [C: classic X-plot / scissor-plot method, e.g. Roskam Airplane Design
%      Part II; Nicolai & Carichner Ch. on tail sizing]
%   B. Flaperon span: time to 30 deg bank (MIL-F-8785C Table IXb, Cat C,
%      1.1 s) and the share of flaperon travel used in a 30 kt crosswind
%      (<= 75%, Kay et al. VPI-Aero-200 Sec. 2.1.2).
%   C. Fin and rudder size: bare-airframe Cn_beta, Dutch roll, and the
%      share of rudder travel used in a 30 kt crosswind.
%
%   Each sweep changes ONE surface and holds everything else at the
%   cca_sc_inputs values. Surfaces are scaled geometrically (span and chords
%   times sqrt(area factor)) with the root station fixed.

clear;
close all;
make_plots = true;
ac0 = cca_sc_inputs();
r2d = 180/pi;
kt = ac0.kt;
W = ac0.W_land;
rho = ac0.rho_sl;
xcg_fwd = ac0.x_mac_LE + ac0.xcg_fwd_mac*ac0.cbar;
[V_app, Vs] = cca_approach_speed(ac0, W, rho, xcg_fwd);
M_app = V_app/ac0.a_sl;
ds_lim = 0.75*ac0.ds_max; % 75% of travel [V: MIL-F-8785C 3.2.3.3.2 takeoff limit, used for approach trim too]
SM_aug = -0.05; % least static margin allowed WITH pitch augmentation [A]

%% =====================================================================
%  A. Stabilator X-plot
%  =====================================================================
kh_list = 0.5:0.1:2.0;
Sh_list = [];
aft_bare = [];
aft_aug = [];
fwd_app = [];
fwd_cat = [];
for i = 1:length(kh_list)
    ac = ac0;
    s = sqrt(kh_list(i));
    ac.bh_panel = ac0.bh_panel*s;
    ac.crh = ac0.crh*s;
    ac.cth = ac0.cth*s;
    ac = cca_geom_derived(ac);
    Sh_list(i) = ac.Sh;

    d = cca_aero_derivs(ac, xcg_fwd, M_app, 1.0, ac.df_land);
    np = (d.x_np - ac.x_mac_LE)/ac.cbar;
    aft_bare(i) = np;
    aft_aug(i) = np - SM_aug;

    % forward limit: scan the CG forward until the trim deflection exceeds the limit
    fwd_app(i) = NaN;
    fwd_cat(i) = NaN;
    for xm = 0.6:-0.005:-0.6
        xcg = ac.x_mac_LE + xm*ac.cbar;
        d = cca_aero_derivs(ac, xcg, M_app, 1.0, ac.df_land);
        tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
        if abs(tr.ds) <= ds_lim && tr.alpha*r2d <= ac.alpha_lim_deg + 1
            fwd_app(i) = xm;
        end
        alpha_09 = (ac.CLfrac_launch*ac.CLmax_land - d.CL0)/d.CLa;
        a_l = min(alpha_09, ac.alpha_lim_deg/r2d);
        ds_l = -(d.Cm0 + d.Cma*a_l)/d.Cmds;
        if abs(ds_l) <= ds_lim
            fwd_cat(i) = xm;
        end
    end
end
fwd_lim = max(fwd_app, fwd_cat); % the more restrictive (more aft) of the two
ok = find(fwd_lim <= ac0.xcg_fwd_mac & aft_aug >= ac0.xcg_aft_mac);
Sh_min = NaN;
if ~isempty(ok)
    Sh_min = Sh_list(ok(1));
end

%% =====================================================================
%  B. Flaperon span (outboard edge fixed, inboard edge moved)
%  =====================================================================
eta_in_list = 0.25:0.05:0.80;
fl_span = [];
t30_fl = [];
t30_both = [];
xw_fl = [];
for i = 1:length(eta_in_list)
    ac = ac0;
    ac.fl_eta_in = eta_in_list(i);
    fl_span(i) = ac.fl_eta_out - ac.fl_eta_in;
    d = cca_aero_derivs(ac, xcg_fwd, M_app, 1.0, ac.df_land);
    tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
    d = cca_aero_derivs(ac, xcg_fwd, M_app, tr.CL, ac.df_land);
    tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
    [Alat, Blat] = cca_lat_ss(ac, d, tr);
    dt = 0.01;
    N = 301;
    U1 = [ac.da_max*ones(1,N); zeros(1,N); zeros(1,N)];
    U2 = [ac.da_max*ones(1,N); zeros(1,N); ac.ds_diff_max*ones(1,N)];
    [t1, X1] = cca_sim_lin(Alat, Blat, [0;0;0;0], U1, dt);
    [t2, X2] = cca_sim_lin(Alat, Blat, [0;0;0;0], U2, dt);
    j1 = find(X1(4,:) >= 30/r2d, 1);
    j2 = find(X2(4,:) >= 30/r2d, 1);
    t30_fl(i) = NaN;
    t30_both(i) = NaN;
    if ~isempty(j1)
        t30_fl(i) = t1(j1);
    end
    if ~isempty(j2)
        t30_both(i) = t2(j2);
    end
    beta_xw = atan(ac.V_xwind_kt*kt/V_app);
    CLw = W/(tr.qbar*ac.S);
    Mx = [d.CYda d.CYdr CLw; d.Clda d.Cldr 0; d.Cnda d.Cndr 0];
    sol = Mx\(-beta_xw*[d.CYb; d.Clb; d.Cnb]);
    xw_fl(i) = abs(sol(1))/ac.da_max;
end

%% =====================================================================
%  C. Fin and rudder size
%  =====================================================================
kv_list = 0.75:0.125:3.0;
cf_list = [0.25 0.30 0.40];
Sv_list = [];
Cnb_v = [];
dr_zeta = [];
dr_wn = [];
xw_ru = [];
for j = 1:length(cf_list)
    for i = 1:length(kv_list)
        ac = ac0;
        s = sqrt(kv_list(i));
        ac.bv_panel = ac0.bv_panel*s;
        ac.crv = ac0.crv*s;
        ac.ctv = ac0.ctv*s;
        ac.ru_cf = cf_list(j);
        ac = cca_geom_derived(ac);
        Sv_list(i) = ac.Sv;
        d = cca_aero_derivs(ac, xcg_fwd, M_app, 1.0, ac.df_land);
        tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
        d = cca_aero_derivs(ac, xcg_fwd, M_app, tr.CL, ac.df_land);
        tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
        [Alat, Blat] = cca_lat_ss(ac, d, tr);
        md = cca_modes(Alat, 'lat');
        Cnb_v(i) = d.Cnb;
        dr_zeta(j,i) = NaN;
        dr_wn(j,i) = NaN;
        for k = 1:length(md)
            if strcmp(md(k).name, 'Dutch roll')
                dr_zeta(j,i) = md(k).zeta;
                dr_wn(j,i) = md(k).wn;
            end
        end
        beta_xw = atan(ac.V_xwind_kt*kt/V_app);
        CLw = W/(tr.qbar*ac.S);
        Mx = [d.CYda d.CYdr CLw; d.Clda d.Cldr 0; d.Cnda d.Cndr 0];
        sol = Mx\(-beta_xw*[d.CYb; d.Clb; d.Cnb]);
        xw_ru(j,i) = abs(sol(2))/ac.dr_max;
    end
end

%% =====================================================================
%  SUMMARY
%  =====================================================================
fprintf('\nV_app %.1f kt, landing W %.0f lb\n', V_app/kt, W);
fprintf('A. stabilator: baseline %.1f ft^2; smallest meeting CG range %.3f-%.3f MAC with SM >= %.2f: %.1f ft^2\n', ac0.Sh, ac0.xcg_fwd_mac, ac0.xcg_aft_mac, SM_aug, Sh_min);
fprintf('B. flaperon span (2y/b): ');
for i = 1:length(fl_span)
    fprintf('%.2f ', fl_span(i));
end
fprintf('\n   t30 flaperon only (s): ');
for i = 1:length(fl_span)
    fprintf('%.2f ', t30_fl(i));
end
fprintf('\n   crosswind flaperon use: ');
for i = 1:length(fl_span)
    fprintf('%.2f ', xw_fl(i));
end
fprintf('\nC. fin area (ft^2, both): ');
for i = 1:length(Sv_list)
    fprintf('%.0f ', Sv_list(i));
end
fprintf('\n   Cn_beta: ');
for i = 1:length(Sv_list)
    fprintf('%.3f ', Cnb_v(i));
end
for j = 1:length(cf_list)
    fprintf('\n   rudder use, cf %.2f: ', cf_list(j));
    for i = 1:length(Sv_list)
        fprintf('%.2f ', xw_ru(j,i));
    end
end
fprintf('\n   Dutch roll zeta (cf %.2f): ', cf_list(2));
for i = 1:length(Sv_list)
    fprintf('%.3f ', dr_zeta(2,i));
end
fprintf('\n');

%% =====================================================================
%  PLOTS
%  =====================================================================
if make_plots
    figure;
    plot(Sh_list, aft_bare, 'b-', Sh_list, aft_aug, 'b--', Sh_list, fwd_app, 'r-', Sh_list, fwd_cat, 'm-');
    hold on;
    plot([Sh_list(1) Sh_list(end)], ac0.xcg_fwd_mac*[1 1], 'k:', [Sh_list(1) Sh_list(end)], ac0.xcg_aft_mac*[1 1], 'k:');
    plot(ac0.Sh*[1 1], [-0.4 0.5], 'k-');
    ylim([-0.4 0.5]);
    grid on;
    xlabel('stabilator area, both sides (ft^2)');
    ylabel('CG position (fraction of MAC)');
    title('Stabilator X-plot (approach and catapult, landing flaps)');
    legend('aft limit: neutral point', 'aft limit: SM = -5% with SAS', 'fwd limit: approach trim', 'fwd limit: launch trim', 'required CG range', '', 'r4f stabilator', 'Location', 'best');

    figure;
    subplot(2,1,1);
    plot(fl_span, t30_fl, 'o-', fl_span, t30_both, 's-');
    hold on;
    plot([fl_span(end) fl_span(1)], [1.1 1.1], 'k--');
    grid on;
    ylabel('time to 30 deg bank (s)');
    legend('flaperons only', 'flaperons + diff. stabilator', '1.1 s limit', 'Location', 'best');
    title('Flaperon span sweep (outboard edge at 0.90 b/2)');
    subplot(2,1,2);
    plot(fl_span, 100*xw_fl, 'o-');
    hold on;
    plot([fl_span(end) fl_span(1)], [75 75], 'k--');
    grid on;
    xlabel('flaperon span, fraction of semispan');
    ylabel('flaperon travel used (%)');
    title('30 kt crosswind steady sideslip');

    figure;
    subplot(2,1,1);
    plot(Sv_list, 100*xw_ru(1,:), Sv_list, 100*xw_ru(2,:), Sv_list, 100*xw_ru(3,:));
    hold on;
    plot([Sv_list(1) Sv_list(end)], [75 75], 'k--');
    plot(ac0.Sv*[1 1], [0 300], 'k:');
    grid on;
    ylabel('rudder travel used (%)');
    legend('c_r/c = 0.25', 'c_r/c = 0.30', 'c_r/c = 0.40', '75% limit', 'r4f fins', 'Location', 'best');
    title('Fin and rudder sweep, 30 kt crosswind');
    subplot(2,1,2);
    plot(Sv_list, dr_zeta(2,:), Sv_list, Cnb_v);
    hold on;
    plot([Sv_list(1) Sv_list(end)], [0.08 0.08], 'k--');
    grid on;
    xlabel('fin area, both fins (ft^2)');
    legend('Dutch roll \zeta (bare)', 'C_{n\beta} (1/rad)', '\zeta = 0.08', 'Location', 'best');
end
