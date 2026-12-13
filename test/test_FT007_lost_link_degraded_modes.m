function tests = test_FT007_lost_link_degraded_modes
%TEST_FT007_LOST_LINK_DEGRADED_MODES  FT-007: Lost-link and degraded-mode testing. Each SYS-049 contingency branch (lost link, degraded navigation, engine or fuel fault) tested in hardware-in-the-loop and then in flight.
%   Verification method in requirements.slreqx: Test, Demonstration.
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
missing = setdiff({'lost link', 'degraded navigation', 'engine fault', 'fuel fault'}, F.items);
verifyEmpty(testCase, missing, sprintf('Missing from the plan: %s', strjoin(missing, ', ')));
end

function testLostLinkBehaviorDefined(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, isfield(B, 'lost_link') && ~isempty(B.lost_link), 'No lost-link behavior to test (CoDR slide 27)');
end

function testHilBeforeFlight(testCase)
F = planBlock(testCase, {'sequence', 'max_contingency_start_s'});
verifyEqual(testCase, F.sequence, {'HIL', 'flight'}, 'Hardware-in-the-loop must come before flight');
verifyLessThanOrEqual(testCase, F.max_contingency_start_s, 30, 'SYS-049 allows 30 s at most');
end

function F = planBlock(testCase, fields)
% FT-007 block of the plan, or Incomplete if it is not filled in yet.
P = x2_te_plan();
if ~isfield(P, 'ft007') || ~all(isfield(P.ft007, fields))
    assumeFail(testCase, sprintf('Incomplete: add P.ft007 fields (%s) to x2_te_plan.m.', strjoin(fields, ', ')));
end
F = P.ft007;
end
