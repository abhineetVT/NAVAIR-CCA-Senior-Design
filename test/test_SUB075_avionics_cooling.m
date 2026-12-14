function tests = test_SUB075_avionics_cooling
%TEST_SUB075_AVIONICS_COOLING  SUB-075: Avionics cooling. Thermal management shall cool avionics at peak load during deck operations on the 89.8 F day and at dash, using fuel as a heat sink only within fuel temperature limits.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Heat-load and sink budget at deck idle and dash.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testCoolingHardwareInLayout(testCase)
P = x2_propulsion_baseline();
verifyTrue(testCase, any(contains(P.thermal, 'ECS')), 'No avionics cooling pack');
verifyTrue(testCase, any(contains(P.thermal, 'heat exchanger')), 'No heat exchanger');
end

function testHeatLoadInsideSink(testCase)
B = need(testCase, 'x2_propulsion_baseline', 'thermal_budget', 'no heat-load and sink budget at deck idle (89.8 F) and dash yet.');
verifyTrue(testCase, all([B.heat_kW] <= [B.sink_kW]), 'Heat load exceeds the sink');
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
