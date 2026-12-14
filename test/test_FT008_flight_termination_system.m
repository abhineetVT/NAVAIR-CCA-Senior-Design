function tests = test_FT008_flight_termination_system
%TEST_FT008_FLIGHT_TERMINATION_SYSTEM  FT-008: Flight termination for test. Test aircraft shall carry a flight termination system meeting RCC 319 for range safety until the autonomy and contingency logic is cleared.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Test listed in the T&E master plan with entry and exit criteria.
%   Flight Test (A. Osterhout). Run with runtests("test").
%
%   Reads x2_te_plan.m; reports Incomplete until the plan block is filled in.
tests = functiontests(localfunctions);
end

function testListedInMasterPlan(testCase)
F = planBlock(testCase, {'entry', 'exit', 'items'});
verifyNotEmpty(testCase, F.entry, 'No entry criteria');
verifyNotEmpty(testCase, F.exit, 'No exit criteria');
missing = setdiff({'flight termination system'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testRangeSafetyStandard(testCase)
F = planBlock(testCase, {'standard'});
verifyEqual(testCase, F.standard, 'RCC 319');
end

function F = planBlock(testCase, fields)
% FT-008 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft008') || ~all(isfield(P.ft008, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft008 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft008;
end
