function tests = test_SYS033_folded_span
%TEST_SYS033_FOLDED_SPAN  SYS-033: Folded wingspan. <= 35 ft, measured wings-folded per NAVAIR carrier elevator/hangar clearance criteria. An aircraft without a wing fold meets this with its spread span.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Folded (or unfolded, if no fold) span <= 35 ft.
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testFoldedSpan(testCase)
% X2 has no wing fold (fold_fraction = 1), so the spread span must meet 35 ft
R = x2Result();
J = x2Json();
verifyLessThanOrEqual(testCase, R.geometry.b * J.geometry.fold_fraction, 35, 'Folded span above 35 ft');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
