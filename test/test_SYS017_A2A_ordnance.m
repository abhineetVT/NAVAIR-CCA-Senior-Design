function tests = test_SYS017_A2A_ordnance
%TEST_SYS017_A2A_ORDNANCE  SYS-017: Air-to-air ordnance load. 2x AIM-120D.
%   Verification method in requirements.slreqx: Inspection, Demonstration.
%   Verification criteria: Two AIM-120D in the stores load-out at design mission weight.
%   Airframe & Survivability (H. Murugavel). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testTwoAIM120D(testCase)
R = x2CounterAirResult(testCase);
stores = R.final_pass.W_payload - R.requirements.weights.fixed_payload_lbf;
verifyGreaterThanOrEqual(testCase, stores, 2*356, 'Counter-air load-out is lighter than 2x AIM-120D (about 356 lb each)');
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
