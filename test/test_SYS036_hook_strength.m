function tests = test_SYS036_hook_strength
%TEST_SYS036_HOOK_STRENGTH  SYS-036: Arresting hook design strength. ≥200,000 lbf.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Hook and fitting sized to >= 200,000 lbf limit with 1.5 ultimate factor (SUB-035).
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testHookFittingInTitanium(testCase)
A = x2_airframe_baseline();
ti = A.materials(contains({A.materials.material}, 'Ti-6Al-4V'));
verifyTrue(testCase, contains(strjoin({ti.component}, ' '), 'arresting hook'), 'Hook not in titanium');
end

function testHookLimitLoad(testCase)
L = need(testCase, 'x2_airframe_baseline', 'loads', 'no hook load analysis yet.');
verifyGreaterThanOrEqual(testCase, L.hook_limit_lbf, 200000, 'Hook design strength below 200,000 lbf');
verifyGreaterThanOrEqual(testCase, L.ultimate_factor, 1.5, 'Hook not sized to 1.5 x limit');
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
end
