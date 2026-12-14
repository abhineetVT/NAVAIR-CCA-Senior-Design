function tests = test_SYS065_combat_turnaround
%TEST_SYS065_COMBAT_TURNAROUND  SYS-065: Combat turnaround. Refuel and rearm between sorties on the flight deck in 60 min or less with existing deck crews and equipment.
%   Verification method in requirements.slreqx: Analysis, Demonstration.
%   Verification criteria: Turnaround timeline (refuel, bay load, BIT) at or under 60 min.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTurnaroundTimeline(testCase)
T = need(testCase, 'x2_carrier_baseline', 'turnaround', 'no refuel / bay load / BIT timeline yet.');
verifyLessThanOrEqual(testCase, sum([T.min]), 60, sprintf('Turnaround %.0f min', sum([T.min])));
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
