function tests = test_SUB067_emission_control
%TEST_SUB067_EMISSION_CONTROL  SUB-067: all transmitters controllable for EMCON; mission segment flyable receive-only.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEmcon(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'emcon')
    assumeFail(testCase, 'Incomplete: the EMCON modes is not decided at CoDR. Add B.emcon to x2_avionics_baseline.m with its source.');
end
verifyTrue(testCase, B.emcon);
end
