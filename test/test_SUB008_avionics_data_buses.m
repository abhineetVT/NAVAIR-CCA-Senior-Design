function tests = test_SUB008_avionics_data_buses
%TEST_SUB008_AVIONICS_DATA_BUSES  SUB-008: MIL-STD-1553B bus for vehicle management and stores, plus a high-bandwidth deterministic network for sensors and autonomy.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function test1553Bus(testCase)
B = x2_avionics_baseline();
verifyEqual(testCase, B.bus.standard, 'MIL-STD-1553');
verifyGreaterThanOrEqual(testCase, B.bus.count, 2);
end

function testHighBandwidthNetwork(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'high_speed_network')
    assumeFail(testCase, 'Incomplete: the sensor / autonomy network is not decided at CoDR. Add B.high_speed_network to x2_avionics_baseline.m with its source.');
end
verifyNotEmpty(testCase, B.high_speed_network);
end
