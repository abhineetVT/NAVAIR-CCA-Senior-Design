function tests = test_FT001_ground_test_prerequisites
%TEST_FT001_GROUND_TEST_PREREQUISITES  FT-001: Ground-test prerequisites to first flight. Before first flight: static test to design limit load (SYS-026), landing-gear drop test at the SUB-041 sink speed, arresting-hook static and fatigue test (SYS-036), engine ground runs, flight-control hardware-in-the-loop / iron-bird test (SUB-004, SUB-055), and EMI/EMC test (SYS-052).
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
missing = setdiff({'static limit load', 'gear drop', 'hook static', 'hook fatigue', 'engine ground run', 'iron bird', 'EMI/EMC'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testGroundTestLoads(testCase)
F = planBlock(testCase, {'static_nz_g', 'drop_sink_fps', 'hook_load_lbf'});
verifyGreaterThanOrEqual(testCase, F.static_nz_g, 5, 'Static test below the SYS-026 load factor');
verifyGreaterThanOrEqual(testCase, F.drop_sink_fps, 22, 'Drop test below the SUB-041 sink speed');
verifyGreaterThanOrEqual(testCase, F.hook_load_lbf, 200000, 'Hook test below the SYS-036 strength');
end

function F = planBlock(testCase, fields)
% FT-001 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft001') || ~all(isfield(P.ft001, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft001 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft001;
end
