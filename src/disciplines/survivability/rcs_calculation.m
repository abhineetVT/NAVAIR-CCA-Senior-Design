%% Monostatic RCS of X1, X2 and X3
% Lukas Sonnleitner, Avionics & Controls Lead, Team 11
% 10 GHz, VV polarization, physical optics, azimuth sweep at 0 deg elevation.
% Needs Antenna Toolbox (platform, mesh, rcs). Takes a while per aircraft.
% Writes rcs/<x1|x2|x3>_rcs_results.csv; rcs_plots.m makes the plots and mean RCS.
clear; close all;

names = {'x1', 'x2', 'x3'};
f = 10e9; % Hz
az = 0:359; % deg
meshSize = 0.015; % max edge length, from the mesh convergence runs in rcs/mesh_convergence_results.csv

for k = 1:3
    p = platform;
    p.FileName = proj_path('src', 'disciplines', 'survivability', 'rcs', [names{k} '_stl_file.stl']);
    p.Units = 'ft';
    mesh(p, 'MaxEdgeLength', meshSize);
    sig = rcs(p, f, az, 0, 'Polarization', 'VV', 'Solver', 'PO'); % dBsm
    T = table(az(:), sig(:), 'VariableNames', {'Azimuth_deg', 'RCS_dBsm'});
    writetable(T, proj_path('src', 'disciplines', 'survivability', 'rcs', [names{k} '_rcs_results.csv']));
end
