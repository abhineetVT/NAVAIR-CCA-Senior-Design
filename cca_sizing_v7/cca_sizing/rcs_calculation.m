
%% AIRCRAFT MONOSTATIC RCS ANALYSIS
% OpenVSP STL -> MATLAB Antenna Toolbox -> RCS
%
% Output:
%   - RCS in dBsm
%   - Corrected mean RCS
%   - STL geometry diagnostics
%   - Aircraft dimensions
%   - Mesh convergence test
%   - RCS vs azimuth plots
%   - CSV and MAT result files
%
% Solver: Physical Optics (PO)
% Requires: MATLAB Antenna Toolbox

clear;
clc;
close all;

%% 1. USER PARAMETERS

stlFile = fullfile('rcs','x2_stl_file.stl');

% OpenVSP STL coordinates are in feet
geometryUnits = 'ft';

frequencyGHz = 10;
frequencyHz = frequencyGHz * 1e9;

polarization = 'VV';
solverMethod = 'PO';

azimuth = 0:1:359;
elevation = 0;

% Expected Fulmar dimensions
expectedLength = 36 * 0.3048;      % 36 ft in meters
expectedWingspan = 32 * 0.3048;   % 32 ft in meters

% Mesh convergence test [meters]
meshSizes = [0.075, 0.05, 0.04, 0.03];

%% 2. CHECK INPUT FILE

if ~isfile(stlFile)
    error('STL file not found: %s',stlFile);
end

fprintf('\n====================================\n');
fprintf('       AIRCRAFT RCS ANALYSIS\n');
fprintf('====================================\n');

fprintf('STL file: %s\n',stlFile);
fprintf('Geometry units: %s\n',geometryUnits);
fprintf('Frequency: %.2f GHz\n',frequencyGHz);

%% 3. STL GEOMETRY DIAGNOSTICS

fprintf('\nRunning STL geometry diagnostics...\n');

s = stlFileChecker(stlFile,ShowLog=1);

fprintf('\nSTL DIAGNOSTIC SUMMARY\n');

fprintf('Non-manifold edges:    %d\n', ...
    size(s.NonManifoldEdges,1));

fprintf('Non-manifold vertices: %d\n', ...
    size(s.NonManifoldVertices,1));

fprintf('Sliver triangles:      %d\n', ...
    numel(s.Slivers));

fprintf('Duplicate vertices:    %d\n', ...
    numel(s.DuplicateVertices));

fprintf('Normal transition:     %d\n', ...
    numel(s.NormalTransitionEdges));

fprintf('Free triangles:        %d\n', ...
    numel(s.FreeTriangles));

fprintf('T-vertices:            %d\n', ...
    numel(s.TVertices));

%% 4. VISUALIZE STL DEFECTS

if ~isempty(s.NonManifoldEdges)

    figure('Name','Non-Manifold Edges');
    showNonManifoldEdges(s);
    title('Non-Manifold Edges');

end

if ~isempty(s.FreeTriangles)

    figure('Name','Free Triangles');
    showFreeTriangles(s);
    title('Free Triangles');

end

if ~isempty(s.Slivers)

    figure('Name','Sliver Triangles');
    showSlivers(s);
    title('Sliver Triangles');

end

if ~isempty(s.NormalTransitionEdges)

    figure('Name','Normal Transition Edges');
    showNormalTransitionEdges(s);
    title('Normal Transition Edges');

end

%% 5. CHECK STL DIMENSIONS

fprintf('\nChecking STL dimensions...\n');

TR = stlread(stlFile);

vertices = TR.Points;

xmin = min(vertices(:,1));
xmax = max(vertices(:,1));

ymin = min(vertices(:,2));
ymax = max(vertices(:,2));

zmin = min(vertices(:,3));
zmax = max(vertices(:,3));

dimX = xmax-xmin;
dimY = ymax-ymin;
dimZ = zmax-zmin;

boundingBoxDiagonal = norm([dimX,dimY,dimZ]);

fprintf('\nSTL DIMENSIONS\n');

fprintf('X dimension: %.4f %s\n',dimX,geometryUnits);
fprintf('Y dimension: %.4f %s\n',dimY,geometryUnits);
fprintf('Z dimension: %.4f %s\n',dimZ,geometryUnits);

fprintf('Bounding box diagonal: %.4f %s\n', ...
    boundingBoxDiagonal,geometryUnits);

%% 6. CONVERT DIMENSIONS TO METERS

if strcmpi(geometryUnits,'ft')

    unitConversion = 0.3048;

elseif strcmpi(geometryUnits,'m')

    unitConversion = 1;

else

    error('Unsupported geometry unit: %s',geometryUnits);

end

dimX_m = dimX * unitConversion;
dimY_m = dimY * unitConversion;
dimZ_m = dimZ * unitConversion;

fprintf('\nSTL DIMENSIONS IN METERS\n');

fprintf('X: %.4f m\n',dimX_m);
fprintf('Y: %.4f m\n',dimY_m);
fprintf('Z: %.4f m\n',dimZ_m);

%% 7. CHECK EXPECTED AIRCRAFT DIMENSIONS

