function tests = test_SUB061_mission_sensors
%TEST_SUB061_MISSION_SENSORS  SUB-061: fire-control sensor for AIM-120D and targeting sensor for GBU-53/B inside the 1,000 lb allocation (TBD).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testFireControlRadar(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'radar')));
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyEqual(testCase, T.group(strcmp(T.item, 'AV_Radar')), {'Avionics'}, 'Radar must sit inside the 1,000 lb allocation');
end

function testTargetingSensor(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'EO/IR')), 'No EO/IR targeting sensor (CoDR slide 34)');
end
