%CCA_SIM3D  Simple 3D simulation of CCA Concept B on the carrier approach.
%
%   Uses the same trim and linear models as cca_sc_analysis.m:
%     x = [u alpha q theta beta p r phi] (longitudinal block, lateral block)
%     u = [ds dT da dr dsd],  gust w = [u_g w_g]
%   The linear model gives the perturbations; the flight path is then
%   integrated in earth axes (north, east, up):
%     V = V0 + u,  gamma = gamma0 + theta - alpha,  heading psi_dot = r,
%     track chi = psi + beta
%     north_dot = V cos(gamma) cos(chi), east_dot = V cos(gamma) sin(chi),
%     up_dot = V sin(gamma)
%   This is a small-perturbation model: it is good for a few degrees and a
%   few seconds, not for large manoeuvres, and it has no surface saturation.
%
%   Pick a scenario and whether the augmentation gains are on, then run.

clear;
close all;
scenario = 'pitch_doublet'; % 'burble', 'side_gust', 'roll_doublet' or 'pitch_doublet'
augmented = false; % true = closed loop with the K_lon, K_lat gains from cca_sc_analysis.m
which_cg = 1; % 1 = forward CG, 2 = aft CG (aft CG bare airframe diverges in pitch)
tf = 20; % s, simulation length
dt = 0.02; % s
animate = true; % false = only the static figures
exag = 5; % deviations from the nominal glideslope drawn 5x larger in the 3D view
scale = 6; % aircraft wireframe drawn 6x size so it shows on a 3,500 ft path

ac = cca_sc_inputs();
r2d = 180/pi;
W = ac.W_land;
rho = ac.rho_sl;
xcg_list = [ac.x_mac_LE + ac.xcg_fwd_mac*ac.cbar, ac.x_mac_LE + ac.xcg_aft_mac*ac.cbar];
xcg = xcg_list(which_cg);
V_app = cca_approach_speed(ac, W, rho, xcg_list(1));
M_app = V_app/ac.a_sl;

%% trim and linear model (same steps as cca_sc_analysis.m)
d = cca_aero_derivs(ac, xcg, M_app, 0.9, ac.df_land);
tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
d = cca_aero_derivs(ac, xcg, M_app, tr.CL, ac.df_land);
tr = cca_trim(ac, d, W, V_app, rho, ac.gamma_gs);
[Alon, Blon, Bw] = cca_lon_ss(ac, d, tr, ac.T_SL_mil);
[Alat, Blat] = cca_lat_ss(ac, d, tr);

A = [Alon zeros(4,4); zeros(4,4) Alat];
B = [Blon zeros(4,3); zeros(4,2) Blat];
Bg = [Bw; zeros(4,2)];
if augmented
    K_lon = [0 -1.0 -0.5 0; 0 0 0 0]; % same preview gains as cca_sc_analysis.m [A]
    K_lat = [0 0.5 0 0; -4.0 0 2.5 0; 0 0 0 0]; % [A]
    K = [K_lon zeros(2,4); zeros(3,4) K_lat];
    A = A - B*K;
end

%% scenario: control inputs U (5 x N), gusts G (2 x N), initial state x0
N = round(tf/dt) + 1;
x0 = zeros(8,1);
U = [];
G = [];
for k = 1:N
    t = (k-1)*dt;
    u = zeros(5,1);
    g = zeros(2,1);
    if strcmp(scenario, 'burble') && t >= 2 && t <= 6
        g(2) = 0.5*8*(1 - cos(2*pi*(t - 2)/4)); % 8 ft/s 1-cosine downdraft [A], as in cca_sc_analysis.m
    end
    if strcmp(scenario, 'roll_doublet')
        if t >= 1 && t < 2
            u(3) = 10/r2d;
        elseif t >= 2 && t < 3
            u(3) = -10/r2d;
        end
    end
    if strcmp(scenario, 'pitch_doublet')
        if t >= 1 && t < 2
            u(1) = -2/r2d;
        elseif t >= 2 && t < 3
            u(1) = 2/r2d;
        end
    end
    U(:,k) = u;
    G(:,k) = g;
end
if strcmp(scenario, 'side_gust')
    x0(5) = 5/r2d; % a sharp side gust leaves the jet at 5 deg sideslip
