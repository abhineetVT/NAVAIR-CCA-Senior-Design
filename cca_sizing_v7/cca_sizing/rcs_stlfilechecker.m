
%% STL DIAGNOSTICS - AIRCRAFT X1

clear;
clc;
close all;

stlFile = fullfile('rcs', 'x1_stl_file.stl');

fprintf('\nChecking STL: %s\n\n', stlFile);

% Detect bad STL features
s = stlFileChecker(stlFile, ShowLog=1);

% Display diagnostic summary
fprintf('\n========== STL DIAGNOSTICS ==========\n');

fprintf('Non-manifold edges:       %d\n', size(s.NonManifoldEdges,1));
fprintf('Non-manifold vertices:    %d\n', numel(s.NonManifoldVertices));
fprintf('Duplicate vertices:       %d\n', numel(s.DuplicateVertices));
fprintf('Slivers:                  %d\n', numel(s.Slivers));
fprintf('Normal transition edges:  %d\n', size(s.NormalTransitionEdges,1));
fprintf('Free triangles:           %d\n', numel(s.FreeTriangles));
fprintf('T-vertices:               %d\n', numel(s.TVertices));

fprintf('=====================================\n');

% Visualize detected problems
if ~isempty(s.NonManifoldEdges)
    figure;
    showNonManifoldEdges(s);
end

if ~isempty(s.NonManifoldVertices)
    figure;
    showNonManifoldVertices(s);
end

if ~isempty(s.DuplicateVertices)
    figure;
    showDuplicateVertices(s);
end

if ~isempty(s.Slivers)
    figure;
    showSlivers(s);
end

if ~isempty(s.NormalTransitionEdges)
    figure;
    showNormalTransitionEdges(s);
end

if ~isempty(s.FreeTriangles)
    figure;
    showFreeTriangles(s);
end

if ~isempty(s.TVertices)
    figure;
    showTVertices(s);
end
