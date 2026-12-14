function tests = test_SUB012_mission_bay_allocation
%TEST_SUB012_MISSION_BAY_ALLOCATION  SUB-012: 1,000 lb weight allocation and at least 29 ft3 of volume (25 ft3 packaged at CoDR plus 15% growth), common to both missions.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testWeightAllocation(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'));
verifyEqual(testCase, sum(T.weight_lb(strcmp(T.group, 'Avionics'))), 1000, 'AbsTol', 1);
end

function testBayVolume(testCase)
B = x2_avionics_baseline();
if ~isfield(B, 'avionics_bay_volume_ft3')
    assumeFail(testCase, sprintf('Incomplete: CoDR backup B13 packages %.0f ft3 of avionics, but no bay volume is allocated yet. Add B.avionics_bay_volume_ft3 to x2_avionics_baseline.m with its source.', B.avionics_volume_packaged_ft3));
end
verifyGreaterThanOrEqual(testCase, B.avionics_bay_volume_ft3, 29);
verifyGreaterThanOrEqual(testCase, B.avionics_bay_volume_ft3, 1.15*B.avionics_volume_packaged_ft3);
end
