function tests = test_FT002_flight_test_instrumentation
%TEST_FT002_FLIGHT_TEST_INSTRUMENTATION  FT-002: Flight-test instrumentation. Instrumentation for air data, inertial state, control-surface positions, structural loads, gear and hook loads, and engine parameters, with telemetry to the ground station; carried outside the 1,000 lb mission avionics allocation.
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
missing = setdiff({'air data', 'inertial state', 'control surfaces', 'structural loads', 'gear and hook loads', 'engine', 'telemetry'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testOutsideMissionAllocation(testCase)
F = planBlock(testCase, {'in_mission_allocation'});
verifyFalse(testCase, F.in_mission_allocation, 'Instrumentation is inside the 1,000 lb mission avionics allocation');
end

function F = planBlock(testCase, fields)
% FT-002 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft002') || ~all(isfield(P.ft002, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft002 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft002;
end