fprintf('\nAIRCRAFT DIMENSION CHECK\n');

fprintf('Expected length: %.2f m\n',expectedLength);
fprintf('Expected wingspan: %.2f m\n',expectedWingspan);

fprintf('Measured X: %.2f m\n',dimX_m);
fprintf('Measured Y: %.2f m\n',dimY_m);

if abs(dimX_m-expectedLength)/expectedLength > 0.2

    warning(['X dimension differs from expected aircraft ', ...
        'length by more than 20%%.']);

end

if abs(dimY_m-expectedWingspan)/expectedWingspan > 0.2

    warning(['Y dimension differs from expected aircraft ', ...
        'wingspan by more than 20%%.']);

end

%% 8. IMPORT AIRCRAFT GEOMETRY

fprintf('\nImporting aircraft STL...\n');

p = platform;

p.FileName = stlFile;
p.Units = geometryUnits;

fprintf('Aircraft imported successfully.\n');

%% 9. DISPLAY AIRCRAFT GEOMETRY

figure('Name','Aircraft Geometry');

show(p);

title('OpenVSP Aircraft Geometry');
axis equal;
grid on;

%% 10. MESH CONVERGENCE TEST

fprintf('\n====================================\n');
fprintf('       MESH CONVERGENCE TEST\n');
fprintf('====================================\n');

% Preallocate results
mean_rcs = nan(size(meshSizes));

triangleCounts = nan(size(meshSizes));
actualMeshSizes = nan(size(meshSizes));

% Store the most recent successful RCS calculation
rcs_dBsm = [];
azimuthOut = [];
elevationOut = [];

successfulMeshSize = NaN;
successfulMeshIndex = 0;

for k = 1:length(meshSizes)

    fprintf('\n------------------------------------\n');

    fprintf('Mesh test %d of %d\n', ...
        k,length(meshSizes));

    fprintf('Requested maximum edge: %.4f m\n', ...
        meshSizes(k));

    try

        %% Generate mesh

        fprintf('Generating mesh...\n');

        m = mesh(p,'MaxEdgeLength',meshSizes(k));

        triangleCounts(k) = size(m.Triangles,2);
        actualMeshSizes(k) = m.MaxEdgeLength;

        fprintf('Number of triangles: %d\n', ...
            triangleCounts(k));

        fprintf('Actual maximum edge: %.6f m\n', ...
            actualMeshSizes(k));

        %% Calculate RCS

        fprintf('Starting RCS calculation...\n');

        [rcs_test,az_test,el_test] = rcs( ...
            p, ...
            frequencyHz, ...
            azimuth, ...
            elevation, ...
            'Solver',solverMethod, ...
            'Polarization',polarization, ...
            'Scale','log');

        %% Calculate mean RCS

        rcs_test_linear = 10.^(rcs_test(:)/10);

        mean_rcs(k) = 10*log10(mean(rcs_test_linear));

        fprintf('Mean RCS: %.2f dBsm\n',mean_rcs(k));

        %% Save successful result

        rcs_dBsm = rcs_test;

        azimuthOut = az_test;
        elevationOut = el_test;

        successfulMeshSize = meshSizes(k);
        successfulMeshIndex = k;

        fprintf('Mesh test completed successfully.\n');

    catch ME

        fprintf('\nRCS CALCULATION FAILED\n');

        fprintf('Mesh size: %.4f m\n',meshSizes(k));

        fprintf('Error identifier: %s\n', ...
            ME.identifier);

        fprintf('Error message: %s\n', ...
            ME.message);

        fprintf('\nFULL ERROR STACK\n');

        for j = 1:numel(ME.stack)

            fprintf('%s, line %d\n', ...
                ME.stack(j).name, ...
                ME.stack(j).line);

        end

        warning('Stopping mesh convergence test.');

        break;

    end

end

%% Check successful mesh calculations

if isempty(rcs_dBsm)

    error(['All mesh convergence tests failed. ', ...
        'Review the error message and stack above.']);

end

fprintf('\nMesh convergence test completed.\n');

fprintf('Finest successful mesh: %.4f m\n', ...
    successfulMeshSize);

%% 11. PLOT MESH CONVERGENCE

validResults = ~isnan(mean_rcs);

figure('Name','RCS Mesh Convergence');

plot( ...
    meshSizes(validResults), ...
    mean_rcs(validResults), ...
    '-o', ...
    'LineWidth',1.5, ...
    'MarkerSize',8);

set(gca,'XDir','reverse');

xlabel('Maximum Mesh Edge Length [m]');
ylabel('Mean RCS [dBsm]');

title('RCS Mesh Convergence at 10 GHz');

grid on;

%% 12. PRINT MESH CONVERGENCE SUMMARY

fprintf('\nMESH CONVERGENCE SUMMARY\n');

for k = 1:length(meshSizes)

    if ~isnan(mean_rcs(k))

        fprintf(['Mesh: %.4f m | Triangles: %d | ', ...
            'Mean RCS: %.2f dBsm\n'], ...
            meshSizes(k), ...
            triangleCounts(k), ...
            mean_rcs(k));

    end

end

%% 13. DISPLAY FINAL COMPUTATIONAL MESH

