function tests = test_SUB066_Link16
%TEST_SUB066_LINK16  SUB-066: Link 16 (MIDS) or equivalent with the controlling F/A-18E/F or F-35C.
%   Verification method in requirements.slreqx: Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testLink16(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'Link 16')), 'No Link 16 (CoDR slide 34)');
end
