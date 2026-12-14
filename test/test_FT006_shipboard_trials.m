function tests = test_FT006_shipboard_trials
%TEST_FT006_SHIPBOARD_TRIALS  FT-006: Shipboard trials. Sea trials on CVN-68 and CVN-78 class carriers: launch and recovery envelopes, crosswind and airwake recoveries (SYS-058), deck handling with the MD-5 GCS, turnaround (SYS-065) and hangar stowage (SYS-008).
%   Verification method in requirements.slreqx: Demonstration.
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
missing = setdiff({'launch envelope', 'recovery envelope', 'crosswind and airwake', 'deck handling', 'turnaround', 'hangar stowage'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testCarriersAndLimits(testCase)
F = planBlock(testCase, {'carriers', 'crosswind_kt', 'max_turnaround_min'});
missing = setdiff({'CVN-68', 'CVN-78'}, F.carriers);
verifyEmpty(testCase, missing, 'Both carrier classes must be trialled (SYS-007)');
verifyGreaterThanOrEqual(testCase, F.crosswind_kt, 15, 'SYS-058 crosswind not covered');
verifyLessThanOrEqual(testCase, F.max_turnaround_min, 60, 'SYS-065 turnaround limit exceeded');
end

function F = planBlock(testCase, fields)
% FT-006 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft006') || ~all(isfield(P.ft006, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft006 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft006;
end
