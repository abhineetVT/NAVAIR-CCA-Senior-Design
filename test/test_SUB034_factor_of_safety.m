function tests = test_SUB034_factor_of_safety
%TEST_SUB034_FACTOR_OF_SAFETY  SUB-034: Factor of safety and negative load factor. Ultimate load = 1.5 x limit load for all cases; symmetric limit load factors +5.0 g / -1.0 g at mid-mission weight.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: V-n diagram and ultimate-load sizing.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testVnLimitsAndUltimateFactor(testCase)
L = need(testCase, 'loads', 'no V-n diagram yet.');
verifyGreaterThanOrEqual(testCase, L.n_limit_pos, 5.0, 'Positive limit below +5.0 g');
verifyLessThanOrEqual(testCase, L.n_limit_neg, -1.0, 'Negative limit above -1.0 g');
verifyGreaterThanOrEqual(testCase, L.ultimate_factor, 1.5, 'Ultimate factor below 1.5');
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
