function tests = test_SYS046_weapons_release_authority
%TEST_SYS046_WEAPONS_RELEASE_AUTHORITY  SYS-046: weapon release only with human authorization, decision logged.
%   Verification method in requirements.slreqx: Analysis, Demonstration.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testHumanAuthorization(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'weapons_release_authority')
    assumeFail(testCase, 'Incomplete: the weapons-release authorization logic is not decided at CoDR. Add B.weapons_release_authority to x2_avionics_baseline.m with its source.');
end
verifyEqual(testCase, B.weapons_release_authority, 'human operator');
end
