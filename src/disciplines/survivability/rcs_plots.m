
%% AIRCRAFT RCS COMPARISON
% Compares X1, X2, and X3 aircraft RCS results.
% Requires the individual MAT files in the rcs folder.

clear;
clc;
close all;

%% FILE SETTINGS

files = {
    proj_path('src','disciplines','survivability','rcs','x1_rcs_results.mat')
    proj_path('src','disciplines','survivability','rcs','x2_rcs_results.mat')
    proj_path('src','disciplines','survivability','rcs','x3_rcs_results.mat')
};

aircraftNames = {'X1','X2','X3'};

numAircraft = numel(files);

%% LOAD RESULTS

azimuth = cell(numAircraft,1);
rcs_dBsm = cell(numAircraft,1);
rcs_m2 = cell(numAircraft,1);

meanRCS = zeros(numAircraft,1);
medianRCS = zeros(numAircraft,1);
maxRCS = zeros(numAircraft,1);
minRCS = zeros(numAircraft,1);

fprintf('\n====================================\n');
fprintf('       AIRCRAFT RCS COMPARISON\n');
fprintf('====================================\n');

for k = 1:numAircraft

    if ~isfile(files{k})
        error('File not found: %s',files{k});
    end

    data = load(files{k});
    results = data.results;

    azimuth{k} = results.Azimuth_deg(:);
    rcs_dBsm{k} = results.RCS_dBsm(:);

    % Recalculate linear RCS from dBsm
    rcs_m2{k} = 10.^(rcs_dBsm{k}/10);

    % Validate data
    if numel(rcs_dBsm{k}) ~= 360 || ...
            any(~isfinite(rcs_dBsm{k}))
        error('%s has incomplete or invalid RCS data.', ...
            aircraftNames{k});
    end

    % Calculate statistics
    meanRCS(k) = 10*log10(mean(rcs_m2{k}));
    medianRCS(k) = median(rcs_dBsm{k});
    maxRCS(k) = max(rcs_dBsm{k});
    minRCS(k) = min(rcs_dBsm{k});

    fprintf('\n%s:\n',aircraftNames{k});
    fprintf('Mean RCS:   %.2f dBsm\n',meanRCS(k));
    fprintf('Median RCS: %.2f dBsm\n',medianRCS(k));
    fprintf('Maximum:    %.2f dBsm\n',maxRCS(k));
    fprintf('Minimum:    %.2f dBsm\n',minRCS(k));

end

%% VERIFY COMMON AZIMUTH GRID

referenceAzimuth = azimuth{1};

for k = 2:numAircraft
    if ~isequal(azimuth{k},referenceAzimuth)
        error('Aircraft azimuth grids do not match.');
    end
end

%% PRINT SUMMARY TABLE

summaryTable = table( ...
    aircraftNames(:), ...
    meanRCS, ...
    medianRCS, ...
    maxRCS, ...
    minRCS, ...
    'VariableNames', ...
    {'Aircraft','Mean_dBsm','Median_dBsm', ...
     'Maximum_dBsm','Minimum_dBsm'});

fprintf('\n========== SUMMARY ==========\n');
disp(summaryTable);

%% COMMON COLORS

colors = lines(numAircraft);

%% AZIMUTH RCS COMPARISON

figure('Name','Aircraft Azimuth RCS Comparison');

hold on;
grid on;

for k = 1:numAircraft

    plot(azimuth{k},rcs_dBsm{k}, ...
        'LineWidth',1.5, ...
        'Color',colors(k,:), ...
        'DisplayName',aircraftNames{k});

end

xlabel('Azimuth Angle (deg)');
ylabel('RCS (dBsm)');

title('Aircraft Azimuth RCS Comparison');

xlim([0 360]);
xticks(0:30:360);

legend('Location','best');
hold off;

%% POLAR RCS COMPARISON
% Use one common dBsm offset for all aircraft.
% This preserves the relative radial scale between aircraft.

globalMin = min(cellfun(@min,rcs_dBsm));
globalMax = max(cellfun(@max,rcs_dBsm));

figure('Name','Aircraft Polar RCS Comparison');

pax = polaraxes;
hold(pax,'on');

for k = 1:numAircraft

    polarRadius = rcs_dBsm{k} - globalMin;

    polarplot(pax,deg2rad(azimuth{k}),polarRadius, ...
        'LineWidth',1.5, ...
        'Color',colors(k,:), ...
        'DisplayName',aircraftNames{k});

end

% Shared radial scale and labels in actual dBsm
tickStart = ceil(globalMin/10)*10;
tickEnd = floor(globalMax/10)*10;

tickValues = tickStart:10:tickEnd;

pax.RTick = tickValues - globalMin;
pax.RTickLabel = compose('%.0f dBsm',tickValues);

rlim(pax,[0 globalMax-globalMin]);

title(pax,'Aircraft Polar RCS Comparison');

legend(pax,'Location','bestoutside');

hold(pax,'off');

%% SAVE SUMMARY

writetable(summaryTable, ...
    proj_path('src','disciplines','survivability','rcs','aircraft_rcs_comparison_summary.csv'));

fprintf('\nComparison complete.\n');
fprintf('Summary saved to src/disciplines/survivability/rcs/aircraft_rcs_comparison_summary.csv\n');
