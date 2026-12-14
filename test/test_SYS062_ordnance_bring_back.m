function tests = test_SYS062_ordnance_bring_back
%TEST_SYS062_ORDNANCE_BRING_BACK  SYS-062: Ordnance bring-back. The aircraft shall recover aboard ship with at least 50% of the design store weight (the SYS-015 landing weight).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Approach speed and arrestment checks (SYS-014, SYS-029) repeated with full stores as the objective case.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testApproachSpeedWithFullStores(testCase)
[~, S, ~, CLland, fp] = design();
W = landingWeight(fp, 1.0);
V = approachKt(W, S, CLland);
verifyLessThanOrEqual(testCase, V, 145, sprintf('Approach %.0f kt with full stores', V));
end

function testArrestmentWithFullStores(testCase)
[~, S, ~, CLland, fp] = design();
W = landingWeight(fp, 1.0);
V = 1.05*approachKt(W, S, CLland) - 15;
cap = chartAt(testCase, 'mk7_mod3_recovery_chart.csv', 'max_engaging_kt', W, ...
    sprintf('Mk 7 Mod 3 chart not digitized (full stores: %.0f lb at %.0f kt relative to the ship).', W, V));
verifyGreaterThanOrEqual(testCase, cap, V, 'Mk 7 Mod 3 cannot arrest with full stores');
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
