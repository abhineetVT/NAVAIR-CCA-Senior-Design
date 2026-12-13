function tests = test_SUB004_actuation_redundancy
%TEST_SUB004_ACTUATION_REDUNDANCY  SUB-004: at least 1 level of redundancy in primary flight-control actuation.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testActuatorRedundancy(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'fcs') || ~isfield(B.fcs, 'actuator_redundancy')
    assumeFail(testCase, 'Incomplete: the actuator redundancy level is not decided at CoDR. Add B.fcs.actuator_redundancy to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.fcs.actuator_redundancy, 1);
end
