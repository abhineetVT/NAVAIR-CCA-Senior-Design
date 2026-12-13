function tests = test_SUB009_JPALS_receiver_datalink
%TEST_SUB009_JPALS_RECEIVER_DATALINK  SUB-009: JPALS-compatible DGPS receiver and two-way datalink.
%   Verification method in requirements.slreqx: Test, Demonstration.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testJpalsReceiverAndLink(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'JPALS two-way')));
verifyTrue(testCase, any(strcmp(B.sensors, 'INS/GPS')));
end
