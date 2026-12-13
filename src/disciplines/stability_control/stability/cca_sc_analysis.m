%% X2 stability for the CoDR: CG shift over the strike mission and Dutch roll at approach
% Lukas Sonnleitner, Avionics & Controls Lead, Team 11
% 1. CG shift: weight and CG at each mission point (x2_mass_table.csv), static
%    margin against the neutral point at approach (M 0.15, landing flaps) and
%    at the sea-level dash (M 0.8, clean). CoDR slide 30.
% 2. Dutch roll: bare-airframe lateral A matrix at the landing weight and CG,
%    on the approach glideslope; eigenvalues give the Dutch roll zeta and wn.
% Requirements: SYS-060 (stability in all loading conditions), SYS-061 (CG travel).
% No toolboxes needed.
clear; close all;

ac = cca_sc_inputs();
P = cca_mass_points(ac);
rho = ac.rho_sl; % approach at sea level, standard day

%% 1. CG shift
d_app = cca_aero_derivs(ac, P(1).x_cg, 0.15, 0.9, ac.df_land); % approach, landing flaps
d_dash = cca_aero_derivs(ac, P(1).x_cg, 0.8, 0.1, 0); % sea-level dash, clean
np_app = (d_app.x_np - ac.x_mac_LE)/ac.cbar; % fraction of MAC
np_dash = (d_dash.x_np - ac.x_mac_LE)/ac.cbar;

fprintf('Neutral point: approach %.1f%% MAC, dash %.1f%% MAC\n', 100*np_app, 100*np_dash);
for k = 1:length(P)
    SM = np_app - P(k).cg_mac; % static margin against the approach neutral point
    fprintf('%-15s %6.0f lb  CG %5.1f%% MAC  SM %+5.1f%%\n', P(k).name, P(k).W, 100*P(k).cg_mac, 100*SM);
end

%% 2. Dutch roll at the landing point (P(4))
W = P(4).W;
x_cg = P(4).x_cg;
V = cca_approach_speed(ac, W, rho, x_cg);
CL = W*cos(ac.gamma_gs)/(0.5*rho*V^2*ac.S); % lift coefficient on the glideslope
d = cca_aero_derivs(ac, x_cg, V/ac.a_sl, CL, ac.df_land);
A = cca_lat_ss(ac, d, W, V, rho);
lam = eig(A);
dr = lam(imag(lam) > 0); % the one oscillatory pair is the Dutch roll
wn = abs(dr);
zeta = -real(dr)/wn;

fprintf('Approach %.1f kt, CL %.2f, Cn_beta %.4f /rad\n', V/ac.kt, CL, d.Cnb);
disp(A);
fprintf('Dutch roll: zeta %.3f, wn %.2f rad/s (MIL-F-8785C Table VI, Cat C: zeta >= 0.08, wn >= 1.0)\n', zeta, wn);

%% CG shift plot (CoDR slide 30)
figure;
hold on; grid on; box on;
plot(100*[P(1:4).cg_mac], [P(1:4).W], 'r-o', 'LineWidth', 1.5);
plot(100*[P(2).cg_mac P(5).cg_mac], [P(2).W P(5).W], 'k--o');
for k = 1:length(P)
    text(100*P(k).cg_mac + 0.2, P(k).W, P(k).name, 'FontSize', 8);
end
yl = ylim;
plot(100*np_app*[1 1], yl, 'b-');
plot(100*np_dash*[1 1], yl, 'b:');
xlabel('CG position (% MAC)');
ylabel('Aircraft weight (lb)');
legend('Strike mission', 'Weapons kept (bring-back)', 'NP approach (M 0.15)', 'NP dash (M 0.8)', 'Location', 'southwest');
title('X2 CG shift over the strike mission');
print('-dpng', '-r150', proj_path('studies', 'results', 'fig_cg_shift_x2.png'));
