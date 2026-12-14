function tests = test_SYS011_tropical_day_launch
%TEST_SYS011_TROPICAL_DAY_LAUNCH  SYS-011: Launch capability at max ambient temperature / zero WOD. Capable of catapult launch at 89.8°F with 0 kt Wind Over Deck.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Catapult end speed (SYS-012) achievable at max takeoff weight on the C-13-2 chart and EMALS, 89.8 F, 0 kt WOD.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEndSpeedOnC13Chart(testCase)
[W, S, CLto] = design();
V = endSpeedKt(W, S, CLto);
cap = chartAt(testCase, 'c13_2_launch_chart.csv', 'end_speed_kt', W, ...
    sprintf('C-13-2 chart not digitized (needs %.0f kt at %.0f lb, 89.8 F, 0 kt WOD).', V, W));
verifyGreaterThanOrEqual(testCase, cap, V, sprintf('C-13-2 gives %.0f kt, design needs %.0f kt', cap, V));
end

function testThrustToWeightForCatapult(testCase)
% CoDR constraint diagram (slide 11): the catapult case needs T/W 0.12 with no headwind
[W] = design();
D = x2_sized_design();
TW = D.disc.prop.T_SL/W;
verifyGreaterThanOrEqual(testCase, TW, 0.12, sprintf('T/W %.2f below the catapult constraint', TW));
end

function [W_TO, S, CLto, CLland, fp] = design()
% converged X-2 design (same source as the SYS-012/013 and SUB-018 tests)
D = x2_sized_design();
W_TO = D.result.W_TO;  S = D.disc.geom.S_ref;  fp = D.result.final_pass;
CLto = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
CLland = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
end
function V = endSpeedKt(W, S, CLto)
% end speed at 90% CLmax power-off on the 89.8 F day (SYS-012 condition 2)
rho = 2116.2/(1716.5*(89.8 + 459.67));
V = sqrt(2*W/(rho*S*0.9*CLto))/1.68781;
end
function cap = chartAt(testCase, file, col, W, what)
% capability read from a digitized RFP chart (see x2_carrier_baseline.m)
f = proj_path('src', 'data', 'carrier', file);
if ~isfile(f)
    assumeFail(testCase, sprintf('Incomplete: %s Digitize the RFP chart into src/data/carrier/%s (columns in x2_carrier_baseline.m).', what, file));
end
T = readtable(f);
verifyLessThanOrEqual(testCase, W, max(T.weight_lb), sprintf('%.0f lb is off the chart in %s', W, file));
cap = interp1(T.weight_lb, T.(col), min(W, max(T.weight_lb)));
end
