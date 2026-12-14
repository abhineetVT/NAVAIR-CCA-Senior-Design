function tests = test_SUB074_emergency_power
%TEST_SUB074_EMERGENCY_POWER  SUB-074: after generator loss, emergency power for FCS, navigation and C2 link for at least 30 min (TBR).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEmergencySourcesFitted(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(strcmp(T.item, 'SY_Batteries')), 'No batteries');
verifyTrue(testCase, any(strcmp(T.item, 'SY_PowerPack')), 'No integrated power pack');
end

function testEmergencyDuration(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'emergency_power_min')
    assumeFail(testCase, 'Incomplete: the emergency-power endurance is not decided at CoDR. Add B.emergency_power_min to x2_avionics_baseline.m with its source.');
end
verifyGreaterThanOrEqual(testCase, B.emergency_power_min, 30);
end
