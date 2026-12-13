function tests = test_SYS010_JPALS_auto_landing
%TEST_SYS010_JPALS_AUTO_LANDING  SYS-010: two-way JPALS (differential GPS) automatic carrier landing.
%   Verification method in requirements.slreqx: Test, Demonstration.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testJpalsTwoWayLink(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.datalinks, 'JPALS two-way')), 'No two-way JPALS link (CoDR slide 34)');
end

function testGpsNavigationForJpals(testCase)
B = x2_avionics_baseline();
verifyTrue(testCase, any(strcmp(B.sensors, 'INS/GPS')), 'No GPS receiver for the JPALS differential solution (CoDR slide 34)');
end

function testApproachSpeedForAutoLanding(testCase)
% the automatic approach is flown at the approach speed of the stability analysis
ac = cca_sc_inputs();
P = cca_mass_points(ac);
V = cca_approach_speed(ac, P(4).W, ac.rho_sl, P(4).x_cg);
verifyLessThan(testCase, V/ac.kt, 145, 'Approach speed above the RFP 3.3.2 b limit');
end