fprintf('\nDisplaying final computational mesh...\n');

figure('Name','Final Aircraft Computational Mesh');

mesh(p);

title(sprintf( ...
    'Aircraft Mesh - %.4f m Maximum Edge', ...
    successfulMeshSize));

axis equal;
grid on;

%% 14. FINAL RCS STATISTICS

% RCS values are already in dBsm.
% Convert to linear square meters before averaging.

rcs_linear = 10.^(rcs_dBsm(:)/10);

meanRCS_linear = mean(rcs_linear);

meanRCS_dBsm = 10*log10(meanRCS_linear);

medianRCS_dBsm = median(rcs_dBsm(:));

maximumRCS_dBsm = max(rcs_dBsm(:));
minimumRCS_dBsm = min(rcs_dBsm(:));

%% 15. PLOT RCS VS AZIMUTH

figure('Name','Aircraft RCS');

plot(azimuthOut,rcs_dBsm,'LineWidth',1.5);

xlabel('Azimuth Angle [degrees]');
ylabel('Monostatic RCS [dBsm]');

title(sprintf( ...
    'Aircraft RCS - %.2f GHz - %s', ...
    frequencyGHz,polarization));

grid on;

xlim([min(azimuthOut),max(azimuthOut)]);

%% 16. POLAR RCS PLOT

figure('Name','Aircraft Polar RCS');

polarplot( ...
    deg2rad(azimuthOut), ...
    rcs_dBsm, ...
    'LineWidth',1.5);

title(sprintf( ...
    'Aircraft Monostatic RCS - %.2f GHz', ...
    frequencyGHz));

%% 17. EXPORT RCS RESULTS TO CSV

results = table( ...
    azimuthOut(:), ...
    repmat(elevationOut(1),numel(azimuthOut),1), ...
    rcs_dBsm(:), ...
    rcs_linear(:), ...
    'VariableNames', ...
    {'Azimuth_deg','Elevation_deg','RCS_dBsm','RCS_m2'});

outputFile = 'aircraft_RCS_results.csv';

writetable(results,outputFile);

%% 18. EXPORT MESH CONVERGENCE RESULTS

meshResults = table( ...
    meshSizes(:), ...
    actualMeshSizes(:), ...
    triangleCounts(:), ...
    mean_rcs(:), ...
    'VariableNames', ...
    {'RequestedMeshSize_m', ...
     'ActualMaxEdgeLength_m', ...
     'NumberOfTriangles', ...
     'MeanRCS_dBsm'});

writetable(meshResults,'mesh_convergence_results.csv');

%% 19. SAVE MATLAB DATA

save('aircraft_RCS_results.mat', ...
    'rcs_dBsm', ...
    'rcs_linear', ...
    'azimuthOut', ...
    'elevationOut', ...
    'frequencyGHz', ...
    'frequencyHz', ...
    'polarization', ...
    'solverMethod', ...
    'meanRCS_linear', ...
    'meanRCS_dBsm', ...
    'medianRCS_dBsm', ...
    'maximumRCS_dBsm', ...
    'minimumRCS_dBsm', ...
    'dimX', ...
    'dimY', ...
    'dimZ', ...
    'dimX_m', ...
    'dimY_m', ...
    'dimZ_m', ...
    'successfulMeshSize', ...
    'successfulMeshIndex', ...
    'meshSizes', ...
    'mean_rcs', ...
    'triangleCounts', ...
    'actualMeshSizes', ...
    's');

%% 20. FINAL SUMMARY

fprintf('\n====================================\n');
fprintf('       AIRCRAFT RCS RESULTS\n');
fprintf('====================================\n');

fprintf('Frequency:       %.2f GHz\n',frequencyGHz);
fprintf('Polarization:    %s\n',polarization);
fprintf('Solver:          %s\n',solverMethod);

fprintf('\nFINAL MESH\n');

fprintf('Maximum edge:    %.4f m\n', ...
    successfulMeshSize);

fprintf('Triangles:       %d\n', ...
    triangleCounts(successfulMeshIndex));

fprintf('\nRCS STATISTICS\n');

fprintf('Maximum RCS:     %.2f dBsm\n',maximumRCS_dBsm);
fprintf('Minimum RCS:     %.2f dBsm\n',minimumRCS_dBsm);
fprintf('Mean RCS:        %.2f dBsm\n',meanRCS_dBsm);
fprintf('Median RCS:      %.2f dBsm\n',medianRCS_dBsm);

fprintf('\nAIRCRAFT DIMENSIONS\n');

fprintf('Length (X):      %.3f %s\n',dimX,geometryUnits);
fprintf('Span (Y):        %.3f %s\n',dimY,geometryUnits);
fprintf('Height (Z):      %.3f %s\n',dimZ,geometryUnits);

fprintf('\nOUTPUT FILES\n');

fprintf('aircraft_RCS_results.csv\n');
fprintf('mesh_convergence_results.csv\n');
fprintf('aircraft_RCS_results.mat\n');

fprintf('\n====================================\n');
fprintf('       ANALYSIS COMPLETED\n');
fprintf('====================================\n');
