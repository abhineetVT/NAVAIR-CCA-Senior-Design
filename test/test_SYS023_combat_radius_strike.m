function tests = test_SYS023_combat_radius_strike
%TEST_SYS023_COMBAT_RADIUS_STRIKE  SYS-023: Combat radius (strike mission). >=500 nm. (700 nm desirable - MoM.)
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Sized mission radius >= 500 nm with mission fuel inside usable tank volume (unit test in test/).
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSizingConverged(testCase)
R = x2Result();
verifyTrue(testCase, logical(R.sizing.converged), 'X2 sizing loop did not converge');
verifyEqual(testCase, char(R.meta.mission_name), 'carrier_strike');
end

function testRadius(testCase)
R = x2Result();
verifyGreaterThanOrEqual(testCase, R.final_pass.radius_nm, 500, 'Strike radius below 500 nm');
if R.final_pass.radius_nm < 700
    log(testCase, sprintf('SYS-023 objective 700 nm not met: %.0f nm', R.final_pass.radius_nm));
end
end

function testFuelFitsInTanks(testCase)
R = x2Result();
verifyLessThanOrEqual(testCase, R.final_pass.W_fuel_total, R.geometry.fuel_capacity_lb, 'Mission fuel does not fit in the tanks');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
