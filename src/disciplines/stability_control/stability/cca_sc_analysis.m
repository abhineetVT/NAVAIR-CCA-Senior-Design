%CCA_SC_ANALYSIS  Stability and control analysis of CCA Concept B (OpenVSP
%   rev 4f) for carrier launch and recovery.
%
%   Pipeline (course notes, Section 7):
%     inputs -> derivatives -> trim (equilibrium) -> linearise (A, B, B_w)
%     -> modal analysis -> flying-qualities checks -> per-mode controllability
%     and observability -> linear and nonlinear simulation.
%
%   Requirements checked (Level 1, Class IV, Flight Phase Category C):
%     MIL-F-8785C 3.2.1.2 phugoid damping >= 0.04 [V]
%     MIL-F-8785C Table IV short-period damping 0.35 to 1.30 [V]
%     MIL-F-8785C Fig. 3 CAP 0.16 to 3.6 (Cat C, Level 1) [V: 0.16 boundary printed on Fig. 3;
%        the 3.6 upper line is shared with Fig. 1; confirm both on the figure]
%     MIL-F-8785C Table VI Dutch roll, Cat C, Class IV: zeta >= 0.08, zeta*wn >= 0.15, wn >= 1.0 rad/s [V]
%     MIL-F-8785C Table VII roll-mode time constant <= 1.0 s (Class IV, Cat C) [V]
%     MIL-F-8785C Table VIII spiral time to double >= 12 s (Cat A and C) [V: through the
%        Takahashi, AIAA 2024-2320 summary of the table]
%     MIL-F-8785C Table IXb roll performance, Cat C: 30 deg bank in 1.1 s [V; same value is the
%        carrier roll criterion in NAWCADPAX/TR-2002/71 Sec. 5.4.2]
%     MIL-F-8785C 3.3.7 crosswind 30 kt, Class IV [V], held with <= 75% of roll and yaw
%        control and <= 5 deg bank [V: Kay et al., VPI-Aero-200 (1993), Sec. 2.1.2]
%     MIL-F-8785C 3.2.3.3.2 takeoff pitch-control travel <= 75% of total travel [V: text of the para.]
%     NAWCADPAX/TR-2002/71 Sec. 5.4.3 flight-path stability dgamma/dV <= 0.06 deg/kt (Level 1) [V]
%     NAWCADPAX/TR-2002/71 Sec. 5.9 waveoff altitude loss <= 30 ft [V]
%     RFP 3.3.1 b: catapult end speed from 10 ft sink and 0.9 CLmax; RFP 3.3.2 b: 1.1 Vs < V_app < 145 kt
%
%   MIL-F-8785C and the Carrier Approach Criteria are written for piloted
%   aircraft. For the CCA they are used as targets for the closed-loop
%   (flight-control-system) response, as in the course notes Section 7.
%
%   No toolboxes are needed. Set make_plots = false to skip the figures.

clear;
close all;
make_plots = true;
ac = cca_sc_inputs();
kt = ac.kt;
r2d = 180/pi;

% Stability-augmentation gains, u = -K*x (PREVIEW of state feedback, which is
% on the "not yet covered" list of the course notes). They are NOT designed by
% pole placement here; they were picked by a coarse gain sweep so that both CGs
% reach Level 1 damping. Their size is the useful output: a gain well above
% 1 rad/rad on a surface means that surface is too weak and will saturate.
% Longitudinal x = [u alpha q theta], u = [ds dT]; ds is +TE down, so the
% stabilising gains are negative.
K_lon = [0 -1.0 -0.5 0; 0 0 0 0]; % [A]
% Lateral x = [beta p r phi], u = [da dr dsd]: roll damper on the flaperons,
% beta and yaw-rate feedback on the rudders.
K_lat = [0 0.5 0 0; -4.0 0 2.5 0; 0 0 0 0]; % [A]

%% =====================================================================
%  1. RECOVERY: approach speed
%  =====================================================================
W = ac.W_land;
rho = ac.rho_sl; % standard day, sea level [V: stall-margin ground rules, NAWCADPAX/TR-2002/71 Sec. 5.5]
xcg_list = [ac.x_mac_LE + ac.xcg_fwd_mac*ac.cbar, ac.x_mac_LE + ac.xcg_aft_mac*ac.cbar];
cg_name = {'forward CG', 'aft CG'};
% approach speed: larger of k_app*Vs and the trimmed-CL speed at the AoA limit
[V_app, Vs] = cca_approach_speed(ac, W, rho, xcg_list(1));
M_app = V_app/ac.a_sl;
V_engage = 1.05*V_app; % RFP 3.3.2 a: arrestment engaging speed

