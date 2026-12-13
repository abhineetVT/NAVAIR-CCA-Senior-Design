function tests = test_SYS067_JP5_fuel
%TEST_SYS067_JP5_FUEL  SYS-067: Fuel type. The aircraft shall operate on JP-5 (MIL-DTL-5624) as the primary fuel, with JP-8 as an alternate for shore-based operations.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Fuel density used in sizing matches JP-5; engine approved for JP-5.
%   Propulsion (A. Viselli). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSizingUsesJP5Density(testCase)
J = x2Json();
rho_lb_gal = J.geometry.fuel.density_lb_per_ft3 / 7.48052;   % lb/ft^3 -> lb/gal
verifyEqual(testCase, rho_lb_gal, 6.7, 'RelTol', 0.02, sprintf('Fuel density %.2f lb/gal is not JP-5 (6.7 lb/gal)', rho_lb_gal));
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
