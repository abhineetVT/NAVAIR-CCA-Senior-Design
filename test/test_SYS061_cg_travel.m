function tests = test_SYS061_cg_travel
%TEST_SYS061_CG_TRAVEL  SYS-061: Center-of-gravity travel. CG travel from fuel burn, stores release and, if fitted, wing fold shall stay inside the SYS-060 stability limits and the nose-gear load limits of SUB-042, without ballast.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: CG excursion diagram (fuel sequence and stores release) inside the allowable envelope.
%   Airframe & Survivability (H. Murugavel). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_airframe_baseline.m (CoDR record), the sizing
%   code and the OpenVSP model. Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testStaticMarginOverCGTravel(testCase)
% the most forward and most aft CG from fuel burn and stores release must both
% keep the static margin inside the SYS-060 limit (>= -5% MAC with FBW)
ac = cca_sc_inputs();
[x_cg, names] = cgTravel();
d = cca_aero_derivs(ac, x_cg(1), 0.8, 0.1, 0);
SM = (d.x_np - x_cg)/ac.cbar;
log(testCase, sprintf('CG travel %.2f to %.2f ft (%.1f%% MAC)', min(x_cg), max(x_cg), 100*(max(x_cg) - min(x_cg))/ac.cbar));
verifyGreaterThanOrEqual(testCase, min(SM), -0.05, ['Static margin below -5% MAC at ' names{SM == min(SM)}]);
end

function testNoseGearLoadOverCGTravel(testCase)
% static nose-gear load share (SUB-042: 8-15%) over the CG range
% gear stations as in cca_mass_points.m (struts of X2_V3.vsp3, extended)
x_nose = 6.6; x_main = 22.63;
[x_cg, names] = cgTravel();
share = (x_main - x_cg)/(x_main - x_nose);
bad = names(share < 0.08 | share > 0.15);
verifyEmpty(testCase, bad, sprintf('Nose-gear load share %.1f%%-%.1f%% leaves 8-15%% at: %s', ...
    100*min(share), 100*max(share), strjoin(bad, ', ')));
end

function testNoBallast(testCase)
T = readtable(proj_path('src', 'data', 'aircraft', 'x2_mass_table.csv'), 'TextType', 'string');
verifyFalse(testCase, any(contains(lower(T.item), 'ballast')), 'Mass table carries ballast');
end

function [x_cg, names] = cgTravel()
% CG of every loading point (fuel burn, stores release, landing, bring-back)
ac = cca_sc_inputs();
P = cca_mass_points(ac);
x_cg = [P.x_cg];
names = {P.name};
end
