%MAKE_EXPORTS  Write the reviewer exports to exports/, readable without MATLAB.
%
%   Run with team11_main.prj open:
%       run utilities/make_exports.m
%
%   Writes
%     exports/requirements_report.pdf     Requirements Toolbox report of requirements.slreqx
%     exports/requirements_report.html    every requirement with its text and attributes
%     exports/component_hierarchy.html    X2 physical breakdown (all levels, variants and
%                                         their options, mass and status from the stereotypes)
%     exports/traceability.html           every SYS/SUB/FT requirement with the components
%                                         that implement it and the tests that verify it,
%                                         plus a coverage summary
%   and creates a "Component Hierarchy" view in top_level_arch, ready to export
%   as an image from the Views gallery (System Composer has no command for that).
%
%   Rerun after requirements, the model or the tests change.

try
    pj = currentProject; %#ok<NASGU>
catch
    error('Open team11_main.prj first, then run this script.');
end
outDir = proj_path('exports');
if ~isfolder(outDir), mkdir(outDir); end
probs = {};

%% Load everything the links live in
slreq.clear;
rs = slreq.load(proj_path('requirements', 'requirements.slreqx'));
phys = systemcomposer.loadModel('top_level_arch');
func = systemcomposer.loadModel('functional_arch');
for s = dir(proj_path('test', '*~m.slmx'))'
    try, slreq.load(fullfile(s.folder, s.name)); catch e, probs{end+1} = ['load ' s.name ': ' e.message]; end %#ok<SAGROW>
end

%% 1. Requirements report
% (a) Requirements Toolbox report as PDF; (b) our own HTML listing of every
% requirement with all attributes, readable in any browser.
try
    opts = slreq.getReportOptions();
    opts.openReport = false;
    % the generator's verification-status section errors on MATLAB test links
    % ("Function testIds must accept one input argument"); links are still listed
    opts.includes.verificationStatus = false;
    opts.titleText = 'Team 11 GobbleWorks: X2 (XMQ-28 Fulmar) Requirements';
    opts.authors = 'Team 11 GobbleWorks';
    opts.reportPath = fullfile(outDir, 'requirements_report.pdf');
    slreq.generateReport(rs, opts);
    fprintf('Wrote exports/requirements_report.pdf\n');
catch e
    probs{end+1} = ['requirements report (pdf): ' e.message];
end
try
    attrs = {'Status', 'Owner', 'Priority', 'VerificationMethod', 'VerificationCriteria', 'Source', 'SourceDetail', 'Objective'};
    reqList = find(rs, 'Type', 'Requirement');
    [~, order] = sort(arrayfun(@(r) idxKey(r.Index), reqList, 'UniformOutput', false));
    reqList = reqList(order);
    html = {htmlHead('X2 requirements'), ...
        '<h1>Team 11 GobbleWorks: X2 (XMQ-28 Fulmar) requirements</h1>', ...
        sprintf('<p>Exported from <code>requirements/requirements.slreqx</code> on %s. %d entries.</p>', ...
                char(datetime('now', 'Format', 'dd-MMM-yyyy')), numel(reqList))};
    for i = 1:numel(reqList)
        r = reqList(i);
        depth = numel(strfind(r.Index, '.'));
        if startsWith(r.Id, '#') || depth == 0          % container / section heading
            html{end+1} = sprintf('<h%d>%s %s</h%d>', min(depth + 2, 4), esc(r.Index), esc(r.Summary), min(depth + 2, 4)); %#ok<SAGROW>
            continue
        end
        a = '';
        for k = 1:numel(attrs)
            try, v = getAttribute(r, attrs{k}); catch, v = ''; end
            if ~isempty(v), a = [a sprintf('<tr><th>%s</th><td>%s</td></tr>', attrs{k}, esc(v))]; end %#ok<AGROW>
        end
        rat = plain(r.Rationale);
        if ~isempty(rat), a = [a sprintf('<tr><th>Rationale</th><td>%s</td></tr>', esc(rat))]; end %#ok<AGROW>
        html{end+1} = sprintf(['<div class="req"><h4>%s &nbsp; %s</h4><p>%s</p>' ...
            '<table class="attr">%s</table></div>'], esc(r.Id), esc(r.Summary), esc(plain(r.Description)), a); %#ok<SAGROW>
    end
    html{end+1} = '</body></html>';
    writeHtml(fullfile(outDir, 'requirements_report.html'), html);
    fprintf('Wrote exports/requirements_report.html\n');
