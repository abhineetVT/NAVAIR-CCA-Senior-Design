function tests = test_SUB072_weapons_release_interlock
%TEST_SUB072_WEAPONS_RELEASE_INTERLOCK  SUB-072: release inhibited in software and hardware until authorization (SYS-046) and target confirmation.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testInterlock(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'release_interlock')
    assumeFail(testCase, 'Incomplete: the release interlock is not decided at CoDR. Add B.release_interlock to x2_avionics_baseline.m with its source.');
end
verifyTrue(testCase, B.release_interlock);
end
