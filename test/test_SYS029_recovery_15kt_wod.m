function tests = test_SYS029_recovery_15kt_wod
%TEST_SYS029_RECOVERY_15KT_WOD  SYS-029: Recovery performance vs. WOD, using Mark 7 Mod 3 gear. Achievable with WOD ≤ 15 kt.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Engaging speed relative to ship (V_engage - 15 kt) within the Mk 7 Mod 3 curve (RFP Fig. 3) at the landing weight.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEngagingSpeedOnMk7Chart(testCase)
[~, S, ~, CLland, fp] = design();
W = landingWeight(fp, 0.5);
V = 1.05*approachKt(W, S, CLland) - 15;     % relative to the ship, 15 kt WOD
cap = chartAt(testCase, 'mk7_mod3_recovery_chart.csv', 'max_engaging_kt', W, ...
    sprintf('Mk 7 Mod 3 chart not digitized (needs %.0f kt relative to the ship at %.0f lb).', V, W));
verifyGreaterThanOrEqual(testCase, cap, V, sprintf('Mk 7 Mod 3 limit %.0f kt, engaging %.0f kt', cap, V));
end

function [W_TO, S, CLto, CLland, fp] = design()
% converged X-2 design (same source as the SYS-012/013 and SUB-018 tests)
D = x2_sized_design();
W_TO = D.result.W_TO;  S = D.disc.geom.S_ref;  fp = D.result.final_pass;
CLto = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'takeoff'));
CLland = D.disc.aero.get_CLmax(get_state(0, 0.2), struct('config', 'landing'));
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
