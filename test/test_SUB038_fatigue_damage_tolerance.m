function tests = test_SUB038_fatigue_damage_tolerance
%TEST_SUB038_FATIGUE_DAMAGE_TOLERANCE  SUB-038: Fatigue and damage tolerance. Primary structure shall show fatigue life of 2x the SYS-066 design spectrum and damage tolerance per JSSG-2006.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Fatigue analysis of hook fitting, gear attach and (if fitted) fold joint.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testFatigueOfCarrierFittings(testCase)
F = need(testCase, 'fatigue', 'no fatigue / damage-tolerance analysis yet (JSSG-2006).');
verifyGreaterThanOrEqual(testCase, F.spectrum_factor, 2, 'Fatigue life below 2x the design spectrum');
for item = ["hook", "gear"]
    verifyTrue(testCase, any(contains(string(F.items), item)), "Fatigue analysis does not cover the " + item);
end
end

function v = need(testCase, path, what)
% Field of x2_airframe_baseline.m (dotted path), or Incomplete if it is not set yet.
v = x2_airframe_baseline();
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add A.%s to x2_airframe_baseline.m.', what, path));
    end
    v = v.(parts{k});
end
end
