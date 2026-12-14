function tests = test_SUB039_structural_weight_allocation
%TEST_SUB039_STRUCTURAL_WEIGHT_ALLOCATION  SUB-039: Structure weight shall stay within the fraction of TOGW used by the sizing code (currently 0.27), or the sizing shall be rerun with the computed value.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Component weight build-up compared with weights.structure_frac_of_WTO.
%   Structure = wing + tail + fuselage (including the 288 lb bay structure) +
%   landing gear and arresting hook, as set in the 13 Dec 2026 requirements review.
%   Build-up: src/data/aircraft/x2_mass_table.csv (CoDR B11 group weight statement).
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStructureWithinSizingAllocation(testCase)
% the build-up structure fraction must not exceed the fraction the saved X2
% sizing run actually used; if it does, the sizing must be rerun with it
[f_build, W_s, W_tot] = structureFraction();
R = x2Result();
f_used = R.requirements.weights.structure_frac_of_WTO;
verifyLessThanOrEqual(testCase, f_build, f_used + 1e-4, sprintf( ...
    ['Build-up structure %.0f lb is %.1f%% of %.0f lb, above the %.1f%% used by the saved X2 sizing run; ' ...
     'rerun sizing with structure_frac_of_WTO = %.3f'], ...
    W_s, 100*f_build, W_tot, 100*f_used, ceil(1000*f_build)/1000));
end

function testSizingRunUsesCurrentJson(testCase)
% the saved result must come from the current input file, or the comparison above is stale
R = x2Result();
J = x2Json();
verifyEqual(testCase, R.requirements.weights.structure_frac_of_WTO, J.weights.structure_frac_of_WTO, ...
    'AbsTol', 1e-9, ...
    'Saved X2 run used a different structure fraction than cca_requirements_x2.json; rerun src/sizing/run_demo.m');
end

function testBuildUpAndSizingDescribeSameAircraft(testCase)
% the build-up and the sizing run must close at the same TOGW (within 2%)
% for the fraction comparison to mean anything
[~, ~, W_tot] = structureFraction();
R = x2Result();
verifyEqual(testCase, W_tot, R.sizing.W_TO, 'RelTol', 0.02, sprintf( ...
    'Mass table totals %.0f lb but the saved X2 run closes at %.0f lb; the build-up and the sizing describe different aircraft', ...
    W_tot, R.sizing.W_TO));
end

function testAllStructureGroupsPresent(testCase)
T = massTable();
G = structureGroups();
for k = 1:numel(G)
    verifyTrue(testCase, any(strcmp(T.group, G{k})), ['Mass table has no ' G{k} ' group']);
end
end

% ---------------------------------------------------------------- helpers
function G = structureGroups()
% weight groups counted as structure (bay structure is inside Fuselage)
G = {'Wing', 'Tail', 'Fuselage', 'Gear_Hook'};
end

function T = massTable()
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'), 'TextType', 'char');
end

function [f, W_s, W_tot] = structureFraction()
% structure weight and its fraction of the build-up TOGW (sum of every row)
T = massTable();
W_s = sum(T.weight_lb(ismember(T.group, structureGroups())));
W_tot = sum(T.weight_lb);
f = W_s / W_tot;
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
