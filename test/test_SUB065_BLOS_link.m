function tests = test_SUB065_BLOS_link
%TEST_SUB065_BLOS_LINK  SUB-065: beyond-line-of-sight link (SATCOM or relay) at the 500-700 nm combat radius.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testBlosLink(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'blos_link')
    assumeFail(testCase, 'Incomplete: the beyond-line-of-sight link is not decided at CoDR. Add B.blos_link to x2_avionics_baseline.m with its source. Slide 34 shows only line-of-sight links.');
end
verifyNotEmpty(testCase, B.blos_link);
end
