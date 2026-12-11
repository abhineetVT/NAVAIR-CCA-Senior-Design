
%% AIRCRAFT MONOSTATIC RCS ANALYSIS
% 10 GHz, VV polarization, Physical Optics
% Azimuth sweep at 0 deg elevation

clear;
clc;
close all;

%% USER SETTINGS

stlFile = proj_path('src','disciplines','survivability','rcs','x2_stl_file.stl'); % X2 = PSC; change to x1/x3 to rerun the others
aircraftName = 'x2'; % must match stlFile above

frequencyHz = 10e9;       % Frequency [Hz]
polarization = 'VV';
solver = 'PO';

meshSize = 0.015;         % Maximum mesh edge length [m]

azimuthDeg = 0:1:359;      % Azimuth sweep [deg]
elevationDeg = 0;          % Elevation [deg]

%% LOAD AIRCRAFT GEOMETRY

if ~isfile(stlFile)
    error('STL file not found: %s', stlFile);
end

fprintf('\n====================================\n');
fprintf('       AIRCRAFT RCS ANALYSIS\n');
fprintf('====================================\n');

fprintf('STL file: %s\n', stlFile);
fprintf('Frequency: %.2f GHz\n', frequencyHz/1e9);
fprintf('Mesh size: %.4f m\n', meshSize);

p = platform;
p.FileName = stlFile;
p.Units = 'ft';

%% GENERATE MESH

fprintf('\nGenerating aircraft mesh...\n');

meshResult = mesh(p, 'MaxEdgeLength', meshSize);

triangleCount = size(meshResult.Triangles, 2);

fprintf('Mesh triangles: %d\n', triangleCount);

%% CALCULATE RCS

fprintf('\nCalculating azimuth RCS...\n');

[rcs_dBsm, azimuthOut, elevationOut] = rcs( ...
    p, frequencyHz, azimuthDeg, elevationDeg, ...
    'Polarization', polarization, ...
    'Solver', solver, ...
    'EnableGPU', false);

%% VALIDATE RESULTS

rcs_dBsm = rcs_dBsm(:);
azimuthOut = azimuthOut(:);

if isscalar(elevationOut)
    elevationOut = repmat(elevationOut, numel(rcs_dBsm), 1);
else
    elevationOut = elevationOut(:);
end

if numel(rcs_dBsm) ~= numel(azimuthDeg) || ...
        any(~isfinite(rcs_dBsm))
    error(['RCS calculation returned invalid or incomplete data. ' ...
           'Check the mesh and MATLAB solver output.']);
end

if numel(azimuthOut) ~= numel(rcs_dBsm)
    azimuthOut = azimuthDeg(:);
end

if numel(elevationOut) ~= numel(rcs_dBsm)
    elevationOut = repmat(elevationDeg, numel(rcs_dBsm), 1);
end

%% RCS STATISTICS

rcsLinear = 10.^(rcs_dBsm / 10);

meanRCS_dBsm = 10*log10(mean(rcsLinear));
medianRCS_dBsm = median(rcs_dBsm);
maxRCS_dBsm = max(rcs_dBsm);
minRCS_dBsm = min(rcs_dBsm);

fprintf('\n====================================\n');
fprintf('             RCS RESULTS\n');
fprintf('====================================\n');

fprintf('Maximum RCS: %.2f dBsm\n', maxRCS_dBsm);
fprintf('Minimum RCS: %.2f dBsm\n', minRCS_dBsm);
fprintf('Mean RCS:    %.2f dBsm\n', meanRCS_dBsm);
fprintf('Median RCS:  %.2f dBsm\n', medianRCS_dBsm);

%% AZIMUTH RCS PLOT

figure('Name', 'Aircraft Azimuth RCS');

plot(azimuthOut, rcs_dBsm, 'LineWidth', 1.5);

grid on;
xlim([0 360]);

xlabel('Azimuth Angle (deg)');
ylabel('RCS (dBsm)');
title('Aircraft Monostatic Azimuth RCS');

%% POLAR RCS PLOT - dBsm DISPLAY

figure('Name', 'Aircraft Polar RCS');

% Shift dBsm values so all polar radii are positive
polarRadius = rcs_dBsm - min(rcs_dBsm);

polarplot(deg2rad(azimuthOut), polarRadius, ...
    'LineWidth', 1.5);

ax = gca;

% Display radial ticks using actual dBsm values
tickValues = -20:10:30;
tickValues = tickValues(tickValues >= min(rcs_dBsm) & ...
                        tickValues <= max(rcs_dBsm));

ax.RTick = tickValues - min(rcs_dBsm);
ax.RTickLabel = compose('%.0f dBsm', tickValues);

title('Aircraft Monostatic Polar RCS');

%% SAVE RCS DATA

outputFolder = proj_path('src','disciplines','survivability','rcs');

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Create results table for CSV export
resultsTable = table( ...
    azimuthOut, ...
    elevationOut, ...
    rcs_dBsm, ...
    rcsLinear, ...
    'VariableNames', ...
    {'Azimuth_deg', 'Elevation_deg', 'RCS_dBsm', 'RCS_m2'});

% Save CSV
csvFile = fullfile(outputFolder, append(aircraftName, '_rcs_results.csv'));
writetable(resultsTable, csvFile);

% Package all simulation data into one structure
results = struct();

% Aircraft and simulation information
results.STLFile = stlFile;
results.GeometryUnits = 'ft';
results.Frequency_Hz = frequencyHz;
results.Frequency_GHz = frequencyHz / 1e9;
results.Polarization = polarization;
results.Solver = solver;
results.MeshSize_m = meshSize;
results.TriangleCount = triangleCount;

% RCS sweep data
results.Azimuth_deg = azimuthOut;
results.Elevation_deg = elevationOut;
results.RCS_dBsm = rcs_dBsm;
results.RCS_m2 = rcsLinear;

% Polar plot data
results.PolarRadius_dBsm = polarRadius;

% RCS statistics
results.Maximum_RCS_dBsm = maxRCS_dBsm;
results.Minimum_RCS_dBsm = minRCS_dBsm;
results.Mean_RCS_dBsm = meanRCS_dBsm;
results.Median_RCS_dBsm = medianRCS_dBsm;

% Save MATLAB data file
matFile = fullfile(outputFolder, append(aircraftName, '_rcs_results.mat'));
save(matFile, 'results');

fprintf('\nResults saved successfully:\n');
fprintf('CSV: %s\n', csvFile);
fprintf('MAT: %s\n', matFile);

fprintf('\nAnalysis complete.\n');