catch e
    probs{end+1} = ['requirements listing (html): ' e.message];
end

%% 2. Component hierarchy (HTML)
try
    html = {htmlHead('X2 Fulmar component hierarchy'), ...
            '<h1>X2 (XMQ-28 Fulmar) component hierarchy</h1>', ...
            '<p>Physical breakdown from <code>platform/top_level_arch.slx</code>. ', ...
            'Variant components list every option considered; the selected option is marked. ', ...
            'Mass and status come from the GobbleworksProfile stereotypes (sizing results).</p>', ...
            '<ul>'};
    html = [html, treeHtml(phys.Architecture.Components)];
    html{end+1} = '</ul></body></html>';
    writeHtml(fullfile(outDir, 'component_hierarchy.html'), html);
    fprintf('Wrote exports/component_hierarchy.html\n');
catch e
    probs{end+1} = ['hierarchy: ' e.message];
end

%% 3. Traceability (HTML): Implemented By and Verified By
try
    reqs = find(rs, 'Type', 'Requirement');
    rows = {}; nImpl = 0; nVer = 0; nAct = 0; gaps = {};
    for i = 1:numel(reqs)
        r = reqs(i);
        if ~startsWith(r.Id, {'SYS-', 'SUB-', 'FT-'}), continue, end
        st = getAttribute(r, 'Status');
        active = ~any(strcmp(st, {'Not applicable', 'Superseded'}));
        impl = {}; verBy = {};
        L = slreq.inLinks(r);
        for k = 1:numel(L)
            name = sourceName(L(k));
            if strcmp(L(k).Type, 'Verify'), verBy{end+1} = name; else, impl{end+1} = name; end %#ok<SAGROW>
        end
        if active
            nAct = nAct + 1;
            nImpl = nImpl + ~isempty(impl);
            nVer = nVer + ~isempty(verBy);
            if isempty(verBy), gaps{end+1} = r.Id; end %#ok<SAGROW>
        end
        rows{end+1} = sprintf('<tr%s><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>', ...
            ternary(active, '', ' class="na"'), r.Id, esc(r.Summary), esc(st), ...
            esc(strjoin(unique(impl), ', ')), esc(strjoin(unique(verBy), ', '))); %#ok<SAGROW>
    end
    html = {htmlHead('X2 requirements traceability'), ...
        '<h1>Requirements traceability</h1>', ...
        sprintf(['<p>Generated from <code>requirements.slreqx</code>, the architecture models and the ' ...
                 'test links. Active SYS/SUB/FT requirements: %d. Implemented by a function or component: %d. ' ...
                 'Verified by a unit test: %d.</p>'], nAct, nImpl, nVer), ...
        sprintf('<p>Active requirements without a test yet: %s</p>', esc(strjoin(gaps, ', '))), ...
        '<table><tr><th>ID</th><th>Requirement</th><th>Status</th><th>Implemented by</th><th>Verified by</th></tr>'};
    html = [html, rows, {'</table></body></html>'}];
    writeHtml(fullfile(outDir, 'traceability.html'), html);
    fprintf('Wrote exports/traceability.html (%d active: %d implemented, %d verified)\n', nAct, nImpl, nVer);
catch e
    probs{end+1} = ['traceability: ' e.message];
end

%% 4. Hierarchy view for the image export
try
    vname = 'Component Hierarchy';
    if isempty(getView(phys, vname))
        createView(phys, vname, 'Select', systemcomposer.query.AnyComponent, ...
            'Color', '#4472C4', 'IncludeReferenceModels', false);
    end
    save(phys);
    openViews(phys);
    fprintf('Created the "%s" view in top_level_arch and opened the Views gallery.\n', vname);
catch e
    probs{end+1} = ['view: ' e.message];
end

if isempty(probs), fprintf('No problems.\n');
else, fprintf('%d problem(s):\n', numel(probs)); fprintf('  %s\n', probs{:}); end

%% ---------------- helpers ----------------
function h = htmlHead(title)
h = ['<!DOCTYPE html><html><head><meta charset="utf-8"><title>' title '</title><style>' ...
     'body{font-family:Arial,sans-serif;margin:24px;max-width:1200px}' ...
     'table{border-collapse:collapse;width:100%;font-size:13px}' ...
     'td,th{border:1px solid #bbb;padding:4px 6px;vertical-align:top}th{background:#e8eef7;text-align:left}' ...
     'tr.na td{color:#999}ul{line-height:1.5}.sel{font-weight:bold}.opt{color:#666}' ...
     '.req{border-top:1px solid #ddd;margin:10px 0}.attr{width:auto}.attr th{width:170px;background:#f4f6fa}' ...
     '</style></head><body>'];
