function tests = test_SYS019_strike_ordnance
%TEST_SYS019_STRIKE_ORDNANCE  SYS-019: Strike ordnance load. 4x GBU-53/B Small Diameter Bomb II.
%   Verification method in requirements.slreqx: Inspection, Demonstration.
%   Verification criteria: Four GBU-53/B in the stores load-out at design mission weight.
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testFourSDBII(testCase)
J = x2Json();
verifyEqual(testCase, J.geometry.stores.n_stores, 4, 'Strike load-out is not 4 stores');
verifyGreaterThanOrEqual(testCase, J.weights.store_weight_each_lbf, 204, 'Store weight is below a GBU-53/B (about 204 lb)');
if ~strcmpi(J.geometry.stores.configuration, 'internal')
    log(testCase, 'SYS-019 objective (carried internally, SYS-041) not met');
end
end

function testSizingCarriesTheStores(testCase)
R = x2Result();
J = x2Json();
stores = R.final_pass.W_payload - J.weights.fixed_payload_lbf;
verifyEqual(testCase, stores, 4*204, 'AbsTol', 1, 'Sized payload does not include 4x GBU-53/B');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
