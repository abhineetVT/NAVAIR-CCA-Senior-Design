function tests = test_SYS032_unfolded_span
%TEST_SYS032_UNFOLDED_SPAN  SYS-032: Unfolded wingspan. <=60 ft.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Unfolded span from the OpenVSP model <= 60 ft.
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testUnfoldedSpan(testCase)
R = x2Result();
verifyLessThanOrEqual(testCase, R.geometry.b, 60, 'Unfolded span above 60 ft');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
