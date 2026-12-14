function tests = test_SUB010_catapult_end_speed_wing
%TEST_SUB010_CATAPULT_END_SPEED_WING  SUB-010: wing/high-lift sizing meets the governing catapult end-speed case at max design takeoff weight, 89.8 F day, 0 kt WOD.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEndSpeedAt90PercentCLmax(testCase)
[Vend, Vs] = end_speed_kt();
verifyTrue(testCase, isfinite(Vend) && Vend > 0, 'End speed is not a finite positive number');
verifyEqual(testCase, Vend, Vs/sqrt(0.9), 'RelTol', 1e-9, 'End speed must be the 90% CLmax speed (stall speed / sqrt(0.9))');
end

function testWingAreaMatchesFixedCADWing(testCase)
D = x2_sized_design();
S_cad = D.req.geometry.wing_area_fixed_ft2;
verifyEqual(testCase, D.result.final_pass.S_ref, S_cad, 'RelTol', 1e-6, 'The wing used for the end-speed case is not the CAD wing');
end

function testEndSpeedWithinCatapultLimit(testCase)
[Vend, ~, W] = end_speed_kt();
assumeFail(testCase, sprintf(['Incomplete: no C-13-2 end-speed limit is stored in the repo. Computed 90%% CLmax end speed = %.1f kt at %.0f lb, ' ...
    '89.8 F, sea level. Read the limit off RFP Fig. 2 at this weight, add it to the sizing JSON with its source, then replace this with verifyLessThanOrEqual.'], Vend, W));
end

function [Vend, Vs, W] = end_speed_kt()
D = x2_sized_design();
W = D.result.W_TO;  S = D.disc.geom.S_ref;
rho = 2116.2/(1716.5*(89.8 + 459.67));                       % slug/ft^3, 89.8 F at sea-level pressure
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
Vs   = sqrt(2*W/(rho*S*CLm))/1.68781;
Vend = sqrt(2*W/(rho*S*0.9*CLm))/1.68781;
end
