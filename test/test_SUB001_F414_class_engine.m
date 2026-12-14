function tests = test_SUB001_F414_class_engine
%TEST_SUB001_F414_CLASS_ENGINE  SUB-001: Engine qualification/type-certificate status. One F414-GE-400 class engine (in production, DoD qualified), about 13,000 lbf dry and 22,000 lbf with afterburner at sea-level static; any alternative must have an existing DoD or commercial qualification.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Engine model and qualification stated; sizing uses its thrust and TSFC.
%   Propulsion (A. Viselli). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testOneEngine(testCase)
J = x2Json();
verifyEqual(testCase, J.propulsion.n_engines, 1);
end

function testDryThrust(testCase)
J = x2Json();
verifyEqual(testCase, J.propulsion.T_SL_each_lbf, 13000, 'RelTol', 0.05, 'Dry SLS thrust is not F414 class (about 13,000 lbf)');
end

function testAfterburnerThrust(testCase)
J = x2Json();
verifyTrue(testCase, logical(J.propulsion.has_afterburner));
T_ab = J.propulsion.T_SL_each_lbf * J.propulsion.ab_thrust_ratio;
verifyEqual(testCase, T_ab, 22000, 'RelTol', 0.05, 'Afterburner SLS thrust is not F414 class (about 22,000 lbf)');
end

function testSizingUsesThisEngine(testCase)
R = x2Result();
J = x2Json();
verifyEqual(testCase, R.engine.T_SL, J.propulsion.T_SL_each_lbf * J.propulsion.n_engines, ...
    'Saved sizing run used a different engine thrust than the JSON: rerun run_demo');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
