function tests = test_SUB059_air_data_inertial_redundancy
%TEST_SUB059_AIR_DATA_INERTIAL_REDUNDANCY  SUB-059: redundant air data and inertial sensors, no single failure corrupts the control solution.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSensorRedundancy(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'air_data_redundancy')
    assumeFail(testCase, 'Incomplete: the air-data / inertial redundancy level is not decided at CoDR. Add B.air_data_redundancy to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.air_data_redundancy, 2);
end
