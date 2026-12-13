function tests = test_SYS020_combat_radius_A2A
%TEST_SYS020_COMBAT_RADIUS_A2A  SYS-020: Combat radius (A2A mission). >=500 nm. (700 nm desirable - tracked as a Measure of Merit.)
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Sized mission radius >= 500 nm with mission fuel inside usable tank volume (unit test in test/).
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testRadius(testCase)
R = x2CounterAirResult(testCase);
verifyGreaterThanOrEqual(testCase, R.final_pass.radius_nm, 500, 'Counter-air radius below 500 nm');
if R.final_pass.radius_nm < 700
    log(testCase, sprintf('SYS-020 objective 700 nm not met: %.0f nm', R.final_pass.radius_nm));
end
end

function testFuelFitsInTanks(testCase)
R = x2CounterAirResult(testCase);
verifyLessThanOrEqual(testCase, R.final_pass.W_fuel_total, R.geometry.fuel_capacity_lb, 'Mission fuel does not fit in the tanks');
end

function R = x2CounterAirResult(testCase)
% A saved X2 sizing run of the counter-air mission, if one exists.
R = [];
d = dir(proj_path('src', 'sizing', 'results', '*X2*.mat'));
for k = 1:numel(d)
    S = load(fullfile(d(k).folder, d(k).name), 'out');
    if isfield(S, 'out') && strcmpi(char(S.out.meta.mission_name), 'counter_air')
        R = S.out;
        return;
    end
end
assumeFail(testCase, ['Incomplete: no X2 counter-air sizing run in src/sizing/results. ' ...
    'Add a counter_air mission to cca_requirements_x2.json and run run_demo with it.']);
end
