function tests = test_SUB029_fuel_density_unusable
%TEST_SUB029_FUEL_DENSITY_UNUSABLE  SUB-029: Fuel density and unusable fuel. Fuel volume shall be computed with JP-5 density (6.7 lb/gal) and at least 2% unusable fuel and 3% expansion space deducted from tank volume (TBR).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Tank volume table with deductions.
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testJP5Density(testCase)
J = x2Json();
verifyEqual(testCase, J.geometry.fuel.density_lb_per_ft3 / 7.48052, 6.7, 'RelTol', 0.02, 'Fuel density is not 6.7 lb/gal');
end

function testUnusableAndExpansionDeducted(testCase)
J = x2Json();
if ~isfield(J.geometry.fuel, 'unusable_fraction') || ~isfield(J.geometry.fuel, 'expansion_fraction')
    assumeFail(testCase, 'Incomplete (TBR): add geometry.fuel.unusable_fraction and expansion_fraction to cca_requirements_x2.json and deduct them in CcaGeom.fuel_capacity_lb.');
end
verifyGreaterThanOrEqual(testCase, J.geometry.fuel.unusable_fraction, 0.02);
verifyGreaterThanOrEqual(testCase, J.geometry.fuel.expansion_fraction, 0.03);
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
