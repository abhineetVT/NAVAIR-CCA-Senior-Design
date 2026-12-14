function tests = test_FT003_land_envelope_expansion
%TEST_FT003_LAND_ENVELOPE_EXPANSION  FT-003: Land-based envelope expansion. Clear the flight envelope to the dash speeds (SYS-022, SYS-025) and 5 g (SYS-026), and weapons separation (SUB-080), on land before shipboard testing.
%   Verification method in requirements.slreqx: Test.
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
missing = setdiff({'dash at 30,000 ft', 'dash at sea level', 'load factor', 'weapons separation'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testEnvelopePoints(testCase)
F = planBlock(testCase, {'dash_mach_30k', 'dash_mach_sl', 'max_nz_g'});
verifyGreaterThanOrEqual(testCase, F.dash_mach_30k, 0.8, 'Below the SYS-022 dash speed');
verifyGreaterThanOrEqual(testCase, F.dash_mach_sl, 0.8, 'Below the SYS-025 dash speed');
verifyGreaterThanOrEqual(testCase, F.max_nz_g, 5, 'Below the SYS-026 load factor');
end

function F = planBlock(testCase, fields)
% FT-003 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft003') || ~all(isfield(P.ft003, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft003 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft003;
end
