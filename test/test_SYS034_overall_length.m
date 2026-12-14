function tests = test_SYS034_overall_length
%TEST_SYS034_OVERALL_LENGTH  SYS-034: Overall aircraft length. Overall length <= F-35C overall length (51.5 ft), for jet blast deflector clearance.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: Overall length from the OpenVSP model <= 51.5 ft.
%   Carrier Suitability (A. Chatterjee). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testOverallLength(testCase)
J = x2Json();
verifyLessThanOrEqual(testCase, J.geometry.overall_length_ft, 51.5, 'Overall length above the F-35C (51.5 ft)');
end

function testFuselageInsideOverallLength(testCase)
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
J = x2Json();
verifyLessThanOrEqual(testCase, R.out.geometry.l_fus, J.geometry.overall_length_ft, 'Fuselage is longer than the stated overall length');
end

function J = x2Json()
J = jsondecode(fileread(proj_path('src', 'data', 'aircraft', 'cca_requirements_x2.json')));
end
