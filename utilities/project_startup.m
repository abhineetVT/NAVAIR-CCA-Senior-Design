function project_startup()
%PROJECT_STARTUP  Runs automatically when team11_main.prj is opened.
%   1. Checks the toolboxes the MBSE package needs
%   2. Makes sure output folders exist
%   3. Loads the requirement set and opens the architecture model
%   4. Prints a short guide to the repository
%
%   The MATLAB path itself is managed by the project (Project > Project Path),
%   so nothing here calls addpath.

fprintf('\n=== Team 11 GobbleWorks - NAVAIR CCA (PSC: X2) ===\n');

%% 1. Toolbox check (warn, do not stop: analysis scripts still run without them)
needed = { ...
    'Simulink',             'simulink'; ...
    'System Composer',      'systemcomposer'; ...
    'Requirements Toolbox', 'slrequirements'; ...
    'Antenna Toolbox',      'antenna'};
missing = {};
for k = 1:size(needed, 1)
    if isempty(ver(needed{k, 2}))
        missing{end+1} = needed{k, 1}; %#ok<AGROW>
    end
end
if ~isempty(missing)
    warning('team11:missingToolbox', ...
        ['Missing: %s.\nThe analysis and trade-study scripts will still run, ' ...
         'but requirements and the architecture model will not open ' ...
         '(Antenna Toolbox is only needed by rcs_calculation.m).'], ...
        strjoin(missing, ', '));
end

%% 2. Output folders (generated files go here, never into the current folder)
outDirs = { proj_path('studies', 'results'), ...
            proj_path('src', 'sizing', 'results'), ...
            proj_path('exports') };
for k = 1:numel(outDirs)
    if ~isfolder(outDirs{k}), mkdir(outDirs{k}); end
end

%% 3. Requirements and architecture
reqFile  = proj_path('requirements', 'requirements.slreqx');
archFile = proj_path('platform', 'top_level_arch.slx');

if ~ismember('Requirements Toolbox', missing) && isfile(reqFile)
    slreq.load(reqFile);
    slreq.editor;
    fprintf('Loaded requirements:  %s\n', reqFile);
end

if ~ismember('System Composer', missing) && isfile(archFile)
    systemcomposer.openModel(archFile);
    fprintf('Opened architecture:  %s\n', archFile);
end

%% 4. Guide
fprintf(['\nWhere things are:\n' ...
    '  requirements/  requirement set (RFP, certification, market, derived)\n' ...
    '  platform/      System Composer architecture of X2 + variant options\n' ...
    '  test/          one unittest per requirement  ->  runtests(''test'')\n' ...
    '  src/sizing/    constraint + mission analysis, sizing loop (run_demo)\n' ...
    '  src/disciplines/  aero, propulsion, weights, S&C, cost, survivability\n' ...
    '  studies/       trade studies; outputs land in studies/results\n' ...
    '  exports/       requirement report, hierarchy view, traceability diagrams\n\n']);
end
