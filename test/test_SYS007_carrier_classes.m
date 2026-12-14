function tests = test_SYS007_carrier_classes
%TEST_SYS007_CARRIER_CLASSES  SYS-007: Carrier class compatibility. Operable from CVN-68 (Nimitz) and CVN-78 (Ford) class carriers.
%   Verification method in requirements.slreqx: Analysis, Demonstration.
%   Verification criteria: Launch and recovery analysis for both carrier classes (SYS-028, SYS-029, SYS-055).
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testCVN78Launch(testCase)
% EMALS published capability: 100,000 lb to 130 kt
[W, S, CLto] = design();
V = endSpeedKt(W, S, CLto);
verifyLessThanOrEqual(testCase, W, 100000, 'Launch weight above EMALS capability');
verifyLessThanOrEqual(testCase, V, 130, sprintf('End speed %.0f kt above EMALS capability', V));
end

function testCVN68LaunchAndRecovery(testCase)
[W, S, CLto, CLland, fp] = design();
cap = chartAt(testCase, 'c13_2_launch_chart.csv', 'end_speed_kt', W, 'C-13-2 chart not digitized.');
verifyGreaterThanOrEqual(testCase, cap, endSpeedKt(W, S, CLto), 'C-13-2 cannot reach the end speed');
WL = landingWeight(fp, 0.5);
cap = chartAt(testCase, 'mk7_mod3_recovery_chart.csv', 'max_engaging_kt', WL, 'Mk 7 Mod 3 chart not digitized.');
verifyGreaterThanOrEqual(testCase, cap, 1.05*approachKt(WL, S, CLland) - 15, 'Mk 7 Mod 3 cannot arrest at this speed');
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
function V = approachKt(W, S, CLland)
% approach speed 1.1 x V_stall at sea level (SYS-014)
V = 1.1*sqrt(2*W/(0.0023769*S*CLland))/1.68781;
end

function W = landingWeight(fp, storeFraction)
% OEW + payload fraction + recovery reserve, as in the SYS-013 test
W = fp.OEW + storeFraction*fp.W_payload + fp.W_fuel_reserve;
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
