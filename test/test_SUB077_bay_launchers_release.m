function tests = test_SUB077_bay_launchers_release
%TEST_SUB077_BAY_LAUNCHERS_RELEASE  SUB-077: Bay launchers and release. AIM-120D on ejection launchers and GBU-53/B on bomb racks, with bay-door open-to-release time of 2 s or less at the dash speeds.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Launcher selection and door actuation time.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testLaunchersSelected(testCase)
Lr = need(testCase, 'bay.launchers', 'no bay launchers or racks selected yet.');
verifyTrue(testCase, any(contains(Lr, 'AIM-120D')) && any(contains(Lr, 'GBU-53')), 'Launchers not chosen for both loads');
end

function testDoorOpenToReleaseWithin2s(testCase)
t = need(testCase, 'bay.release_time_s', 'no door open-to-release time yet.');
verifyLessThanOrEqual(testCase, t, 2, sprintf('Door open-to-release %.1f s above 2 s', t));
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
