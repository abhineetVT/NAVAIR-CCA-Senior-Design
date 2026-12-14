%LINK_TESTS  Link every unit test in test/ to its requirement as "Verified By".
%
%   Run with team11_main.prj open:
%       run utilities/link_tests.m
%
%   For each test/test_<ID>_<description>.m (ID like SYS004, SUB092, FT003)
%   it finds the requirement (SYS-004, ...) in requirements/requirements.slreqx
%   and creates a Verify link from the whole test file to it. The links are
%   stored next to each test as test_<...>~m.slmx (the same way the FT tests
%   were linked) and added to the project.
%
%   Safe to rerun after new tests are pushed: a test that already has a link
%   to its requirement is skipped. Prints what it linked, skipped and could
%   not match.

try
    pj = currentProject;
catch
    error('Open team11_main.prj first, then run this script.');
end

rs = slreq.load(proj_path('requirements', 'requirements.slreqx'));
files = dir(proj_path('test', 'test_*.m'));
linked = {}; skipped = {}; problems = {};
newSets = {};

for k = 1:numel(files)
    f = fullfile(files(k).folder, files(k).name);
    tok = regexp(files(k).name, '^test_(SYS|SUB|FT|RFP)(\d+)_', 'tokens', 'once');
    if isempty(tok)
        problems{end+1} = sprintf('%s: name does not start with test_<ID>_', files(k).name); %#ok<SAGROW>
        continue
    end
    id = sprintf('%s-%s', tok{1}, tok{2});
    req = find(rs, 'Type', 'Requirement', 'Id', id);
    if isempty(req)
        problems{end+1} = sprintf('%s: no requirement %s in requirements.slreqx', files(k).name, id); %#ok<SAGROW>
        continue
    end

    % already linked? (e.g. the FT tests, linked by hand): load its link file and look for a Verify link
    slmx = fullfile(files(k).folder, [files(k).name(1:end-2) '~m.slmx']);
    if isfile(slmx)
        ls = [];
        try, ls = slreq.load(slmx); catch, end
        if isempty(ls), ls = slreq.find('type', 'LinkSet', 'Artifact', f); end
        Ls = [];
        if ~isempty(ls), Ls = getLinks(ls); end
        if ~isempty(Ls) && any(strcmp({Ls.Type}, 'Verify'))
            skipped{end+1} = sprintf('%s -> %s (already linked)', files(k).name, id); %#ok<SAGROW>
            continue
        end
    end

    try
        n = numel(strsplit(strtrim(fileread(f)), newline));
        tr = slreq.createTextRange(f, [1 n]);
        L = slreq.createLink(tr, req);
        L.Type = 'Verify';
        newSets{end+1} = f; %#ok<SAGROW>
        linked{end+1} = sprintf('%s -> %s', files(k).name, id); %#ok<SAGROW>
    catch e
        problems{end+1} = sprintf('%s -> %s: %s', files(k).name, id, e.message); %#ok<SAGROW>
    end
end

% Save only the link files this script created. (slreq.saveAll would also try
% to save link sets loaded from teammates' files, which store their own
% machine paths and fail with "Package does not exist".)
for i = 1:numel(newSets)
    try
        ls = slreq.find('type', 'LinkSet', 'Artifact', newSets{i});
        save(ls);
    catch e
        problems{end+1} = sprintf('save %s: %s', newSets{i}, e.message); %#ok<SAGROW>
    end
end

% register the link files with the project
for s = dir(proj_path('test', '*~m.slmx'))'
    try, addFile(pj, fullfile(s.folder, s.name)); catch, end
end

fprintf('\nLinked %d test(s) as Verified By:\n', numel(linked));
fprintf('  %s\n', linked{:});
fprintf('Skipped %d already linked.\n', numel(skipped));
if ~isempty(problems)
    fprintf('%d problem(s):\n', numel(problems));
    fprintf('  %s\n', problems{:});
end

% coverage: active SYS/SUB/FT requirements with no Verify link
reqs = find(rs, 'Type', 'Requirement');
noTest = {};
for i = 1:numel(reqs)
    r = reqs(i);
    if ~startsWith(r.Id, {'SYS-', 'SUB-', 'FT-'}), continue, end
    st = getAttribute(r, 'Status');
    if any(strcmp(st, {'Not applicable', 'Superseded'})), continue, end
    inL = slreq.inLinks(r);
    if isempty(inL) || ~any(strcmp({inL.Type}, 'Verify'))
        noTest{end+1} = r.Id; %#ok<SAGROW>
    end
end
fprintf('\nActive SYS/SUB/FT requirements with no Verified By test: %d\n', numel(noTest));
if ~isempty(noTest), fprintf('  %s\n', strjoin(noTest, ', ')); end
fprintf('Commit test/*.slmx, requirements/ and resources/project.\n');
