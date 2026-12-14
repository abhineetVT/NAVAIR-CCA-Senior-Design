function tests = test_SUB042_ground_stability
%TEST_SUB042_GROUND_STABILITY  SUB-042: Ground stability geometry. Tip-back angle at least 15 deg, turnover angle no more than 54 deg, and nose-gear static load 8-15% of aircraft weight over the full CG range (SYS-061).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Gear geometry check on the X-2 CAD.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testTipBackAngle(testCase)
% CG height taken at the fuselage reference line of X2_V3.vsp3 until W&B gives z_cg
G = x2_vsp();
h = G.Fuselage.z - G.ground_z;
tb = atand((G.MainWheel.x - max(cgTravel()))/h);
verifyGreaterThanOrEqual(testCase, tb, 15, sprintf('Tip-back %.1f deg at the aft CG', tb));
end

function testTurnoverAngle(testCase)
G = x2_vsp();
h = G.Fuselage.z - G.ground_z;
beta = atan2(abs(G.MainWheel.y), G.MainWheel.x - G.NoseWheel.x);
d = (cgTravel() - G.NoseWheel.x)*sin(beta);     % CG to the nose-main wheel line, ground plane
psi = atand(h./d);
verifyLessThanOrEqual(testCase, max(psi), 54, sprintf('Turnover angle %.1f deg at the forward CG', max(psi)));
end

function testNoseGearLoadShare(testCase)
G = x2_vsp();
share = (G.MainWheel.x - cgTravel())/(G.MainWheel.x - G.NoseWheel.x);
verifyTrue(testCase, all(share >= 0.08 & share <= 0.15), sprintf('Nose-gear share %.1f%%-%.1f%%, outside 8-15%%', 100*min(share), 100*max(share)));
end

function x_cg = cgTravel()
% CG of every loading point (fuel burn, stores release, landing, bring-back)
P = cca_mass_points(cca_sc_inputs());
x_cg = [P.x_cg];
end
