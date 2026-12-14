function tests = test_SYS055_emals_aag
%TEST_SYS055_EMALS_AAG  SYS-055: CVN-78 launch and recovery equipment. Launch and recovery shall also be compatible with the Electromagnetic Aircraft Launch System (EMALS) and Advanced Arresting Gear (AAG) on CVN-78 class carriers, including their tow-force and run-out limits at the launch and landing weights.
%   Verification method in requirements.slreqx: Analysis.
%   Verification criteria: Launch and landing weights shown inside published EMALS/AAG capability (EMALS: 100,000 lb to 130 kn, published; AAG: limits not published, team judgment to confirm at PDR).
%   Carrier Suitability (A. Chatterjee). Run with runtests(proj_path("test")).
%   Design data: src/disciplines/subsystems/x2_*_baseline.m (CoDR records), the sizing code
%   and the OpenVSP model (utilities/x2_vsp.m). Items not decided yet report Incomplete.
tests = functiontests(localfunctions);
end

function testEMALSLaunch(testCase)
% EMALS published capability: 100,000 lb to 130 kt
[W, S, CLto] = design();
V = endSpeedKt(W, S, CLto);
verifyLessThanOrEqual(testCase, W, 100000, 'Launch weight above EMALS capability');
verifyLessThanOrEqual(testCase, V, 130, sprintf('End speed %.0f kt above EMALS capability', V));
end

function testAAGRecovery(testCase)
[~, S, ~, CLland, fp] = design();
W = landingWeight(fp, 0.5);
V = 1.05*approachKt(W, S, CLland);
G = need(testCase, 'x2_carrier_baseline', 'aag', sprintf('AAG limits not published; team judgment needed (landing %.0f lb at %.0f kt).', W, V));
verifyLessThanOrEqual(testCase, W, G.max_W_lb, 'Landing weight above the AAG limit');
verifyLessThanOrEqual(testCase, V, G.max_engaging_kt, 'Engaging speed above the AAG limit');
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
