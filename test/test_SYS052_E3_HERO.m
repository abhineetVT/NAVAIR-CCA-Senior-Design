function tests = test_SYS052_E3_HERO
%TEST_SYS052_E3_HERO  SYS-052: MIL-STD-464 shipboard electromagnetic environment, including HERO.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testE3Standard(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'e3_standard')
    assumeFail(testCase, 'Incomplete: the E3 / HERO qualification plan is not decided at CoDR. Add B.e3_standard to x2_avionics_baseline.m with its source.');
end
verifyEqual(testCase, B.e3_standard, 'MIL-STD-464');
end
