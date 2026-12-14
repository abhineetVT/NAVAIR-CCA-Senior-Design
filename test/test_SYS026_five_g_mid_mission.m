function tests = test_SYS026_five_g_mid_mission
%TEST_SYS026_FIVE_G_MID_MISSION  SYS-026: Design vertical load factor (Nz) at mid-mission weight. ≥ 5g.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: V-n diagram at mid-mission weight with +5 g limit; structure sized to 1.5x limit (SUB-034).
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testFiveGLimitAtMidMissionWeight(testCase)
L = need(testCase, 'loads', 'no V-n diagram or loads analysis at mid-mission weight yet.');
D = x2_sized_design();
W_mid = 0.5*(D.result.W_TO + D.result.final_pass.mission.W_land);
verifyGreaterThanOrEqual(testCase, L.n_limit_pos, 5, 'Positive limit load factor below 5 g');
verifyGreaterThanOrEqual(testCase, L.W_design_lb, W_mid, sprintf('Loads analysis weight below mid-mission weight %.0f lb', W_mid));
verifyGreaterThanOrEqual(testCase, L.ultimate_factor, 1.5, 'Structure not sized to 1.5 x limit');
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
