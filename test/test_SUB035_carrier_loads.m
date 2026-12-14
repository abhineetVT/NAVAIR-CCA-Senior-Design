function tests = test_SUB035_carrier_loads
%TEST_SUB035_CARRIER_LOADS  SUB-035: Carrier landing and catapult loads. Structure shall carry arrested-landing loads at the SUB-041 sink speed and catapult tow and holdback loads from C-13-2 and EMALS at max takeoff weight.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Load paths from gear, hook and launch bar into the keel shown.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testCarrierFittingsInTitanium(testCase)
A = x2_airframe_baseline();
ti = A.materials(contains({A.materials.material}, 'Ti-6Al-4V'));
verifyNotEmpty(testCase, ti, 'No titanium structure recorded');
for item = ["arresting hook", "launch bar", "gear attach"]
    verifyTrue(testCase, contains(strjoin({ti.component}, ' '), item), "Carrier fitting not in titanium: " + item);
end
end

function testLoadPathsIntoKeel(testCase)
P = need(testCase, 'loads.carrier_paths', 'no load paths from gear, hook and launch bar into the keel yet.');
for item = ["gear", "hook", "launch bar"]
    verifyTrue(testCase, any(contains(P, item) & contains(P, 'keel')), "No load path into the keel from the " + item);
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
