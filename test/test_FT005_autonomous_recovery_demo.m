function tests = test_FT005_autonomous_recovery_demo
%TEST_FT005_AUTONOMOUS_RECOVERY_DEMO  FT-005: Autonomous recovery demonstration. JPALS 2-way automatic landing (SYS-010) and CASE I/II/III pattern logic (SYS-057) demonstrated shore-based before shipboard use.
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
missing = setdiff({'JPALS autoland', 'CASE I', 'CASE II', 'CASE III', 'wave-off and bolter'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testJpalsLinkInBaseline(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'JPALS two-way')), 'No two-way JPALS link to demonstrate (CoDR slide 34)');
end

function F = planBlock(testCase, fields)
% FT-005 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft005') || ~all(isfield(P.ft005, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft005 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft005;
end
