function tests = test_SUB064_LOS_command_link
%TEST_SUB064_LOS_COMMAND_LINK  SUB-064: line-of-sight C2 link to the MD-5 GCS and the carrier.
%   Verification method in requirements.slreqx: Analysis, Demonstration.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMd5Link(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'MD-5 C2')), 'No MD-5 C2 link (CoDR slide 34)');
end
