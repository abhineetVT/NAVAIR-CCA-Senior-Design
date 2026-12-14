function tests = test_SUB003_LRU_TRL
%TEST_SUB003_LRU_TRL  SUB-003: LRUs from vendors with documented TRL >= 6.
%   Verification method in requirements.slreqx: Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testTrl(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'trl_min')
    assumeFail(testCase, 'Incomplete: the LRU vendor list is not decided at CoDR. Add B.trl_min to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.trl_min, 6);
end
