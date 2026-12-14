function tests = test_SUB014_usable_fuel_volume
%TEST_SUB014_USABLE_FUEL_VOLUME  SUB-014: Usable fuel volume. Usable internal fuel volume (JP-5) shall hold the mission fuel plus reserve for the more demanding of the two design missions at 500 nm radius, with at least 5% margin at CoDR.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Fuel capacity / fuel loaded >= 1.05 for both missions (unit test in test/).
%   Performance & Mission Ops (A. Srivastava). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStrikeFuelMargin(testCase)
R = x2Result();
ratio = R.geometry.fuel_capacity_lb / R.final_pass.W_fuel_total;
verifyGreaterThanOrEqual(testCase, ratio, 1.05, sprintf('Strike: tank capacity / fuel loaded = %.3f', ratio));
end

function testCounterAirFuelMargin(testCase)
d = dir(proj_path('src', 'sizing', 'results', '*X2*.mat'));
R = [];
for k = 1:numel(d)
    S = load(fullfile(d(k).folder, d(k).name), 'out');
    if strcmpi(char(S.out.meta.mission_name), 'counter_air'), R = S.out; end
end
if isempty(R)
    assumeFail(testCase, 'Incomplete: no X2 counter-air sizing run in src/sizing/results.');
end
ratio = R.geometry.fuel_capacity_lb / R.final_pass.W_fuel_total;
verifyGreaterThanOrEqual(testCase, ratio, 1.05, sprintf('Counter-air: tank capacity / fuel loaded = %.3f', ratio));
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
