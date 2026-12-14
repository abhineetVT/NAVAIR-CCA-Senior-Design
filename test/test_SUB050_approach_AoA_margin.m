function tests = test_SUB050_approach_AoA_margin
%TEST_SUB050_APPROACH_AOA_MARGIN  SUB-050: approach angle of attack at V_app leaves at least 3 deg to stall and respects the tail-down clearance of SUB-045.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testAlphaMarginToStallAtLeast3deg(testCase)
% With a linear lift curve, alpha_stall - alpha_app = (CLmax - CL_app)/CL_alpha, whatever the zero-lift angle.
D = x2_sized_design();  g = D.disc.geom;  fp = D.result.final_pass;
W = fp.OEW + fp.W_payload + fp.W_fuel_reserve;               % arrestment weight, conservative
rho = get_state(0).rho;
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
Vs = sqrt(2*W/(rho*g.S_ref*CLm));
Vapp = 1.1*Vs;
CL_app = W/(0.5*rho*Vapp^2*g.S_ref);
CLa = D.disc.aero.lift_curve_slope(get_state(0, Vapp/get_state(0).a));   % per rad
margin_deg = (CLm - CL_app)/CLa*180/pi;
verifyGreaterThanOrEqual(testCase, margin_deg, 3, sprintf('Only %.1f deg of angle of attack to stall at V_app', margin_deg));
end

function testApproachCLBelowCLmax(testCase)
D = x2_sized_design();  g = D.disc.geom;  fp = D.result.final_pass;
W = fp.OEW + fp.W_payload + fp.W_fuel_reserve;
rho = get_state(0).rho;
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
Vapp = 1.1*sqrt(2*W/(rho*g.S_ref*CLm));
verifyEqual(testCase, W/(0.5*rho*Vapp^2*g.S_ref), CLm/1.1^2, 'RelTol', 1e-9, 'Approach CL must be CLmax/1.1^2');
end

function testTailDownClearance(testCase)
assumeFail(testCase, ['Incomplete: SUB-045 tail-down angle is not computed anywhere in the repo (no gear geometry in x2_mass_table.csv or the stability inputs). ' ...
    'Add the main-gear and aft-fuselage positions, then verify tail-down angle > approach alpha + 2 deg.']);
end
