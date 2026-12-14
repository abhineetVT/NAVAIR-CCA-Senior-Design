function tests = test_SUB049_high_lift_CLmax
%TEST_SUB049_HIGH_LIFT_CLMAX  SUB-049: High-lift system. The high-lift system shall provide CLmax of at least 1.8 in both takeoff and landing configurations (the value assumed by the sizing code), trimmed, at the forward CG limit.
%   Verification method in requirements.slreqx: Analysis, Test.
%   Verification criteria: Flap/slat layout and trimmed CLmax estimate (DATCOM/VSPAERO), wind tunnel before PDR (FT-009).
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testSizingCLmax(testCase)
R = load(proj_path('src', 'sizing', 'results', 'cca_requirements_X2.mat'), 'out');
verifyGreaterThanOrEqual(testCase, R.out.aero_summary.CLmax_takeoff, 1.8, 'Takeoff CLmax below 1.8');
verifyGreaterThanOrEqual(testCase, R.out.aero_summary.CLmax_landing, 1.8, 'Landing CLmax below 1.8');
end

function testTrimmedAtForwardCG(testCase)
assumeFail(testCase, 'Incomplete: no trimmed CLmax at the forward CG yet (flap/slat layout with DATCOM or VSPAERO, wind tunnel FT-009 before PDR).');
end
