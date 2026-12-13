function tests = test_SUB063_built_in_test
%TEST_SUB063_BUILT_IN_TEST  SUB-063: BIT detects >= 95% and isolates >= 90% of avionics failures (TBR).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testBitCoverage(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'bit_detect')
    assumeFail(testCase, 'Incomplete: the BIT coverage analysis is not decided at CoDR. Add B.bit_detect to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.bit_detect, 0.95);
verifyGreaterThanOrEqual(testCase, B.bit_isolate, 0.90);
end
