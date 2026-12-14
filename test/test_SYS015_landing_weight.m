function tests = test_SYS015_landing_weight
%TEST_SYS015_LANDING_WEIGHT  SYS-015: Arrestment design landing weight. Includes 10-min loiter fuel at 10,000 ft + 2 landing attempts + 25% max fuel weight + 50% store weight.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: none written in requirements.slreqx yet.
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testMissionHasLoiterAndTwoLandings(testCase)
J = x2Json();
seg = J.missions.carrier_strike.segments;
if ~iscell(seg), seg = num2cell(seg); end
types = cellfun(@(s) string(s.type), seg);
verifyEqual(testCase, nnz(types == "landing"), 2, 'Strike mission needs two landing attempts');
k = find(types == "loiter", 1);
verifyNotEmpty(testCase, k, 'Strike mission has no loiter segment');
if ~isempty(k)
    verifyEqual(testCase, seg{k}.alt_ft, 10000, 'Loiter is not at 10,000 ft');
    verifyGreaterThanOrEqual(testCase, seg{k}.time_min, 10, 'Loiter is shorter than 10 min');
end
end

function testReserveIsQuarterOfMaximumFuel(testCase)
% RFP 3.3.2.c asks for 25% of MAXIMUM fuel; sizing keeps 25% of fuel LOADED
R = x2Result();
verifyGreaterThanOrEqual(testCase, R.final_pass.W_fuel_reserve, 0.25*R.geometry.fuel_capacity_lb, ...
    sprintf('Reserve %.0f lb is below 25%% of tank capacity (%.0f lb): sizing uses 25%% of fuel loaded', ...
    R.final_pass.W_fuel_reserve, 0.25*R.geometry.fuel_capacity_lb));
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
