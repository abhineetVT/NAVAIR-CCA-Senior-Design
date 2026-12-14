function tests = test_SUB044_hook_geometry
%TEST_SUB044_HOOK_GEOMETRY  SUB-044: Arresting hook geometry. Hook point location and stroke shall engage the cross-deck pendants over the full touchdown attitude range, with hook-to-main-gear distance sized against wire skip and hook bounce dampers fitted.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Hook geometry on the side view at approach attitude.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testHookGeometryAtApproachAttitude(testCase)
H = need(testCase, 'x2_carrier_baseline', 'hook', 'hook point location and stroke not on the side view yet.');
verifyTrue(testCase, H.bounce_damper, 'No hook bounce damper');
verifyGreaterThan(testCase, H.hook_to_main_ft, 0, 'Hook point is not aft of the main gear');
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
