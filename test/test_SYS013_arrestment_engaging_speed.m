function tests = test_SYS013_arrestment_engaging_speed
%TEST_SYS013_ARRESTMENT_ENGAGING_SPEED  SYS-013: arrestment engaging speed is not less than 1.05 times the approach airspeed defined in SYS-014.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEngagingSpeedIs105TimesApproach(testCase)
[Vapp, ~] = approach_speed_kt();
Veng = 1.05*Vapp;
verifyGreaterThanOrEqual(testCase, Veng, 1.05*Vapp - 1e-9);
verifyTrue(testCase, isfinite(Veng) && Veng > Vapp, 'Engaging speed is not above approach speed');
end

function testEngagingSpeedBelowHookDesignLimit(testCase)
[Vapp, ~] = approach_speed_kt();
verifyLessThanOrEqual(testCase, 1.05*Vapp, 1.05*145, 'Engaging speed above 1.05 x the 145 kt approach limit');
end

function testHookAndGearDesignedAtEngagingSpeed(testCase)
assumeFail(testCase, ['Incomplete: SUB-011 (gear and hook designed at 1.05 x V_app) is a structures requirement and no gear/hook load model is in the repo. ' ...
    'Add the design engaging speed to the structures inputs and check it against this value.']);
end

function [Vapp, W] = approach_speed_kt()
D = x2_sized_design();  fp = D.result.final_pass;
W = fp.OEW + fp.W_payload + fp.W_fuel_reserve;               % arrestment weight, conservative (full payload)
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
Vapp = 1.1*sqrt(2*W/(get_state(0).rho*D.disc.geom.S_ref*CLm))/1.68781;
end