end

[t, X] = cca_sim_lin(A, [B Bg], x0, [U; G], dt);

% stop where the small-perturbation model stops meaning anything
% (an unstable mode has grown past 60 deg bank, 20 deg sideslip or 10 deg AoA change)
k_end = N;
for k = 1:N
    if k_end == N && (abs(X(8,k)) > 60/r2d || abs(X(5,k)) > 20/r2d || abs(X(2,k)) > 10/r2d)
        k_end = k;
    end
end
if k_end < N
    fprintf('Diverged at t = %.1f s: the linear model is no longer valid, simulation stopped there.\n', t(k_end));
    N = k_end;
    t = t(1:N);
    X = X(:,1:N);
end

%% flight path in earth axes
pos = [0; 0; 0];
pos_nom = [0; 0; 0];
psi = 0;
for k = 2:N
    V = V_app + X(1,k-1);
    gam = ac.gamma_gs + X(4,k-1) - X(2,k-1);
    chi = psi(k-1) + X(5,k-1);
    psi(k) = psi(k-1) + X(7,k-1)*dt;
    pos(:,k) = pos(:,k-1) + [V*cos(gam)*cos(chi); V*cos(gam)*sin(chi); V*sin(gam)]*dt;
    pos_nom(:,k) = pos_nom(:,k-1) + [V_app*cos(ac.gamma_gs); 0; V_app*sin(ac.gamma_gs)]*dt;
end
dev = pos - pos_nom; % deviation from the ideal glideslope (ft)
pos_draw = pos_nom + exag*dev;

loop_name = 'bare airframe';
if augmented
    loop_name = 'augmented';
end
fprintf('%s, %s, CG %d: max height error %.1f ft, max lateral drift %.1f ft, max bank %.1f deg\n', scenario, loop_name, which_cg, max(abs(dev(3,:))), max(abs(dev(2,:))), max(abs(X(8,:)))*r2d);

%% 3D view
figure;
plot3(pos_nom(1,:), pos_nom(2,:), pos_nom(3,:), 'k--');
hold on;
plot3(pos_draw(1,:), pos_draw(2,:), pos_draw(3,:), 'b-', 'LineWidth', 2);
grid on;
pad = 40*scale; % ft of room around the path for the drawn aircraft
xlim([min(pos_draw(1,:)) - pad, max(pos_draw(1,:)) + pad]);
ylim([min(pos_draw(2,:)) - pad, max(pos_draw(2,:)) + pad]);
zlim([min(pos_draw(3,:)) - pad, max(pos_draw(3,:)) + pad]);
daspect([1 1 1]);
xlabel('north (ft)');
ylabel('east (ft)');
zlabel('height (ft)');
title(sprintf('%s: path deviations drawn %dx, aircraft drawn %dx', strrep(scenario, '_', ' '), exag, scale));
view(-125, 20); % from behind and to the left of the approach
for k = 1:round(4/dt):N
    th_body = ac.gamma_gs + tr.alpha + X(4,k); % body pitch attitude
    cca_draw_aircraft(ac, xcg, pos_draw(:,k), X(8,k), th_body, psi(k), scale, [0.6 0.6 0.6]);
end
if animate
    hp = [];
    for k = 1:5:N
        if ~isempty(hp)
            delete(hp);
        end
        th_body = ac.gamma_gs + tr.alpha + X(4,k);
        hp = cca_draw_aircraft(ac, xcg, pos_draw(:,k), X(8,k), th_body, psi(k), scale, [0.85 0.1 0.1]);
        drawnow;
    end
end

%% time histories (true size)
figure;
subplot(4,1,1);
plot(t, dev(3,:));
grid on;
ylabel('height error (ft)');
title(strrep(scenario, '_', ' '));
subplot(4,1,2);
plot(t, dev(2,:));
grid on;
ylabel('lateral drift (ft)');
subplot(4,1,3);
plot(t, X(8,:)*r2d, t, X(5,:)*r2d);
grid on;
ylabel('deg');
legend('bank \phi', 'sideslip \beta');
subplot(4,1,4);
plot(t, X(2,:)*r2d, t, X(4,:)*r2d);
grid on;
ylabel('deg');
xlabel('time (s)');
legend('\Delta\alpha', '\Delta\theta');
