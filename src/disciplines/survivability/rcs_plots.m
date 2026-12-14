%% RCS comparison of X1, X2 and X3: azimuth and polar plots, mean RCS
% Lukas Sonnleitner, Avionics & Controls Lead, Team 11
% Reads the CSVs written by rcs_calculation.m.
% Mean RCS is the average of the linear RCS (m^2) over all azimuths, in dBsm.
clear; close all;

names = {'X1', 'X2', 'X3'};

for k = 1:3
    T = readtable(proj_path('src', 'disciplines', 'survivability', 'rcs', [lower(names{k}) '_rcs_results.csv']));
    az{k} = T.Azimuth_deg;
    sig{k} = T.RCS_dBsm;
    fprintf('%s mean RCS: %.1f dBsm\n', names{k}, 10*log10(mean(10.^(sig{k}/10))));
end

% azimuth plot
figure;
hold on; grid on;
for k = 1:3
    plot(az{k}, sig{k}, 'LineWidth', 1.2);
end
xlim([0 360]);
xlabel('Azimuth (deg)');
ylabel('RCS (dBsm)');
legend(names);
title('Monostatic RCS, 10 GHz VV, 0 deg elevation');

% polar plot (radius = dBsm above the lowest value of all three)
lo = min([sig{1}; sig{2}; sig{3}]);
figure;
for k = 1:3
    polarplot(az{k}*pi/180, sig{k} - lo, 'LineWidth', 1.2);
    hold on;
end
legend(names);
title(sprintf('Monostatic RCS, dBsm above %.0f dBsm', lo));