%% =====================================================================
%  2. RECOVERY: trim, linear models and flying qualities at each CG
%  =====================================================================
for ic = 1:2
    xcg = xcg_list(ic);
    % lateral derivatives depend on CL, so evaluate twice
    d = cca_aero_derivs(ac, xcg, M_app, 0.9, ac.df_land);
    tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
    d = cca_aero_derivs(ac, xcg, M_app, tr.CL, ac.df_land);
    tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
    T_mil = ac.T_SL_mil; % approach is at sea level, standard day
    [Alon, Blon, Bw] = cca_lon_ss(ac, d, tr, T_mil);
    [Alat, Blat] = cca_lat_ss(ac, d, tr);
    lon = cca_modes(Alon, 'lon');
    lat = cca_modes(Alat, 'lat');

    R(ic).xcg = xcg;
    R(ic).SM = (d.x_np - xcg)/ac.cbar; % static margin, fraction of MAC
    R(ic).alpha = tr.alpha;
    R(ic).ds = tr.ds;
    R(ic).T = tr.T;
    R(ic).d = d;
    R(ic).tr = tr;
    R(ic).Alon = Alon;
    R(ic).Blon = Blon;
    R(ic).Bw = Bw;
    R(ic).Alat = Alat;
    R(ic).Blat = Blat;
    R(ic).lon = lon;
    R(ic).lat = lat;

    % short-period and phugoid numbers (NaN when the pair has split into real roots)
    R(ic).sp_zeta = NaN;
    R(ic).sp_wn = NaN;
    R(ic).ph_zeta = NaN;
    R(ic).sp_T2 = NaN;
    for k = 1:length(lon)
        if strcmp(lon(k).name, 'short period')
            R(ic).sp_zeta = lon(k).zeta;
            R(ic).sp_wn = lon(k).wn;
        end
        if strcmp(lon(k).name, 'phugoid')
            R(ic).ph_zeta = lon(k).zeta;
        end
        if strcmp(lon(k).name, 'short period (real root)') && real(lon(k).lambda) > 0
            R(ic).sp_T2 = lon(k).T2;
        end
    end
    n_alpha = tr.qbar*ac.S*d.CLa/W; % g per rad
    R(ic).n_alpha = n_alpha;
    R(ic).CAP = R(ic).sp_wn^2/n_alpha;

    R(ic).dr_zeta = NaN;
    R(ic).dr_wn = NaN;
    R(ic).tauR = NaN;
    R(ic).spiral_T2 = Inf;
    for k = 1:length(lat)
        if strcmp(lat(k).name, 'Dutch roll')
            R(ic).dr_zeta = lat(k).zeta;
            R(ic).dr_wn = lat(k).wn;
        end
        if strcmp(lat(k).name, 'roll')
            R(ic).tauR = lat(k).tau;
        end
        if strcmp(lat(k).name, 'spiral') && real(lat(k).lambda) > 0
            R(ic).spiral_T2 = lat(k).T2;
        end
    end

    % flight-path stability: gamma vs V at the trim thrust, pitch attitude as the control
    dV = 2*kt;
    Vp = V_app + dV;
    Vm = V_app - dV;
    gp = asin((tr.T - 0.5*rho*Vp^2*ac.S*(d.CD0 + d.K*(W/(0.5*rho*Vp^2*ac.S))^2))/W);
    gm = asin((tr.T - 0.5*rho*Vm^2*ac.S*(d.CD0 + d.K*(W/(0.5*rho*Vm^2*ac.S))^2))/W);
    R(ic).dgdV = (gp - gm)*r2d/(2*dV/kt); % deg/kt

    % roll performance: full flaperon + full differential stabilator, step input
    dt = 0.01;
    N = 151;
    U = [ac.da_max*ones(1,N); zeros(1,N); ac.ds_diff_max*ones(1,N)];
    [t_r, X_r] = cca_sim_lin(Alat, Blat, [0;0;0;0], U, dt);
    i30 = find(X_r(4,:) >= 30/r2d, 1);
    R(ic).t30 = NaN;
    if ~isempty(i30)
        R(ic).t30 = t_r(i30);
    end
    R(ic).t_roll = t_r;
    R(ic).phi_roll = X_r(4,:);

    % steady crosswind sideslip: solve [da dr phi] for beta = atan(Vxw/V)
    beta_xw = atan(ac.V_xwind_kt*kt/V_app);
    CLw = W/(tr.qbar*ac.S);
    Mx = [d.CYda d.CYdr CLw; d.Clda d.Cldr 0; d.Cnda d.Cndr 0];
    sol = Mx\(-beta_xw*[d.CYb; d.Clb; d.Cnb]);
    R(ic).xw_da = sol(1)/ac.da_max; % fraction of travel used
    R(ic).xw_dr = sol(2)/ac.dr_max;
    R(ic).xw_phi = sol(3);

    % per-mode controllability (course Section 5): |w_i' b_j| times full deflection
    % rows = modes, columns = inputs. A zero row means that mode is uncontrollable.
    R(ic).lon_ctrb = [];
    for k = 1:length(lon)
        R(ic).lon_ctrb(k,:) = abs(lon(k).w.'*Blon).*[ac.ds_max, 1];
    end
    R(ic).lat_ctrb = [];
    for k = 1:length(lat)
        R(ic).lat_ctrb(k,:) = abs(lat(k).w.'*Blat).*[ac.da_max, ac.dr_max, ac.ds_diff_max];
    end
    R(ic).rank_ctrb_lon = rank([Blon Alon*Blon Alon^2*Blon Alon^3*Blon]);
    R(ic).rank_ctrb_lat = rank([Blat Alat*Blat Alat^2*Blat Alat^3*Blat]);

    % observability (course Section 6) for an IMU-only sensor set:
    % longitudinal y = [q; theta], lateral y = [p; r; phi]
    Clon = [0 0 1 0; 0 0 0 1];
    Clat = [0 1 0 0; 0 0 1 0; 0 0 0 1];
    R(ic).rank_obsv_lon = rank([Clon; Clon*Alon; Clon*Alon^2; Clon*Alon^3]);
    R(ic).rank_obsv_lat = rank([Clat; Clat*Alat; Clat*Alat^2; Clat*Alat^3]);
    R(ic).lon_obsv = [];
    for k = 1:length(lon)
        R(ic).lon_obsv(k) = norm(Clon*lon(k).v)/norm(lon(k).v);
    end
    R(ic).lat_obsv = [];
    for k = 1:length(lat)
        R(ic).lat_obsv(k) = norm(Clat*lat(k).v)/norm(lat(k).v);
    end

    % augmented (closed-loop) modes: A - B*K
    lonc = cca_modes(Alon - Blon*K_lon, 'lon');
    latc = cca_modes(Alat - Blat*K_lat, 'lat');
    R(ic).sp_zeta_c = NaN;
    R(ic).sp_wn_c = NaN;
    R(ic).dr_zeta_c = NaN;
    R(ic).dr_wn_c = NaN;
    R(ic).max_re_c = max([real(eig(Alon - Blon*K_lon)); real(eig(Alat - Blat*K_lat))]);
    for k = 1:length(lonc)
        if strcmp(lonc(k).name, 'short period')
            R(ic).sp_zeta_c = lonc(k).zeta;
            R(ic).sp_wn_c = lonc(k).wn;
        end
    end
    for k = 1:length(latc)
        if strcmp(latc(k).name, 'Dutch roll')
            R(ic).dr_zeta_c = latc(k).zeta;
            R(ic).dr_wn_c = latc(k).wn;
        end
    end
    R(ic).CAP_c = R(ic).sp_wn_c^2/n_alpha;
end

%% =====================================================================
%  3. RECOVERY: response to a ship-airwake (burble) downdraft, controls fixed
%  =====================================================================
% 1-cosine downdraft entering through B_w. Magnitude and length are
% PLACEHOLDERS [A]; replace with a carrier airwake model (for example the
% MIL-F-8785C atmospheric-disturbance section or CFD of the CVN deck).
w_burble = 8; % ft/s peak downdraft [A]
L_burble = 4; % s, time to pass through it [A]
dt = 0.02;
N = 751;
ic = 1;
Ug = [];
for k = 1:N
    tk = (k-1)*dt;
    wg = 0;
    if tk >= 1 && tk <= 1 + L_burble
        wg = 0.5*w_burble*(1 - cos(2*pi*(tk - 1)/L_burble));
    end
    Ug(:,k) = [0; wg];
end
[t_b, X_b] = cca_sim_lin(R(ic).Alon, R(ic).Bw, [0;0;0;0], Ug, dt);
% height change: h_dot = V*sin(gamma), so dh_dot = V*(dtheta - dalpha) + dV*sin(gamma0)
dh = 0;
for k = 2:N
    hdot = V_app*(X_b(4,k-1) - X_b(2,k-1)) + X_b(1,k-1)*sin(ac.gamma_gs);
    dh(k) = dh(k-1) + hdot*dt;
end
burble_sink = -min(dh); % ft below the glideslope, controls fixed

%% =====================================================================
%  4. LAUNCH: catapult minimum end speed (RFP 3.3.1 b), forward CG, max weight
%  =====================================================================
W_TO = ac.W_TO;
rho_l = ac.rho_trop;
sig = rho_l/ac.rho_sl;
T_ab = ac.T_SL_mil*ac.ab_ratio*sig^ac.lapse_exp; % lbf, max AB thrust on the tropical day
xcg = xcg_list(1);
dL = cca_aero_derivs(ac, xcg, 0.15, 1.0, ac.df_land);
% (ii) lift-limit speed from 0.9 CLmax, power off, out of ground effect
V_LL = sqrt(2*W_TO/(rho_l*ac.S*ac.CLfrac_launch*ac.CLmax_land));
% launch-trim AoA: the smaller of the 0.9 CLmax AoA and the AoA limit
alpha_09 = (ac.CLfrac_launch*ac.CLmax_land - dL.CL0)/dL.CLa;
alpha_launch = min(alpha_09, ac.alpha_lim_deg/r2d);
ds_launch = -(dL.Cm0 + dL.Cma*alpha_launch)/dL.Cmds; % hands-off launch-trim stabilator setting
ds_launch_frac = abs(ds_launch)/ac.ds_max; % MIL-F-8785C 3.2.3.3.2 limit is 0.75

ctrl.mode = 'fixed';
ctrl.ds = ds_launch;
thr.t_on = 0;
thr.T0 = T_ab;
thr.T_cmd = T_ab;
% (i) sink-limited speed: bisection for 10 ft CG sink
V_lo = 60*kt;
V_hi = 250*kt;
for it = 1:30
    Vm = 0.5*(V_lo + V_hi);
    s0 = [Vm; 0; 0; ac.theta_deck; 0; 0; T_ab];
    o = cca_long_sim(ac, dL, W_TO, rho_l, s0, thr, ctrl, 6);
    if -min(o.s(5,:)) > ac.sink_max
        V_lo = Vm;
    else
        V_hi = Vm;
    end
end
V_sink = V_hi;
V_end_min = max(V_LL, V_sink);
s0 = [V_end_min; 0; 0; ac.theta_deck; 0; 0; T_ab];
L1 = cca_long_sim(ac, dL, W_TO, rho_l, s0, thr, ctrl, 4);
s0 = [V_end_min + 30*kt; 0; 0; ac.theta_deck; 0; 0; T_ab]; % top of the launch speed range checked
L2 = cca_long_sim(ac, dL, W_TO, rho_l, s0, thr, ctrl, 4);
% attitude checks over the hands-off window only; after that the flight
% control system flies the climb-out
t_handsoff = 3; % s [A]
i3 = find(L1.t <= t_handsoff);
launch_sink = -min(L1.s(5,:));
launch_alpha_pk = max(L1.alpha(i3));
launch_theta_pk_hi = max(L2.s(4,i3));
launch_alpha_pk_hi = max(L2.alpha(i3));

%% =====================================================================
%  5. RECOVERY: waveoff from the glideslope (NAWCADPAX/TR-2002/71 Sec. 5.9)
%  =====================================================================
% 0.7 s reaction [V: same section], then MIL thrust through a first-order
% engine lag; AoA held at the approach value by a simple AoA-hold loop.
ic = 1;
trw = R(ic).tr;
dW = R(ic).d;
ctrlw.mode = 'alpha';
ctrlw.ds0 = trw.ds;
ctrlw.alpha_cmd = trw.alpha;
ctrlw.Ka = 2.0; % rad/rad [A] simple AoA-hold gains
ctrlw.Kq = 0.5; % rad per rad/s [A]
thrw.t_on = 0.7;
thrw.T0 = trw.T;
thrw.T_cmd = ac.T_SL_mil;
s0 = [V_app; ac.gamma_gs; 0; trw.alpha + ac.gamma_gs; 0; 0; trw.T];
WO = cca_long_sim(ac, dW, W, rho, s0, thrw, ctrlw, 8);
waveoff_loss = -min(WO.s(5,:));

%% =====================================================================
%  6. SUMMARY (numbers used in the report)
%  =====================================================================
fprintf('\nRECOVERY  W = %.0f lb, Vs = %.1f kt, V_app = %.1f kt, V_engage = %.1f kt, Mach %.3f\n', W, Vs/kt, V_app/kt, V_engage/kt, M_app);
fprintf('  RFP 3.3.2b: V_app/Vs = %.3f (> 1.10), V_app <= 145 kt: %d\n', V_app/Vs, V_app/kt <= ac.V_app_max_kt);
fprintf('  neutral point = %.3f MAC\n', (R(1).d.x_np - ac.x_mac_LE)/ac.cbar);
for ic = 1:2
    fprintf('\n%s (%.3f MAC): static margin %.3f\n', cg_name{ic}, (R(ic).xcg - ac.x_mac_LE)/ac.cbar, R(ic).SM);
    fprintf('  trim alpha %.2f deg, stabilator %.2f deg (%.0f%% travel), thrust %.0f lbf\n', R(ic).alpha*r2d, R(ic).ds*r2d, 100*abs(R(ic).ds)/ac.ds_max, R(ic).T);
    fprintf('  short period zeta %.3f [0.35-1.30], wn %.2f rad/s, CAP %.3f [0.16-3.6], unstable T2 %.2f s\n', R(ic).sp_zeta, R(ic).sp_wn, R(ic).CAP, R(ic).sp_T2);
    fprintf('  phugoid zeta %.3f [>= 0.04]\n', R(ic).ph_zeta);
    fprintf('  Dutch roll zeta %.3f [>= 0.08], zeta*wn %.3f [>= 0.15], wn %.2f [>= 1.0]\n', R(ic).dr_zeta, R(ic).dr_zeta*R(ic).dr_wn, R(ic).dr_wn);
    fprintf('  roll tau_R %.2f s [<= 1.0], spiral T2 %.1f s [>= 12], 30 deg bank in %.2f s [<= 1.1]\n', R(ic).tauR, R(ic).spiral_T2, R(ic).t30);
    fprintf('  dgamma/dV %.3f deg/kt [<= 0.06]\n', R(ic).dgdV);
    fprintf('  30 kt crosswind: flaperon %.0f%%, rudder %.0f%% [<= 75%%], bank %.1f deg [<= 5]\n', 100*abs(R(ic).xw_da), 100*abs(R(ic).xw_dr), R(ic).xw_phi*r2d);
    fprintf('  rank ctrb lon/lat %d/%d, rank obsv (IMU only) lon/lat %d/%d\n', R(ic).rank_ctrb_lon, R(ic).rank_ctrb_lat, R(ic).rank_obsv_lon, R(ic).rank_obsv_lat);
    fprintf('  AUGMENTED: short period zeta %.3f, wn %.2f, CAP %.2f; Dutch roll zeta %.3f, wn %.2f; max Re(lambda) %.4f\n', R(ic).sp_zeta_c, R(ic).sp_wn_c, R(ic).CAP_c, R(ic).dr_zeta_c, R(ic).dr_wn_c, R(ic).max_re_c);
end
% per-mode controllability at the forward CG: |w_i' b_j| x full deflection
fprintf('\nper-mode control power, forward CG (|w''b| x full travel; compare along a row)\n');
fprintf('  %-26s %10s %10s\n', 'mode', 'stabilator', 'throttle');
for k = 1:length(R(1).lon)
    fprintf('  %-26s %10.3f %10.3f\n', R(1).lon(k).name, R(1).lon_ctrb(k,1), R(1).lon_ctrb(k,2));
end
fprintf('  %-26s %10s %10s %10s\n', 'mode', 'flaperon', 'rudder', 'diff stab');
for k = 1:length(R(1).lat)
    fprintf('  %-26s %10.3f %10.3f %10.3f\n', R(1).lat(k).name, R(1).lat_ctrb(k,1), R(1).lat_ctrb(k,2), R(1).lat_ctrb(k,3));
end
fprintf('\nburble (%.0f ft/s, controls fixed): %.1f ft below glideslope\n', w_burble, burble_sink);
fprintf('waveoff altitude loss %.1f ft [<= 30]\n', waveoff_loss);
fprintf('\nLAUNCH  W = %.0f lb, tropical day, T_AB = %.0f lbf\n', W_TO, T_ab);
fprintf('  end speed: lift limit %.1f kt, 10 ft sink %.1f kt, minimum %.1f kt\n', V_LL/kt, V_sink/kt, V_end_min/kt);
fprintf('  launch trim %.2f deg (%.0f%% travel) [<= 75%%], sink %.1f ft, peak alpha %.1f deg\n', ds_launch*r2d, 100*ds_launch_frac, launch_sink, launch_alpha_pk*r2d);
fprintf('  at +30 kt, first 3 s: peak alpha %.1f deg, peak pitch %.1f deg\n', launch_alpha_pk_hi*r2d, launch_theta_pk_hi*r2d);

%% =====================================================================
%  7. PLOTS
%  =====================================================================
if make_plots
    figure;
    for ic = 1:2
        subplot(1,2,ic);
        lamL = eig(R(ic).Alon);
        lamT = eig(R(ic).Alat);
        plot(real(lamL), imag(lamL), 'bx', real(lamT), imag(lamT), 'ro');
        hold on;
        plot([0 0], ylim, 'k-');
        grid on;
        xlabel('Re \lambda (1/s)');
        ylabel('Im \lambda (rad/s)');
        title(['Approach poles, ' cg_name{ic}]);
        legend('longitudinal', 'lateral-directional', 'Location', 'best');
    end

    figure;
    plot(R(1).t_roll, R(1).phi_roll*r2d, R(2).t_roll, R(2).phi_roll*r2d);
    hold on;
    plot([1.1 1.1], [0 90], 'k--', [0 1.5], [30 30], 'k:');
    ylim([0 90]);
    grid on;
    xlabel('time (s)');
    ylabel('bank angle (deg)');
    title('Full flaperon + differential stabilator step, approach');
    legend(cg_name{1}, cg_name{2}, '1.1 s', '30 deg');

    figure;
    plot(t_b, dh);
    grid on;
    xlabel('time (s)');
    ylabel('height change from glideslope (ft)');
    title('Burble downdraft, controls fixed (forward CG)');

    figure;
    subplot(3,1,1);
    plot(L1.t, L1.s(5,:), L2.t, L2.s(5,:));
    hold on;
    plot([0 4], -ac.sink_max*[1 1], 'k--');
    ylim([-15 60]);
    grid on;
    ylabel('h change (ft)');
    title('Catapult launch, hands-off with launch trim');
    legend('minimum end speed', '+30 kt', '10 ft sink limit', 'Location', 'northwest');
    subplot(3,1,2);
    plot(L1.t, L1.alpha*r2d, L2.t, L2.alpha*r2d);
    grid on;
    ylabel('\alpha (deg)');
    subplot(3,1,3);
    plot(L1.t, L1.s(4,:)*r2d, L2.t, L2.s(4,:)*r2d);
    grid on;
    ylabel('\theta (deg)');
    xlabel('time (s)');

    figure;
    subplot(2,1,1);
    plot(WO.t, WO.s(5,:));
    grid on;
    ylabel('h change (ft)');
    title('Waveoff: 0.7 s reaction, MIL thrust, AoA hold');
    subplot(2,1,2);
    plot(WO.t, WO.ds*r2d);
    grid on;
    ylabel('stabilator (deg)');
    xlabel('time (s)');
end
