function tests = test_SUB018_C13_2_launch_chart
%TEST_SUB018_C13_2_LAUNCH_CHART  SUB-018: launch performance verified against the published C-13-2 catapult chart (RFP Fig. 2) at design launch weight.
%   Verification method in requirements.slreqx: Analysis.
%   Aerodynamics (H. Tracy). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testLaunchWeightAndEndSpeedAreDefined(testCase)
D = x2_sized_design();
W = D.result.W_TO;
verifyTrue(testCase, isfinite(W) && W > 0 && W <= 60000, 'Design launch weight is not a valid weight');
rho = 2116.2/(1716.5*(89.8 + 459.67));
CLm = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
Vend = sqrt(2*W/(rho*D.disc.geom.S_ref*0.9*CLm))/1.68781;
verifyTrue(testCase, isfinite(Vend) && Vend > 0, 'No end speed to compare with the chart');
end

function testAgainstChart(testCase)
D = x2_sized_design();
assumeFail(testCase, sprintf(['Incomplete: the C-13-2 chart (RFP Fig. 2) has not been digitized. Design launch weight = %.0f lb. ' ...
    'Digitize the end-speed vs. launch-weight curve for the 89.8 F, 0 kt WOD case, store it under src/data, and compare here.'], D.result.W_TO));
end
