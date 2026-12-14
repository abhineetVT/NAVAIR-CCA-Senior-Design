function tests = test_SYS053_shipboard_environment
%TEST_SYS053_SHIPBOARD_ENVIRONMENT  SYS-053: Natural and shipboard environment. The air vehicle shall operate and be stored in the shipboard environment of MIL-STD-810H: salt fog, humidity, fungus, solar radiation, rain, shock and vibration (catapult/arrestment), and ambient temperatures up to the 89.8 F launch day of SYS-011.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Environmental qualification matrix listing the MIL-STD-810H methods that apply to each LRU class.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEnvironmentalQualificationMatrix(testCase)
E = need(testCase, 'environment', 'no MIL-STD-810H qualification matrix by LRU class yet.');
methods = string([E.methods]);
want = ["501", "505", "506", "507", "508", "509", "514", "516"];   % high temp, solar, rain, humidity, fungus, salt fog, vibration, shock
covered = ismember(want, extractBefore(methods + ".", "."));
verifyTrue(testCase, all(covered), "MIL-STD-810H methods not covered: " + strjoin(want(~covered), ", "));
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
