function tests = test_SYS060_stability_all_loadings
%TEST_SYS060_STABILITY_ALL_LOADINGS  SYS-060: stable, or stabilized by the FCS (SUB-055), in all flight and loading conditions; static margin >= -5% MAC with FBW augmentation (wording proposed for the CoDR baseline).
%   Verification method in requirements.slreqx: Analysis.
%   Avionics & Controls (L. Sonnleitner). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testStaticMarginOverMission(testCase)
ac = cca_sc_inputs();
P = cca_mass_points(ac);
d_app = cca_aero_derivs(ac, P(1).x_cg, 0.15, 0.9, ac.df_land);
d_dash = cca_aero_derivs(ac, P(1).x_cg, 0.8, 0.1, 0);
for k = 1:length(P)
    SM_app = (d_app.x_np - P(k).x_cg)/ac.cbar;
    SM_dash = (d_dash.x_np - P(k).x_cg)/ac.cbar;
    verifyGreaterThanOrEqual(testCase, min(SM_app, SM_dash), -0.05, ['Static margin below -5% MAC at ' P(k).name]);
end
end

function testDutchRollNeedsAndHasAugmentation(testCase)
% bare-airframe Dutch roll at the landing point; if it is below the MIL-F-8785C
% level (zeta 0.08) the FCS must damp it, which needs fly-by-wire rudders
ac = cca_sc_inputs();
P = cca_mass_points(ac);
V = cca_approach_speed(ac, P(4).W, ac.rho_sl, P(4).x_cg);
CL = P(4).W*cos(ac.gamma_gs)/(0.5*ac.rho_sl*V^2*ac.S);
d = cca_aero_derivs(ac, P(4).x_cg, V/ac.a_sl, CL, ac.df_land);
lam = eig(cca_lat_ss(ac, d, P(4).W, V, ac.rho_sl));
dr = lam(imag(lam) > 0);
zeta = -real(dr)/abs(dr);
B = x2_avionics_baseline();
if zeta < 0.08
    verifyTrue(testCase, any(strcmp(B.fcs.surfaces, 'rudders')) && B.fcs.channels >= 2, 'Dutch roll needs a yaw damper but the rudders are not on a redundant FBW system');
end
end
