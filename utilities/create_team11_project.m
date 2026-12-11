%CREATE_TEAM11_PROJECT  One-time script that builds team11_main.prj.
%   Run this ONCE from any folder, then commit the new team11_main.prj and
%   the resources/ folder it creates. After that, nobody needs this script:
%   double-clicking team11_main.prj does everything.
%
%   If createProject refuses the folder on your MATLAB release, make it in the
%   GUI instead (Home > New > Project > From Folder, name it team11_main) and
%   run only the "configure" section below with proj = currentProject().

root = fileparts(fileparts(mfilename('fullpath')));   % repo root

%% Create
proj = matlab.project.createProject('Folder', root, 'Name', 'team11_main');

%% Configure
% Put every file under project control
addFolderIncludingChildFiles(proj, root);

% Project path: utilities, every folder under src, plus studies/test/platform
pathRoots = {'utilities', 'src', 'studies', 'test', 'platform', 'requirements'};
for k = 1:numel(pathRoots)
    top = fullfile(root, pathRoots{k});
    if ~isfolder(top), continue, end
    sub = strsplit(genpath(top), pathsep);
    sub = sub(~cellfun(@isempty, sub));
    for j = 1:numel(sub)
        addPath(proj, sub{j});
    end
end

% Runs on open
addStartupFile(proj, fullfile(root, 'utilities', 'project_startup.m'));

fprintf('Created %s\n', fullfile(root, 'team11_main.prj'));
fprintf('Commit team11_main.prj and the resources/ folder, then test on a clean machine.\n');
