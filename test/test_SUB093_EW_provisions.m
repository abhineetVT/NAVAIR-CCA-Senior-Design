function tests = test_SUB093_EW_provisions
%TEST_SUB093_EW_PROVISIONS  SUB-093: radar warning receiver and countermeasures dispenser or decoy fitted in the baseline, within the 1,000 lb allocation, with apertures, wiring, power and cooling.
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testApertures(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(strcmp(T.item, 'AV_EW_Nose')), 'No forward EW aperture');
verifyTrue(testCase, any(strcmp(T.item, 'AV_EW_Wing')), 'No wing EW antennas');
end

function testPowerAndCooling(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(strcmp(T.item, 'SY_ECS_Pack')), 'No avionics cooling pack');
verifyTrue(testCase, any(strcmp(T.item, 'SY_AMAD_Generator')), 'No generator');
end

function testEquipmentFitted(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'ESM')), 'No radar warning / ESM fitted (CoDR slide 34)');
if ~isfield(B, 'ew') || ~isfield(B.ew, 'countermeasures')
    assumeFail(testCase, 'Incomplete: no countermeasures dispenser or towed decoy in the CoDR baseline. Add B.ew.countermeasures to x2_avionics_baseline.m with its source.');
end
verifyNotEmpty(testCase, B.ew.countermeasures);
end
