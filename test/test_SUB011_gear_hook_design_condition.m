function tests = test_SUB011_gear_hook_design_condition
%TEST_SUB011_GEAR_HOOK_DESIGN_CONDITION  SUB-011: Landing gear & hook design condition. Gear and hook designed to the SYS-015 arrestment landing weight at the SYS-013 engaging speed (1.05 × V_app, with V_app per SYS-014, at most 145 kt).
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Gear and hook load cases at the SYS-013 engaging speed and the SYS-015 landing weight.
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testDesignedAtEngagingSpeedAndLandingWeight(testCase)
[~, S, ~, CLland, fp] = design();
W = landingWeight(fp, 0.5);
V = 1.05*approachKt(W, S, CLland);
g = need(testCase, 'x2_carrier_baseline', 'gear', sprintf('no gear and hook load cases yet (design for %.0f lb at %.0f kt).', W, V));
verifyGreaterThanOrEqual(testCase, g.design_W_lb, W, 'Gear designed below the SYS-015 landing weight');
verifyGreaterThanOrEqual(testCase, g.design_Veng_kt, V, 'Gear designed below the SYS-013 engaging speed');
end

function v = need(testCase, rec, path, what)
% Field of a design record (dotted path), or Incomplete if it is not set yet.
v = feval(rec);
parts = strsplit(path, '.');
for k = 1:numel(parts)
    if ~isstruct(v) || ~isfield(v, parts{k}) || isempty(v(1).(parts{k}))
        assumeFail(testCase, sprintf('Incomplete: %s Add %s.%s to %s.m.', what, upper(rec(4)), path, rec));
    end
    v = v.(parts{k});
end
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
