function tests = test_SYS044_EW_self_protection
%TEST_SYS044_EW_SELF_PROTECTION  SYS-044: radar warning and expendable countermeasures, fitted within the SYS-016/018 1,000 lb allocation.
%   Verification method in requirements.slreqx: Inspection, Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testRadarWarning(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'ESM')), 'No ESM / radar warning in the baseline (CoDR slide 34)');
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyTrue(testCase, any(startsWith(T.item, 'AV_EW')), 'No EW apertures in the mass table');
end

function testCountermeasures(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'ew') || ~isfield(B.ew, 'countermeasures')
    assumeFail(testCase, 'Incomplete: the countermeasures dispenser or towed decoy (TBR) is not decided at CoDR. Add B.ew.countermeasures to x2_avionics_baseline.m with its source. It must fit inside the 1,000 lb allocation, which x2_mass_table.csv already spends in full.');
end
verifyNotEmpty(testCase, B.ew.countermeasures);
end
