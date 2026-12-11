%CREATE_TEAM11_PROJECT  One-time script that builds team11_main.prj.
%   Run this ONCE from any folder, then commit the new team11_main.prj and
%   the resources/ folder it creates. After that, nobody needs this script:
%   double-clicking team11_main.prj does everything.
%   Safe to re-run: it reuses the project if it already exists.

root    = fileparts(fileparts(mfilename('fullpath')));   % repo root
prjFile = fullfile(root, 'team11_main.prj');

%% Create, or reuse the project if it already exists
proj = [];
try
    p = currentProject();
    if strcmp(char(p.RootFolder), root), proj = p; end
catch
    % no project open
end
if isempty(proj)
    if isfile(prjFile)
        proj = openProject(prjFile);
    else
        proj = matlab.project.createProject('Folder', root, 'Name', 'team11_main');
    end
end

%% Put repo files under project control (skip git and project internals)
skip = {'.', '..', '.git', 'resources'};
items = dir(root);
for k = 1:numel(items)
    name = items(k).name;
    full = fullfile(root, name);
    if any(strcmp(name, skip)) || endsWith(name, '.prj')
        continue
    end
    if items(k).isdir
        addFolderIncludingChildFiles(proj, full);
    else
        addFile(proj, full);
    end
end

%% Project path: utilities and every folder under src, studies, test, platform, requirements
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

%% Runs every time the project opens
addStartupFile(proj, fullfile(root, 'utilities', 'project_startup.m'));

fprintf('Project ready: %s\n', prjFile);
fprintf('Commit team11_main.prj and the resources/ folder, then test on a clean machine.\n');
