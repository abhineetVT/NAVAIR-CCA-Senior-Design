function tests = test_SYS045_cyber_survivability
%TEST_SYS045_CYBER_SURVIVABILITY  SYS-045: NSA-approved encryption on all C2 and weapons links; no single compromised node can command release or approach.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEncryption(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'crypto')
    assumeFail(testCase, 'Incomplete: link encryption is not decided at CoDR. Add B.crypto to x2_avionics_baseline.m with its source.');
end
verifyEqual(testCase, B.crypto, 'NSA Type 1');
end
