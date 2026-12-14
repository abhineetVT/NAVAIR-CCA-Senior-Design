function tests = test_SUB041_design_sink_speed
%TEST_SUB041_DESIGN_SINK_SPEED  SUB-041: Design sink speed. Main and nose gear shall absorb an arrested landing at a design sink speed of at least 22 ft/s at the SYS-015 landing weight.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Stroke and energy calculation.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testSinkSpeedAtLeast22fps(testCase)
g = need(testCase, 'x2_carrier_baseline', 'gear', 'no gear stroke and energy calculation yet.');
verifyGreaterThanOrEqual(testCase, g.design_sink_fps, 22, 'Design sink speed below 22 ft/s');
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
