function tests = test_SUB076_actuation_power
%TEST_SUB076_ACTUATION_POWER  SUB-076: hydraulic or electro-hydrostatic actuation power for flight controls, gear, bay doors and wing fold, redundant for flight controls.
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testRedundantHydraulics(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyGreaterThanOrEqual(testCase, T.copies(strcmp(T.item, 'SY_Hydraulics')), 2, 'Flight-control actuation power is not redundant');
end

function testActuatorsForFbwSurfaces(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(strcmp(T.item, 'SY_TailActuators')), 'No stabilator / rudder actuators');
verifyTrue(testCase, any(strcmp(T.item, 'SY_WingActuators')), 'No flaperon actuators');
end
