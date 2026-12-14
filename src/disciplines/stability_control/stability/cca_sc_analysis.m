%% X2 stability for the final report: CG shift, static margin and lateral modes at landing
% Lukas Sonnleitner, Avionics & Controls Lead, Team 11
% Derivatives from VSPAERO (cca_sc_inputs.m), weights and CGs from the
% internal-component mass table (x2_mass_table.csv, via cca_mass_points.m).
% 1. Static margin at each mission point against the VSPAERO neutral point.
% 2. Bare-airframe lateral A matrix at landing; eigenvalues and mode shapes.
% Control surfaces are not sized yet, so no trim or control derivatives are used.
% Requirements: SYS-060 (stability in all loading conditions), SYS-061 (CG travel).
% No toolboxes needed.
clear; close all;

ac = cca_sc_inputs();
P = cca_mass_points(ac);
rho = ac.rho_sl; % approach at sea level, standard day

%% 1. Neutral point and static margin
d0 = cca_aero_derivs(ac, P(1).x_cg, 0.15, 0, 0);
np = (d0.x_np - ac.x_mac_LE)/ac.cbar; % fraction of MAC
fprintf('Neutral point %.2f ft, %.1f%% MAC\n', d0.x_np, 100*np);
for k = 1:length(P)
    SM = np - P(k).cg_mac;
    fprintf('%-15s %6.0f lb  CG %5.1f%% MAC  SM %+5.1f%% MAC\n', P(k).name, P(k).W, 100*P(k).cg_mac, 100*SM);
end

%% 2. Lateral-directional modes at the landing point (P(4)), approach speed from CoDR slide 28
W = P(4).W;
x_cg = P(4).x_cg;
V = ac.V_app;
d = cca_aero_derivs(ac, x_cg, V/ac.a_sl, 0, 0); % clean: control surfaces not modeled at CoDR
A = cca_lat_ss(ac, d, W, V, rho);
disp(A);
[vec, lam] = eig(A);
lam = diag(lam);
for k = 1:length(lam)
    v = abs(vec(:,k))/max(abs(vec(:,k))); % mode shape, |beta| |p| |r| |phi|
    if imag(lam(k)) > 0
        wn = abs(lam(k));
        zeta = -real(lam(k))/wn;
        fprintf('Dutch roll: zeta %.3f, wn %.2f rad/s, shape [%.2f %.2f %.2f %.2f]\n', zeta, wn, v);
    elseif imag(lam(k)) == 0
        fprintf('Real root %.4f 1/s, shape [%.2f %.2f %.2f %.2f]\n', real(lam(k)), v);
    end
end

%% CG shift plot
figure;
hold on; box off;
plot(100*[P(1:4).cg_mac], [P(1:4).W], '-o', 'Color', [0.55 0.11 0.25], 'LineWidth', 2);
plot(100*[P(2).cg_mac P(5).cg_mac], [P(2).W P(5).W], '--o', 'Color', [0.42 0.42 0.42], 'LineWidth', 1.5);
xline(100*np, 'k-', 'LineWidth', 1.2);
text(100*np - 0.25, 17300, sprintf('Neutral point\n%.1f%% MAC', 100*np), 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
for k = 1:length(P)
    text(100*P(k).cg_mac + 0.35, P(k).W, sprintf('%s\n%.1f%% MAC', P(k).name, 100*P(k).cg_mac), 'FontSize', 8);
end
xlim([6 21]);
ylim([11800 17700]);
xlabel('CG position (% MAC)');
ylabel('Aircraft weight (lb)');
legend('Strike mission', 'Weapons kept (bring-back)', 'Location', 'southwest');
title('CG stays ahead of the neutral point for the whole strike mission');
print('-dpng', '-r300', proj_path('studies', 'results', 'fig_cg_shift_x2.png'));
