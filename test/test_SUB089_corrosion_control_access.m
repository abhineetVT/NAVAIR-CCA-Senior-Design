function tests = test_SUB089_corrosion_control_access
%TEST_SUB089_CORROSION_CONTROL_ACCESS  SUB-089: Corrosion control access. All drainage paths, low points and corrosion-prone joints shall be inspectable without removing primary structure.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Inspection access plan.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testServicedAreasHaveDoorAccess(testCase)
A = x2_airframe_baseline();
a = lower(strjoin(string(A.access), ' | '));
for item = ["gear and hook", "fuel", "engine"]
    verifyTrue(testCase, contains(a, item), "No inspection access recorded for: " + item);
end
end

function testDrainageInspectionPlan(testCase)
d = need(testCase, 'drainage_plan', 'no drainage and low-point inspection plan yet.');
verifyNotEmpty(testCase, d);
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
