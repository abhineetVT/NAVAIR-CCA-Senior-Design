function tests = test_SUB006_outer_mold_line
%TEST_SUB006_OUTER_MOLD_LINE  SUB-006: Outer mold line / wing-fold geometry. Unfolded span <=60 ft, folded span <=35 ft (spread span if no wing fold is fitted), length <= F-35C length, height <=18.5 ft (wings folded, if fitted) - simultaneously.
%   Verification method in requirements.slreqx: Analysis, Inspection.
%   Verification criteria: All four dimensions within limits on the same configuration.
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSpanLengthTogether(testCase)
R = x2Result();
J = x2Json();
verifyLessThanOrEqual(testCase, R.geometry.b, 60, 'Unfolded span above 60 ft');
verifyLessThanOrEqual(testCase, R.geometry.b * J.geometry.fold_fraction, 35, 'Folded span above 35 ft');
verifyLessThanOrEqual(testCase, J.geometry.overall_length_ft, 51.5, 'Overall length above 51.5 ft');
end

function testHeight(testCase)
J = x2Json();
if ~isfield(J.geometry, 'overall_height_ft')
    assumeFail(testCase, 'Incomplete: add geometry.overall_height_ft (on gear, from the OpenVSP model) to cca_requirements_x2.json.');
end
verifyLessThanOrEqual(testCase, J.geometry.overall_height_ft, 18.5, 'Height above 18.5 ft');
end

function R = x2Result()
% Saved X2 strike sizing run written by src/sizing/run_demo.m.
S = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
R = S.out;
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