end

function out = treeHtml(comps)
out = {};
for ci = 1:numel(comps)
    c = comps(ci);
    isVar = isa(c, 'systemcomposer.arch.VariantComponent');
    label = esc(c.Name);
    info = stereoInfo(c);
    if isVar
        active = '';
        try, a = getActiveChoice(c); active = a.Name; catch, end
        out{end+1} = sprintf('<li><b>%s</b> <i>(variant: options considered)</i>%s<ul>', label, info); %#ok<AGROW>
        ch = getChoices(c);
        for k = 1:numel(ch)
            sel = strcmp(ch(k).Name, active);
            out{end+1} = sprintf('<li class="%s">%s%s%s</li>', ternary(sel, 'sel', 'opt'), ...
                esc(ch(k).Name), ternary(sel, ' &#10004; selected', ''), stereoInfo(ch(k))); %#ok<AGROW>
            if sel && ~isempty(ch(k).Architecture.Components)
                out{end+1} = '<ul>'; %#ok<AGROW>
                out = [out, treeHtml(ch(k).Architecture.Components)]; %#ok<AGROW>
                out{end+1} = '</ul>'; %#ok<AGROW>
            end
        end
        out{end+1} = '</ul></li>'; %#ok<AGROW>
    else
        out{end+1} = sprintf('<li><b>%s</b>%s', label, info); %#ok<AGROW>
        sub = c.Architecture.Components;
        if ~isempty(sub)
            out{end+1} = '<ul>'; %#ok<AGROW>
            out = [out, treeHtml(sub)]; %#ok<AGROW>
            out{end+1} = '</ul>'; %#ok<AGROW>
        end
        out{end+1} = '</li>'; %#ok<AGROW>
    end
end
end

function s = stereoInfo(c)
% " - mass 4,895 lb, Selected" from the PhysicalComponent stereotype, if present
s = '';
try
    m = getProperty(c, 'GobbleworksProfile.PhysicalComponent.Mass_lb');
    st = getProperty(c, 'GobbleworksProfile.PhysicalComponent.Status');
    m = str2double(m); st = strrep(st, '"', '');
    parts = {};
    if m > 0, parts{end+1} = sprintf('mass %s lb', num2str(round(m))); end
    if ~isempty(st), parts{end+1} = st; end
    if ~isempty(parts), s = [' &mdash; ' esc(strjoin(parts, ', '))]; end
catch
end
end

function k = idxKey(ix)
% sortable key for an index like 3.12.4
p = str2double(strsplit(char(ix), '.'));
k = sprintf('%05d.', p);
end

function s = plain(h)
% rich-text (HTML) field -> plain text
s = char(h);
s = regexprep(s, '(?s)<style.*?</style>', '');
s = regexprep(s, '<(br|/p|/li)[^>]*>', ' ');
s = regexprep(s, '<[^>]*>', '');
s = strrep(strrep(strrep(strrep(strrep(s, '&nbsp;', ' '), '&lt;', '<'), '&gt;', '>'), '&quot;', '"'), '&amp;', '&');
s = strtrim(regexprep(s, '\s+', ' '));
end

function n = sourceName(link)
% readable name of a link source: component path in a model, or a test file name
n = '';
try
    s = source(link);
    if contains(s.domain, 'matlab')
        [~, n] = fileparts(s.artifact);
    elseif contains(s.domain, 'simulink')
        [~, mdl] = fileparts(s.artifact);
        full = Simulink.ID.getFullName([mdl s.id]);
        n = strrep(full, [mdl '/'], '');
        n = strrep(n, 'AirVehicle/X2_Fulmar/', 'X2/');
        n = [mdl ': ' n];
    end
catch
end
if isempty(n)
    try, n = link.Description; catch, n = '(unresolved)'; end
end
end

function writeHtml(f, parts)
fid = fopen(f, 'w', 'n', 'UTF-8');
fprintf(fid, '%s\n', parts{:});
fclose(fid);
end

function s = esc(s)
s = strrep(strrep(strrep(char(s), '&', '&amp;'), '<', '&lt;'), '>', '&gt;');
end

function out = ternary(c, a, b)
if c, out = a; else, out = b; end
end
