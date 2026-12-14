function tests = test_SUB026_power_extraction
%TEST_SUB026_POWER_EXTRACTION  SUB-026: Power extraction. Engine shaft power and bleed extraction shall cover peak electrical (SUB-073) and cooling (SUB-075) loads without exceeding the engine extraction limits.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Extraction vs limit table at idle, cruise and dash.
%   Propulsion (A. Viselli). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testExtractionWithinLimits(testCase)
E = need(testCase, 'x2_propulsion_baseline', 'extraction', 'no shaft-power and bleed extraction table at idle, cruise and dash yet.');
verifyTrue(testCase, all([E.shaft_hp] <= [E.shaft_limit_hp]), 'Shaft power above the F414 limit');
verifyTrue(testCase, all([E.bleed_lbs] <= [E.bleed_limit_lbs]), 'Bleed above the F414 limit');
end

function testGeneratorOnEngineGearbox(testCase)
P = x2_propulsion_baseline();
verifySubstring(testCase, P.accessory_drive, 'generator', 'No engine-driven generator');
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
